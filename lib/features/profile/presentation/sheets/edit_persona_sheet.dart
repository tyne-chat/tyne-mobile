// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/expression_picker.dart';
import 'package:fluxer_app/features/chat/utils/messages/timestamp_format.dart';
import 'package:fluxer_app/features/profile/data/persona_edit_drafts.dart';
import 'package:fluxer_app/features/profile/data/persona_image_upload.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_duplicate_name.dart';
import 'package:fluxer_app/features/profile/domain/persona_group.dart';
import 'package:fluxer_app/features/profile/domain/persona_image_urls.dart';
import 'package:fluxer_app/features/profile/domain/persona_mention_setting.dart';
import 'package:fluxer_app/features/profile/domain/persona_name_search.dart';
import 'package:fluxer_app/features/profile/domain/public_persona.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/persona_copy_bar.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/persona_groups_field.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_banner.dart';
import 'package:fluxer_app/features/profile/providers/deleted_personas.dart';
import 'package:fluxer_app/features/profile/providers/persona_groups_provider.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_provider.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/image_crop_sheet.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/wide_settings_content_layout.dart';
import 'package:fluxer_app/features/settings/providers/preferences/time_format_providers.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fork_unsaved_sheets.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_utils.dart';
import 'package:fluxer_app/shared/utils/emoji/image_cache.dart';
import 'package:fluxer_app/shared/utils/fork_image_upload_limit.dart';
import 'package:fluxer_app/shared/utils/image_utils.dart';
import 'package:fluxer_app/shared/widgets/unicode_emoji_widget.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

const int _kDefaultProfileAccentColor = 0x4641D9;

class EditPersonaSheet {
  EditPersonaSheet._();

  /// Picks the image for an avatar or banner; tests replace it.
  @visibleForTesting
  static Future<({Uint8List bytes, String name})?> Function() pickImage =
      ImageUtils.pickImage;

  /// Opens the editor for [persona], or for a new persona: an empty one, or
  /// with [copyOf] a copy of that persona (tyne-chat/tyne#599).
  static Future<PublicPersona?> show(
    BuildContext context, {
    PublicPersona? persona,
    PublicPersona? copyOf,
  }) {
    final l10n = FluxerLocalizations.of(context);
    final isEditing = persona != null;
    // A copy is unsaved from the start: a drag or Back does not dismiss it,
    // its bar's Cancel does.
    final canDismissNotifier = ValueNotifier<bool>(copyOf == null);

    return FluxerBottomSheet.showScrollable<PublicPersona?>(
      context,
      title: isEditing
          ? l10n.fork.personaEditTitle
          : l10n.fork.personaCreateTitle,
      useRootNavigator: true,
      minChildSize: 0.6,
      canDismissNotifier: canDismissNotifier,
      // A copy has no close button (on wide layouts) that could not close it.
      isDismissible: copyOf == null,
      builder: (sheetContext, scrollController, close) {
        return _EditPersonaBody(
          persona: persona,
          copyOf: isEditing ? null : copyOf,
          scrollController: scrollController,
          canDismissNotifier: canDismissNotifier,
        );
      },
    );
  }
}

class _EditPersonaBody extends ConsumerStatefulWidget {
  const _EditPersonaBody({
    required this.persona,
    required this.scrollController,
    required this.canDismissNotifier,
    this.copyOf,
  });

  final PublicPersona? persona;

  /// The persona a new one starts as a copy of.
  final PublicPersona? copyOf;
  final ScrollController scrollController;
  final ValueNotifier<bool> canDismissNotifier;

  @override
  ConsumerState<_EditPersonaBody> createState() => _EditPersonaBodyState();
}

class _TagPairControllers {
  _TagPairControllers({
    required String prefix,
    required String suffix,
    required VoidCallback onChanged,
  }) : prefixController = TextEditingController(text: prefix),
       suffixController = TextEditingController(text: suffix) {
    prefixController.addListener(onChanged);
    suffixController.addListener(onChanged);
  }

  final TextEditingController prefixController;
  final TextEditingController suffixController;

  String get prefix => prefixController.text.trim();
  String get suffix => suffixController.text.trim();

  bool get isNotEmpty => prefix.isNotEmpty || suffix.isNotEmpty;

  void dispose() {
    prefixController.dispose();
    suffixController.dispose();
  }
}

class _EditPersonaBodyState extends ConsumerState<_EditPersonaBody> {
  late final TextEditingController _nameController;
  // Fork: one row per alias (tyne-chat/tyne#707).
  final List<TextEditingController> _aliasControllers =
      <TextEditingController>[];
  late final TextEditingController _pronounsController;
  late final TextEditingController _bioController;
  final List<_TagPairControllers> _tagControllers = [];

  late String _initialName;
  late List<String> _initialAliases;
  late String _initialPronouns;
  late String _initialBio;
  late List<({String prefix, String suffix})> _initialTags;
  late List<SignatureEmoji> _initialSignatureEmojis;
  List<SignatureEmoji> _signatureEmojis = [];
  String? _initialAvatarHash;
  String? _initialBannerHash;
  int? _initialColor;
  int? _initialAvatarColor;
  late String _initialVisibility;
  // Who gets it in mention suggestions (tyne-chat/tyne#652); null follows the
  // visibility until a value is picked.
  String? _initialMentionableBy;
  late bool _initialAutoTagDisabled;

  String? _avatarHash;
  String? _bannerHash;
  int? _color;
  int? _avatarColor;
  bool _autoTagDisabled = false;
  String _visibility = 'unlisted';
  String? _mentionableBy;
  // A picked image, not stored yet: Save uploads it first and Reset drops it,
  // as in upstream's profile editor.
  Uint8List? _pendingAvatar;
  Uint8List? _pendingBanner;
  bool _isSaving = false;

  // The groups the form puts the persona in or takes it out of
  // (tyne-chat/tyne#829), against the groups as the server has them, so that a
  // list that loads or changes while the editor is open still counts. Save
  // sends them in one request.
  final Set<String> _addedGroupIds = <String>{};
  final Set<String> _removedGroupIds = <String>{};

  // The form's draft on this device (tyne-chat/tyne#1267): written a moment
  // after each change, when the app leaves the foreground and when the editor
  // closes, and dropped by Save, Delete, a confirmed Reset or a copy's
  // confirmed Cancel. It brings the edits back after any other close.
  static const Duration _draftWriteDelay = Duration(milliseconds: 400);
  String? _draftAccountId;
  late final String _draftKey;
  // Nothing is written until the stored draft has been read: an editor that
  // closed at once would otherwise remove a draft it never offered back.
  bool _draftReady = false;
  bool _draftDone = false;
  bool _applyingDraft = false;
  Timer? _draftTimer;
  AppLifecycleListener? _draftLifecycle;
  // The form as last seen changed, and when: selection moves and spaces at
  // the ends of text are not edits.
  Map<String, Object?>? _lastDraftForm;
  DateTime? _editedAt;
  // The draft the form was filled from, for the bar's notice until the next
  // edit.
  ({DateTime savedAt, bool withoutPictures})? _restoredDraft;
  // This editor's sheet, marked while it holds unsaved edits so that a route
  // change or a failed connection does not close it (tyne-chat/tyne#1270).
  ModalRoute<dynamic>? _sheetRoute;

  void _onFieldChanged() {
    if (!mounted) {
      return;
    }
    final bool canDismiss = widget.copyOf == null && !_hasChanges;
    if (widget.canDismissNotifier.value != canDismiss) {
      widget.canDismissNotifier.value = canDismiss;
    }
    _onDraftFieldChanged();
    _markUnsavedSheet();
    setState(() {});
  }

