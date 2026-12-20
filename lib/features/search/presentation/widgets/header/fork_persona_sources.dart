// Persona suggestions for `from:` and `mentions:` in the header search field
// of the wide layout (tyne#46). A personas section follows the accounts
// section. A picked persona is inserted like an account, with its search id
// (`persona:<id>`) as the id the field remembers for its name.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/features/chat/data/channel_persona_mention_cache.dart';
import 'package:fluxer_app/features/chat/data/persona_search_ids.dart';
import 'package:fluxer_app/features/search/domain/suggestion_section.dart';
import 'package:fluxer_app/features/search/presentation/widgets/header/host.dart';
import 'package:fluxer_app/features/search/presentation/widgets/header/suggestions/entry.dart';
import 'package:fluxer_app/features/search/utils/privacy.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

/// The personas section of the header field's suggestions: a header, then one
/// entry per persona, inserted under [filterKey]. Empty when there are no
/// personas. In streamer mode the names are shortened as the accounts' are.
List<HeaderSearchSuggestion> personaSuggestionEntries(
  List<PersonaSearchSuggestion> personas, {
  required String title,
  required String filterKey,
  bool hidePersonalInformation = false,
}) {
  if (personas.isEmpty) {
    return const <HeaderSearchSuggestion>[];
  }
  String safe(String value) =>
      hidePersonalInformation ? truncateNameForStreamerMode(value) : value;
  return <HeaderSearchSuggestion>[
    HeaderSearchSuggestion.header(
      section: SearchSuggestionSection.users,
      label: title,
      icon: PhosphorIconsFill.magnifyingGlass,
    ),
    for (final PersonaSearchSuggestion persona in personas)
      HeaderSearchSuggestion(
        section: SearchSuggestionSection.users,
        label: safe(persona.name),
        subtitle: safe(persona.ownerTag),
        userId: persona.searchId,
        avatarImageUrl: persona.avatarUrl,
        avatarColor: persona.avatarColor,
        value: safe(persona.name),
        filterKey: filterKey,
      ),
  ];
}

/// Loads the personas for the value typed after `from:` or `mentions:`; the
/// header's sources hand it every such value they search accounts for.
class ForkHeaderPersonaSources {
  ForkHeaderPersonaSources(this._ref, this._host, {required this.onChanged});

  static const Duration _debounce = Duration(milliseconds: 300);

  final WidgetRef _ref;
  final HeaderSearchFieldHost _host;

  /// Runs once the personas for the latest value have arrived.
  final void Function() onChanged;

  Timer? _timer;
  String? _key;
  String _query = '';
  List<PersonaSearchSuggestion> _personas = const <PersonaSearchSuggestion>[];

  /// Called for each value the header searches accounts for. A value already
  /// loaded or waiting is not asked for again; the channel's persona cache
  /// shares the rest.
  void schedule(String query) {
    final String trimmed = query.trim();
    final String key = '${_host.channelId}|$trimmed';
    if (key == _key) {
      return;
    }
    _key = key;
    _timer?.cancel();
    _query = trimmed;
    _personas = const <PersonaSearchSuggestion>[];
    if (trimmed.isEmpty) {
      return;
    }
    _timer = Timer(_debounce, () => unawaited(_load(trimmed, key)));
  }

  Future<void> _load(String query, String key) async {
    final List<PersonaSearchSuggestion> personas =
        await fetchPersonaSearchSuggestions(
          cache: _ref.read(channelPersonaMentionCacheProvider),
          dio: _ref.read(fluxerDioProvider),
          channelId: _host.channelId,
          guildId: _host.guildId,
          query: query,
        );
    if (!_host.mounted || key != _key) {
      return;
    }
    _personas = personas;
    onChanged();
  }

  /// The personas section that follows the accounts section.
  List<HeaderSearchSuggestion> section({
    required String title,
    required String filterKey,
    required bool hidePersonalInformation,
  }) => personaSuggestionEntries(
    _query.isEmpty ? const <PersonaSearchSuggestion>[] : _personas,
    title: title,
    filterKey: filterKey,
    hidePersonalInformation: hidePersonalInformation,
  );

  void dispose() => _timer?.cancel();
}
