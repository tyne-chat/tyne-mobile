part of 'package:fluxer_app/features/chat/presentation/widgets/composer/autocomplete_field.dart';

const int _kRoleMentionLimit = 10;
const int _kChannelLimit = 10;
const int _kEmojiLimit = 50;
const int _kAutocompleteTypingDebounceMs = 300;
const Duration _kAutocompleteFadeDuration = FluxerMotionTheme.fastDuration;
const Duration _kAutocompleteAnnounceDelay = Duration(milliseconds: 700);

String _composerMentionAutocompleteRightLabel(
  Member member,
  Map<String, String>? discriminatorByUserId,
) {
  final String? disc = discriminatorByUserId?[member.id];
  final String username = member.username;
  if (disc != null && disc.isNotEmpty && disc != '0') {
    return '$username#$disc';
  }
  return username;
}

class _ComposerRow {
  _ComposerRow({
    required this.title,
    required this.onApply,
    this.subtitle,
    this.mentionMember,
    this.mentionAvatarUrl,
    this.avatarUserId,
    this.avatarImageUrl,
    this.avatarFallbackText,
    this.avatarColor,
    this.titleColor,
    this.channelRowType,
    this.leadingIcon,
    this.emojiSurrogates,
    this.emojiImageUrl,
    this.emojiCacheKey,
    this.mediaPreviewUrl,
    this.mediaPreviewCacheKey,
    this.gif,
    this.personaTagText,
    this.personaTagIcon,
    this.personaOwnerUserId,
    this.personaOwnerAvatarUrl,
    this.personaOwnerAvatarColor,
    this.personaOwnerFallbackText,
    this.isDivider = false,
  }) : isSectionHeading = false;

  final String title;
  final VoidCallback onApply;
  final String? subtitle;
  final Member? mentionMember;
  final String? mentionAvatarUrl;
  final String? avatarUserId;
  final String? avatarImageUrl;
  final String? avatarFallbackText;
  final int? avatarColor;
  final Color? titleColor;
  final ChannelType? channelRowType;
  final IconData? leadingIcon;
  final String? emojiSurrogates;
  final String? emojiImageUrl;
  final String? emojiCacheKey;
  final String? mediaPreviewUrl;
  final String? mediaPreviewCacheKey;
  final GifPickerGif? gif;
  final String? personaTagText;
  final String? personaTagIcon;
  final String? personaOwnerUserId;
  final String? personaOwnerAvatarUrl;
  final int? personaOwnerAvatarColor;
  final String? personaOwnerFallbackText;
  final bool isDivider;
  final bool isSectionHeading;
}