  void _markUnsavedSheet() {
    forkUnsavedSheets.mark(
      _sheetRoute,
      unsaved: widget.copyOf != null ? _copyChanged : _hasChanges,
      // Discarded from a notification, a link or a call that asked first.
      onDiscard: _finishDraft,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sheetRoute = ModalRoute.of(context);
  }

  @override
  void initState() {
    super.initState();
    _startDraft();
    final PublicPersona? copyOf = widget.copyOf;
    if (copyOf != null) {
      _initCopyOf(copyOf);
      return;
    }
    final p = widget.persona;
    _initialName = p?.name ?? '';
    _initialAliases = normalizePersonaAliases(p?.aliases ?? const <String>[]);
    _initialPronouns = p?.pronouns ?? '';
    _initialBio = p?.bio ?? '';

    final List<PersonaTag> existingTags =
        p?.personaTags ?? const <PersonaTag>[];
    if (existingTags.isNotEmpty) {
      _initialTags = existingTags
          .map(
            (PersonaTag t) => (
              prefix: (t.prefix ?? '').trim(),
              suffix: (t.suffix ?? '').trim(),
            ),
          )
          .toList();
    } else {
      _initialTags = [(prefix: '', suffix: '')];
    }

    final List<SignatureEmoji> existingSigs =
        p?.signatureEmojis ?? const <SignatureEmoji>[];
    _initialSignatureEmojis = List<SignatureEmoji>.from(existingSigs);
    _signatureEmojis = List<SignatureEmoji>.from(existingSigs);

    for (final tag in _initialTags) {
      _tagControllers.add(
        _TagPairControllers(
          prefix: tag.prefix,
          suffix: tag.suffix,
          onChanged: _onFieldChanged,
        ),
      );
    }

    _initialAvatarHash = p?.avatarHash;
    _initialBannerHash = p?.bannerHash;
    _initialColor = p?.color;
    _initialAvatarColor = p?.avatarColor;
    _initialAutoTagDisabled = p?.autoTagDisabled ?? false;
    _initialVisibility = p?.visibility ?? 'unlisted';
    _initialMentionableBy = p?.mentionableBy;

    _nameController = TextEditingController(text: _initialName);
    _setAliasRows(_initialAliases);
    _pronounsController = TextEditingController(text: _initialPronouns);
    _bioController = TextEditingController(text: _initialBio);

    _nameController.addListener(_onFieldChanged);
    _pronounsController.addListener(_onFieldChanged);
    _bioController.addListener(_onFieldChanged);

    _avatarHash = _initialAvatarHash;
    _bannerHash = _initialBannerHash;
    _color = _initialColor;
    _avatarColor = _initialAvatarColor;
    _autoTagDisabled = _initialAutoTagDisabled;
    _visibility = _initialVisibility;
    _mentionableBy = _initialMentionableBy;
  }

  /// A new persona that starts as a copy of [source] (tyne-chat/tyne#599): its
  /// pictures (the same stored files), colours, pronouns, bio, visibility,
  /// mention setting and tag matching, under a numbered name, selected so typing replaces it. Tags
  /// and signature emojis start empty, since each belongs to one persona.
  void _initCopyOf(PublicPersona source) {
    final List<Persona> personas =
        ref.read(myPersonasProvider).asData?.value ?? const <Persona>[];
    _initialName = duplicatePersonaName(source.name, <String>[
      source.name,
      for (final Persona p in personas) p.name,
    ]);
    _initialAliases = normalizePersonaAliases(source.aliases);
    _initialPronouns = source.pronouns ?? '';
    _initialBio = source.bio ?? '';
    _initialTags = [(prefix: '', suffix: '')];
    _initialSignatureEmojis = <SignatureEmoji>[];
    _signatureEmojis = <SignatureEmoji>[];
    _tagControllers.add(
      _TagPairControllers(prefix: '', suffix: '', onChanged: _onFieldChanged),
    );
    _initialAvatarHash = source.avatarHash;
    _initialBannerHash = source.bannerHash;
    _initialColor = source.color;
    _initialAvatarColor = source.avatarColor;
    _initialAutoTagDisabled = source.autoTagDisabled;
    _initialVisibility = source.visibility ?? 'unlisted';
    _initialMentionableBy = source.mentionableBy;

    _nameController = TextEditingController(text: _initialName)
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: _initialName.length,
      );
    _setAliasRows(_initialAliases);
    _pronounsController = TextEditingController(text: _initialPronouns);
    _bioController = TextEditingController(text: _initialBio);
    _nameController.addListener(_onFieldChanged);
    _pronounsController.addListener(_onFieldChanged);
    _bioController.addListener(_onFieldChanged);

    _avatarHash = _initialAvatarHash;
    _bannerHash = _initialBannerHash;
    _color = _initialColor;
    _avatarColor = _initialAvatarColor;
    _autoTagDisabled = _initialAutoTagDisabled;
    _visibility = _initialVisibility;
    _mentionableBy = _initialMentionableBy;
    // The copy goes in the groups of the persona it copies, read when they are
    // needed (`_baseId`), so groups that load after the copy opened count too.
  }

  /// The persona whose groups the form starts from: the one edited, or the one
  /// a copy is made from.
  String? get _baseId => widget.persona?.id ?? widget.copyOf?.id;

  /// The group changes Save would send for [personaId]. A new persona is in
  /// no group yet, so a copy is put in every group the form shows it in.
  List<PersonaGroupMemberChange> _groupChanges(String personaId) {
    final List<PersonaGroup> groups = ref.read(personaGroupsProvider);
    return personaGroupChangesForPersona(
      personaId: personaId,
      groups: groups,
      added: widget.persona == null && widget.copyOf != null
          ? _chosenGroupIds(groups)
          : _addedGroupIds,
      removed: _removedGroupIds,
    );
  }

  /// The groups the persona is in as the form stands.
  Set<String> _chosenGroupIds(List<PersonaGroup> groups) {
    final String? id = _baseId;
    return <String>{
      for (final PersonaGroup g in groups)
        if (_addedGroupIds.contains(g.id) ||
            (id != null && g.contains(id) && !_removedGroupIds.contains(g.id)))
          g.id,
    };
  }

  void _addToGroup(String groupId) {
    setState(() {
      _removedGroupIds.remove(groupId);
      _addedGroupIds.add(groupId);
    });
    _onFieldChanged();
  }

  void _removeFromGroup(String groupId) {
    setState(() {
      _addedGroupIds.remove(groupId);
      _removedGroupIds.add(groupId);
    });
    _onFieldChanged();
  }

