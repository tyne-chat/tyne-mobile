// Persona suggestions for `from:` and `mentions:` on the search page
// (tyne#46). They follow the account suggestions; picking one adds a search
// token whose value is the persona's search id (`persona:<id>`).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/features/chat/data/channel_persona_mention_cache.dart';
import 'package:fluxer_app/features/chat/data/persona_search_ids.dart';
import 'package:fluxer_app/features/search/domain/active_filter.dart';
import 'package:fluxer_app/features/search/domain/token.dart';
import 'package:fluxer_app/features/search/domain/token_kind.dart';
import 'package:fluxer_app/features/search/presentation/widgets/mobile/suggestions/row.dart';
import 'package:fluxer_app/features/search/presentation/widgets/mobile/suggestions/section_header.dart';
import 'package:fluxer_app/features/search/utils/privacy.dart';
import 'package:fluxer_app/features/settings/providers/preferences/streamer_mode_provider.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';

/// The search token a picked persona becomes.
SearchToken personaSearchToken(
  SearchTokenKind kind,
  PersonaSearchSuggestion persona,
) => SearchToken(kind: kind, value: persona.searchId, label: persona.name);

/// What the suggestions panel shows after its rows: the personas section for
/// `from:` and `mentions:`, nothing for the other filters.
List<Widget> forkPersonaSuggestions({
  required SearchActiveFilter filter,
  required String channelId,
  required String? guildId,
  required ValueChanged<SearchToken> onPick,
}) => <Widget>[
  if (filter.kind == SearchTokenKind.from ||
      filter.kind == SearchTokenKind.mentions)
    ChannelSearchPersonaSuggestions(
      channelId: channelId,
      guildId: guildId,
      kind: filter.kind,
      query: filter.query,
      onPick: onPick,
    ),
];

/// The value a persona token's chip shows: the name it was picked with,
/// shortened in streamer mode as the chip shortens an account's name.
String forkPersonaTokenLabel(WidgetRef ref, SearchToken token) {
  final String name = token.label ?? '';
  final bool hidePersonalInformation = ref.watch(
    streamerModeProvider.select(
      (StreamerModeState state) => state.shouldHidePersonalInformation,
    ),
  );
  return hidePersonalInformation ? truncateNameForStreamerMode(name) : name;
}

class ChannelSearchPersonaSuggestions extends ConsumerStatefulWidget {
  const ChannelSearchPersonaSuggestions({
    required this.channelId,
    required this.guildId,
    required this.kind,
    required this.query,
    required this.onPick,
    super.key,
  });

  final String channelId;
  final String? guildId;
  final SearchTokenKind kind;

  /// The value typed after `from:` or `mentions:` so far.
  final String query;
  final ValueChanged<SearchToken> onPick;

  @override
  ConsumerState<ChannelSearchPersonaSuggestions> createState() =>
      _ChannelSearchPersonaSuggestionsState();
}

class _ChannelSearchPersonaSuggestionsState
    extends ConsumerState<ChannelSearchPersonaSuggestions> {
  List<PersonaSearchSuggestion> _personas = const <PersonaSearchSuggestion>[];
  String _loadedQuery = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(ChannelSearchPersonaSuggestions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query ||
        oldWidget.channelId != widget.channelId) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final String query = widget.query.trim();
    final List<PersonaSearchSuggestion> personas =
        await fetchPersonaSearchSuggestions(
          cache: ref.read(channelPersonaMentionCacheProvider),
          dio: ref.read(fluxerDioProvider),
          channelId: widget.channelId,
          guildId: widget.guildId,
          query: query,
        );
    if (!mounted || query != widget.query.trim()) {
      return;
    }
    setState(() {
      _personas = personas;
      _loadedQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_personas.isEmpty || _loadedQuery != widget.query.trim()) {
      return const SizedBox.shrink();
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ChannelSearchSectionHeader(title: l10n.fork.personaSectionTitle),
        for (final PersonaSearchSuggestion persona in _personas)
          ChannelSearchSuggestionRow(
            key: ValueKey<String>('search-persona-${persona.id}'),
            leading: FluxerAvatar.user(
              imageUrl: persona.avatarUrl,
              fallbackText: persona.name,
              avatarColor: persona.avatarColor,
              size: 32,
              showStatus: false,
              userId: persona.ownerUserId,
            ),
            title: persona.name,
            subtitle: persona.ownerTag,
            onTap: () =>
                widget.onPick(personaSearchToken(widget.kind, persona)),
          ),
      ],
    );
  }
}
