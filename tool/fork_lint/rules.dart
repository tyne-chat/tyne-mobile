// Fork: single source of truth for mobile custom linter and rule metadata
// (tyne-chat/tyne#955).

const List<String> kAllMobileLinters = <String>[
  'string',
  'async-ref',
  'safety',
];

const Set<String> kAllStringRules = <String>{'string-lint'};
const Set<String> kAllAsyncRefRules = <String>{'async-ref'};
const Set<String> kAllSafetyRules = <String>{
  'dispose-ref',
  'unmounted-listener',
  'chat-layout',
  'build-network',
  'keepalive-reset',
  'reduced-motion-animated-size',
  'notifier-rebuild-mounted',
  'unbounded-parallel-io',
  'state-and-notifier-dispose',
  'unhandled-async-ondispose',
  'drift-table-migration-fork-schema',
  'sdk-shallow-tojson-roundtrip',
  'gateway-parse-skips-and-isolate',
  'dead-synced-prefs-proto',
  'synced-field-adapter-wholesale',
  'message-row-modal-host',
  'persona-and-markdown-hygiene',
  'upstream-branding',
  'upstream-brand-string',
  'fork-test-sleep',
  'single-slot-registry',
  'real-time-stopwatch',
  'emoji-glyph-tap',
  'db-read-then-write',
};

/// The safety rules that run on fork test files ([isForkTestFile]).
const Set<String> kForkTestSafetyRules = <String>{
  'fork-test-sleep',
  'emoji-glyph-tap',
};

/// Fork-owned test files (`*_fork_test.dart`, `fork_*_test.dart` under
/// `test/`): linted for `fork-test-sleep` (tyne-chat/tyne#1019) and
/// `emoji-glyph-tap` (tyne-chat/tyne#1202) only.
bool isForkTestFile(String file) {
  if (!file.startsWith('test/') || !file.endsWith('_test.dart')) {
    return false;
  }
  final String name = file.substring(file.lastIndexOf('/') + 1);
  return name.endsWith('_fork_test.dart') || name.startsWith('fork_');
}

const Map<String, Set<String>> kRulesByLinter = <String, Set<String>>{
  'string': kAllStringRules,
  'async-ref': kAllAsyncRefRules,
  'safety': kAllSafetyRules,
};

const Set<String> kValidReviewedLinters = <String>{
  'string',
  'async-ref',
  'safety',
};

const Set<String> kMultiRuleLinters = <String>{'safety'};

final Map<String, String> kRuleOwner = <String, String>{
  for (final MapEntry<String, Set<String>> entry in kRulesByLinter.entries)
    for (final String rule in entry.value) rule: entry.key,
};