  /// Sends the form's group changes for the saved persona [personaId], after
  /// the persona's own. Returns false when they failed, which a toast says;
  /// the persona's own fields are saved either way.
  Future<bool> _saveGroups(String personaId) async {
    if (personaId.isEmpty) {
      return true;
    }
    final List<PersonaGroupMemberChange> changes = _groupChanges(personaId);
    if (changes.isEmpty) {
      return true;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final Toast toasts = ref.read(toastProvider.notifier);
    try {
      await ref.read(personaGroupsProvider.notifier).changeMembers(changes);
      return true;
    } on Object catch (err, st) {
      talker.warning('[EditPersonaSheet] Saving groups failed: $err', err, st);
      toasts.show(
        FluxerToast(
          message: userFacingErrorMessage(err, l10n.fork.personaGroupFailed),
          variant: FluxerToastVariant.danger,
        ),
      );
      return false;
    }
  }

  /// Closes this persona's editor and opens a new persona's, filled in from
  /// it. Only with nothing unsaved: the button is off until Save or Reset.
  Future<void> _duplicate() async {
    final PublicPersona? source = widget.persona;
    if (source == null || _hasChanges) {
      return;
    }
    final NavigatorState navigator = Navigator.of(context, rootNavigator: true)
      ..pop();
    // One scrim from this sheet to the next, as other sheet-to-sheet steps do.
    await handOffFluxerSheet(navigator.context);
    if (!navigator.mounted) {
      return;
    }
    await EditPersonaSheet.show(navigator.context, copyOf: source);
  }

  bool get _hasChanges =>
      _personaFieldsChanged ||
      _groupChanges(widget.persona?.id ?? '').isNotEmpty;

  /// Whether the persona's own fields changed. Its groups are another request
  /// (tyne-chat/tyne#829): a save that changes only them does not send the
  /// persona, which would tell every community it changed.
  bool get _personaFieldsChanged => _changedPersonaFields.isNotEmpty;

  /// The persona's fields changed here, against the persona as the sheet
  /// opened it. Save sends only these: the others may have been changed on
  /// another device since, and sending them as they were would put those
  /// changes back (tyne-chat/tyne#1268).
  Set<_PersonaField> get _changedPersonaFields {
    final changed = <_PersonaField>{};
    if (_nameController.text.trim() != _initialName) {
      changed.add(_PersonaField.name);
    }
    if (!_sameAliases(_aliases, _initialAliases)) {
      changed.add(_PersonaField.aliases);
    }
    if (_pronounsController.text.trim() != _initialPronouns) {
      changed.add(_PersonaField.pronouns);
    }
    if (_bioController.text.trim() != _initialBio) {
      changed.add(_PersonaField.bio);
    }
    if (_avatarHash != _initialAvatarHash ||
        _pendingAvatar != null ||
        _avatarColor != _initialAvatarColor) {
      changed.add(_PersonaField.avatar);
    }
    if (_bannerHash != _initialBannerHash || _pendingBanner != null) {
      changed.add(_PersonaField.banner);
    }
    if (_color != _initialColor) {
      changed.add(_PersonaField.color);
    }
    if (_visibility != _initialVisibility) {
      changed.add(_PersonaField.visibility);
    }
    if (_mentionableBy != _initialMentionableBy) {
      changed.add(_PersonaField.mentionableBy);
    }
    if (_autoTagDisabled != _initialAutoTagDisabled) {
      changed.add(_PersonaField.autoTagDisabled);
    }

    final currentTags = _tagControllers
        .where((c) => c.isNotEmpty)
        .map((c) => (prefix: c.prefix, suffix: c.suffix))
        .toList();
    final initialTags = _initialTags
        .where((t) => t.prefix.isNotEmpty || t.suffix.isNotEmpty)
        .toList();
    bool tagsChanged = currentTags.length != initialTags.length;
    for (int i = 0; !tagsChanged && i < currentTags.length; i++) {
      tagsChanged =
          currentTags[i].prefix != initialTags[i].prefix ||
          currentTags[i].suffix != initialTags[i].suffix;
    }
    if (tagsChanged) {
      changed.add(_PersonaField.tags);
    }

    bool emojisChanged =
        _signatureEmojis.length != _initialSignatureEmojis.length;
    for (int i = 0; !emojisChanged && i < _signatureEmojis.length; i++) {
      emojisChanged = !_signatureEmojis[i].matches(
        emojiName: _initialSignatureEmojis[i].name,
        emojiId: _initialSignatureEmojis[i].id,
      );
    }
    if (emojisChanged) {
      changed.add(_PersonaField.signatureEmojis);
    }
    return changed;
  }

  void _startDraft() {
    _draftAccountId = accountUserIdOrNull(ref);
    _draftKey = personaEditDraftKey(
      personaId: widget.persona?.id,
      copyOfId: widget.copyOf?.id,
    );
    _draftLifecycle = AppLifecycleListener(
      onInactive: _writeDraft,
      onHide: _writeDraft,
      onPause: _writeDraft,
    );
    unawaited(_restoreDraft());
  }

  /// The form as the person left it, as plain JSON values. Newly picked
  /// pictures are left out: they are not uploaded until Save.
  Map<String, Object?> _formSnapshot() => <String, Object?>{
    'name': _nameController.text,
    'aliases': _aliases,
    'pronouns': _pronounsController.text,
    'bio': _bioController.text,
    'tags': <Map<String, String>>[
      for (final _TagPairControllers c in _tagControllers)
        if (c.isNotEmpty)
          <String, String>{'prefix': c.prefix, 'suffix': c.suffix},
    ],
    'signatureEmojis': <Map<String, dynamic>>[
      for (final SignatureEmoji e in _signatureEmojis) e.toJson(),
    ],
    'avatarHash': _avatarHash,
    'bannerHash': _bannerHash,
    'color': _color,
    'avatarColor': _avatarColor,
    'visibility': _visibility,
    'mentionableBy': _mentionableBy,
    'autoTagDisabled': _autoTagDisabled,
    'addedGroups': _addedGroupIds.toList()..sort(),
    'removedGroups': _removedGroupIds.toList()..sort(),
  };

  /// The same fields as the editor opened, or as last saved.
  Map<String, Object?> _baseSnapshot() => <String, Object?>{
    'name': _initialName,
    'aliases': _initialAliases,
    'pronouns': _initialPronouns,
    'bio': _initialBio,
    'tags': <Map<String, String>>[
      for (final ({String prefix, String suffix}) t in _initialTags)
        if (t.prefix.isNotEmpty || t.suffix.isNotEmpty)
          <String, String>{'prefix': t.prefix, 'suffix': t.suffix},
    ],
    'signatureEmojis': <Map<String, dynamic>>[
      for (final SignatureEmoji e in _initialSignatureEmojis) e.toJson(),
    ],
    'avatarHash': _initialAvatarHash,
    'bannerHash': _initialBannerHash,
    'color': _initialColor,
    'avatarColor': _initialAvatarColor,
    'visibility': _initialVisibility,
    'mentionableBy': _initialMentionableBy,
    'autoTagDisabled': _initialAutoTagDisabled,
    'addedGroups': const <String>[],
    'removedGroups': const <String>[],
  };

  /// Fills the form from [form], a snapshot such as [_formSnapshot] gives.
  void _applyForm(Map<String, Object?> form) {
    String text(String key) => form[key] is String ? form[key]! as String : '';
    List<Object?> list(String key) =>
        form[key] is List ? form[key]! as List<Object?> : const <Object?>[];
    String? textOrNull(String key) =>
        form[key] is String ? form[key]! as String : null;
    int? number(String key) => form[key] is int ? form[key]! as int : null;

    _nameController.text = text('name');
    _setAliasRows(<String>[
      for (final Object? alias in list('aliases'))
        if (alias is String) alias,
    ]);
    _pronounsController.text = text('pronouns');
    _bioController.text = text('bio');
    for (final _TagPairControllers c in _tagControllers) {
      c.dispose();
    }
    _tagControllers.clear();
    for (final Object? tag in list('tags')) {
      if (tag is Map) {
        _tagControllers.add(
          _TagPairControllers(
            prefix: tag['prefix'] is String ? tag['prefix']! as String : '',
            suffix: tag['suffix'] is String ? tag['suffix']! as String : '',
            onChanged: _onFieldChanged,
          ),
        );
      }
    }
    if (_tagControllers.isEmpty) {
      _tagControllers.add(
        _TagPairControllers(prefix: '', suffix: '', onChanged: _onFieldChanged),
      );
    }
    _signatureEmojis = <SignatureEmoji>[
      for (final Object? e in list('signatureEmojis'))
        if (e is Map && e['name'] is String)
          SignatureEmoji.fromJson(Map<String, dynamic>.from(e)),
    ];
    setState(() {
      _avatarHash = textOrNull('avatarHash');
      _bannerHash = textOrNull('bannerHash');
      _color = number('color');
      _avatarColor = number('avatarColor');
      _visibility = form['visibility'] is String
          ? form['visibility']! as String
          : _initialVisibility;
      _mentionableBy = textOrNull('mentionableBy');
      _autoTagDisabled = form['autoTagDisabled'] == true;
      _addedGroupIds
        ..clear()
        ..addAll(list('addedGroups').whereType<String>());
      _removedGroupIds
        ..clear()
        ..addAll(list('removedGroups').whereType<String>());
    });
  }

  /// Offers back the draft this editor left, if any, unless the form already
  /// changed: a field changed elsewhere since keeps its new value unless the
  /// draft changed it too.
  Future<void> _restoreDraft() async {
    final String? accountId = _draftAccountId;
    PersonaEditDraft? draft;
    if (accountId != null) {
      try {
        draft = await readPersonaEditDraft(accountId, _draftKey);
      } on Object catch (err) {
        talker.warning('[EditPersonaSheet] Could not read the draft: $err');
      }
    }
    if (!mounted) {
      return;
    }
    _draftReady = true;
    final Map<String, Object?> base = _baseSnapshot();
    if (draft == null || !samePersonaEditValue(_formSnapshot(), base)) {
      return;
    }
    final Map<String, Object?> merged = mergePersonaEditDraft(draft, base);
    if (samePersonaEditValue(merged, base)) {
      _removeDraft();
      return;
    }
    _applyingDraft = true;
    try {
      _applyForm(merged);
      _lastDraftForm = _formSnapshot();
      _editedAt = draft.savedAt;
      _restoredDraft = (
        savedAt: draft.savedAt,
        withoutPictures: draft.droppedPictures,
      );
      _onFieldChanged();
    } finally {
      _applyingDraft = false;
    }
  }

  void _onDraftFieldChanged() {
    if (_applyingDraft) {
      return;
    }
    final Map<String, Object?> form = _formSnapshot();
    if (samePersonaEditValue(form, _lastDraftForm ?? _baseSnapshot())) {
      return;
    }
    _lastDraftForm = form;
    _editedAt = clock.now();
    _restoredDraft = null;
    _draftTimer?.cancel();
    _draftTimer = Timer(_draftWriteDelay, _writeDraft);
  }

  /// Stores the form as it is now, or removes the draft when nothing differs
  /// from the persona. Reads no `ref` or `context`: [dispose] calls it.
  void _writeDraft() {
    _draftTimer?.cancel();
    _draftTimer = null;
    final String? accountId = _draftAccountId;
    if (_draftDone || !_draftReady || accountId == null) {
      return;
    }
    final Map<String, Object?> form = _formSnapshot();
    final Map<String, Object?> base = _baseSnapshot();
    if (samePersonaEditValue(form, base)) {
      unawaited(removePersonaEditDraft(accountId, _draftKey));
      return;
    }
    unawaited(
      savePersonaEditDraft(
        accountId,
        _draftKey,
        PersonaEditDraft(
          form: form,
          base: base,
          savedAt: _editedAt ?? clock.now(),
          droppedPictures: _pendingAvatar != null || _pendingBanner != null,
        ),
      ),
    );
  }

  /// Drops the stored draft; later edits start a new one.
  void _removeDraft() {
    _draftTimer?.cancel();
    _draftTimer = null;
    _restoredDraft = null;
    final String? accountId = _draftAccountId;
    if (accountId != null) {
      unawaited(removePersonaEditDraft(accountId, _draftKey));
    }
  }

  /// Drops the draft for good, when the editor closes having saved, deleted
  /// or discarded.
  void _finishDraft() {
    _removeDraft();
    _draftDone = true;
  }

  /// The bar's text after a draft was brought back, until the next edit.
  String? _restoredNoticeText(BuildContext context) {
    final restored = _restoredDraft;
    if (restored == null) {
      return null;
    }
    final String time = formatMessageTimestamp(
      restored.savedAt.toLocal(),
      FluxerLocalizations.of(context),
      Localizations.localeOf(context).toString(),
      use12Hour: ref.watch(use12HourTimeFormatProvider),
      now: clock.now(),
    );
    final l10n = FluxerLocalizations.of(context);
    return restored.withoutPictures
        ? l10n.fork.personaDraftRestoredWithoutPictures(time)
        : l10n.fork.personaDraftRestored(time);
  }

  /// Whether a copy differs from how it started, in its fields or its groups.
  bool get _copyChanged =>
      _personaFieldsChanged ||
      _addedGroupIds.isNotEmpty ||
      _removedGroupIds.isNotEmpty;

  /// A copy's Cancel: asks first when the copy was changed (tyne-chat/tyne#1258).
  Future<void> _cancelCopy() async {
    if (_copyChanged && !await confirmDiscardChanges(context)) {
      return;
    }
    if (!mounted) {
      return;
    }
    _finishDraft();
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _reset() {
    _nameController.text = _initialName;
    _setAliasRows(_initialAliases);
    _pronounsController.text = _initialPronouns;
    _bioController.text = _initialBio;

    for (final c in _tagControllers) {
      c.dispose();
    }
    _tagControllers.clear();
    for (final tag in _initialTags) {
      _tagControllers.add(
        _TagPairControllers(
          prefix: tag.prefix,
          suffix: tag.suffix,
          onChanged: _onFieldChanged,
        ),
      );
    }

    _signatureEmojis = List<SignatureEmoji>.from(_initialSignatureEmojis);

    setState(() {
      _avatarHash = _initialAvatarHash;
      _bannerHash = _initialBannerHash;
      _pendingAvatar = null;
      _pendingBanner = null;
      _color = _initialColor;
      _avatarColor = _initialAvatarColor;
      _autoTagDisabled = _initialAutoTagDisabled;
      _visibility = _initialVisibility;
      _mentionableBy = _initialMentionableBy;
      _addedGroupIds.clear();
      _removedGroupIds.clear();
    });
    widget.canDismissNotifier.value = true;
    _removeDraft();
    _markUnsavedSheet();
  }

  /// The aliases as typed, tidied as the server stores them.
  List<String> get _aliases => normalizePersonaAliases(
    _aliasControllers.map((TextEditingController c) => c.text),
  );

  static bool _sameAliases(List<String> a, List<String> b) =>
      a.length == b.length &&
      Iterable<int>.generate(a.length).every((int i) => a[i] == b[i]);

  /// One row per alias, and one empty row when there are none.
  void _setAliasRows(List<String> aliases) {
    for (final TextEditingController c in _aliasControllers) {
      c.dispose();
    }
    _aliasControllers.clear();
    for (final String alias in aliases.isEmpty ? <String>[''] : aliases) {
      _aliasControllers.add(
        TextEditingController(text: alias)..addListener(_onFieldChanged),
      );
    }
  }

  void _addAlias() {
    if (_aliasControllers.length >= kPersonaAliasesMax) {
      return;
    }
    setState(() {
      _aliasControllers.add(
        TextEditingController()..addListener(_onFieldChanged),
      );
    });
    _onFieldChanged();
  }

  void _removeAlias(int index) {
    if (index < 0 || index >= _aliasControllers.length) {
      return;
    }
    setState(() {
      _aliasControllers.removeAt(index).dispose();
      if (_aliasControllers.isEmpty) {
        _aliasControllers.add(
          TextEditingController()..addListener(_onFieldChanged),
        );
      }
    });
    _onFieldChanged();
  }

  void _addTagPair() {
    if (_tagControllers.length >= 5) {
      return;
    }
    setState(() {
      _tagControllers.add(
        _TagPairControllers(prefix: '', suffix: '', onChanged: _onFieldChanged),
      );
    });
    _onFieldChanged();
  }

  void _removeTagPair(int index) {
    if (index < 0 || index >= _tagControllers.length) {
      return;
    }
    setState(() {
      _tagControllers.removeAt(index).dispose();
      if (_tagControllers.isEmpty) {
        _tagControllers.add(
          _TagPairControllers(
            prefix: '',
            suffix: '',
            onChanged: _onFieldChanged,
          ),
        );
      }
    });
    _onFieldChanged();
  }

  @override
  void dispose() {
    _draftLifecycle?.dispose();
    _writeDraft();
    forkUnsavedSheets.mark(_sheetRoute, unsaved: false);
    _nameController.removeListener(_onFieldChanged);
    _pronounsController.removeListener(_onFieldChanged);
    _bioController.removeListener(_onFieldChanged);
    _nameController.dispose();
    for (final TextEditingController c in _aliasControllers) {
      c.dispose();
    }
    _pronounsController.dispose();
    _bioController.dispose();
    for (final c in _tagControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await EditPersonaSheet.pickImage();
    if (picked == null || !mounted) {
      return;
    }

    final l10n = FluxerLocalizations.of(context);
    if (isImageOverUploadLimit(ref, picked.bytes)) {
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: imageFileTooLargeMessage(l10n, ref),
              variant: FluxerToastVariant.danger,
            ),
          );
      return;
    }

    final Uint8List uploadBytes;
    final animCheck = ImageUtils.checkAnimated(picked.bytes);
    if (animCheck.isAnimated) {
      ref
          .read(toastProvider.notifier)
          .show(FluxerToast(message: l10n.croppingAnimatedNotSupported));
      uploadBytes = picked.bytes;
    } else {
      final croppedBytes = await showImageCropSheet(
        context,
        imageBytes: picked.bytes,
        aspectRatio: 1,
        title: l10n.cropAvatar,
        maskShape: CropMaskShape.circle,
      );
      if (croppedBytes == null || !mounted) {
        return;
      }
      uploadBytes = croppedBytes;
    }

    setState(() => _pendingAvatar = uploadBytes);
    _onFieldChanged();
  }

  Future<void> _pickBanner() async {
    final picked = await EditPersonaSheet.pickImage();
    if (picked == null || !mounted) {
      return;
    }

    final l10n = FluxerLocalizations.of(context);
    if (isImageOverUploadLimit(ref, picked.bytes)) {
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: imageFileTooLargeMessage(l10n, ref),
              variant: FluxerToastVariant.danger,
            ),
          );
      return;
    }