class ComposerAutocompleteFieldState
    extends ConsumerState<ComposerAutocompleteField>
    with SingleTickerProviderStateMixin {
  final List<_ComposerRow> _rows = <_ComposerRow>[];
  int _selectedIndex = 0;
  int _syncGeneration = 0;
  Timer? _debounce;
  String? _panelHeading;
  bool _gifEmpty = false;
  String? _revealedQueryKey;
  Timer? _countAnnouncement;
  int? _announcedCount;

  final OverlayPortalController _overlayController = OverlayPortalController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  MentionAutocompleteSession? _mentionSession;
  ProviderSubscription<AsyncValue<Map<String, db.Role>>>?
  _guildRolesSubscription;
  String? _guildRolesWatchGuildId;
  ProviderSubscription<ChannelPermissionCaches>? _channelPermissionSubscription;
  String? _channelPermissionWatchChannelId;
  ProviderSubscription<AsyncValue<int>>? _guildMemberCountSubscription;
  String? _guildMemberCountWatchGuildId;
  ViewChannelFilterContext? _viewChannelFilterContext;
  String? _viewChannelFilterContextKey;
  // Fork: a GIF search waits for typing to pause (tyne-chat/tyne#911).
  final ForkTypingPause _forkGifSearchPause = ForkTypingPause(
    const Duration(milliseconds: _kAutocompleteTypingDebounceMs),
  );

  String get _channelId => widget.channelId ?? '';

  bool get _usesInStackPanel =>
      widget.renderMode == AutocompleteRenderMode.inStack;

  ScrollController get _activeScrollController =>
      _usesInStackPanel ? widget.panelScrollController! : _scrollController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: _kAutocompleteFadeDuration,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    widget.controller.addListener(_onTextChanged);
    widget.focusNode.addListener(_onFocusChanged);
    widget.slashSession?.addListener(_onSlashSessionChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationController.duration = context.motion.fast;
  }

  @override
  void didUpdateWidget(ComposerAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChanged);
      widget.focusNode.addListener(_onFocusChanged);
    }
    if (oldWidget.slashSession != widget.slashSession) {
      oldWidget.slashSession?.removeListener(_onSlashSessionChanged);
      widget.slashSession?.addListener(_onSlashSessionChanged);
    }
    if (oldWidget.channelId != widget.channelId) {
      _stopMentionAutocompleteWatches();
      _setRows(const <_ComposerRow>[]);
      _scheduleSync();
    }
  }

  @override
  void dispose() {
    // Fork: invalidate in-flight async autocomplete syncs immediately on dispose (tyne-chat/tyne#955).
    ++_syncGeneration;
    // Fork: no GIF search timer outlives the field (tyne-chat/tyne#911).
    _forkGifSearchPause.cancel();
    _debounce?.cancel();
    _countAnnouncement?.cancel();
    _stopMentionAutocompleteWatches();
    widget.controller.removeListener(_onTextChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    widget.slashSession?.removeListener(_onSlashSessionChanged);
    _animationController.dispose();
    _scrollController.dispose();
    widget.panelHost?.value = null;
    super.dispose();
  }

  void _onFocusChanged() {
    final ComposerSlashSession? session = widget.slashSession;
    if (session != null &&
        session.isActive &&
        (session.focusedSlot != null || session.optionalHintFocused)) {
      _scheduleSync();
      return;
    }
    if (!widget.focusNode.hasFocus) {
      _stopMentionAutocompleteWatches();
      _setRows(const <_ComposerRow>[]);
    }
  }

  void _onTextChanged() {
    _debounce?.cancel();
    final TextEditingValue editing = widget.controller.value;
    final int? caret = _autocompleteCaretIndex(editing);
    if (caret != null) {
      final ComposerAutocompleteTrigger? trigger =
          ComposerAutocompleteTrigger.detectIfAllowed(
            fullText: editing.text,
            caretIndex: caret,
          );
      if (trigger?.kind == ComposerAutocompleteTriggerKind.mention) {
        _scheduleSync();
        return;
      }
      if (hasOpenMenu) {
        _scheduleSync();
        return;
      }
    }
    _syncGeneration++;
    _debounce = Timer(
      const Duration(milliseconds: _kAutocompleteTypingDebounceMs),
      _scheduleSync,
    );
  }

  static const Duration _kFavoritesRemoteDebounce = Duration(milliseconds: 120);
  static const int _kFavoritesMinRemoteQuery = 2;

  static const Set<ComposerAutocompleteTriggerKind> _mentionTriggerKinds =
      <ComposerAutocompleteTriggerKind>{
        ComposerAutocompleteTriggerKind.mention,
        ComposerAutocompleteTriggerKind.commandArgMention,
        ComposerAutocompleteTriggerKind.commandArg,
      };

  ComposerAutocompleteTrigger? _liveMentionTrigger() {
    final ComposerSlashSession? session = widget.slashSession;
    if (session != null &&
        session.isActive &&
        session.focusedSlot?.option.type == ComposerCommandOptionType.user) {
      final String query = _slashSlotQuery(session.focusedSlot!);
      return ComposerAutocompleteTrigger(
        kind: ComposerAutocompleteTriggerKind.commandArg,
        matchStart: 0,
        matchEnd: query.length,
        matchedText: query,
        commandName: normalizeComposerCommandName(session.command?.name),
      );
    }
    final int? caret = _autocompleteCaretIndex(widget.controller.value);
    if (caret == null) {
      return null;
    }
    final ComposerAutocompleteTrigger? trigger =
        ComposerAutocompleteTrigger.detectIfAllowed(
          fullText: widget.controller.text,
          caretIndex: caret,
        );
    if (trigger == null ||
        !_mentionTriggerKinds.contains(trigger.kind) ||
        !widget.allowedTriggers.contains(trigger.kind)) {
      return null;
    }
    return trigger;
  }

  ParsedMentionQuery? _liveMentionParsedQuery() {
    final ComposerAutocompleteTrigger? trigger = _liveMentionTrigger();
    if (trigger == null) {
      return null;
    }
    return parseMentionQuery(trigger.matchedText);
  }

  String? _liveCommandArgName() {
    final ComposerAutocompleteTrigger? trigger = _liveMentionTrigger();
    if (trigger == null) {
      return null;
    }
    if (trigger.kind == ComposerAutocompleteTriggerKind.mention) {
      return null;
    }
    final String name = normalizeComposerCommandName(trigger.commandName);
    return name.isEmpty ? null : name;
  }

  int? _autocompleteCaretIndex(TextEditingValue editing) {
    final TextSelection selection = editing.selection;
    if (selection.isValid) {
      if (selection.isCollapsed) {
        return selection.baseOffset;
      }
      if (editing.composing.isValid && !editing.composing.isCollapsed) {
        return editing.composing.end;
      }
      return selection.extentOffset;
    }
    if (editing.composing.isValid && !editing.composing.isCollapsed) {
      return editing.composing.end;
    }
    return null;
  }

  void _scheduleSync() {
    if (!mounted || !widget.enabled) {
      return;
    }
    final int gen = ++_syncGeneration;
    unawaited(_sync(gen));
  }

  Future<void> _sync(int generation) async {
    if (widget.slashSession != null && widget.slashSession!.isActive) {
      await _syncSlashSession(generation);
      return;
    }
    final TextEditingValue editing = widget.controller.value;
    final int? caret = _autocompleteCaretIndex(editing);
    if (caret == null) {
      if (generation == _syncGeneration) {
        _setRows(const <_ComposerRow>[]);
      }
      return;
    }
    final String full = editing.text;
    final ComposerAutocompleteTrigger? trigger =
        ComposerAutocompleteTrigger.detectIfAllowed(
          fullText: full,
          caretIndex: caret,
        );
    if (generation != _syncGeneration) {
      return;
    }
    if (trigger == null || !widget.allowedTriggers.contains(trigger.kind)) {
      if (widget.slashSession != null && widget.slashSession!.isActive) {
        await _syncSlashSession(generation);
        return;
      }
      _stopMentionAutocompleteWatches();
      _setRows(const <_ComposerRow>[]);
      return;
    }
    switch (trigger.kind) {
      case ComposerAutocompleteTriggerKind.emojiReaction:
        _setRows(const <_ComposerRow>[]);
        return;
      case ComposerAutocompleteTriggerKind.channel:
        await _syncChannels(trigger, generation);
        return;
      case ComposerAutocompleteTriggerKind.mention:
      case ComposerAutocompleteTriggerKind.commandArgMention:
      case ComposerAutocompleteTriggerKind.commandArg:
        await _syncMention(trigger, generation);
        return;
      case ComposerAutocompleteTriggerKind.emoji:
        await _syncEmoji(trigger, generation);
        return;
      case ComposerAutocompleteTriggerKind.command:
        await _syncCommands(trigger, generation);
        return;
      case ComposerAutocompleteTriggerKind.gif:
        await _syncGifs(trigger, generation);
        return;
      case ComposerAutocompleteTriggerKind.sticker:
        await _syncStickers(trigger, generation);
        return;
      case ComposerAutocompleteTriggerKind.meme:
        _syncMemes(trigger, generation);
        return;
    }
  }

  Future<int> _channelPermissionBits() async {
    if (_channelId.isEmpty) {
      return 0;
    }
    final bool isDirectChat = isComposerDirectChat(
      // Fork: a DM thread is direct, as its DM (tyne-chat/tyne#699).
      channelId: forkDirectChatId(_channelId),
      dmConversations: ref.read(dmViewModelProvider).conversations,
      currentUserId: ref.read(currentUserIdProvider),
    );
    if (isDirectChat) {
      return allPermissions;
    }
    final int? cached = ref.read(
      channelPermissionCacheProvider(readAccountUserId(ref)),
    )[_channelId];
    if (cached != null) {
      return cached;
    }
    return await readEffectiveGuildChannelPermissionBits(
      container: ref.container,
      channelId: _channelId,
    );
  }

  Future<Channel?> _resolveComposerChannel() async {
    if (_channelId.isEmpty) {
      return null;
    }
    final Channel? cached = resolveGuildChannel(ref, _channelId);
    if (cached != null) {
      return cached;
    }
    final db.Channel? row = await ref
        .read(fluxerDatabaseProvider)
        .channelDao
        .getChannelById(_channelId);
    if (row == null) {
      return null;
    }
    return Channel.fromRow(row);
  }

  void _warmCustomEmoji() {
    ref.listen<AsyncValue<List<GuildEmojiEntry>>>(
      allGuildEmojisForPickerProvider,
      (_, AsyncValue<List<GuildEmojiEntry>> next) {
        if (mounted && next.hasValue) {
          _scheduleSync();
        }
      },
    );
  }

  void _stopMentionAutocompleteWatches() {
    final String? guildId =
        _guildMemberCountWatchGuildId ?? _guildRolesWatchGuildId;
    _stopGuildRolesWatch();
    _stopChannelPermissionWatch();
    _stopGuildMemberCountWatch();
    _clearMentionSessionCaches();
    if (guildId != null && guildId.isNotEmpty) {
      ref.read(guildMentionMemberSearchProvider).cancelGatewaySearch(guildId);
    }
  }

  void _clearMentionSessionCaches() {
    _viewChannelFilterContext = null;
    _viewChannelFilterContextKey = null;
  }

  Future<ViewChannelFilterContext?> _viewChannelFilterContextFor({
    required String guildId,
    required String channelId,
  }) async {
    final String key = '$guildId:$channelId';
    if (_viewChannelFilterContextKey == key &&
        _viewChannelFilterContext != null) {
      return _viewChannelFilterContext;
    }
    final ViewChannelFilterContext? context =
        await loadViewChannelFilterContext(
          database: ref.read(fluxerDatabaseProvider),
          channelId: channelId,
          guildId: guildId,
        );
    if (!mounted) {
      return context;
    }
    _viewChannelFilterContextKey = key;
    _viewChannelFilterContext = context;
    return context;
  }

  void _startMentionAutocompleteWatches({
    required String guildId,
    required String channelId,
  }) {
    prefetchGuildRoles(ref, guildId);
    unawaited(
      ref
          .read(channelPersonaMentionCacheProvider)
          .getChannelPersonas(
            dio: ref.read(fluxerDioProvider),
            channelId: channelId,
            guildId: guildId,
          ),
    );
    _startGuildRolesWatch(guildId);
    _startChannelPermissionWatch(channelId);
    _startGuildMemberCountWatch(guildId);
  }

  void _startGuildMemberCountWatch(String guildId) {
    if (_guildMemberCountWatchGuildId == guildId &&
        _guildMemberCountSubscription != null) {
      return;
    }
    _stopGuildMemberCountWatch();
    _guildMemberCountWatchGuildId = guildId;
    _guildMemberCountSubscription = ref.listenManual(
      guildMemberRowCountProvider(guildId),
      (AsyncValue<int>? previous, AsyncValue<int> next) {
        if (!mounted || !next.hasValue) {
          return;
        }
        if (previous?.value == next.value) {
          return;
        }
        final GuildMentionMemberSearch search = ref.read(
          guildMentionMemberSearchProvider,
        );
        if (search.snapshotMatchesRowCount(guildId, next.requireValue)) {
          return;
        }
        search.invalidateSnapshot(guildId);
        _clearMentionSessionCaches();
        _scheduleSync();
      },
    );
  }

  void _stopGuildMemberCountWatch() {
    _guildMemberCountSubscription?.close();
    _guildMemberCountSubscription = null;
    _guildMemberCountWatchGuildId = null;
  }

  void _startChannelPermissionWatch(String channelId) {
    if (channelId.isEmpty) {
      _stopChannelPermissionWatch();
      return;
    }
    if (_channelPermissionWatchChannelId == channelId &&
        _channelPermissionSubscription != null) {
      return;
    }
    _stopChannelPermissionWatch();
    _channelPermissionWatchChannelId = channelId;
    _channelPermissionSubscription = ref.listenManual(
      channelPermissionCacheProvider(readAccountUserId(ref)),
      (ChannelPermissionCaches? previous, ChannelPermissionCaches next) {
        if (!mounted) {
          return;
        }
        final int? previousBits = previous?[channelId];
        final int? nextBits = next[channelId];
        if (nextBits != null && nextBits != previousBits) {
          _clearMentionSessionCaches();
          _scheduleSync();
        }
      },
    );
    unawaited(
      ref
          .read(channelPermissionCacheProvider(readAccountUserId(ref)).notifier)
          .rebuildChannel(channelId),
    );
  }

  void _stopChannelPermissionWatch() {
    _channelPermissionSubscription?.close();
    _channelPermissionSubscription = null;
    _channelPermissionWatchChannelId = null;
  }

  void _startGuildRolesWatch(String guildId) {
    if (_guildRolesWatchGuildId == guildId && _guildRolesSubscription != null) {
      return;
    }
    _stopGuildRolesWatch();
    _guildRolesWatchGuildId = guildId;
    _guildRolesSubscription = ref
        .listenManual(guildRolesByIdProvider(guildId), (
          AsyncValue<Map<String, db.Role>>? previous,
          AsyncValue<Map<String, db.Role>> next,
        ) {
          if (!mounted || !next.hasValue) {
            return;
          }
          _scheduleSync();
        });
  }

  void _stopGuildRolesWatch() {
    _guildRolesSubscription?.close();
    _guildRolesSubscription = null;
    _guildRolesWatchGuildId = null;
  }

  void _onSlashSessionChanged() {
    _scheduleSync();
  }

  int _firstSelectableRowIndex() {
    for (int i = 0; i < _rows.length; i++) {
      if (!_rows[i].isDivider && !_rows[i].isSectionHeading) {
        return i;
      }
    }
    return 0;
  }

  int _normalizeSelectableIndex(int index) {
    if (_rows.isEmpty) {
      return 0;
    }
    var normalized = index.clamp(0, _rows.length - 1);
    if (_rows[normalized].isDivider || _rows[normalized].isSectionHeading) {
      normalized = _nextSelectableIndex(normalized, 1);
    }
    return normalized;
  }

  int _nextSelectableIndex(int from, int delta) {
    if (_rows.isEmpty) {
      return 0;
    }
    var index = from;
    for (int step = 0; step < _rows.length; step++) {
      index = (index + delta + _rows.length) % _rows.length;
      if (!_rows[index].isDivider && !_rows[index].isSectionHeading) {
        return index;
      }
    }
    return from.clamp(0, _rows.length - 1);
  }

  Future<void> _syncChannels(
    ComposerAutocompleteTrigger trigger,
    int generation,
  ) async {
    final Channel? ch = await _resolveComposerChannel();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final String? guildId = ch?.guildId;
    if (guildId == null || guildId.isEmpty) {
      _setRows(const <_ComposerRow>[]);
      return;
    }
    final ChannelListState list = ref.read(channelListViewModelProvider);
    List<Channel> fallback = const <Channel>[];
    if (list.guild?.id != guildId) {
      final List<db.Channel> rows = await ref
          .read(fluxerDatabaseProvider)
          .channelDao
          .getChannels(guildId);
      if (generation != _syncGeneration || !mounted) {
        return;
      }
      fallback = <Channel>[
        for (final db.Channel row in rows) Channel.fromRow(row),
      ];
    }
    List<Channel> mentionable = mentionableChannelsForGuild(
      guildId: guildId,
      currentList: list,
      fallbackChannels: fallback,
    );
    final db.FluxerDatabase database = ref.read(fluxerDatabaseProvider);
    final Set<String> joined = await database.threadDao.getJoinedThreadIds();
    final List<db.Channel> threadRows = await database.threadDao
        .getThreadsForGuild(guildId);
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    mentionable = <Channel>[
      ...mentionable,
      for (final db.Channel row in threadRows)
        if (row.threadArchived != true &&
            (joined.contains(row.id) ||
                row.type != ChannelType.privateThread.wireValue))
          Channel.fromRow(row),
    ];
    final String q = trigger.matchedText.toLowerCase();
    List<Channel> filtered = mentionable;
    if (q.isNotEmpty) {
      filtered = mentionable
          .where((Channel c) => c.name.toLowerCase().contains(q))
          .toList();
    }
    filtered.sort((Channel a, Channel b) => a.position.compareTo(b.position));
    final String rolesLabel = FluxerLocalizations.of(
      context,
    ).selfAssignableRolesPageTitle;
    final bool showRoles =
        widget.slashSession?.isActive != true &&
        ref.read(selfAssignableRolesEntryVisibleProvider(guildId)) &&
        (q.isEmpty || rolesLabel.toLowerCase().contains(q));
    final int limit = showRoles ? _kChannelLimit - 1 : _kChannelLimit;
    if (filtered.length > limit) {
      filtered = filtered.sublist(0, limit);
    }
    _setRows(<_ComposerRow>[
      for (final Channel c in filtered)
        _ComposerRow(
          title: c.name,
          onApply: () => _applyChannel(c),
          channelRowType: c.type,
        ),
      if (showRoles)
        _ComposerRow(
          title: rolesLabel,
          onApply: () => _applyRolesPage(rolesLabel),
          leadingIcon: PhosphorIconsFill.shield,
        ),
    ]);
  }

  Future<void> _syncMention(
    ComposerAutocompleteTrigger trigger,
    int generation,
  ) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final ParsedMentionQuery parsed = parseMentionQuery(trigger.matchedText);
    final Channel? ch = await _resolveComposerChannel();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final String? guildId = ch?.guildId;
    final Map<String, String?> friendNicknameById = friendNicknamesById(
      ref.read(dmViewModelProvider).friendsList,
    );
    if (guildId != null && guildId.isNotEmpty) {
      _startMentionAutocompleteWatches(guildId: guildId, channelId: _channelId);
      ref
          .read(guildSyncProvider(readAccountUserId(ref)).notifier)
          .syncIfNeeded(guildId);
      final GuildMentionMemberSearch search = ref.read(
        guildMentionMemberSearchProvider,
      );
      final GuildMentionSnapshot snapshot = await search.ensureSnapshot(
        guildId,
      );
      if (generation != _syncGeneration) {
        return;
      }
      final String searchQuery = parsed.usernameQuery.trim();
      await _renderMentionRows(
        generation: generation,
        parsed: parsed,
        guildId: guildId,
        members: snapshot.members,
        remoteSearchMemberIds: search.remoteMemberIdsFor(guildId),
        friendNicknameById: friendNicknameById,
        l10n: l10n,
        discriminators: snapshot.discriminators,
      );
      if (generation != _syncGeneration) {
        return;
      }
      search.scheduleGatewaySearch(
        guildId: guildId,
        query: searchQuery,
        onComplete: () {
          if (mounted) {
            _scheduleSync();
          }
        },
      );
      return;
    }
    _stopMentionAutocompleteWatches();
    final List<Member> members = await _dmMentionMembers();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final Map<String, String> discs = await ref
        .read(guildMentionMemberSearchProvider)
        .discriminatorsFor(members);
    if (generation != _syncGeneration) {
      return;
    }
    final MentionAutocompleteSession stableSession = MentionAutocompleteSession(
      sessionKey: 'dm:${parsed.usernameQuery}',
    );
    final List<Member> ranked = filterGuildMembersForAutocomplete(
      members: members,
      parsed: parsed,
      limit: kMentionResultLimit,
      discriminatorByUserId: discs,
      friendNicknameById: friendNicknameById,
      stableSession: stableSession,
    );
    await _renderMentionRows(
      generation: generation,
      parsed: parsed,
      guildId: null,
      members: ranked,
      remoteSearchMemberIds: const <String>{},
      friendNicknameById: friendNicknameById,
      l10n: l10n,
      discriminators: discs,
    );
  }

  MentionAutocompleteSession _mentionSessionFor(
    String guildId,
    ParsedMentionQuery parsed,
  ) {
    final String sessionKey = '$guildId:${parsed.usernameQuery}';
    if (_mentionSession == null || _mentionSession!.sessionKey != sessionKey) {
      _mentionSession = MentionAutocompleteSession(sessionKey: sessionKey);
    }
    return _mentionSession!;
  }

  Future<void> _renderMentionRows({
    required int generation,
    required ParsedMentionQuery parsed,
    required String? guildId,
    required List<Member> members,
    required Set<String> remoteSearchMemberIds,
    required Map<String, String?> friendNicknameById,
    required FluxerLocalizations l10n,
    Map<String, String>? discriminators,
  }) async {
    if (generation != _syncGeneration) {
      return;
    }
    final ParsedMentionQuery? liveParsed = _liveMentionParsedQuery();
    if (liveParsed == null) {
      if (generation == _syncGeneration) {
        _setRows(const <_ComposerRow>[]);
      }
      return;
    }
    final ParsedMentionQuery activeParsed = liveParsed;
    final Map<String, String> discs =
        discriminators ??
        await ref
            .read(guildMentionMemberSearchProvider)
            .discriminatorsFor(members);
    if (generation != _syncGeneration) {
      return;
    }
    final MentionAutocompleteSession? stableSession =
        guildId != null && guildId.isNotEmpty
        ? _mentionSessionFor(guildId, activeParsed)
        : null;
    List<Member> ranked = filterGuildMembersForAutocomplete(
      members: members,
      parsed: activeParsed,
      limit: kMentionMemberSearchLimit,
      discriminatorByUserId: discs,
      friendNicknameById: friendNicknameById,
      stableSession: stableSession,
      prioritizeMemberIds: remoteSearchMemberIds.isEmpty
          ? null
          : remoteSearchMemberIds,
    );
    final String? commandArgName = _liveCommandArgName();
    final int? managePermission = managePermissionForCommand(commandArgName);
    final bool isCommandArg = commandArgName != null;
    if (managePermission != null && (guildId == null || guildId.isEmpty)) {
      ranked = const <Member>[];
    }
    final bool filterByViewChannel =
        guildId != null && guildId.isNotEmpty && managePermission == null;
    if (filterByViewChannel) {
      final ViewChannelFilterContext? viewChannelContext =
          await _viewChannelFilterContextFor(
            guildId: guildId,
            channelId: _channelId,
          );
      if (generation != _syncGeneration) {
        return;
      }
      if (viewChannelContext != null) {
        ranked = filterMembersByViewChannelWithContext(
          context: viewChannelContext,
          guildId: guildId,
          members: ranked,
          assumeVisibleForUserIds: remoteSearchMemberIds,
        );
      }
    }
    if (managePermission != null && guildId != null && guildId.isNotEmpty) {
      ranked = await _filterManageableCommandMembers(
        guildId: guildId,
        members: ranked,
        allMembers: members,
        permission: managePermission,
      );
      if (generation != _syncGeneration) {
        return;
      }
    }
    if (ranked.length > kMentionResultLimit) {
      ranked = ranked.sublist(0, kMentionResultLimit);
    }
    if (generation != _syncGeneration) {
      return;
    }
    final List<_ComposerRow> memberRows = ranked
        .map(
          (Member m) => _ComposerRow(
            title: memberDisplayLabel(
              m,
              friendNickname: friendNicknameById[m.id],
            ),
            subtitle: _composerMentionAutocompleteRightLabel(m, discs),
            onApply: () => _applyUserMention(m),
            mentionMember: m,
            mentionAvatarUrl: mentionMemberAvatarUrl(
              member: m,
              guildId: guildId,
            ),
          ),
        )
        .toList();
    final int bits = await _channelPermissionBits();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final bool canMentionEveryone =
        !isCommandArg &&
        guildId != null &&
        guildId.isNotEmpty &&
        hasPermission(bits, PermissionBits.mentionEveryone);
    final String q = activeParsed.usernameQuery.trim().toLowerCase();
    final List<_ComposerRow> specialRows = <_ComposerRow>[];
    if (canMentionEveryone) {
      if (q.isEmpty || 'everyone'.startsWith(q)) {
        specialRows.add(
          _ComposerRow(
            title: '@everyone',
            onApply: () => _applyLiteralMention('@everyone'),
          ),
        );
      }
      if (q.isEmpty || 'here'.startsWith(q)) {
        specialRows.add(
          _ComposerRow(
            title: '@here',
            onApply: () => _applyLiteralMention('@here'),
          ),
        );
      }
    }
    final List<_ComposerRow> roleRows = <_ComposerRow>[];
    if (!isCommandArg && guildId != null && guildId.isNotEmpty) {
      final String roleSubtitle =
          l10n.composerAutocompleteRoleMentionDescription;
      final db.FluxerDatabase database = ref.read(fluxerDatabaseProvider);
      final MemberRepository memberRepository = ref.read(
        memberRepositoryProvider,
      );
      final Map<String, db.Role>? cachedRolesById = ref
          .read(guildRolesByIdProvider(guildId))
          .value;
      final List<db.Role> dbRoles = await localRolesForMentionAutocomplete(
        ref: ref,
        database: database,
        repository: memberRepository,
        guildId: guildId,
        rolesById: cachedRolesById,
      );
      if (generation != _syncGeneration) {
        return;
      }
      final Map<String, db.Role> roleById = <String, db.Role>{
        for (final db.Role role in dbRoles) role.id: role,
      };
      final List<RoleMentionSearchTarget> rankedRoles =
          rankRolesForMentionQuery(
            dbRoles
                .map(
                  (db.Role role) => RoleMentionSearchTarget(
                    id: role.id,
                    name: role.name,
                    position: role.position,
                    mentionable: role.mentionable,
                  ),
                )
                .toList(),
            guildId: guildId,
            query: q,
            canMentionEveryone: canMentionEveryone,
          );
      for (final RoleMentionSearchTarget role in rankedRoles) {
        final int color = roleById[role.id]?.color ?? 0;
        final Color? titleColor = (color & 0xffffff) == 0
            ? null
            : Color(0xff000000 | (color & 0xffffff));
        roleRows.add(
          _ComposerRow(
            title: '@${role.name}',
            subtitle: roleSubtitle,
            titleColor: titleColor,
            onApply: () => _applyRoleMention(role.id, role.name, color),
          ),
        );
      }
    }
    // Tier 2: Channel personas (frecency-ranked: recent in-room speakers + channel directory)
    if (!mounted) {
      return;
    }
    final String? currentUserId = ref.read(currentUserIdProvider);
    final UserSettingsViewState userSettings = ref.read(
      userSettingsViewModelProvider,
    );
    final Map<String, Member> membersById = <String, Member>{
      for (final Member m in members) m.id: m,
    };
    final List<Message> channelMessages = ref
        .read(chatViewModelProvider)
        .messages;
    final Map<String, int> inChannelLastUsedAtMs = <String, int>{};
    // Messages only rank the personas that spoke here. Other accounts' come
    // only from the mention route, which applies their mention setting, and
    // the account's own from its own list, unless set to nobody
    // (tyne-chat/tyne#652).
    final Map<String, Persona> ownPersonas = <String, Persona>{
      for (final Persona p
          in ref.read(myPersonasProvider).asData?.value ?? const <Persona>[])
        p.id: p,
    };
    final List<Map<String, dynamic>> channelMsgPersonas =
        <Map<String, dynamic>>[];
    final Set<String> seenMsgPersonaIds = <String>{};

    for (final Message msg in channelMessages.reversed) {
      final String? pid = msg.personaId;
      final String? pName = msg.personaName;
      if (pid == null || pid.isEmpty || pName == null || pName.isEmpty) {
        continue;
      }
      final int msgTimeMs = msg.timestamp.millisecondsSinceEpoch;
      inChannelLastUsedAtMs.putIfAbsent(pid, () => msgTimeMs);
      if (seenMsgPersonaIds.contains(pid)) {
        continue;
      }
      seenMsgPersonaIds.add(pid);
      final Persona? own = msg.authorId == currentUserId
          ? ownPersonas[pid]
          : null;
      if (own == null ||
          !isOwnPersonaSuggested(own.mentionableBy, own.visibility)) {
        continue;
      }

      final Member? ownerMember = membersById[msg.authorId];
      final String resolvedOwnerUsername = (msg.authorId == currentUserId)
          ? (userSettings.username.isNotEmpty
                ? userSettings.username
                : (ownerMember?.username ?? msg.authorName))
          : (ownerMember?.username ?? msg.authorName);
      final String? ownerDisc = discs[msg.authorId];

      channelMsgPersonas.add(<String, dynamic>{
        'id': pid,
        'name': own.name,
        'aliases': own.aliases,
        'avatar_hash': own.avatarHash,
        'avatar_color': msg.authorAvatarColor,
        'display_tag_text': msg.personaTag,
        'display_tag_icon': msg.personaTagIcon,
        'owner_user_id': msg.authorId,
        'owner_username': resolvedOwnerUsername,
        'owner_discriminator': ownerDisc,
        'owner_avatar': msg.authorAvatar,
        'use_count': 1,
        'last_used_at_ms': msgTimeMs,
        'visibility': own.visibility,
      });
    }

    final List<_ComposerRow> personaRows = <_ComposerRow>[];
    if (_channelId.isNotEmpty) {
      try {
        final Dio dio = ref.read(fluxerDioProvider);
        final List<Map<String, dynamic>> channelPersonas = await ref
            .read(channelPersonaMentionCacheProvider)
            .getChannelPersonas(
              dio: dio,
              channelId: _channelId,
              query: q,
              overrideLastUsedAtMs: inChannelLastUsedAtMs,
              seedItems: channelMsgPersonas,
            );
        if (generation != _syncGeneration) {
          return;
        }
        // Fork: widget may unmount while channelPersonas fetch completes (tyne-chat/tyne#955).
        if (!mounted) {
          return;
        }
        final Set<String> seenPersonaIds = <String>{};

        for (final Map<String, dynamic> map in channelPersonas) {
          final String pid = map['id'] as String? ?? '';
          final String pName = map['name'] as String? ?? '';
          final String ownerId = map['owner_user_id'] as String? ?? '';
          final String rawOwnerUsername =
              map['owner_username'] as String? ?? '';
          if (pid.isEmpty || pName.isEmpty || ownerId.isEmpty) {
            continue;
          }
          if (seenPersonaIds.contains(pid)) {
            continue;
          }
          seenPersonaIds.add(pid);

          final Member? ownerMember = membersById[ownerId];
          final String resolvedOwner = (ownerId == currentUserId)
              ? (userSettings.username.isNotEmpty
                    ? userSettings.username
                    : (ownerMember?.username ??
                          (rawOwnerUsername.isNotEmpty
                              ? rawOwnerUsername
                              : '')))
              : (ownerMember?.username ??
                    (rawOwnerUsername.isNotEmpty ? rawOwnerUsername : ''));

          final String? avatarUrl = personaAvatarUrl(
            ownerUserId: ownerId,
            hash: map['avatar_hash'] as String?,
          );
          final int? color =
              (map['avatar_color'] as num?)?.toInt() ??
              (map['color'] as num?)?.toInt();
          final String? ownerDisc =
              (map['owner_discriminator'] as String?) ?? discs[ownerId];
          final String ownerTag =
              (ownerDisc != null && ownerDisc.isNotEmpty && ownerDisc != '0')
              ? '$resolvedOwner#$ownerDisc'
              : resolvedOwner;
          final String? systemTag = (map['display_tag_text'] as String?)
              ?.trim();
          final String? systemTagIcon = personaTagIconUrl(
            ownerUserId: ownerId,
            icon: map['display_tag_icon'] as String?,
          );
          final String? ownerAvatarHash = map['owner_avatar'] as String?;
          final String? rootAvatarUrl =
              (ownerAvatarHash != null && ownerAvatarHash.isNotEmpty)
              ? FluxerMediaUrl.userAvatar(
                  userId: ownerId,
                  hash: ownerAvatarHash,
                  animated: true,
                )
              : (ownerId == userSettings.userId &&
                        userSettings.avatar != null &&
                        userSettings.avatar!.isNotEmpty
                    ? FluxerMediaUrl.userAvatar(
                        userId: userSettings.userId,
                        hash: userSettings.avatar,
                        animated: true,
                      )
                    : (ownerMember?.avatar != null &&
                              ownerMember!.avatar!.isNotEmpty
                          ? FluxerMediaUrl.userAvatar(
                              userId: ownerId,
                              hash: ownerMember.avatar,
                              animated: true,
                            )
                          : null));

          personaRows.add(
            _ComposerRow(
              title: pName,
              subtitle: ownerTag,
              avatarUserId: ownerId,
              avatarImageUrl: avatarUrl,
              avatarColor: color,
              avatarFallbackText: pName,
              personaTagText: (systemTag != null && systemTag.isNotEmpty)
                  ? systemTag
                  : null,
              personaTagIcon:
                  (systemTagIcon != null && systemTagIcon.isNotEmpty)
                  ? systemTagIcon
                  : null,
              personaOwnerUserId: ownerId,
              personaOwnerAvatarUrl: rootAvatarUrl,
              personaOwnerAvatarColor: ownerId == userSettings.userId
                  ? userSettings.avatarColor
                  : color,
              personaOwnerFallbackText: resolvedOwner,
              onApply: () {
                // Fork: row selection can fire right as the composer unmounts (tyne-chat/tyne#955).
                if (!mounted) {
                  return;
                }
                unawaited(
                  recordPickedMentionPersona(
                    ref.read(fluxerDatabaseProvider),
                    map,
                  ),
                );
                _applyPersonaMention(
                  userId: ownerId,
                  personaId: pid,
                  personaName: pName,
                  personaColor: resolvePersonaColor(
                    color: (map['color'] as num?)?.toInt(),
                    avatarColor: (map['avatar_color'] as num?)?.toInt(),
                    avatarHash: map['avatar_hash'] as String?,
                  ),
                );
              },
            ),
          );
          if (q.isEmpty && personaRows.length >= 15) {
            break;
          }
        }
      } on Object catch (_) {}
    }

    final List<_ComposerRow> rows = <_ComposerRow>[
      ...memberRows,
      ...personaRows,
      ...specialRows,
    ];
    if (roleRows.isNotEmpty) {
      rows
        ..add(_ComposerRow(title: '', onApply: () {}, isDivider: true))
        ..addAll(roleRows);
    }
    if (generation != _syncGeneration) {
      return;
    }
    _setRows(rows);
  }

  Future<List<Member>> _filterManageableCommandMembers({
    required String guildId,
    required List<Member> members,
    required List<Member> allMembers,
    required int permission,
  }) async {
    final String? currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null || currentUserId.isEmpty) {
      return const <Member>[];
    }
    final int bits = await _channelPermissionBits();
    if (!mounted) {
      return const <Member>[];
    }
    String? ownerId;
    for (final Guild guild in ref.read(guildListViewModelProvider).guilds) {
      if (guild.id == guildId) {
        ownerId = guild.ownerId;
        break;
      }
    }
    MemberRole? viewerHighest;
    for (final Member member in allMembers) {
      if (member.id == currentUserId) {
        viewerHighest = highestRole(member.roles);
        break;
      }
    }
    if (viewerHighest == null) {
      final String? roleIdsJson = ref
          .read(currentUserMemberIdentityProvider(guildId))
          .value
          ?.roleIdsJson;
      final Map<String, db.Role>? rolesById = ref
          .read(guildRolesByIdProvider(guildId))
          .value;
      if (roleIdsJson != null &&
          roleIdsJson.isNotEmpty &&
          rolesById != null &&
          rolesById.isNotEmpty) {
        final List<dynamic> ids = jsonDecode(roleIdsJson) as List<dynamic>;
        final List<MemberRole> viewerRoles = <MemberRole>[];
        for (final dynamic id in ids) {
          final db.Role? row = rolesById[id as String];
          if (row != null) {
            viewerRoles.add(MemberRole.fromRow(row));
          }
        }
        viewerHighest = highestRole(viewerRoles);
      }
    }
    return members
        .where(
          (Member member) => canManageUserForCommand(
            currentUserId: currentUserId,
            otherUserId: member.id,
            permission: permission,
            viewerPermissions: bits,
            ownerId: ownerId,
            targetIsOwner: ownerId != null && ownerId == member.id,
            viewerHighest: viewerHighest,
            targetHighest: highestRole(member.roles),
          ),
        )
        .toList();
  }

  Future<List<Member>> _dmMentionMembers() async {
    final List<DmConversation> dms = ref.read(
      dmViewModelProvider.select((DmViewState s) => s.conversations),
    );
    // Fork: a DM thread mentions its DM's people (tyne-chat/tyne#699).
    final DmConversation? dm = findDmById(dms, forkDirectChatId(_channelId));
    if (dm == null) {
      return const <Member>[];
    }
    if (dm.isGroup) {
      final String? currentUserId = ref.read(currentUserIdProvider);
      final List<String> participantIds = dm.remoteRecipientIds
          .where((String id) => id != currentUserId)
          .toList();
      final List<db.User> users = await ref
          .read(fluxerDatabaseProvider)
          .userDao
          .getUsersByIds(participantIds);
      final Map<String, db.User> userById = <String, db.User>{
        for (final db.User u in users) u.id: u,
      };
      final Map<String, GroupMemberInfo> cachedById = <String, GroupMemberInfo>{
        for (final GroupMemberInfo g in dm.groupMembers) g.id: g,
      };
      return <Member>[
        for (final String id in participantIds)
          dmGroupParticipantMentionMember(
            participantId: id,
            user: userById[id],
            cached: cachedById[id],
          ),
      ];
    }
    final db.User? recipientUser = await ref
        .read(fluxerDatabaseProvider)
        .userDao
        .getUserById(dm.recipientId);
    return <Member>[
      dmRecipientMentionMember(dm: dm, recipientUser: recipientUser),
    ];
  }

  Future<void> _syncEmoji(
    ComposerAutocompleteTrigger trigger,
    int generation,
  ) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    await EmojiRegistry.ensureLoaded();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final bool hasChannel = _channelId.isNotEmpty;
    final String activeGuildId = ref.read(contextualGuildIdProvider) ?? '';
    final bool hasPlutoniumEmojiAccess = ref.read(
      instanceFeatureEnabledProvider(LimitKeys.featureGlobalExpressions),
    );
    final bool canUseExternal =
        !hasChannel ||
        readChannelMessagePermissionsForComposer(
          ref,
          _channelId,
        ).canUseExternalEmojis;
    final List<Guild> guilds = ref.read(guildListViewModelProvider).guilds;

    final List<GuildEmojiEntry> allCustom = await ref.read(
      allGuildEmojisForPickerProvider.future,
    );
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final UsageRanking ranking = await ref.read(
      emojiUsageRankingProvider(EmojiUsageHistory.general).future,
    );
    if (generation != _syncGeneration || !mounted) {
      return;
    }

    final bool hasGlobalEmojiPickerAccess =
        !hasChannel || (hasPlutoniumEmojiAccess && canUseExternal);
    final Map<Guild, List<GuildEmojiEntry>> grouped =
        guildEmojiEntriesForPicker(
          guilds: guilds,
          emojis: allCustom,
          activeGuildId: activeGuildId.isEmpty ? null : activeGuildId,
          isPremium: hasGlobalEmojiPickerAccess,
          canUseExternalEmojis: canUseExternal,
        );
    final List<GuildEmojiEntry> customOrdered = <GuildEmojiEntry>[];
    for (final MapEntry<Guild, List<GuildEmojiEntry>> e in grouped.entries) {
      if (e.key.id == activeGuildId) {
        customOrdered.addAll(e.value);
      }
    }
    for (final MapEntry<Guild, List<GuildEmojiEntry>> e in grouped.entries) {
      if (e.key.id != activeGuildId) {
        customOrdered.addAll(e.value);
      }
    }
    final Map<String, String> guildNameById = <String, String>{
      for (final Guild g in guilds) g.id: g.name,
    };

    final Map<String, String> customDisplayNames = buildCustomEmojiDisplayNames(
      emojis: allCustom,
      guildIds: [for (final Guild g in guilds) g.id],
      activeGuildId: activeGuildId.isEmpty ? null : activeGuildId,
      reservedNamesLower: EmojiRegistry.reservedNamesLower,
    );
    final List<EmojiAutocompleteResult> results = searchEmojiAutocomplete(
      matchedText: trigger.matchedText,
      unicode: EmojiRegistry.allEmojis,
      custom: customOrdered,
      usageScore: (String key) => emojiUsageScoreForKey(ranking, key),
      customDisplayNames: customDisplayNames,
      limit: _kEmojiLimit,
    );
    final List<_ComposerRow> rows = <_ComposerRow>[
      for (final EmojiAutocompleteResult r in results)
        switch (r) {
          CustomEmojiResult(:final GuildEmojiEntry entry) => _ComposerRow(
            title: ':${customEmojiDisplayName(entry, customDisplayNames)}:',
            subtitle: guildNameById[entry.guildId],
            onApply: () => _applyEmoji(
              name: customEmojiDisplayName(entry, customDisplayNames),
              wire: entry.markdown,
            ),
            emojiImageUrl: entry.url,
            emojiCacheKey: entry.cacheKeyForSize(kCustomEmojiFetchSize),
          ),
          UnicodeEmojiResult(:final EmojiEntry entry) => _ComposerRow(
            title: ':${entry.primaryName}:',
            subtitle: l10n.emojiAutocompleteDefaultLabel,
            onApply: () => _applyEmoji(
              name: entry.primaryName,
              wire: ':${entry.primaryName}:',
            ),
            emojiSurrogates: entry.surrogates,
          ),
        },
    ];
    // Fork: matching stickers and saved media follow (tyne-chat/tyne#777).
    if (await _forkWithExpressionMedia(trigger, generation, rows)) {
      return;
    }
    _setRows(rows, heading: l10n.composerAutocompleteEmojisHeading);
  }

  Future<void> _syncCommands(
    ComposerAutocompleteTrigger trigger,
    int generation,
  ) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final Channel? ch = await _resolveComposerChannel();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final bool isDirect = isComposerDirectChat(
      // Fork: a DM thread is direct, as its DM (tyne-chat/tyne#699).
      channelId: forkDirectChatId(_channelId),
      dmConversations: ref.read(dmViewModelProvider).conversations,
      currentUserId: ref.read(currentUserIdProvider),
    );
    final int bits =
        ref.read(
          channelPermissionCacheProvider(readAccountUserId(ref)),
        )[_channelId] ??
        (isDirect ? allPermissions : 0);
    // Fork: the user's community commands join the built-ins.
    final GuildCommandsNotifier guildCommands = ref.read(
      guildCommandsProvider.notifier,
    );
    await guildCommands.loadForList();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final List<ComposerSlashCommand> commands = guildCommands.composerCommands(
      composerSlashCommands(l10n),
      channelGuildId: ch?.guildId,
      channelPermissionBits: bits,
    );
    final List<ComposerSlashCommand> filtered =
        filterCommandsByQuery(commands, trigger.matchedText)
            .where((ComposerSlashCommand c) {
              return canUseComposerCommand(
                command: c,
                hasChannel: _channelId.isNotEmpty,
                isGuild: ch?.guildId != null && ch!.guildId.isNotEmpty,
                channelPermissionBits: bits,
              );
            })
            .toList(growable: false);
    _setRows(
      filtered
          .map(
            (ComposerSlashCommand c) => _ComposerRow(
              title: c.name,
              subtitle: c.description,
              onApply: () => _applyCommand(c),
            ),
          )
          .toList(),
      heading: l10n.composerAutocompleteCommandsHeading,
    );
  }

  Future<void> _syncGifs(
    ComposerAutocompleteTrigger trigger,
    int generation,
  ) async {
    final String query = trigger.matchedText.trim();
    if (query.isEmpty) {
      _setRows(const <_ComposerRow>[], gifEmpty: true);
      return;
    }
    // Fork: search once typing pauses, not on every keystroke: an open list
    // and a `/gif` command's query field skip upstream's debounce
    // (tyne-chat/tyne#911).
    final bool forkTypingPaused = await _forkGifSearchPause.wait();
    if (!forkTypingPaused || !mounted || generation != _syncGeneration) {
      return;
    }
    final locale = apiLocaleFromFlutterLocale(Localizations.localeOf(context));
    final List<GifPickerGif> results = await ref.read(
      gifSearchProvider((query: query, locale: locale)).future,
    );
    if (generation != _syncGeneration) {
      return;
    }
    final List<GifPickerGif> limited = results.length > kMentionResultLimit
        ? results.sublist(0, kMentionResultLimit)
        : results;
    if (limited.isEmpty) {
      _setRows(const <_ComposerRow>[], gifEmpty: true);
      return;
    }
    _setRows(
      limited
          .map(
            (GifPickerGif gif) => _ComposerRow(
              title: gif.title.trim().isEmpty
                  ? parseKlipyTitleFromUrl(gif.url)
                  : gif.title,
              onApply: () => _applyGif(gif),
              gif: gif,
            ),
          )
          .toList(),
    );
  }

  Future<void> _syncStickers(
    ComposerAutocompleteTrigger trigger,
    int generation,
  ) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String q = trigger.matchedText.trim().toLowerCase();
    final List<StickerEntry> all =
        ref.read(allGuildStickersForPickerProvider).value ??
        const <StickerEntry>[];
    final List<StickerEntry> frecent =
        ref.read(frecentStickersProvider).value ?? const <StickerEntry>[];
    bool matches(StickerEntry s) {
      if (q.isEmpty) {
        return true;
      }
      if (s.name.toLowerCase().contains(q)) {
        return true;
      }
      return s.tags.any((String t) => t.toLowerCase().contains(q));
    }

    final List<StickerEntry> results = <StickerEntry>[];
    final Set<String> seen = <String>{};
    for (final StickerEntry s in <StickerEntry>[...frecent, ...all]) {
      if (seen.contains(s.id) || !matches(s)) {
        continue;
      }
      seen.add(s.id);
      results.add(s);
      if (results.length >= kMentionResultLimit) {
        break;
      }
    }
    if (generation != _syncGeneration) {
      return;
    }
    _setRows(
      results
          .map(
            (StickerEntry s) => _ComposerRow(
              title: s.name,
              subtitle: s.description,
              onApply: () => _applySticker(s),
              mediaPreviewUrl: s.urlForSize(64),
              mediaPreviewCacheKey: s.cacheKeyForSize(64),
            ),
          )
          .toList(),
      heading: l10n.composerAutocompleteStickersHeading,
    );
  }

  void _syncMemes(ComposerAutocompleteTrigger trigger, int generation) {
    if (ref.read(favoritesEnabledProvider)) {
      unawaited(_syncFavoriteItems(trigger, generation));
      return;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String q = trigger.matchedText.trim().toLowerCase();
    final List<FavoriteMeme> all =
        ref.read(favoriteMemesProvider).value ?? const <FavoriteMeme>[];
    final List<FavoriteMeme> filtered = all.where((FavoriteMeme m) {
      if (q.isEmpty) {
        return true;
      }
      if (m.name.toLowerCase().contains(q)) {
        return true;
      }
      return m.tags.any((String t) => t.toLowerCase().contains(q));
    }).toList();
    final List<FavoriteMeme> limited = filtered.length > kMentionResultLimit
        ? filtered.sublist(0, kMentionResultLimit)
        : filtered;
    if (generation != _syncGeneration) {
      return;
    }
    _setRows(
      limited
          .map(
            (FavoriteMeme m) => _ComposerRow(
              title: m.name,
              onApply: () => _applyMeme(m),
              mediaPreviewUrl: m.url,
            ),
          )
          .toList(),
      heading: l10n.composerAutocompleteMediaHeading,
    );
  }

  Future<void> _syncFavoriteItems(
    ComposerAutocompleteTrigger trigger,
    int generation,
  ) async {
    final String query = trigger.matchedText.trim();
    final FavoritesCollection collection = ref.read(favoriteItemsProvider);
    unawaited(ref.read(favoriteItemsProvider.notifier).ensureLoaded());
    final List<FavoriteItem> local;
    if (query.isEmpty) {
      final Map<String, int> ranks =
          ref.read(favoriteMemeUsageRanksProvider).value ??
          const <String, int>{};
      final List<FavoriteItem> frecent =
          collection.items
              .where((FavoriteItem item) => (ranks[item.id] ?? 0) > 0)
              .toList()
            ..sort(
              (FavoriteItem a, FavoriteItem b) =>
                  (ranks[b.id] ?? 0).compareTo(ranks[a.id] ?? 0),
            );
      local = mergeFavoritesResults(
        frecent,
        collection.items,
        removedIds: collection.removedIds,
      );
    } else {
      local = filterFavoriteItems(collection.items, kind: null, query: query);
    }
    _setFavoriteRows(local, generation);
    if (collection.isComplete || query.length < _kFavoritesMinRemoteQuery) {
      return;
    }
    await Future<void>.delayed(_kFavoritesRemoteDebounce);
    if (!mounted || generation != _syncGeneration) {
      return;
    }
    try {
      final FavoritesSearchPage page = await ref
          .read(favoriteItemsRepositoryProvider)
          .search(query, limit: kMentionResultLimit);
      if (!mounted || generation != _syncGeneration) {
        return;
      }
      _setFavoriteRows(
        mergeFavoritesResults(local, <FavoriteItem>[
          for (final wire in page.items) FavoriteItem(wire),
        ], removedIds: ref.read(favoriteItemsProvider).removedIds),
        generation,
      );
    } on Object catch (error, stackTrace) {
      talker.warning(
        '[Favorites] Autocomplete search failed',
        error,
        stackTrace,
      );
    }
  }

  void _setFavoriteRows(List<FavoriteItem> items, int generation) {
    if (!mounted || generation != _syncGeneration) {
      return;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final double ratio = MediaQuery.devicePixelRatioOf(context);
    _setRows(
      items
          .where((FavoriteItem item) => !item.isUnavailable)
          .take(kMentionResultLimit)
          .map((FavoriteItem item) {
            final String? preview = favoriteThumbUrl(
              item,
              cssWidth: 32,
              devicePixelRatio: ratio,
            );
            return _ComposerRow(
              title: item.name,
              onApply: () => _applyFavoriteItem(item),
              mediaPreviewUrl: preview,
              leadingIcon: preview == null ? favoriteKindIcon(item.kind) : null,
            );
          })
          .toList(),
      heading: l10n.favoriteItemsTab,
    );
  }

  void _applyFavoriteItem(FavoriteItem item) {
    widget.onSelectFavoriteItem?.call(item);
    widget.slashSession?.clear();
    _afterApply();
  }

  Future<void> _syncSlashSession(int generation) async {
    final ComposerSlashSession session = widget.slashSession!;
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    if (session.optionalHintFocused) {
      _setRows(
        session.absentOptional
            .map(
              (ComposerCommandOption option) => _ComposerRow(
                title: option.name,
                subtitle: option.description,
                onApply: () => session.addOptionalOption(option.name),
              ),
            )
            .toList(),
        heading: l10n.composerAutocompleteOptionalArgumentsHeading,
      );
      return;
    }
    final ComposerSlashSlotState? slot = session.focusedSlot;
    if (slot == null) {
      _setRows(const <_ComposerRow>[]);
      return;
    }
    final String query = slot.text.trim();
    final String commandName = session.command?.name ?? '';
    switch (slot.option.type) {
      case ComposerCommandOptionType.choice:
      case ComposerCommandOptionType.boolean:
        final List<ComposerCommandChoice> choices =
            slot.option.type == ComposerCommandOptionType.boolean
            ? const <ComposerCommandChoice>[
                ComposerCommandChoice(name: 'true', value: 'true'),
                ComposerCommandChoice(name: 'false', value: 'false'),
              ]
            : slot.option.choices;
        final String needle = query.toLowerCase();
        final List<ComposerCommandChoice> filtered = needle.isEmpty
            ? choices
            : choices
                  .where(
                    (ComposerCommandChoice c) =>
                        c.name.toLowerCase().contains(needle) ||
                        c.value.toLowerCase().contains(needle),
                  )
                  .toList();
        _setRows(
          filtered
              .map(
                (ComposerCommandChoice c) => _ComposerRow(
                  title: c.name,
                  onApply: () {
                    session.applySlotChoice(
                      session.focusedSlotIndex,
                      c.name,
                      c.value,
                    );
                    session.focusNextSlot();
                    _afterApply();
                  },
                ),
              )
              .toList(),
          heading: l10n.composerAutocompleteChoicesHeading,
        );
        return;
      case ComposerCommandOptionType.user:
        await _syncMention(
          _slashSlotTrigger(
            kind: ComposerAutocompleteTriggerKind.commandArg,
            query: _slashSlotQuery(slot),
            commandName: normalizeComposerCommandName(commandName),
          ),
          generation,
        );
        return;
      case ComposerCommandOptionType.channel:
        await _syncChannels(
          _slashSlotTrigger(
            kind: ComposerAutocompleteTriggerKind.channel,
            query: _slashSlotQuery(slot),
          ),
          generation,
        );
        return;
      case ComposerCommandOptionType.role:
        await _syncRoles(slot, generation);
        return;
      case ComposerCommandOptionType.string:
        if (commandName == '/gif') {
          await _syncGifs(
            _slashSlotTrigger(
              kind: ComposerAutocompleteTriggerKind.gif,
              query: query,
            ),
            generation,
          );
          return;
        }
        if (commandName == '/sticker') {
          await _syncStickers(
            _slashSlotTrigger(
              kind: ComposerAutocompleteTriggerKind.sticker,
              query: query,
            ),
            generation,
          );
          return;
        }
        if (commandName == '/saved') {
          _syncMemes(
            _slashSlotTrigger(
              kind: ComposerAutocompleteTriggerKind.meme,
              query: query,
            ),
            generation,
          );
          return;
        }
        _setRows(const <_ComposerRow>[]);
        return;
      case ComposerCommandOptionType.integer:
      case ComposerCommandOptionType.number:
        _setRows(const <_ComposerRow>[]);
    }
  }

  String _slashSlotQuery(ComposerSlashSlotState slot) {
    String query = slot.text.trim();
    switch (slot.option.type) {
      case ComposerCommandOptionType.user:
      case ComposerCommandOptionType.role:
        if (query.startsWith('@')) {
          query = query.substring(1);
        }
      case ComposerCommandOptionType.channel:
        if (query.startsWith('#')) {
          query = query.substring(1);
        }
      case ComposerCommandOptionType.string:
      case ComposerCommandOptionType.integer:
      case ComposerCommandOptionType.number:
      case ComposerCommandOptionType.boolean:
      case ComposerCommandOptionType.choice:
        break;
    }
    return query;
  }

  ComposerAutocompleteTrigger _slashSlotTrigger({
    required ComposerAutocompleteTriggerKind kind,
    required String query,
    String? commandName,
  }) {
    return ComposerAutocompleteTrigger(
      kind: kind,
      matchStart: 0,
      matchEnd: query.length,
      matchedText: query,
      commandName: commandName,
    );
  }

  Future<void> _syncRoles(ComposerSlashSlotState slot, int generation) async {
    final Channel? ch = await _resolveComposerChannel();
    if (generation != _syncGeneration || !mounted) {
      return;
    }
    final String? guildId = ch?.guildId;
    if (guildId == null || guildId.isEmpty) {
      _setRows(const <_ComposerRow>[]);
      return;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final db.FluxerDatabase database = ref.read(fluxerDatabaseProvider);
    final MemberRepository memberRepository = ref.read(
      memberRepositoryProvider,
    );
    final Map<String, db.Role>? cachedRolesById = ref
        .read(guildRolesByIdProvider(guildId))
        .value;
    final List<db.Role> dbRoles = await localRolesForMentionAutocomplete(
      ref: ref,
      database: database,
      repository: memberRepository,
      guildId: guildId,
      rolesById: cachedRolesById,
    );
    if (generation != _syncGeneration) {
      return;
    }
    final String q = _slashSlotQuery(slot).toLowerCase();
    List<db.Role> filtered = dbRoles;
    if (q.isNotEmpty) {
      filtered = dbRoles
          .where((db.Role role) => role.name.toLowerCase().contains(q))
          .toList();
    }
    filtered.sort((db.Role a, db.Role b) => b.position.compareTo(a.position));
    if (filtered.length > _kRoleMentionLimit) {
      filtered = filtered.sublist(0, _kRoleMentionLimit);
    }
    final String roleSubtitle = l10n.composerAutocompleteRoleMentionDescription;
    _setRows(
      filtered.map((db.Role role) {
        final int color = role.color;
        final Color? titleColor = (color & 0xffffff) == 0
            ? null
            : Color(0xff000000 | (color & 0xffffff));
        return _ComposerRow(
          title: '@${role.name}',
          subtitle: roleSubtitle,
          titleColor: titleColor,
          onApply: () => _applyRoleMention(role.id, role.name, color),
        );
      }).toList(),
    );
  }

  void _setRows(
    List<_ComposerRow> next, {
    String? heading,
    bool gifEmpty = false,
  }) {
    if (!mounted) {
      return;
    }
    final bool open = next.isNotEmpty || gifEmpty;
    final String? queryKey = open ? _autocompleteQueryKey() : null;
    final int previousIndex = _selectedIndex;
    setState(() {
      _rows
        ..clear()
        ..addAll(next);
      _panelHeading = heading;
      _gifEmpty = gifEmpty;
      if (next.isEmpty) {
        _selectedIndex = 0;
      } else if (_selectedIndex >= next.length ||
          next[_selectedIndex].isDivider ||
          next[_selectedIndex].isSectionHeading) {
        _selectedIndex = _firstSelectableRowIndex();
      }
    });
    final bool revealSelection =
        open &&
        (queryKey != _revealedQueryKey || _selectedIndex != previousIndex);
    _revealedQueryKey = queryKey;
    if (!open) {
      _stopMentionAutocompleteWatches();
    }
    if (_usesInStackPanel) {
      _publishPanel();
    } else if (open) {
      _showOverlay();
    } else {
      _hideOverlay();
    }
    if (revealSelection) {
      _scheduleScrollSelectionIntoView();
    }
    _scheduleCountAnnouncement(open: open);
  }

  void _scheduleCountAnnouncement({required bool open}) {
    _countAnnouncement?.cancel();
    if (!open || !SemanticsBinding.instance.semanticsEnabled) {
      _announcedCount = null;
      return;
    }
    final int count = _rows
        .where((_ComposerRow row) => !row.isDivider && !row.isSectionHeading)
        .length;
    if (count == _announcedCount) {
      return;
    }
    _countAnnouncement = Timer(_kAutocompleteAnnounceDelay, () {
      if (!mounted || !widget.focusNode.hasFocus) {
        return;
      }
      _announcedCount = count;
      announceForScreenReader(
        context,
        FluxerLocalizations.of(context).composerA11ySuggestionCount(count),
      );
    });
  }

  String? _autocompleteQueryKey() {
    final ComposerSlashSession? session = widget.slashSession;
    if (session != null && session.isActive) {
      return 'slash:${session.command?.name}:${session.focusedSlotIndex}:'
          '${session.optionalHintFocused}:${session.focusedSlot?.text}';
    }
    final int? caret = _autocompleteCaretIndex(widget.controller.value);
    if (caret == null) {
      return null;
    }
    final ComposerAutocompleteTrigger? trigger =
        ComposerAutocompleteTrigger.detectIfAllowed(
          fullText: widget.controller.text,
          caretIndex: caret,
        );
    if (trigger == null) {
      return null;
    }
    return '${trigger.kind.name}:${trigger.matchStart}:${trigger.matchedText}';
  }

  ComposerAutocompletePanelSnapshot _panelSnapshot() {
    final int safeIndex = _rows.isEmpty
        ? 0
        : _normalizeSelectableIndex(_selectedIndex);
    final List<ComposerAutocompleteGifTile> gifs = _rows
        .where((_ComposerRow r) => r.gif != null)
        .map(
          (_ComposerRow r) => ComposerAutocompleteGifTile(
            title: r.title,
            imageUrl: r.gif!.proxySrc.isNotEmpty ? r.gif!.proxySrc : r.gif!.src,
            onTap: r.onApply,
          ),
        )
        .toList();
    return ComposerAutocompletePanelSnapshot(
      rows: _rows.map((_ComposerRow r) {
        final Member? m = r.mentionMember;
        return ComposerAutocompletePanelRow(
          title: r.title,
          subtitle: r.subtitle,
          titleColor: r.titleColor,
          onTap: r.onApply,
          channelRowType: r.channelRowType,
          leadingIcon: r.leadingIcon,
          userAvatarUserId: r.avatarUserId ?? m?.id,
          userAvatarImageUrl:
              r.avatarImageUrl ??
              (m == null
                  ? null
                  : (r.mentionAvatarUrl ??
                        FluxerMediaUrl.userAvatar(
                          userId: m.id,
                          hash: m.avatar,
                        ))),
          userAvatarFallbackText:
              r.avatarFallbackText ?? (m != null ? r.title : null),
          userAvatarColor: r.avatarColor ?? m?.avatarColor,
          emojiSurrogates: r.emojiSurrogates,
          emojiImageUrl: r.emojiImageUrl,
          emojiCacheKey: r.emojiCacheKey,
          mediaPreviewUrl: r.mediaPreviewUrl,
          mediaPreviewCacheKey: r.mediaPreviewCacheKey,
          personaTagText: r.personaTagText,
          personaTagIcon: r.personaTagIcon,
          personaOwnerUserId: r.personaOwnerUserId,
          personaOwnerAvatarUrl: r.personaOwnerAvatarUrl,
          personaOwnerAvatarColor: r.personaOwnerAvatarColor,
          personaOwnerFallbackText: r.personaOwnerFallbackText,
          isDivider: r.isDivider,
          isSectionHeading: r.isSectionHeading,
        );
      }).toList(),
      selectedIndex: safeIndex,
      heading: _panelHeading,
      gifs: gifs,
      gifEmpty: _gifEmpty,
    );
  }

  void _publishPanel() {
    final ComposerAutocompletePanelHost? host = widget.panelHost;
    if (host == null) {
      return;
    }
    if (_rows.isEmpty && !_gifEmpty) {
      host.value = null;
      return;
    }
    host.value = _panelSnapshot();
  }

  void _showOverlay() {
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
    _animationController.forward();
  }

  void _hideOverlay() {
    if (!_overlayController.isShowing) {
      return;
    }
    unawaited(
      _animationController.reverse().then((_) {
        if (mounted && _overlayController.isShowing && _rows.isEmpty) {
          _overlayController.hide();
        }
      }),
    );
  }

  void _scheduleScrollSelectionIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ScrollController controller = _activeScrollController;
      if (!mounted || !controller.hasClients) {
        return;
      }
      final double offset =
          (_selectedIndex * kComposerAutocompleteScrollRowStride).clamp(
            0.0,
            controller.position.maxScrollExtent,
          );
      controller.animateTo(
        offset,
        duration: context.motion.normal,
        curve: Curves.easeOutCubic,
      );
    });
  }

  ComposerAutocompleteTrigger? _autocompleteTriggerAtCaret(
    ComposerAutocompleteTriggerKind kind,
  ) {
    final int? caret = _autocompleteCaretIndex(widget.controller.value);
    if (caret == null) {
      return null;
    }
    final ComposerAutocompleteTrigger? trigger =
        ComposerAutocompleteTrigger.detectIfAllowed(
          fullText: widget.controller.text,
          caretIndex: caret,
        );
    if (trigger == null ||
        trigger.kind != kind ||
        !widget.allowedTriggers.contains(kind)) {
      return null;
    }
    return trigger;
  }

  ComposerAutocompleteTrigger? _autocompleteTriggerForApply(
    ComposerAutocompleteTriggerKind kind,
  ) {
    final ComposerAutocompleteTrigger? atCaret = _autocompleteTriggerAtCaret(
      kind,
    );
    if (atCaret != null) {
      return atCaret;
    }
    final String text = widget.controller.text;
    if (text.isEmpty) {
      return null;
    }
    final ComposerAutocompleteTrigger? atEnd =
        ComposerAutocompleteTrigger.detectIfAllowed(
          fullText: text,
          caretIndex: text.length,
        );
    if (atEnd == null ||
        atEnd.kind != kind ||
        !widget.allowedTriggers.contains(kind)) {
      return null;
    }
    return atEnd;
  }

  void _replaceTrigger(ComposerAutocompleteTrigger trigger, String inserted) {
    final String full = widget.controller.text;
    final String before = full.substring(0, trigger.matchStart);
    final String after = full.substring(trigger.matchEnd);
    final String spaced = inserted.endsWith(' ') ? inserted : '$inserted ';
    final String next = '$before$spaced$after';
    final int cursor = before.length + spaced.length;
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }

  void _applyUserMention(Member member) {
    // Fork: guard late selection callbacks if composer already unmounted (tyne-chat/tyne#955).
    if (!mounted) {
      return;
    }
    ref
        .read(mentionFrecencyProvider.notifier)
        .record(
          guildId: ref.read(contextualGuildIdProvider),
          userId: member.id,
        );
    final ComposerSlashSession? session = widget.slashSession;
    if (session != null &&
        session.isActive &&
        session.focusedSlot?.option.type == ComposerCommandOptionType.user) {
      session.applySlotPayload(
        index: session.focusedSlotIndex,
        display: memberDisplayLabel(member),
        wire: '<@${member.id}>',
      );
      session.focusNextSlot();
      _afterApply();
      return;
    }
    for (final ComposerAutocompleteTriggerKind kind
        in <ComposerAutocompleteTriggerKind>[
          ComposerAutocompleteTriggerKind.commandArgMention,
          ComposerAutocompleteTriggerKind.commandArg,
          ComposerAutocompleteTriggerKind.mention,
        ]) {
      final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
        kind,
      );
      if (trigger == null) {
        continue;
      }
      final int start = composerAutocompleteReplacementStart(
        textUpToCursor: widget.controller.text.substring(0, trigger.matchEnd),
        trigger: trigger,
      );
      if (widget.controller is ComposerMentionController) {
        String? friendNickname;
        for (final friend in ref.read(dmViewModelProvider).friendsList) {
          if (friend.id == member.id) {
            friendNickname = friend.nickname;
            break;
          }
        }
        (widget.controller as ComposerMentionController)
            .insertUserMentionPlaceholder(
              matchStart: start,
              matchEnd: trigger.matchEnd,
              userId: member.id,
              displayName: memberDisplayLabel(
                member,
                friendNickname: friendNickname,
              ),
            );
        _afterApply();
        return;
      }
      final String full = widget.controller.text;
      final String next =
          '${full.substring(0, start)}<@${member.id}> ${full.substring(trigger.matchEnd)}';
      widget.controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(
          offset: start + member.id.length + 4,
        ),
      );
      _afterApply();
      return;
    }
  }

  void _applyPersonaMention({
    required String userId,
    required String personaId,
    required String personaName,
    int? personaColor,
  }) {
    // Fork: guard late selection callbacks if composer already unmounted (tyne-chat/tyne#955).
    if (!mounted) {
      return;
    }
    final ComposerSlashSession? session = widget.slashSession;
    if (session != null &&
        session.isActive &&
        session.focusedSlot?.option.type == ComposerCommandOptionType.user) {
      session.applySlotPayload(
        index: session.focusedSlotIndex,
        display: '@$personaName',
        wire: '<@$userId:$personaId>',
      );
      session.focusNextSlot();
      _afterApply();
      return;
    }
    for (final ComposerAutocompleteTriggerKind kind
        in <ComposerAutocompleteTriggerKind>[
          ComposerAutocompleteTriggerKind.commandArgMention,
          ComposerAutocompleteTriggerKind.commandArg,
          ComposerAutocompleteTriggerKind.mention,
        ]) {
      final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
        kind,
      );
      if (trigger == null) {
        continue;
      }
      final int start = composerAutocompleteReplacementStart(
        textUpToCursor: widget.controller.text.substring(0, trigger.matchEnd),
        trigger: trigger,
      );
      if (widget.controller is ComposerMentionController) {
        (widget.controller as ComposerMentionController)
            .insertUserMentionPlaceholder(
              matchStart: start,
              matchEnd: trigger.matchEnd,
              userId: userId,
              personaId: personaId,
              displayName: personaName,
              personaColor: personaColor,
            );
        _afterApply();
        return;
      }
      final String full = widget.controller.text;
      final String next =
          '${full.substring(0, start)}<@$userId:$personaId> ${full.substring(trigger.matchEnd)}';
      widget.controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(
          offset: start + userId.length + personaId.length + 5,
        ),
      );
      _afterApply();
      return;
    }
  }

  void _applyLiteralMention(String text) {
    // Fork: guard late selection callbacks if composer already unmounted (tyne-chat/tyne#955).
    if (!mounted) {
      return;
    }
    final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
      ComposerAutocompleteTriggerKind.mention,
    );
    if (trigger == null) {
      return;
    }
    _replaceTrigger(trigger, text);
    _afterApply();
  }

  void _applyRoleMention(String roleId, String displayName, int colorArgb) {
    // Fork: guard late selection callbacks if composer already unmounted (tyne-chat/tyne#955).
    if (!mounted) {
      return;
    }
    final ComposerSlashSession? session = widget.slashSession;
    if (session != null &&
        session.isActive &&
        session.focusedSlot?.option.type == ComposerCommandOptionType.role) {
      session.applySlotPayload(
        index: session.focusedSlotIndex,
        display: '@$displayName',
        wire: '<@&$roleId>',
      );
      session.focusNextSlot();
      _afterApply();
      return;
    }
    final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
      ComposerAutocompleteTriggerKind.mention,
    );
    if (trigger == null) {
      return;
    }
    if (widget.controller is ComposerMentionController) {
      (widget.controller as ComposerMentionController)
          .insertRoleMentionPlaceholder(
            matchStart: trigger.matchStart,
            matchEnd: trigger.matchEnd,
            roleId: roleId,
            displayName: displayName,
            colorArgb: colorArgb,
          );
      _afterApply();
      return;
    }
    _replaceTrigger(trigger, '<@&$roleId>');
    _afterApply();
  }

  void _applyChannel(Channel c) {
    // Fork: guard late selection callbacks if composer already unmounted (tyne-chat/tyne#955).
    if (!mounted) {
      return;
    }
    final ComposerSlashSession? session = widget.slashSession;
    if (session != null &&
        session.isActive &&
        session.focusedSlot?.option.type == ComposerCommandOptionType.channel) {
      session.applySlotPayload(
        index: session.focusedSlotIndex,
        display: c.name,
        wire: '<#${c.id}>',
      );
      session.focusNextSlot();
      _afterApply();
      return;
    }
    final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
      ComposerAutocompleteTriggerKind.channel,
    );
    if (trigger == null) {
      return;
    }
    if (widget.controller is ComposerMentionController) {
      (widget.controller as ComposerMentionController)
          .insertChannelMentionPlaceholder(
            matchStart: trigger.matchStart,
            matchEnd: trigger.matchEnd,
            channelId: c.id,
            displayName: c.name,
          );
      _afterApply();
      return;
    }
    _replaceTrigger(trigger, '<#${c.id}>');
    _afterApply();
  }

  void _applyRolesPage(String label) {
    final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
      ComposerAutocompleteTriggerKind.channel,
    );
    if (trigger == null) {
      return;
    }
    if (widget.controller is ComposerMentionController) {
      (widget.controller as ComposerMentionController)
          .insertRolesPageMentionPlaceholder(
            matchStart: trigger.matchStart,
            matchEnd: trigger.matchEnd,
            displayName: label,
          );
      _afterApply();
      return;
    }
    _replaceTrigger(trigger, kRolesPageMentionToken);
    _afterApply();
  }

  void _applyEmoji({required String name, required String wire}) {
    // Fork: guard late selection callbacks if composer already unmounted (tyne-chat/tyne#955).
    if (!mounted) {
      return;
    }
    final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
      ComposerAutocompleteTriggerKind.emoji,
    );
    if (trigger == null) {
      return;
    }
    final TextEditingController controller = widget.controller;
    // Fork: honour "Add a space after emoji" (tyne-chat/tyne#650).
    if (!ref.read(spaceAfterEmojiPreferenceProvider)) {
      forkReplaceRangeWithEmojiWithoutSpacing(
        controller,
        matchStart: trigger.matchStart,
        matchEnd: trigger.matchEnd,
        name: name,
        wire: wire,
        maxActualLength: widget.maxActualLength,
      );
      _afterApply();
      return;
    }
    if (controller is InlineTokenTextEditingController) {
      controller.replaceRangeWithToken(
        trigger.matchStart,
        trigger.matchEnd,
        EmojiInlineToken(displayName: name, wireText: wire),
        ensureTrailingSpace: true,
        maxWireLength: widget.maxActualLength,
      );
    } else {
      _replaceTrigger(trigger, wire);
    }
    _afterApply();
  }

  void _applyCommand(ComposerSlashCommand command) {
    // Fork: guard late selection callbacks if composer already unmounted (tyne-chat/tyne#955).
    if (!mounted) {
      return;
    }
    final int? caret = _autocompleteCaretIndex(widget.controller.value);
    if (caret == null) {
      return;
    }
    final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
      ComposerAutocompleteTriggerKind.command,
    );
    if (trigger == null) {
      return;
    }
    final ({int start, int end, String text}) replacement =
        createComposerCommandReplacement(
          display: widget.controller.text,
          textUpToCursor: widget.controller.text.substring(0, caret),
          matchStart: trigger.matchStart,
          caret: caret,
          command: command,
        );
    if (command is ComposerActionSlashCommand && command.options.isNotEmpty) {
      final String next =
          widget.controller.text.substring(0, replacement.start) +
          widget.controller.text.substring(replacement.end);
      widget.controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: replacement.start),
      );
      widget.slashSession?.start(command);
      _afterApply();
      return;
    }
    widget.controller.value = TextEditingValue(
      text:
          widget.controller.text.substring(0, replacement.start) +
          replacement.text +
          widget.controller.text.substring(replacement.end),
      selection: TextSelection.collapsed(
        offset: replacement.start + replacement.text.length,
      ),
    );
    _afterApply();
  }

  void _applyGif(GifPickerGif gif) {
    widget.onSelectGif?.call(gif);
    widget.slashSession?.clear();
    _afterApply();
  }

  void _applySticker(StickerEntry sticker) {
    widget.onSelectSticker?.call(sticker);
    widget.slashSession?.clear();
    _afterApply();
  }

  void _applyMeme(FavoriteMeme meme) {
    widget.onSelectMeme?.call(meme);
    widget.slashSession?.clear();
    _afterApply();
  }

  void _afterApply() {
    widget.onApplied?.call();
    _closeMenu();
  }

  void _closeMenu() {
    _stopGuildRolesWatch();
    _setRows(const <_ComposerRow>[]);
  }

  void closeAutocompleteMenu() {
    _closeMenu();
  }

  void moveSelection(int delta) {
    if (_rows.isEmpty) {
      return;
    }
    setState(() {
      _selectedIndex = _nextSelectableIndex(_selectedIndex, delta);
    });
    if (_usesInStackPanel) {
      _publishPanel();
    }
    _scheduleScrollSelectionIntoView();
  }

  void moveSelectionToEdge({required bool first}) {
    if (_rows.isEmpty) {
      return;
    }
    setState(() {
      _selectedIndex = first
          ? _firstSelectableRowIndex()
          : _nextSelectableIndex(_rows.length, -1);
    });
    if (_usesInStackPanel) {
      _publishPanel();
    }
    _scheduleScrollSelectionIntoView();
  }

  void applyCurrentSelection() {
    if (_rows.isEmpty) {
      return;
    }
    final int index = _normalizeSelectableIndex(_selectedIndex);
    if (_rows[index].isDivider || _rows[index].isSectionHeading) {
      return;
    }
    _rows[index].onApply();
  }

  bool get hasOpenMenu => _rows.isNotEmpty || _gifEmpty;

  Widget _buildOverlay(BuildContext context, OverlayChildLayoutInfo info) {
    if (_rows.isEmpty && !_gifEmpty) {
      return const SizedBox.shrink();
    }
    final Rect target = MatrixUtils.transformRect(
      info.childPaintTransform,
      Offset.zero & info.childSize,
    );
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final ({bool openAbove, double maxHeight}) placement =
        composerAutocompleteOverlayPlacement(
          target: target,
          overlaySize: info.overlaySize,
          topSafePadding: mediaQuery.padding.top,
          bottomSafePadding: math.max(
            mediaQuery.padding.bottom,
            mediaQuery.viewInsets.bottom,
          ),
        );
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: FluxerGestureDetector(
            onTap: _closeMenu,
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            child: const ColoredBox(color: Colors.transparent),
          ),
        ),
        Positioned(
          left: target.left,
          width: target.width,
          top: placement.openAbove ? null : target.bottom,
          bottom: placement.openAbove
              ? info.overlaySize.height - target.top
              : null,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: TextFieldTapRegion(
              child: ComposerAutocompletePanelBody(
                snap: _panelSnapshot(),
                scrollController: _scrollController,
                maxHeight: placement.maxHeight,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    _warmCustomEmoji();
    if (_usesInStackPanel) {
      return widget.child;
    }
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _overlayController,
      overlayChildBuilder: _buildOverlay,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double maxW = constraints.maxWidth;
          final bool hasWidth = maxW.isFinite && maxW > 0;
          return SizedBox(width: hasWidth ? maxW : null, child: widget.child);
        },
      ),
    );
  }
}