    final Uint8List uploadBytes;
    final animCheck = ImageUtils.checkAnimated(picked.bytes);
    if (animCheck.isAnimated) {
      ref
          .read(toastProvider.notifier)
          .show(FluxerToast(message: l10n.croppingAnimatedNotSupported));
      uploadBytes = picked.bytes;
    } else {
      final croppedBytes = await showImageCropSheet(
        context,
        imageBytes: picked.bytes,
        aspectRatio: 17.0 / 6.0,
        title: l10n.cropBanner,
      );
      if (croppedBytes == null || !mounted) {
        return;
      }
      uploadBytes = croppedBytes;
    }

    setState(() => _pendingBanner = uploadBytes);
    _onFieldChanged();
  }

  void _addSignatureEmoji() {
    unawaited(
      FluxerEmojiPickerSheet.show(
        context,
        visibleTabs: const [ExpressionPickerTab.emojis],
        onEmojiSelected: (selectedEmoji) {
          final emojiName = selectedEmoji.isCustom
              ? selectedEmoji.name
              : selectedEmoji.surrogates;
          final emojiId = selectedEmoji.isCustom ? selectedEmoji.emojiId : null;

          // Intra-persona duplicate check
          final alreadyAdded = _signatureEmojis.any(
            (s) => s.matches(emojiName: emojiName, emojiId: emojiId),
          );
          if (alreadyAdded) {
            ref
                .read(toastProvider.notifier)
                .show(
                  FluxerToast(
                    message: FluxerLocalizations.of(
                      context,
                    ).fork.personaSignatureEmojiAlreadyAdded,
                    variant: FluxerToastVariant.danger,
                  ),
                );
            return;
          }

          // Cross-persona duplicate collision check
          final existingPersonas =
              ref.read(myPersonasProvider).asData?.value ?? const [];
          final currentId = widget.persona?.id;
          for (final other in existingPersonas) {
            if (currentId != null && other.id == currentId) {
              continue;
            }
            final conflict = other.signatureEmojis.any(
              (s) => s.matches(emojiName: emojiName, emojiId: emojiId),
            );
            if (conflict) {
              ref
                  .read(toastProvider.notifier)
                  .show(
                    FluxerToast(
                      message: FluxerLocalizations.of(context).fork
                          .personaSignatureEmojiAlreadyUsedByOther(other.name),
                      variant: FluxerToastVariant.danger,
                    ),
                  );
              return;
            }
          }

          setState(() {
            _signatureEmojis.add(
              SignatureEmoji(
                id: emojiId,
                name: emojiName,
                animated: selectedEmoji.animated,
              ),
            );
          });
          _onFieldChanged();
        },
      ),
    );
  }

  void _removeSignatureEmoji(int index) {
    setState(() {
      _signatureEmojis.removeAt(index);
    });
    _onFieldChanged();
  }

  /// Stores the picked images before the persona is saved. Each stored image
  /// is kept at once, so a later failure does not upload it again on the next
  /// Save. A failure throws, and the caller saves nothing.
  Future<void> _storePendingImages(Dio dio) async {
    final Uint8List? avatar = _pendingAvatar;
    if (avatar != null) {
      final stored = await uploadPersonaImage(
        dio,
        PersonaImageKind.avatar,
        avatar,
      );
      if (_avatarHash != null && _avatarHash != stored.hash) {
        unawaited(CachedNetworkImage.evictFromCache(_avatarHash!));
      }
      _avatarHash = stored.hash;
      if (stored.avatarColor != null) {
        _avatarColor = stored.avatarColor;
      }
      _pendingAvatar = null;
    }
    final Uint8List? banner = _pendingBanner;
    if (banner != null) {
      final stored = await uploadPersonaImage(
        dio,
        PersonaImageKind.banner,
        banner,
      );
      if (_bannerHash != null && _bannerHash != stored.hash) {
        unawaited(CachedNetworkImage.evictFromCache(_bannerHash!));
      }
      _bannerHash = stored.hash;
      _pendingBanner = null;
    }
  }

  Future<void> _save() async {
    final l10n = FluxerLocalizations.of(context);
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: l10n.fork.personaNameRequired,
              variant: FluxerToastVariant.danger,
            ),
          );
      return;
    }
    if (name.length > 100) {
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: l10n.fork.personaNameTooLong,
              variant: FluxerToastVariant.danger,
            ),
          );
      return;
    }

    final validTags = _tagControllers.where((c) => c.isNotEmpty).toList();

    for (final c in validTags) {
      if (c.prefix.length > 32) {
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.fork.personaTagPrefixTooLong,
                variant: FluxerToastVariant.danger,
              ),
            );
        return;
      }
      if (c.suffix.length > 32) {
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.fork.personaTagSuffixTooLong,
                variant: FluxerToastVariant.danger,
              ),
            );
        return;
      }
    }

    // Intra-persona duplicate tag pair check
    // A record compares prefix and suffix separately, so neither can be read as
    // part of the other.
    final seenTags = <(String, String)>{};
    for (final tag in validTags) {
      final key = (tag.prefix, tag.suffix);
      if (seenTags.contains(key)) {
        final pattern = PersonaTag(
          prefix: tag.prefix.isNotEmpty ? tag.prefix : null,
          suffix: tag.suffix.isNotEmpty ? tag.suffix : null,
        ).displayPattern(l10n.fork.personaTagExampleText);
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.fork.personaTagPairDuplicate(pattern),
                variant: FluxerToastVariant.danger,
              ),
            );
        return;
      }
      seenTags.add(key);
    }

    // Client-side duplicate tag collision check against own personas
    final existingPersonas =
        ref.read(myPersonasProvider).asData?.value ?? const [];
    final currentId = widget.persona?.id;
    if (validTags.isNotEmpty) {
      for (final tag in validTags) {
        for (final other in existingPersonas) {
          if (currentId != null && other.id == currentId) {
            continue;
          }
          for (final otherTag in other.personaTags) {
            final otherPrefix = (otherTag.prefix ?? '').trim();
            final otherSuffix = (otherTag.suffix ?? '').trim();
            if (otherPrefix.isEmpty && otherSuffix.isEmpty) {
              continue;
            }
            if (otherPrefix == tag.prefix && otherSuffix == tag.suffix) {
              final String otherPattern = otherTag.displayPattern(
                l10n.fork.personaTagExampleText,
              );
              final tagDisplay = otherPattern.isNotEmpty
                  ? otherPattern
                  : '${tag.prefix}...${tag.suffix}';
              ref
                  .read(toastProvider.notifier)
                  .show(
                    FluxerToast(
                      message: l10n.fork.personaTagCollisionError(
                        tagDisplay,
                        other.name,
                      ),
                      variant: FluxerToastVariant.danger,
                    ),
                  );
              return;
            }
          }
        }
      }
    }

    // Client-side duplicate signature emoji collision check against own personas
    for (final sig in _signatureEmojis) {
      for (final other in existingPersonas) {
        if (currentId != null && other.id == currentId) {
          continue;
        }
        if (other.signatureEmojis.any(
          (s) => s.matches(emojiName: sig.name, emojiId: sig.id),
        )) {
          ref
              .read(toastProvider.notifier)
              .show(
                FluxerToast(
                  message: l10n.fork.personaSignatureEmojiAlreadyUsedByOther(
                    other.name,
                  ),
                  variant: FluxerToastVariant.danger,
                ),
              );
          return;
        }
      }
    }

    // Read before the images are stored, which clears the pending ones.
    final Set<_PersonaField> changed = _changedPersonaFields;
    final bool personaChanged = widget.persona == null || changed.isNotEmpty;
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    setState(() => _isSaving = true);
    try {
      final Dio dio = ref.read(fluxerDioProvider);
      await _storePendingImages(dio);
      final List<String> aliases = _aliases;
      final String? pronouns = _pronounsController.text.trim().isEmpty
          ? null
          : _pronounsController.text.trim();
      final String? bio = _bioController.text.trim().isEmpty
          ? null
          : _bioController.text.trim();

      final List<Map<String, dynamic>> tags = validTags
          .map(
            (c) => PersonaTag(
              prefix: c.prefix.isNotEmpty ? c.prefix : null,
              suffix: c.suffix.isNotEmpty ? c.suffix : null,
            ).toJson(),
          )
          .toList();

      final payload = <String, dynamic>{
        'name': name,
        'avatar_hash': _avatarHash,
        'banner_hash': _bannerHash,
        'color': _color,
        'avatar_color': _avatarColor,
        'aliases': aliases,
        'pronouns': pronouns,
        'bio': bio,
        'auto_tag_disabled': _autoTagDisabled,
        'persona_tags': tags,
        'signature_emojis': _signatureEmojis.map((e) => e.toJson()).toList(),
        'visibility': _visibility,
        // Null while it follows the visibility, which the server reads the same way.
        'mentionable_by': _mentionableBy,
      };

      final PublicPersona result;
      if (widget.persona != null && !personaChanged) {
        // Only the groups changed: the persona is not sent.
        result = widget.persona!;
      } else if (widget.persona != null) {
        // Only the fields changed here (tyne-chat/tyne#1268).
        final Response<dynamic> response = await dio.patch<dynamic>(
          '/users/@me/personas/${widget.persona!.id}',
          data: <String, dynamic>{
            for (final _PersonaField field in changed)
              for (final String key in field.keys) key: payload[key],
          },
        );
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          result = PublicPersona.fromJson(data);
        } else if (data is Map) {
          result = PublicPersona.fromJson(Map<String, dynamic>.from(data));
        } else {
          result = widget.persona!.copyWith(
            name: name,
            avatarHash: _avatarHash,
            bannerHash: _bannerHash,
            color: _color,
            avatarColor: _avatarColor,
            aliases: aliases,
            pronouns: pronouns,
            bio: bio,
            autoTagDisabled: _autoTagDisabled,
            visibility: _visibility,
            mentionableBy: _mentionableBy,
            personaTags: validTags
                .map(
                  (c) => PersonaTag(
                    prefix: c.prefix.isNotEmpty ? c.prefix : null,
                    suffix: c.suffix.isNotEmpty ? c.suffix : null,
                  ),
                )
                .toList(),
            signatureEmojis: _signatureEmojis,
          );
        }
        final ownUserId = container.read(userSettingsViewModelProvider).userId;
        if (ownUserId.isNotEmpty) {
          container.invalidate(
            publicPersonaProvider((
              userId: ownUserId,
              personaId: widget.persona!.id,
            )),
          );
          if (widget.persona?.bannerHash != null &&
              widget.persona!.bannerHash != _bannerHash) {
            final oldBannerUrl = FluxerMediaUrl.userBanner(
              userId: ownUserId,
              hash: widget.persona!.bannerHash,
            );
            if (oldBannerUrl != null) {
              unawaited(CachedNetworkImage.evictFromCache(oldBannerUrl));
            }
          }
          if (widget.persona?.avatarHash != null &&
              widget.persona!.avatarHash != _avatarHash) {
            final oldAvatarUrl = FluxerMediaUrl.userAvatar(
              userId: ownUserId,
              hash: widget.persona!.avatarHash,
            );
            if (oldAvatarUrl != null) {
              unawaited(CachedNetworkImage.evictFromCache(oldAvatarUrl));
            }
          }
        }
      } else {
        final Response<dynamic> response = await dio.post<dynamic>(
          '/users/@me/personas',
          data: payload,
        );
        final dynamic data = response.data;
        if (data is Map<String, dynamic>) {
          result = PublicPersona.fromJson(data);
        } else if (data is Map) {
          result = PublicPersona.fromJson(Map<String, dynamic>.from(data));
        } else {
          result = PublicPersona(
            id: '',
            name: name,
            avatarHash: _avatarHash,
            bannerHash: _bannerHash,
            color: _color,
            aliases: aliases,
            pronouns: pronouns,
            bio: bio,
            autoTagDisabled: _autoTagDisabled,
            visibility: _visibility,
            mentionableBy: _mentionableBy,
            personaTags: validTags
                .map(
                  (c) => PersonaTag(
                    prefix: c.prefix.isNotEmpty ? c.prefix : null,
                    suffix: c.suffix.isNotEmpty ? c.suffix : null,
                  ),
                )
                .toList(),
            signatureEmojis: _signatureEmojis,
          );
        }
      }

      // Fork: the persona's groups (tyne-chat/tyne#829), in one request. When
      // they fail, the toast says so instead of the success one. With only
      // the groups changed the editor stays open, so Save can try again; a
      // new persona exists by now, so its editor closes either way.
      final bool groupsSaved = !mounted || await _saveGroups(result.id);
      if (!groupsSaved && widget.persona != null && !personaChanged) {
        return;
      }
      _finishDraft();
      if (mounted && groupsSaved) {
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: widget.persona != null
                    ? l10n.fork.personaUpdatedToast
                    : l10n.fork.personaCreatedToast,
                variant: FluxerToastVariant.success,
              ),
            );
      }

      if (mounted) {
        _initialName = _nameController.text.trim();
        _initialAliases = _aliases;
        _initialPronouns = _pronounsController.text.trim();
        _initialBio = _bioController.text.trim();
        _initialTags = validTags
            .map((c) => (prefix: c.prefix, suffix: c.suffix))
            .toList();
        if (_initialTags.isEmpty) {
          _initialTags = [(prefix: '', suffix: '')];
        }
        _initialAvatarHash = _avatarHash;
        _initialBannerHash = _bannerHash;
        _initialColor = _color;
        _initialVisibility = _visibility;
        _initialMentionableBy = _mentionableBy;
        _initialAutoTagDisabled = _autoTagDisabled;

        if (personaChanged) {
          ref
              .read(myPersonasProvider.notifier)
              .upsertPersona(result.toPersona());
          unawaited(ref.read(myPersonasProvider.notifier).reloadSilently());
        }
        widget.canDismissNotifier.value = true;
        Navigator.of(context, rootNavigator: true).pop(result);
      }
    } on Object catch (err, st) {
      talker.error('[EditPersonaSheet] Save failed: $err', err, st);
      final String errorMessage = userFacingErrorMessage(err, err.toString());
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: widget.persona != null
                    ? l10n.fork.personaUpdateFailedToast(errorMessage)
                    : l10n.fork.personaCreateFailedToast(errorMessage),
                variant: FluxerToastVariant.danger,
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDeletePersona() async {
    final persona = widget.persona;
    if (persona == null) {
      return;
    }
    final l10n = FluxerLocalizations.of(context);
    final colors = context.colors;

    final bool? confirmed = await FluxerModal.show<bool>(
      context,
      title: l10n.fork.personaDeleteTitle,
      description: l10n.fork.personaDeleteMessage(persona.name),
      centered: true,
      actionsBuilder: (pop) => [
        TextButton(onPressed: () => pop(false), child: Text(l10n.cancel)),
        TextButton(
          onPressed: () => pop(true),
          child: Text(
            l10n.fork.personaDeleteConfirm,
            style: TextStyle(color: colors.textDanger),
          ),
        ),
      ],
      builder: (_, _) => const SizedBox.shrink(),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _isSaving = true);
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    try {
      final Dio dio = ref.read(fluxerDioProvider);
      await dio.delete<dynamic>('/users/@me/personas/${persona.id}');
      final Persona? deleted = container
          .read(myPersonasProvider)
          .asData
          ?.value
          .where((Persona p) => p.id == persona.id)
          .firstOrNull;
      container.read(myPersonasProvider.notifier).removePersona(persona.id);
      // Into the settings page's deleted list, if it is showing under this
      // sheet.
      if (deleted != null) {
        container.read(deletedPersonasProvider.notifier).personasDeleted(
          <Persona>[deleted],
        );
      }

      final active = container.read(activePersonaProvider);
      if (active.activePersonaId == persona.id) {
        await container.read(activePersonaProvider.notifier).unlatch();
      }

      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.fork.personaDeletedToast,
                variant: FluxerToastVariant.success,
              ),
            );
        widget.canDismissNotifier.value = true;
        Navigator.of(context, rootNavigator: true).pop();
      }
      _finishDraft();
    } on Object catch (err, st) {
      talker.error(
        '[EditPersonaSheet] Failed to delete persona: $err',
        err,
        st,
      );
      final String errorMessage = userFacingErrorMessage(err, err.toString());
      if (mounted) {
        ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: errorMessage,
                variant: FluxerToastVariant.danger,
              ),
            );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// "Allow mentions by" (tyne-chat/tyne#652): who gets the persona in mention
  /// and search suggestions. While nothing is picked it shows, and follows,
  /// what the visibility implies; Follow Visibility drops a pick.
  List<Widget> _buildMentionableBy(BuildContext context) {
    final l10n = FluxerLocalizations.of(context);
    final colors = context.colors;
    final textStyles = context.textStyles;
    final layout = context.layout;
    final String effective = effectiveMentionableBy(
      _mentionableBy,
      _visibility,
    );
    final String description = switch (effective) {
      PersonaMentionableBy.self =>
        l10n.fork.personaMentionableBySelfDescription,
      PersonaMentionableBy.nobody =>
        l10n.fork.personaMentionableByNobodyDescription,
      _ => l10n.fork.personaMentionableByEveryoneDescription,
    };
    return <Widget>[
      Text(
        l10n.fork.personaMentionableByLabel,
        style: textStyles.label.copyWith(color: colors.textPrimary),
      ),
      SizedBox(height: layout.s2),
      FluxerRadioGroup<String>(
        value: effective,
        items: [
          FluxerRadioItem(
            value: PersonaMentionableBy.everyone,
            label: l10n.fork.personaMentionableByEveryone,
          ),
          FluxerRadioItem(
            value: PersonaMentionableBy.self,
            label: l10n.fork.personaMentionableBySelf,
          ),
          FluxerRadioItem(
            value: PersonaMentionableBy.nobody,
            label: l10n.fork.personaMentionableByNobody,
          ),
        ],
        onChanged: (val) {
          if (!_isSaving) {
            setState(() => _mentionableBy = val);
            _onFieldChanged();
          }
        },
      ),
      SizedBox(height: layout.s1),
      Text(
        _mentionableBy == null
            ? '$description ${l10n.fork.personaMentionableByFollows}'
            : description,
        style: textStyles.bodySmall.copyWith(color: colors.textSecondary),
      ),
      if (_mentionableBy != null) ...[
        SizedBox(height: layout.s2),
        FluxerButton.ghost(
          label: l10n.fork.personaMentionableByFollowVisibility,
          size: FluxerButtonSize.small,
          fitContent: true,
          onPressed: _isSaving
              ? null
              : () {
                  setState(() => _mentionableBy = null);
                  _onFieldChanged();
                },
        ),
      ],
      SizedBox(height: layout.s3),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final layout = context.layout;
    final colors = context.colors;
    final textStyles = context.textStyles;
    final l10n = FluxerLocalizations.of(context);
    final isEditing = widget.persona != null;
    // The groups changing elsewhere can make the form's group edits change
    // nothing any more, or something again: the sheet's dismissal follows.
    ref.listen(personaGroupsProvider, (_, _) => _onFieldChanged());

    final currentUserSettings = ref.watch(userSettingsViewModelProvider);
    final bool hasCustomAvatar =
        _avatarHash != null && _avatarHash!.trim().isNotEmpty;
    final int effectiveDefaultColor;
    if (hasCustomAvatar) {
      effectiveDefaultColor = (_avatarColor != null && _avatarColor != 0)
          ? _avatarColor!
          : _kDefaultProfileAccentColor;
    } else {
      if (currentUserSettings.avatarColor != null &&
          currentUserSettings.avatarColor != 0) {
        effectiveDefaultColor = currentUserSettings.avatarColor!;
      } else if (currentUserSettings.accentColor != null &&
          currentUserSettings.accentColor != 0) {
        effectiveDefaultColor = currentUserSettings.accentColor!;
      } else {
        effectiveDefaultColor = _kDefaultProfileAccentColor;
      }
    }

    final String? rootAvatarUrl = currentUserSettings.avatar != null
        ? FluxerMediaUrl.userAvatar(
            userId: currentUserSettings.userId,
            hash: currentUserSettings.avatar,
            animated: true,
          )
        : null;
    final String? customAvatarUrl = personaAvatarUrl(
      ownerUserId: currentUserSettings.userId,
      hash: _avatarHash,
    );
    final String? effectiveAvatarUrl = hasCustomAvatar
        ? customAvatarUrl
        : rootAvatarUrl;
    final String? effectiveBannerUrl = personaBannerUrl(
      ownerUserId: currentUserSettings.userId,
      hash: _bannerHash,
    );
    final bool isColorDefault = _color == null || _color == 0;
    final PublicPersona? copyOf = widget.copyOf;

    final Widget form = ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(
        layout.s4,
        0,
        layout.s4,
        // A copy's bar sits below the list, not over it.
        copyOf != null
            ? kSettingsScrollBottomPadding
            : kSettingsScrollBottomPadding + kSettingsSaveBarScrollExtra,
      ),
      children: [
        // Live Profile Card Preview
        Container(
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            borderRadius: layout.radiusLg,
            border: Border.all(
              color: _color != null && _color != 0
                  ? Color(_color! | 0xFF000000)
                  : Color(effectiveDefaultColor | 0xFF000000),
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth;
              // Aspect ratio 2.1 matches the mobile profile sheet (e.g. ~390 / 184)
              final bannerHeight = cardWidth / 2.1;
              const avatarRadius = 36.0;
              const avatarBorderWidth = 4.0;
              const avatarTotalRadius = avatarRadius + avatarBorderWidth;
              final avatarTop = bannerHeight - avatarTotalRadius;
              final stackHeight = bannerHeight + avatarTotalRadius;

              return SizedBox(
                height: stackHeight + layout.s3,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Banner (tappable)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: bannerHeight,
                      child: GestureDetector(
                        onTap: _isSaving ? null : _pickBanner,
                        behavior: HitTestBehavior.opaque,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_pendingBanner != null)
                              Image.memory(_pendingBanner!, fit: BoxFit.cover)
                            else
                              UserProfileBanner(
                                key: ValueKey(
                                  '$_bannerHash-$_color-$effectiveDefaultColor',
                                ),
                                bannerUrl: effectiveBannerUrl,
                                bannerColor: _color != null && _color != 0
                                    ? Color(_color! | 0xFF000000)
                                    : Color(effectiveDefaultColor | 0xFF000000),
                                height: bannerHeight,
                              ),
                            if (_isSaving && _pendingBanner != null)
                              const Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.black45,
                                  ),
                                  child: Center(
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: FluxerLoadingSpinner(),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    // Avatar (tappable)
                    Positioned(
                      left: layout.s4,
                      top: avatarTop,
                      child: GestureDetector(
                        onTap: _isSaving ? null : _pickAvatar,
                        behavior: HitTestBehavior.opaque,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.backgroundSecondary,
                              width: avatarBorderWidth,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircleAvatar(
                                radius: avatarRadius,
                                backgroundColor: colors.backgroundPrimary,
                                backgroundImage: _pendingAvatar != null
                                    ? MemoryImage(_pendingAvatar!)
                                    : effectiveAvatarUrl != null &&
                                          effectiveAvatarUrl.isNotEmpty
                                    ? NetworkImage(effectiveAvatarUrl)
                                    : null,
                                child:
                                    _pendingAvatar == null &&
                                        (effectiveAvatarUrl == null ||
                                            effectiveAvatarUrl.isEmpty)
                                    ? Icon(
                                        PhosphorIconsFill.user,
                                        size: 36,
                                        color: colors.textPrimaryMuted,
                                      )
                                    : null,
                              ),
                              if (_isSaving && _pendingAvatar != null)
                                const Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.black45,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: FluxerLoadingSpinner(),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // A copy looks like the persona it came from: this badge,
                    // over the banner's corner, says which one is being edited.
                    if (widget.copyOf != null)
                      PositionedDirectional(
                        top: layout.s2,
                        start: layout.s2,
                        child: PersonaCopyBadge(
                          label: l10n.fork.personaCopyBadge,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(height: layout.s3),

        // Avatar Actions
        Row(
          children: [
            FluxerButton.secondary(
              label: _avatarHash != null || _pendingAvatar != null
                  ? l10n.fork.personaChangeAvatar
                  : l10n.fork.personaUploadAvatar,
              icon: PhosphorIconsFill.uploadSimple,
              size: FluxerButtonSize.small,
              fitContent: true,
              onPressed: _isSaving ? null : _pickAvatar,
            ),
            if (_avatarHash != null || _pendingAvatar != null) ...[
              SizedBox(width: layout.s2),
              FluxerButton.ghost(
                label: l10n.fork.personaRemoveAvatar,
                icon: PhosphorIconsFill.trash,
                size: FluxerButtonSize.small,
                fitContent: true,
                onPressed: _isSaving
                    ? null
                    : () {
                        final avatarHash = _avatarHash;
                        if (avatarHash != null) {
                          final ownUserId = ref
                              .read(userSettingsViewModelProvider)
                              .userId;
                          if (ownUserId.isNotEmpty) {
                            final oldUrl = FluxerMediaUrl.userAvatar(
                              userId: ownUserId,
                              hash: avatarHash,
                            );
                            if (oldUrl != null) {
                              unawaited(
                                CachedNetworkImage.evictFromCache(oldUrl),
                              );
                            }
                          }
                        }
                        setState(() {
                          _avatarHash = null;
                          _avatarColor = null;
                          _pendingAvatar = null;
                        });
                        _onFieldChanged();
                      },
              ),
            ],
          ],
        ),
        SizedBox(height: layout.s2),

        // Banner Actions
        Row(
          children: [
            FluxerButton.secondary(
              label: l10n.changeBanner,
              icon: PhosphorIconsFill.image,
              size: FluxerButtonSize.small,
              fitContent: true,
              onPressed: _isSaving ? null : _pickBanner,
            ),
            if (_bannerHash != null || _pendingBanner != null) ...[
              SizedBox(width: layout.s2),
              FluxerButton.ghost(
                label: l10n.removeBanner,
                icon: PhosphorIconsFill.trash,
                size: FluxerButtonSize.small,
                fitContent: true,
                onPressed: _isSaving
                    ? null
                    : () {
                        final bannerHash = _bannerHash;
                        if (bannerHash != null) {
                          final ownUserId = ref
                              .read(userSettingsViewModelProvider)
                              .userId;
                          if (ownUserId.isNotEmpty) {
                            final oldUrl = FluxerMediaUrl.userBanner(
                              userId: ownUserId,
                              hash: bannerHash,
                            );
                            if (oldUrl != null) {
                              unawaited(
                                CachedNetworkImage.evictFromCache(oldUrl),
                              );
                            }
                          }
                        }
                        setState(() {
                          _bannerHash = null;
                          _pendingBanner = null;
                        });
                        _onFieldChanged();
                      },
              ),
            ],
          ],
        ),
        SizedBox(height: layout.s4),

        // Accent Color
        FluxerColorPickerField(
          label: l10n.accentColorLabel,
          description: l10n.accentColorDescription,
          value: isColorDefault ? effectiveDefaultColor : _color!,
          defaultValue: effectiveDefaultColor,
          isDefaultValue: isColorDefault,
          disabled: _isSaving,
          onReset: () {
            setState(() => _color = null);
            _onFieldChanged();
          },
          onChanged: (newColor) {
            setState(() => _color = newColor);
            _onFieldChanged();
          },
        ),
        SizedBox(height: layout.s4),

        // Display Name
        FluxerInput(
          controller: _nameController,
          label: l10n.fork.personaDisplayNameLabel,
          hint: l10n.fork.personaDisplayNameHint,
          maxLength: 100,
          enabled: !_isSaving,
          autofocus: !isEditing,
        ),
        SizedBox(height: layout.s3),

        // Aliases: only for finding the persona, never shown
        // (tyne-chat/tyne#707). One row each, as the tag pairs below.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.fork.personaAliasesLabel,
                style: textStyles.label.copyWith(color: colors.textPrimary),
              ),
            ),
            SizedBox(width: layout.s2),
            FluxerButton.secondary(
              label: l10n.fork.personaAddAlias(
                _aliasControllers.length,
                kPersonaAliasesMax,
              ),
              icon: PhosphorIconsBold.plus,
              size: FluxerButtonSize.small,
              fitContent: true,
              onPressed:
                  (_isSaving || _aliasControllers.length >= kPersonaAliasesMax)
                  ? null
                  : _addAlias,
            ),
          ],
        ),
        SizedBox(height: layout.s1),
        Text(
          l10n.fork.personaAliasesHelp,
          style: textStyles.bodySmall.copyWith(color: colors.textSecondary),
        ),
        SizedBox(height: layout.s2),
        for (int i = 0; i < _aliasControllers.length; i++) ...[
          // Keyed by its controller, so removing a row above keeps the focus
          // and the keyboard where they are.
          Padding(
            key: ObjectKey(_aliasControllers[i]),
            padding: EdgeInsets.only(bottom: layout.s2),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: l10n.fork.personaAliasLabel,
                    textField: true,
                    child: FluxerInput(
                      key: ValueKey<String>('persona-alias-$i'),
                      controller: _aliasControllers[i],
                      maxLength: kPersonaAliasMaxLength,
                      enabled: !_isSaving,
                    ),
                  ),
                ),
                if (_aliasControllers.length > 1) ...[
                  SizedBox(width: layout.s2),
                  FluxerButton.dangerSecondary(
                    size: FluxerButtonSize.small,
                    isSquare: true,
                    icon: PhosphorIconsBold.trash,
                    semanticLabel: l10n.fork.personaRemoveAlias,
                    onPressed: _isSaving ? null : () => _removeAlias(i),
                  ),
                ],
              ],
            ),
          ),
        ],
        SizedBox(height: layout.s1),

        // Pronouns
        FluxerInput(
          controller: _pronounsController,
          label: l10n.fork.personaPronounsLabel,
          hint: l10n.fork.personaPronounsHint,
          maxLength: 100,
          enabled: !_isSaving,
        ),
        SizedBox(height: layout.s3),

        // Persona Tags
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.fork.personaTagsLabel,
              style: textStyles.label.copyWith(color: colors.textPrimary),
            ),
            FluxerButton.secondary(
              label: l10n.fork.personaAddTagPair(_tagControllers.length),
              icon: PhosphorIconsBold.plus,
              size: FluxerButtonSize.small,
              fitContent: true,
              onPressed: (_isSaving || _tagControllers.length >= 5)
                  ? null
                  : _addTagPair,
            ),
          ],
        ),
        SizedBox(height: layout.s2),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.fork.personaTagPrefixLabel,
                style: textStyles.label.copyWith(color: colors.textSecondary),
              ),
            ),
            const SizedBox(width: 32),
            Expanded(
              child: Text(
                l10n.fork.personaTagSuffixLabel,
                style: textStyles.label.copyWith(color: colors.textSecondary),
              ),
            ),
            if (_tagControllers.length > 1) const SizedBox(width: 44),
          ],
        ),
        SizedBox(height: layout.s1),
        for (int i = 0; i < _tagControllers.length; i++) ...[
          Padding(
            padding: EdgeInsets.only(bottom: layout.s2),
            child: Row(
              children: [
                Expanded(
                  child: FluxerInput(
                    controller: _tagControllers[i].prefixController,
                    hint: '[',
                    maxLength: 32,
                    enabled: !_isSaving,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: layout.s2),
                  child: Text(
                    l10n.fork.personaTagExampleText,
                    style: textStyles.bodySmall.copyWith(
                      color: colors.textPrimaryMuted,
                    ),
                  ),
                ),
                Expanded(
                  child: FluxerInput(
                    controller: _tagControllers[i].suffixController,
                    hint: ']',
                    maxLength: 32,
                    enabled: !_isSaving,
                  ),
                ),
                if (_tagControllers.length > 1) ...[
                  SizedBox(width: layout.s2),
                  FluxerButton.dangerSecondary(
                    size: FluxerButtonSize.small,
                    isSquare: true,
                    icon: PhosphorIconsBold.trash,
                    semanticLabel: l10n.fork.personaRemoveTagPair,
                    onPressed: _isSaving ? null : () => _removeTagPair(i),
                  ),
                ],
              ],
            ),
          ),
        ],
        FluxerSettingsSwitchItem(
          label: l10n.fork.personaAutoTagDisabledLabel,
          description: l10n.fork.personaAutoTagDisabledDescription,
          value: _autoTagDisabled,
          enabled: !_isSaving,
          onChanged: (bool value) {
            setState(() => _autoTagDisabled = value);
            _onFieldChanged();
          },
        ),
        SizedBox(height: layout.s3),

        // Signature Emojis
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.fork.personaSignatureEmojisLabel,
              style: textStyles.label.copyWith(color: colors.textPrimary),
            ),
            FluxerButton.secondary(
              label: _signatureEmojis.isEmpty
                  ? l10n.fork.personaAddSignatureEmoji
                  : '${l10n.fork.personaAddSignatureEmoji} (${_signatureEmojis.length})',
              icon: PhosphorIconsBold.plus,
              size: FluxerButtonSize.small,
              fitContent: true,
              onPressed: _isSaving ? null : _addSignatureEmoji,
            ),
          ],
        ),
        SizedBox(height: layout.s1),
        Text(
          l10n.fork.personaSignatureEmojisDescription,
          style: textStyles.bodySmall.copyWith(
            color: colors.textSecondary,
            fontSize: 12,
          ),
        ),
        if (_signatureEmojis.isNotEmpty) ...[
          SizedBox(height: layout.s2),
          Wrap(
            spacing: layout.s2,
            runSpacing: layout.s2,
            children: [
              for (int i = 0; i < _signatureEmojis.length; i++) ...[
                Builder(
                  builder: (context) {
                    final sig = _signatureEmojis[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (sig.isCustom)
                            CachedEmojiImage(
                              emojiId: sig.id!,
                              animated: sig.animated ?? false,
                              size: 20,
                              requestSize: kCustomEmojiFetchSize,
                            )
                          else
                            UnicodeEmojiWidget(emoji: sig.name, size: 20),
                          if (sig.isCustom) ...[
                            const SizedBox(width: 4),
                            Text(
                              ':${sig.name}:',
                              style: textStyles.bodySmall.copyWith(
                                color: colors.textPrimary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const SizedBox(width: 6),
                          Semantics(
                            label: l10n.fork.personaRemoveSignatureEmoji,
                            button: true,
                            child: FluxerGestureDetector(
                              onTap: _isSaving
                                  ? null
                                  : () => _removeSignatureEmoji(i),
                              child: PhosphorIcon(
                                PhosphorIconsBold.x,
                                size: 14,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ],
        SizedBox(height: layout.s3),

        // Visibility Radio Selector
        Text(
          l10n.fork.personaVisibilityLabel,
          style: textStyles.label.copyWith(color: colors.textPrimary),
        ),
        SizedBox(height: layout.s2),
        FluxerRadioGroup<String>(
          value: _visibility,
          items: [
            FluxerRadioItem(
              value: 'unlisted',
              label: l10n.fork.personaVisibilityUnlisted,
            ),
            FluxerRadioItem(
              value: 'public',
              label: l10n.fork.personaVisibilityPublic,
            ),
            FluxerRadioItem(
              value: 'private',
              label: l10n.fork.personaVisibilityPrivate,
            ),
          ],
          onChanged: (val) {
            if (!_isSaving) {
              setState(() => _visibility = val);
              _onFieldChanged();
            }
          },
        ),
        SizedBox(height: layout.s3),
        ..._buildMentionableBy(context),

        // About Me
        FluxerInput.multiline(
          controller: _bioController,
          textCapitalization: TextCapitalization.sentences,
          label: l10n.aboutMeLabel,
          hint: l10n.fork.personaBioHint,
          maxLines: 8,
          maxLength: 4096,
          showCounter: true,
          enabled: !_isSaving,
        ),
        SizedBox(height: layout.s3),

        // Groups (tyne-chat/tyne#829)
        PersonaGroupsField(
          chosenIds: _chosenGroupIds(ref.watch(personaGroupsProvider)),
          enabled: !_isSaving,
          onAdd: _addToGroup,
          onRemove: _removeFromGroup,
        ),
        if (isEditing) ...[
          SizedBox(height: layout.s4),
          FluxerButton.secondary(
            label: l10n.fork.personaDuplicateButton,
            icon: PhosphorIconsFill.copy,
            onPressed: _isSaving || _hasChanges
                ? null
                : () => unawaited(_duplicate()),
          ),
          SizedBox(height: layout.s2),
          FluxerButton.dangerPrimary(
            label: l10n.fork.personaDeleteTitle,
            icon: PhosphorIconsFill.trash,
            onPressed: _isSaving ? null : _confirmDeletePersona,
          ),
        ],
        SizedBox(height: layout.s2),
      ],
    );

    final String? restoredNotice = _restoredNoticeText(context);
    // The copy's bar is always up, so it takes its own space below the list:
    // over it, it would cover the field being typed in.
    if (copyOf != null) {
      return Column(
        children: [
          Expanded(child: form),
          PersonaCopyBar(
            label: restoredNotice ?? l10n.fork.personaCopyOf(copyOf.name),
            isSaving: _isSaving,
            onCancel: () => unawaited(_cancelCopy()),
            onCreate: _save,
          ),
        ],
      );
    }
    return FluxerSettingsSheet(
      hasUnsavedChanges: _hasChanges,
      isSaving: _isSaving,
      onReset: _reset,
      onSave: _save,
      saveBarLabel: restoredNotice,
      child: form,
    );
  }
}

/// A persona field as the editor saves it, with the keys it is sent under:
/// the avatar goes with its colour, the tags as one list (tyne-chat/tyne#1268).
enum _PersonaField {
  name(['name']),
  aliases(['aliases']),
  pronouns(['pronouns']),
  bio(['bio']),
  avatar(['avatar_hash', 'avatar_color']),
  banner(['banner_hash']),
  color(['color']),
  visibility(['visibility']),
  mentionableBy(['mentionable_by']),
  autoTagDisabled(['auto_tag_disabled']),
  tags(['persona_tags']),
  signatureEmojis(['signature_emojis']);

  const _PersonaField(this.keys);

  final List<String> keys;
}
