// Fork: unit tests for tyne-chat/tyne#983 mobile `safety` roadmap rules.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint/passes/safety_roadmap_rules.dart'
    show safetyNeedsSemanticResolution;

List<String> _lint(
  String source, {
  String file = 'lib/example.dart',
  Set<int>? lines,
  Set<String> rules = kAllSafetyRules,
  Set<int>? forkLines,
  bool allForkLines = false,
}) => lintDartFileSync(
  file,
  source,
  lines,
  linters: const <String>['safety'],
  safetyRules: rules,
  forkLines: forkLines,
  allForkLines: allForkLines,
).problems;

void main() {
  test(
    'reduced-motion-animated-size flags unguarded motion/zero durations and allows disableAnimations bypass',
    () {
      expect(
        _lint(
          '''
class _PanelState extends State<Panel> {
  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: <Widget>[
        AnimatedSize(
          duration: context.motion.panel,
          child: const SizedBox.shrink(),
        ),
        AnimatedSize(
          duration: flag ? context.motion.normal : Duration.zero,
          child: const SizedBox.shrink(),
        ),
        reduced
            ? const SizedBox.shrink()
            : AnimatedSize(
                duration: context.motion.fast,
                child: const SizedBox.shrink(),
              ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          child: const SizedBox.shrink(),
        ),
      ],
    );
  }
}
''',
          rules: const <String>{'reduced-motion-animated-size'},
        ),
        <String>[
          'lib/example.dart:7:9: [reduced-motion-animated-size] `AnimatedSize(duration: context.motion.panel)` evaluates to `Duration.zero` under Reduced Motion and mutates `RenderAnimatedSize` during `performLayout` (use `ForkAnimatedSize` from `lib/shared/widgets/`, or bypass `AnimatedSize` when `disableAnimations` is true; tyne-chat/tyne#944)',
          'lib/example.dart:11:9: [reduced-motion-animated-size] `AnimatedSize(duration: flag ? context.motion.normal : Duration.zero)` evaluates to `Duration.zero` under Reduced Motion and mutates `RenderAnimatedSize` during `performLayout` (use `ForkAnimatedSize` from `lib/shared/widgets/`, or bypass `AnimatedSize` when `disableAnimations` is true; tyne-chat/tyne#944)',
        ],
      );
    },
  );

  test(
    'notifier-rebuild-mounted flags watched Notifier build() relying solely on ref.mounted directly or via helper',
    () {
      expect(
        _lint(
          r'''
@riverpod
class DirectTrapNotifier extends _$DirectTrapNotifier {
  @override
  Future<void> build() async {
    final userId = ref.watch(userIdProvider);
    await fetchBadges(userId);
    if (!ref.mounted) return;
    applyState();
  }
}

@riverpod
class HelperTrapNotifier extends _$HelperTrapNotifier {
  @override
  Future<void> build() async {
    final url = ref.watch(instanceUrlProvider);
    final res = await probe(url);
    _applyIfMounted(res);
  }

  void _applyIfMounted(Object res) {
    if (!ref.mounted) return;
    apply(res);
  }
}

@riverpod
class SafeOnDisposeNotifier extends _$SafeOnDisposeNotifier {
  @override
  Future<void> build() async {
    bool cancelled = false;
    ref.onDispose(() => cancelled = true);
    final userId = ref.watch(userIdProvider);
    await fetchBadges(userId);
    if (cancelled || !ref.mounted) return;
  }
}
''',
          rules: const <String>{'notifier-rebuild-mounted'},
        ),
        <String>[
          'lib/example.dart:7:10: [notifier-rebuild-mounted] `ref.mounted` after `await` in watched Notifier `build()` stays true across rebuilds without a dominating epoch check or cancellation token (tyne-chat/tyne#909, #912)',
          'lib/example.dart:18:5: [notifier-rebuild-mounted] `_applyIfMounted()` after `await` in watched Notifier `build()` gates on `ref.mounted` without `ref.onDispose` cancellation token or epoch check (tyne-chat/tyne#912)',
        ],
      );
    },
  );

  test(
    'unbounded-parallel-io flags Future.wait over per-item HTTP/repository calls while allowing DAOs',
    () {
      expect(
        _lint(
          r'''
Future<void> runBatch(List<String> ids, Dio dio, ChannelRepository channelRepository, MessageDao messageDao) async {
  await Future.wait(ids.map((id) => dio.get('/items/$id')));
  await Future.wait(ids.map((id) => channelRepository.fetchChannel(id)).toList());
  await Future.wait(ids.map((id) => messageDao.getMessages(id)));
}
''',
          rules: const <String>{'unbounded-parallel-io'},
        ),
        <String>[
          'lib/example.dart:2:9: [unbounded-parallel-io] unbounded `Future.wait(...map(...))` over `dio.get()` fires concurrent requests per item (use bounded concurrency or a batch endpoint; tyne-chat/tyne#310, #886)',
          'lib/example.dart:3:9: [unbounded-parallel-io] unbounded `Future.wait(...map(...))` over `channelRepository.fetchChannel()` fires concurrent requests per item (use bounded concurrency or a batch endpoint; tyne-chat/tyne#310, #886)',
        ],
      );
    },
  );

  test(
    r'state-and-notifier-dispose flags undisposed State/ChangeNotifier resources and respects cascades, helpers, and Riverpod _$* classes',
    () {
      expect(
        _lint(
          r'''
class _LeakyState extends State<MyWidget> {
  final TextEditingController _leakedCtrl = TextEditingController();
  final FocusNode _cascadedFocus = FocusNode();
  Timer? _helperTimer;
  ScrollController get _fallbackCtrl => widget.ctrl ?? (_lazy ??= ScrollController());
  ScrollController? _lazy;

  void start(Stream<int> s) {
    _helperTimer = Timer(const Duration(seconds: 1), () {});
    Timer(const Duration(seconds: 2), () {});
    s.listen((_) {});
  }

  void _cleanHelpers() {
    _helperTimer?.cancel();
    _lazy?.dispose();
  }

  @override
  void dispose() {
    _cascadedFocus
      ..removeListener(_noop)
      ..dispose();
    _cleanHelpers();
    super.dispose();
  }
}

class MissingDisposeNotifier extends ChangeNotifier {
  Timer? _timer;
  Future<void> close() async {
    _timer?.cancel();
  }
}

@riverpod
class GuildReadState extends _$GuildReadState {
  StreamSubscription<int>? _sub;
}
''',
          rules: const <String>{'state-and-notifier-dispose'},
        ),
        <String>[
          'lib/example.dart:2:31: [state-and-notifier-dispose] owned `TextEditingController` field `_leakedCtrl` on `_LeakyState` is not unconditionally disposed/cancelled in `dispose()`',
          'lib/example.dart:10:5: [state-and-notifier-dispose] uncaptured `Timer` inside `State` cannot be cancelled on `dispose()`',
          'lib/example.dart:11:5: [state-and-notifier-dispose] uncaptured `Stream.listen` inside `State` cannot be cancelled on `dispose()`',
          'lib/example.dart:29:7: [state-and-notifier-dispose] `ChangeNotifier` subclass `MissingDisposeNotifier` owns disposable resources / custom teardown without overriding `dispose()` and calling `super.dispose()`',
        ],
      );
    },
  );

  test(
    'unhandled-async-ondispose, drift-table-migration-fork-schema, and sdk-shallow-tojson-roundtrip enforce lifecycle/data invariants',
    () {
      expect(
        _lint(
          '''
void registerDb(Ref ref, AppDatabase db) {
  ref.onDispose(db.close);
  ref.onDispose(() async {
    await db.close();
  });
  ref.onDispose(() {
    unawaited(db.close().catchError((_) {}));
  });
}
''',
          rules: const <String>{'unhandled-async-ondispose'},
        ),
        <String>[
          'lib/example.dart:2:17: [unhandled-async-ondispose] `ref.onDispose(db.close)` drops the returned `Future`, leaving async close/teardown errors unhandled in the disposing zone (wrap with `unawaited(...catchError(...))`; tyne-chat/tyne#823)',
          'lib/example.dart:3:17: [unhandled-async-ondispose] `ref.onDispose(() async {await db.close();})` drops the returned `Future`, leaving async close/teardown errors unhandled in the disposing zone (wrap with `unawaited(...catchError(...))`; tyne-chat/tyne#823)',
        ],
      );

      expect(
        _lint(
          '''
Future<void> migrateBad(Migrator m) async {
  await m.alterTable(TableMigration(messages));
}

Future<void> migrateGood(Migrator m) async {
  await ensureForkSchema(this, m);
  await m.alterTable(TableMigration(messages));
}
''',
          file: 'lib/core/database/fluxer_database.dart',
          rules: const <String>{'drift-table-migration-fork-schema'},
        ),
        <String>[
          'lib/core/database/fluxer_database.dart:2:22: [drift-table-migration-fork-schema] `TableMigration(...)` without dominating `await ensureForkSchema(...)` in the migration block drops or fails on fork columns (`lib/core/database/AGENTS.md`)',
        ],
      );

      expect(
        _lint(
          '''
void roundtrip(MessageResponse msg) {
  MessageResponse.fromJson(msg.toJson());
  MessageResponse.fromJson(Map<String, dynamic>.from(msg.toJson()));
  MessageResponse.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
''',
          rules: const <String>{'sdk-shallow-tojson-roundtrip'},
        ),
        <String>[
          'lib/example.dart:2:19: [sdk-shallow-tojson-roundtrip] passing `msg.toJson()` directly into `fromJson(...)` leaves nested SDK models unserialized as Dart objects and throws `TypeError` at runtime (tyne-chat/tyne#193)',
          'lib/example.dart:3:19: [sdk-shallow-tojson-roundtrip] passing `msg.toJson()` directly into `fromJson(...)` leaves nested SDK models unserialized as Dart objects and throws `TypeError` at runtime (tyne-chat/tyne#193)',
        ],
      );
    },
  );

  test(
    'dead-synced-prefs-proto, synced-field-adapter-wholesale, gateway-parse-skips-and-isolate, message-row-modal-host, and persona-and-markdown-hygiene fire on violations and clear on compliant code',
    () {
      expect(
        _lint(
          'syntax = "proto3";\n',
          file: 'lib/core/synced_preferences/proto/preferences.proto',
          rules: const <String>{'dead-synced-prefs-proto'},
          allForkLines: true,
        ),
        <String>[
          'lib/core/synced_preferences/proto/preferences.proto:1:1: [dead-synced-prefs-proto] editing dead `lib/core/synced_preferences/proto/` has no effect (synced preference protos are generated from `fluxer/packages/schema/proto/`; tyne-chat/tyne#822)',
        ],
      );
      expect(
        _lint(
          'syntax = "proto3";\n',
          file: 'lib/core/synced_preferences/proto/preferences.proto',
          rules: const <String>{'dead-synced-prefs-proto'},
        ),
        isEmpty,
      );

      expect(
        _lint(
          '''
class BadSubMessageField extends SyncedFieldAdapter<Foo> {}
class GoodMergedField extends SyncedFieldAdapter<Foo> {
  @override
  Foo? readWireSubMessage(SyncedPreferences p) => p.hasFoo() ? p.foo : null;

  @override
  Foo toProtoMessageForPush(Foo local, {GeneratedMessage? wireSubMessage}) =>
      (wireSubMessage is Foo ? (wireSubMessage.deepCopy()..mergeFromMessage(local)) : local);
}
class GoodScalarField extends SyncedFieldAdapter<int> {
  @override
  int get fieldPushWireType => 0;
}
''',
          file: 'lib/core/synced_preferences/fields/example_field.dart',
          rules: const <String>{'synced-field-adapter-wholesale'},
        ),
        <String>[
          'lib/core/synced_preferences/fields/example_field.dart:1:7: [synced-field-adapter-wholesale] `BadSubMessageField` extends `SyncedFieldAdapter` for a sub-message without reading `readWireSubMessage` and preserving unknown fields via `mergeFromMessage` on push (tyne-chat/tyne#341)',
        ],
      );

      expect(
        _lint(
          '''
Object? parseItem(Map<String, Object?> raw) {
  try {
    return Foo.fromJson(raw);
  } catch (e) {
    return null;
  }
}

Future<int> decodeInWorker() => Isolate.run(() => 1);
''',
          file: 'dart_sdk/lib/gateway_client/event_parser.dart',
          rules: const <String>{'gateway-parse-skips-and-isolate'},
        ),
        <String>[
          'dart_sdk/lib/gateway_client/event_parser.dart:4:5: [gateway-parse-skips-and-isolate] `catch` block in `event_parser.dart` has a non-throwing exit path that drops gateway payload/item without calling `ForkGatewayParseSkips.report(...)` (tyne-chat/tyne#193)',
          'dart_sdk/lib/gateway_client/event_parser.dart:9:33: [gateway-parse-skips-and-isolate] raw `Isolate.run(...)` in `gateway_client` loses `ForkGatewayParseSkips` reports from worker isolates (use `ForkGatewayParseSkips.isolateRun`; tyne-chat/tyne#957)',
        ],
      );

      expect(
        _lint(
          '''
void openBad(BuildContext context) {
  showFluxerBottomSheet(context: context);
}

void openGood(BuildContext context) {
  final hostContext = ForkMessageActionHost.resolveContext(context);
  showFluxerBottomSheet(context: hostContext);
}
''',
          file:
              'lib/features/chat/presentation/widgets/messages/row_widget.dart',
          rules: const <String>{'message-row-modal-host'},
        ),
        <String>[
          'lib/features/chat/presentation/widgets/messages/row_widget.dart:2:3: [message-row-modal-host] `showFluxerBottomSheet(...)` opened directly from a message-row widget without `ForkMessageActionHost` breaks or drops actions when `_reanchor` unmounts the row (tyne-chat/tyne#942, #943)',
        ],
      );

      expect(
        _lint(
          r'''
String badChannelPersona(ActivePersonaState state, Persona persona) {
  final id = state.activePersonaId;
  return 'https://cdn/avatars/${persona.id}/${persona.avatarHash}.png';
}
''',
          file: 'lib/features/chat/presentation/widgets/composer/send_box.dart',
          rules: const <String>{'persona-and-markdown-hygiene'},
        ),
        <String>[
          'lib/features/chat/presentation/widgets/composer/send_box.dart:2:20: [persona-and-markdown-hygiene] reading `.activePersonaId` in channel/composer/signal path ignores per-channel scope and unlatched state (use `.latchedIdFor(channelId)` instead)',
          'lib/features/chat/presentation/widgets/composer/send_box.dart:3:10: [persona-and-markdown-hygiene] manual persona media URL interpolation bypasses `PERSONA_ASSET_HASH` validation (use `personaAvatarUrl` / `personaBannerUrl` / `personaTagIconUrl`)',
        ],
      );

      expect(
        _lint(
          '''
const int _forkBadTag = 12;
const int _forkGoodTag = 255;
''',
          file: 'packages/fluxer_markdown_native/lib/src/decode_binary.dart',
          rules: const <String>{'persona-and-markdown-hygiene'},
          allForkLines: true,
        ),
        <String>[
          'packages/fluxer_markdown_native/lib/src/decode_binary.dart:1:11: [persona-and-markdown-hygiene] fork markdown binary tag/kind `_forkBadTag = 12` must count down from `255` (`240..255`), never taking upstream sequential values (tyne-chat/tyne#135)',
        ],
      );
    },
  );

  test(
    'historical unfixed commits fire and current fixed files clear (#909, #942, #823)',
    () {
      String? gitShow(String spec) {
        final ProcessResult r = Process.runSync('git', <String>['show', spec]);
        return r.exitCode == 0 ? (r.stdout as String) : null;
      }

      final String? unfixed909 = gitShow(
        '94bf8e10f4^:lib/features/profile/providers/own_profile_badges_provider.dart',
      );
      if (unfixed909 != null) {
        expect(
          _lint(
            unfixed909,
            file:
                'lib/features/profile/providers/own_profile_badges_provider.dart',
            rules: const <String>{'notifier-rebuild-mounted'},
          ),
          isNotEmpty,
        );
        expect(
          _lint(
            File(
              'lib/features/profile/providers/own_profile_badges_provider.dart',
            ).readAsStringSync(),
            file:
                'lib/features/profile/providers/own_profile_badges_provider.dart',
            rules: const <String>{'notifier-rebuild-mounted'},
          ),
          isEmpty,
        );
      }

      final String? unfixed942 = gitShow(
        'c2f302792f^:lib/features/chat/presentation/widgets/messages/message_item.dart',
      );
      if (unfixed942 != null) {
        expect(
          _lint(
            unfixed942,
            file:
                'lib/features/chat/presentation/widgets/messages/message_item.dart',
            rules: const <String>{'message-row-modal-host'},
          ),
          isNotEmpty,
        );
        expect(
          _lint(
            File(
              'lib/features/chat/presentation/widgets/messages/message_item.dart',
            ).readAsStringSync(),
            file:
                'lib/features/chat/presentation/widgets/messages/message_item.dart',
            rules: const <String>{'message-row-modal-host'},
          ),
          isEmpty,
        );
      }

      final String? unfixed823 = gitShow(
        '7e8d1bb21e^:lib/core/providers/database_provider.dart',
      );
      if (unfixed823 != null) {
        expect(
          _lint(
            unfixed823,
            file: 'lib/core/providers/database_provider.dart',
            rules: const <String>{'unhandled-async-ondispose'},
          ),
          isNotEmpty,
        );
        expect(
          _lint(
            File(
              'lib/core/providers/database_provider.dart',
            ).readAsStringSync(),
            file: 'lib/core/providers/database_provider.dart',
            rules: const <String>{'unhandled-async-ondispose'},
          ),
          isEmpty,
        );
      }
    },
  );

  test('roadmap_safety_rules.dart.fixture exercises new mobile safety rules', () {
    final String fixture = File(
      'tool/fork_lint/fixtures/roadmap_safety_rules.dart.fixture',
    ).readAsStringSync();
    expect(
      _lint(
        fixture,
        rules: const <String>{
          'reduced-motion-animated-size',
          'notifier-rebuild-mounted',
          'state-and-notifier-dispose',
        },
      ),
      <String>[
        'lib/example.dart:9:10: [notifier-rebuild-mounted] `ref.mounted` after `await` in watched Notifier `build()` stays true across rebuilds without a dominating epoch check or cancellation token (tyne-chat/tyne#909, #912)',
        'lib/example.dart:33:31: [state-and-notifier-dispose] owned `TextEditingController` field `_leakedController` on `_FixtureLeakyState` is not unconditionally disposed/cancelled in `dispose()`',
        'lib/example.dart:44:12: [reduced-motion-animated-size] `AnimatedSize(duration: context.motion.panel)` evaluates to `Duration.zero` under Reduced Motion and mutates `RenderAnimatedSize` during `performLayout` (use `ForkAnimatedSize` from `lib/shared/widgets/`, or bypass `AnimatedSize` when `disableAnimations` is true; tyne-chat/tyne#944)',
        'lib/example.dart:51:7: [state-and-notifier-dispose] `ChangeNotifier` subclass `FixtureLeakyChangeNotifier` owns disposable resources / custom teardown without overriding `dispose()` and calling `super.dispose()`',
      ],
    );
  });

  test(
    'Round 1 regressions: Drift path dominance, Reduced Motion polarity, Notifier correlation, Dispose paths, SyncedFieldAdapter, Gateway catch, Modal host, onDispose, Decode tags, SDK toJson, Parallel IO, and Discovery',
    () async {
      // F-001 / F-036: conditional sibling `ensureForkSchema` and unawaited call fail.
      expect(
        _lint(
          '''
Future<void> onUpgrade(Migrator m, int from) async {
  if (from < 98) {
    await ensureForkSchema(this, m);
  }
  if (from < 99) {
    await m.alterTable(TableMigration(messages));
  }
}

Future<void> unawaitedRepair(Migrator m) async {
  ensureForkSchema(this, m);
  await m.alterTable(TableMigration(messages));
}
''',
          file: 'lib/core/database/fluxer_database.dart',
          rules: const <String>{'drift-table-migration-fork-schema'},
        ).length,
        2,
      );

      // F-011 / F-050: inverted Reduced Motion polarity fails.
      expect(
        _lint(
          '''
class _BadMotionState extends State<W> {
  Widget buildA(BuildContext context, Widget child) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    return reduced ? AnimatedSize(duration: context.motion.fast, child: child) : child;
  }

  Widget buildB(BuildContext context, Widget child) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    if (!reduced) return child;
    return AnimatedSize(duration: context.motion.fast, child: child);
  }
}
''',
          rules: const <String>{'reduced-motion-animated-size'},
        ).length,
        2,
      );

      // F-012 / F-051: unrelated ref.onDispose and unrelated identical(...) do not suppress.
      expect(
        _lint(
          r'''
@riverpod
class UnrelatedDisposeNotifier extends _$UnrelatedDisposeNotifier {
  @override
  Future<void> build(String id) async {
    ref.onDispose(timer.cancel);
    final url = ref.watch(instanceUrlProvider);
    await fetch(url);
    if (identical(a, b)) {}
    if (!ref.mounted) return;
  }
}
''',
          rules: const <String>{'notifier-rebuild-mounted'},
        ).length,
        1,
      );

      // F-013 / F-052: reading/aliasing/conditional/unregistered bag do not pass; registered bag passes.
      expect(
        _lint(
          '''
class _DisposePathWidget extends State<W> {
  final TextEditingController _loggedCtrl = TextEditingController();
  final TextEditingController _aliasedCtrl = TextEditingController();
  final TextEditingController _condCtrl = TextEditingController();
  final TextEditingController _unregCtrl = TextEditingController();
  final TextEditingController _regCtrl = TextEditingController();
  final DisposeBag _bag = DisposeBag();

  @override
  void initState() {
    super.initState();
    _bag.add(_regCtrl);
  }

  @override
  void dispose() {
    log(_loggedCtrl);
    final alias = _aliasedCtrl;
    if (flag) {
      _condCtrl.dispose();
    }
    _bag.disposeAll();
    super.dispose();
  }
}
''',
          rules: const <String>{'state-and-notifier-dispose'},
        ).length,
        4,
      );

      // F-014 / F-037: wireType 2, missing readWireSubMessage, or helper mergeFromMessage still flagged.
      expect(
        _lint(
          '''
class Wire2Field extends SyncedFieldAdapter<Foo> {
  @override
  int get fieldPushWireType => 2;
}
class MissingReadWire extends SyncedFieldAdapter<Foo> {
  @override
  Foo toProtoMessageForPush(Foo local, {GeneratedMessage? wireSubMessage}) =>
      (wireSubMessage is Foo ? (wireSubMessage.deepCopy()..mergeFromMessage(local)) : local);
}
class UnrelatedMergeField extends SyncedFieldAdapter<Foo> {
  @override
  Foo? readWireSubMessage(SyncedPreferences p) => p.hasFoo() ? p.foo : null;

  Foo _migrateHelper(Foo a, Foo b) => a..mergeFromMessage(b);

  @override
  Foo toProtoMessageForPush(Foo local, {GeneratedMessage? wireSubMessage}) => local;
}
''',
          file: 'lib/core/synced_preferences/fields/bad_fields.dart',
          rules: const <String>{'synced-field-adapter-wholesale'},
        ).length,
        3,
      );

      // F-016: partial branch rethrow + silent null exit flagged.
      expect(
        _lint(
          '''
Object? parsePartial(Map<String, Object?> raw) {
  try {
    return Foo.fromJson(raw);
  } catch (e) {
    if (e is StateError) rethrow;
    return null;
  }
}
''',
          file: 'dart_sdk/lib/gateway_client/event_parser.dart',
          rules: const <String>{'gateway-parse-skips-and-isolate'},
        ).length,
        1,
      );

      // F-017 / F-054: sibling unhosted modal in same method still flagged.
      expect(
        _lint(
          '''
class _RowWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hostContext = ForkMessageActionHost.resolveContext(context);
    void safeOpen() => showFluxerBottomSheet(context: hostContext);
    void unsafeOpen() => showFluxerBottomSheet(context: context);
    return const SizedBox.shrink();
  }
}
''',
          file:
              'lib/features/chat/presentation/widgets/messages/row_widget.dart',
          rules: const <String>{'message-row-modal-host'},
        ).length,
        1,
      );

      // F-018 / F-053: ref..onDispose cascade and sync block discarding Future flagged.
      expect(
        _lint(
          '''
void reg(Ref ref, AppDatabase db) {
  ref..onDispose(db.close);
  ref.onDispose(() {
    db.close();
  });
}
''',
          rules: const <String>{'unhandled-async-ondispose'},
        ).length,
        2,
      );

      // tyne-chat/tyne#990: every dropped Future in one callback is reported, not
      // only the first (gateway_provider.dart's dispatcher.dispose() hid behind
      // the subscription cancel before it). Unresolved here, so the receiver
      // names match the rule's fallback.
      expect(
        _lint(
          '''
void bind(Ref ref, StreamSubscription<int> sub, MessageBus bus) {
  ref.onDispose(() {
    sub.cancel();
    unawaited(bus.dispose());
  });
}
''',
          rules: const <String>{'unhandled-async-ondispose'},
        ).map((String line) => line.split(': [').first).toList(),
        <String>['lib/example.dart:3:5', 'lib/example.dart:4:15'],
      );

      // F-024: decode_binary switch arm tag outside 240..255 on fork line flagged.
      expect(
        _lint(
          '''
Object decodeNode(int tag) => switch (tag) {
  21 => const MdNode(),
  255 => const MdPersona(),
  _ => const MdUnknown(),
};
''',
          file: 'packages/fluxer_markdown_native/lib/src/decode_binary.dart',
          rules: const <String>{'persona-and-markdown-hygiene'},
          allForkLines: true,
        ).length,
        1,
      );

      // F-029 / F-058: aliased shallow toJson fails; scalar ServerListButtons and PublicPersona pass.
      expect(
        _lint(
          '''
void roundtripCases(
  MessageResponse msg,
  ServerListButtons? buttons,
  PublicPersona persona,
) {
  final raw = msg.toJson();
  MessageResponse.fromJson(raw);
  InstanceServerListButtons.fromJson(buttons?.toJson());
  PublicPersona.fromJson(persona.toJson());
}
''',
          rules: const <String>{'sdk-shallow-tojson-roundtrip'},
        ).length,
        1,
      );

      // F-030 / F-055: tear-off and split iterable fail; length > 8 early return and take(8) pass.
      expect(
        _lint(
          r'''
Future<void> batchCases(
  List<String> ids,
  ChannelRepository channelRepository,
  Dio dio,
) async {
  await Future.wait(ids.map(channelRepository.fetchChannel));
  final reqs = ids.map((id) => dio.get('/items/$id'));
  await Future.wait(reqs);
  await Future.wait(ids.take(8).map((id) => dio.get('/safe/$id')));
  if (ids.length > 8) return;
  await Future.wait(ids.map((id) => dio.get('/guarded/$id')));
}
''',
          rules: const <String>{'unbounded-parallel-io'},
        ).length,
        2,
      );
      expect(
        safetyNeedsSemanticResolution(
          'Future<void> f() => Future.wait(xs);',
          const <String>{'unbounded-parallel-io'},
        ),
        isTrue,
      );

      // tyne-chat/tyne#990: a bound that is a resolved `const` (guild commands'
      // `_maxGuildRefreshes`) bounds the batch; a mutable, `final` or shadowed
      // name does not, and neither does a const above the batch limit.
      Future<int> constBoundFindings(String bound, {String local = ''}) async =>
          (await lintDartFileWithPipeline(
            'lib/fork_lint_const_bound_probe.dart',
            '''
import 'package:dio/dio.dart';

$bound

class Refresher {
  Refresher(this.dio);
  final Dio dio;
  final Set<String> _stale = <String>{};
  bool loaded = false;

  Future<void> ensureLoaded() async {
    $local
    if (!loaded || _stale.length > _maxRefreshes) {
      await dio.get<void>('/all');
      return;
    }
    await Future.wait(_stale.toList().map((String id) => dio.get<void>('/one/\$id')));
  }
}
''',
            null,
            linters: const <String>['safety'],
            safetyRules: const <String>{'unbounded-parallel-io'},
          )).problems.length;
      expect(await constBoundFindings('const int _maxRefreshes = 3;'), 0);
      expect(await constBoundFindings('const int _maxRefreshes = 2 + 1;'), 0);
      expect(await constBoundFindings('const int _maxRefreshes = 50;'), 1);
      expect(await constBoundFindings('int _maxRefreshes = 3;'), 1);
      expect(await constBoundFindings('final int _maxRefreshes = 3;'), 1);
      expect(
        await constBoundFindings(
          'const int _maxRefreshes = 3;',
          local: 'var _maxRefreshes = 3; _maxRefreshes = dio.hashCode;',
        ),
        1,
      );

      // tyne-chat/tyne#994: with types resolved, any Future-returning call on a
      // repository counts as a request, whatever its name (deactivate, a bare
      // delete); a Stream-returning one does not.
      Future<List<String>> repositoryFindings(String call) async =>
          (await lintDartFileWithPipeline(
            'lib/fork_lint_repository_verb_probe.dart',
            '''
class SignalBarRepository {
  Future<void> deactivate(String id) async {}
  Future<void> delete(String id) async {}
  Stream<int> watchCount(String id) => const Stream<int>.empty();
}

Future<void> withdrawAll(SignalBarRepository repository, List<String> ids) async {
  await Future.wait(ids.map((String id) => $call));
}
''',
            null,
            linters: const <String>['safety'],
            safetyRules: const <String>{'unbounded-parallel-io'},
          )).problems;
      expect(
        await repositoryFindings('repository.deactivate(id)'),
        hasLength(1),
      );
      expect(await repositoryFindings('repository.delete(id)'), hasLength(1));
      expect(
        await repositoryFindings('repository.watchCount(id).first'),
        isEmpty,
      );

      // F-006 / F-032 / F-038: deletion-only SDK catch edit and deletion-only dead proto edit fire.
      final DartPipelineResult sdkDeletionRes = await lintDartFileWithPipeline(
        'dart_sdk/lib/gateway_client/event_parser.dart',
        '''
Object? parseItem(Map<String, Object?> raw) {
  try {
    return Foo.fromJson(raw);
  } catch (e) {
    return null;
  }
}
''',
        <int>{},
        linters: const <String>['safety'],
        safetyRules: const <String>{'gateway-parse-skips-and-isolate'},
        mergeBaseSource: '''
Object? parseItem(Map<String, Object?> raw) {
  try {
    return Foo.fromJson(raw);
  } catch (e) {
    ForkGatewayParseSkips.report('item', e);
    return null;
  }
}
''',
        resolveWithAnalyzer: false,
      );
      expect(sdkDeletionRes.problems.length, 1);

      final DartPipelineResult protoDeletionRes =
          await lintDartFileWithPipeline(
            'lib/core/synced_preferences/proto/preferences.proto',
            'syntax = "proto3";\n',
            <int>{},
            linters: const <String>['safety'],
            safetyRules: const <String>{'dead-synced-prefs-proto'},
            forkLines: <int>{},
            resolveWithAnalyzer: false,
          );
      expect(protoDeletionRes.problems, <String>[
        'lib/core/synced_preferences/proto/preferences.proto:1:1: [dead-synced-prefs-proto] editing dead `lib/core/synced_preferences/proto/` has no effect (synced preference protos are generated from `fluxer/packages/schema/proto/`; tyne-chat/tyne#822)',
      ]);

      // F-005 / F-006 / F-038 / F-039: SDK discovery uses parent merge-base gitlink + carries repoSubdir/mergeBase.
      if (isUpstreamRefResolvable('upstream/canary') &&
          Directory('dart_sdk/lib/gateway_client').existsSync()) {
        final List<MobileTargetDescriptor> sdkTargets =
            discoverMobileTargetDescriptors(
              upstream: 'upstream/canary',
              all: true,
              given: const <String>[
                'dart_sdk/lib/gateway_client/event_parser.dart',
              ],
            );
        expect(sdkTargets, hasLength(1));
        expect(sdkTargets.first.repoSubdir, 'dart_sdk');
        expect(sdkTargets.first.mergeBase, isNotEmpty);
        final Map<String, String?> baseBlobs = await readGitFilesAtRef(
          sdkTargets.first.mergeBase,
          const <String>['lib/gateway_client/event_parser.dart'],
          repoSubdir: 'dart_sdk',
        );
        expect(baseBlobs['lib/gateway_client/event_parser.dart'], isNotEmpty);
      }

      // Round 2 mobile regressions:
      // F-011: compound local bool using disableAnimations does not leak name heuristic to else arm.
      expect(
        _lint(
          '''
class _CompoundMotionState extends State<W> {
  Widget build(BuildContext context, Widget child, bool enabled) {
    final bool reducedMotion = MediaQuery.disableAnimationsOf(context) && enabled;
    return reducedMotion
        ? child
        : AnimatedSize(duration: context.motion.fast, child: child);
  }
}
''',
          rules: const <String>{'reduced-motion-animated-size'},
        ).length,
        1,
      );

      // F-012 / F-070: polarity-aware cancel guard (`cancelled && ref.mounted`), strict identical(),
      // and per-await cancellation reset.
      expect(
        _lint(
          r'''
@riverpod
class CancelGuardPolarityNotifier extends _$CancelGuardPolarityNotifier {
  @override
  Future<void> build() async {
    bool cancelled = false;
    ref.onDispose(() { cancelled = true; });
    final id = ref.watch(userIdProvider);
    await client.get(id);
    if (cancelled && ref.mounted) {
      applyStale();
    }
  }
}

@riverpod
class PerAwaitResetNotifier extends _$PerAwaitResetNotifier {
  @override
  Future<void> build() async {
    final abort = CancelToken();
    ref.onDispose(() { abort.cancel(); });
    final id = ref.watch(userIdProvider);
    await client.get(id, cancelToken: abort);
    await unCancellableRepo.fetch(id);
    if (identical(_cache, other) && !ref.mounted) return;
  }
}
''',
          rules: const <String>{'notifier-rebuild-mounted'},
        ).length,
        2,
      );

      // F-013: unrelated one-arm null check `_sub != null` does not credit `_timer.cancel()`.
      expect(
        _lint(
          '''
class _NullCheckDisposeState extends State<W> {
  final TextEditingController _sub = TextEditingController();
  final Timer _timer = Timer(Duration.zero, () {});
  @override
  void dispose() {
    if (_sub != null) {
      _timer.cancel();
    }
    _sub.dispose();
    super.dispose();
  }
}
''',
          rules: const <String>{'state-and-notifier-dispose'},
        ).length,
        1,
      );

      // F-014 / F-072: merging wire base then returning fresh `local` (block or expression body) fails.
      expect(
        _lint(
          '''
class MergeDiscardBlock extends SyncedFieldAdapter<Foo> {
  @override
  Foo? readWireSubMessage(SyncedPreferences p) => p.hasFoo() ? p.foo : null;

  @override
  Foo toProtoMessageForPush(Foo local, {GeneratedMessage? wireSubMessage}) {
    wireSubMessage?.mergeFromMessage(local);
    return local;
  }
}
class MergeDiscardExpr extends SyncedFieldAdapter<Foo> {
  @override
  Foo? readWireSubMessage(SyncedPreferences p) => p.hasFoo() ? p.foo : null;

  @override
  Foo toProtoMessageForPush(Foo local, {GeneratedMessage? wireSubMessage}) => local;
}
class ValidCascadeReturn extends SyncedFieldAdapter<Foo> {
  @override
  Foo? readWireSubMessage(SyncedPreferences p) => p.hasFoo() ? p.foo : null;

  @override
  Foo toProtoMessageForPush(Foo local, {GeneratedMessage? wireSubMessage}) {
    if (wireSubMessage == null) return local;
    return wireSubMessage.deepCopy()..mergeFromMessage(local);
  }
}
''',
          file: 'lib/core/synced_preferences/fields/merge_r2.dart',
          rules: const <String>{'synced-field-adapter-wholesale'},
        ).length,
        2,
      );

      // F-016 / F-063: counter increment before ForkGatewayParseSkips.report passes;
      // non-exhaustive switch without default falling through to silent `return null` fails.
      expect(
        _lint(
          '''
Object? parseCounterBeforeReport(Map<String, Object?> raw, int code) {
  try {
    return Foo.fromJson(raw);
  } catch (error) {
    drops?.count++;
    ForkGatewayParseSkips.report('Foo', error);
    return null;
  }
}
Object? parseNonExhaustiveSwitch(Map<String, Object?> raw, int code) {
  try {
    return Foo.fromJson(raw);
  } catch (error) {
    switch (code) {
      case 1:
        rethrow;
    }
    return null;
  }
}
''',
          file: 'dart_sdk/lib/gateway_client/event_parser.dart',
          rules: const <String>{'gateway-parse-skips-and-isolate'},
        ).length,
        1,
      );

      // F-017: local `final hostContext = context` and nested closure capture do not pass.
      expect(
        _lint(
          '''
class _HostShadowWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hostContext = context;
    void nested() { _forkCaptureActionSession(); }
    Future<Object?> openBad() {
      return showFluxerBottomSheet(context: hostContext);
    }
    return const SizedBox.shrink();
  }
}
''',
          file:
              'lib/features/chat/presentation/widgets/messages/row_shadow.dart',
          rules: const <String>{'message-row-modal-host'},
        ).length,
        1,
      );

      // F-024: nested spoiler switch(readByte()) on a fork line inside decode_binary is ignored.
      expect(
        _lint(
          '''
Object readNode(int tag) => switch (tag) {
  20 => SpoilerNode(
    switch (readByte()) { 0 => false, _ => true },
  ),
  _ => const UnknownNode(),
};
''',
          file: 'packages/fluxer_markdown_native/lib/src/decode_binary.dart',
          rules: const <String>{'persona-and-markdown-hygiene'},
          forkLines: const <int>{3},
        ),
        isEmpty,
      );

      // F-030 / F-066: local function tear-off fails and intervening collection mutation invalidates length guard.
      expect(
        _lint(
          r'''
Future<void> batchR2(List<String> ids, List<String> extra, Dio dio) async {
  Future<void> loadItem(String id) => dio.get('/items/$id');
  await Future.wait(ids.map(loadItem));
  if (extra.length > 8) return;
  extra.addAll(ids);
  await Future.wait(extra.map((id) => dio.get('/extra/$id')));
}
''',
          rules: const <String>{'unbounded-parallel-io'},
        ).length,
        2,
      );

      // F-053: conditional inside synchronous ref.onDispose still flags discarded Future.
      expect(
        _lint(
          '''
void regConditionalDispose(Ref ref, AppDatabase db, bool ownsDb) {
  ref.onDispose(() {
    if (ownsDb) db.close();
  });
}
''',
          rules: const <String>{'unhandled-async-ondispose'},
        ).length,
        1,
      );

      // F-058 / F-059: analyzer-backed semantic resolution against real `package:fluxer_dart/fluxer_dart.dart`.
      if (Directory('dart_sdk/lib').existsSync()) {
        final DartPipelineResult sdkSemanticRes =
            await lintDartFileWithPipeline(
              'lib/example_round2_sdk_probe.dart',
              '''
import 'package:fluxer_dart/fluxer_dart.dart';

void badRoundTrips(MessageResponseSchema msg, ServerListButtonsSchema buttons) {
  MessageResponseSchema.fromJson(msg.toJson());
  final Map<String, Object?> raw = msg.toJson();
  MessageResponseSchema.fromJson(raw);
  ServerListButtonsSchema.fromJson(buttons.toJson());
}
''',
              null,
              linters: const <String>['safety'],
              safetyRules: const <String>{'sdk-shallow-tojson-roundtrip'},
              forceOverlay: true,
            );
        expect(sdkSemanticRes.problems.length, 2);
      }

      // F-005: uninitialized dart_sdk submodule fails closed, and SDK rollback still inspects reverted files.
      final Directory tmpParent = Directory.systemTemp.createTempSync(
        'fork-sdk-r2-',
      );
      try {
        final String scriptAbs = File('tool/fork_lint.dart').absolute.path;
        final String pkgCfg = File(
          '.dart_tool/package_config.json',
        ).absolute.path;
        final Directory sdkRemote = Directory('${tmpParent.path}/sdk_remote')
          ..createSync();
        final Directory parentRepo = Directory('${tmpParent.path}/parent')
          ..createSync();
        final String sdkWorkPath = '${parentRepo.path}/dart_sdk';

        void runGit(String cwd, List<String> args) {
          final ProcessResult r = Process.runSync('git', <String>[
            '-C',
            cwd,
            ...args,
          ]);
          if (r.exitCode != 0) {
            throw StateError('git $args failed: ${r.stderr}');
          }
        }

        File(
          '${sdkRemote.path}/lib/gateway_client/event_parser.dart',
        ).createSync(recursive: true);
        File(
          '${sdkRemote.path}/lib/gateway_client/event_parser.dart',
        ).writeAsStringSync('Object? runOld() => Isolate.run(() => 1);\n');
        runGit(sdkRemote.path, <String>['init', '-q']);
        runGit(sdkRemote.path, <String>[
          'config',
          'user.email',
          'test@example.com',
        ]);
        runGit(sdkRemote.path, <String>['config', 'user.name', 'Test']);
        runGit(sdkRemote.path, <String>['add', '.']);
        runGit(sdkRemote.path, <String>['commit', '-qm', 'old-raw-isolate']);
        final String oldSdkSha =
            (Process.runSync('git', <String>[
                      '-C',
                      sdkRemote.path,
                      'rev-parse',
                      'HEAD',
                    ]).stdout
                    as String)
                .trim();

        File(
          '${sdkRemote.path}/lib/gateway_client/event_parser.dart',
        ).writeAsStringSync(
          'Object? runSafe() => ForkGatewayParseSkips.isolateRun(() => 1);\n',
        );
        runGit(sdkRemote.path, <String>['add', '.']);
        runGit(sdkRemote.path, <String>['commit', '-qm', 'new-safe-isolate']);
        final String newSdkSha =
            (Process.runSync('git', <String>[
                      '-C',
                      sdkRemote.path,
                      'rev-parse',
                      'HEAD',
                    ]).stdout
                    as String)
                .trim();
        expect(newSdkSha, isNot(oldSdkSha));

        runGit(parentRepo.path, <String>['init', '-q']);
        runGit(parentRepo.path, <String>[
          'config',
          'user.email',
          'test@example.com',
        ]);
        runGit(parentRepo.path, <String>['config', 'user.name', 'Test']);
        runGit(parentRepo.path, <String>[
          '-c',
          'protocol.file.allow=always',
          'submodule',
          'add',
          '-q',
          sdkRemote.path,
          'dart_sdk',
        ]);
        Directory('${parentRepo.path}/lib').createSync();
        File(
          '${parentRepo.path}/lib/app.dart',
        ).writeAsStringSync('void ok() {}\n');
        runGit(parentRepo.path, <String>['add', '.']);
        runGit(parentRepo.path, <String>['commit', '-qm', 'base']);
        runGit(parentRepo.path, <String>[
          'branch',
          '-f',
          'upstream-ref',
          'HEAD',
        ]);
        runGit(parentRepo.path, <String>[
          'commit',
          '--allow-empty',
          '-qm',
          'fork',
        ]);

        // Roll back dart_sdk to older raw Isolate.run revision (ancestor of baseline gitlink).
        runGit(sdkWorkPath, <String>['checkout', '-q', oldSdkSha]);
        final ProcessResult rollbackRes = Process.runSync('dart', <String>[
          '--packages=$pkgCfg',
          scriptAbs,
          '--upstream',
          'upstream-ref',
        ], workingDirectory: parentRepo.path);
        expect(rollbackRes.exitCode, 1);
        expect(
          rollbackRes.stdout.toString(),
          contains('[gateway-parse-skips-and-isolate]'),
        );

        // Uninitialized dart_sdk directory must fail closed (exit 2), not silently skip.
        Directory(
          '$sdkWorkPath/lib/gateway_client',
        ).deleteSync(recursive: true);
        final ProcessResult uninitRes = Process.runSync('dart', <String>[
          '--packages=$pkgCfg',
          scriptAbs,
          '--upstream',
          'upstream-ref',
        ], workingDirectory: parentRepo.path);
        expect(uninitRes.exitCode, 2);
        expect(uninitRes.stderr.toString(), contains('not initialized'));
      } finally {
        tmpParent.deleteSync(recursive: true);
      }
    },
  );

  test(
    'Round 3 regressions: SyncedFieldAdapter production shapes, closure session capture, F-066, F-011, F-012, F-016, F-053',
    () {
      // F-082 / F-077 / F-014: ExpressionPicker (_toProto helper return), Accessibility (cascade over conditional + settings cascade + nested .map return),
      // and negative compound condition losing wire fields.
      expect(
        _lint(
          '''
class ExpressionPickerSyncedFieldR3 extends SyncedFieldAdapter {
  static pb.Picker _toProto(Object local, pb.Picker proto) {
    final l = local;
    return proto;
  }
  pb.Picker? readWireSubMessage(pb.SyncedPreferences wire) => wire.hasPicker ? wire.picker : null;
  pb.Picker toProtoMessageForPush(Object local, {pb.Picker? wireSubMessage}) {
    final proto = pb.Picker();
    if (wireSubMessage != null) {
      proto.mergeFromMessage(wireSubMessage);
    }
    final ignored = <int>[1].map((e) => e + 1).toList();
    return _toProto(local, proto);
  }
}
class AccessibilitySyncedFieldR3 extends SyncedFieldAdapter {
  pb.Acc? readWireSubMessage(pb.SyncedPreferences wire) => wire.hasAcc ? wire.acc : null;
  static pb.Acc toProtoForPush({required Object local, pb.Acc? wireBase}) {
    final settings = (wireBase != null
        ? (pb.Acc()..mergeFromMessage(wireBase))
        : pb.Acc())
      ..spaceAfterEmoji = true;
    if (local != null) {
      return settings..customThemeCss = '';
    }
    return settings;
  }
  pb.Acc toProtoMessageForPush(Object local, {pb.Acc? wireSubMessage}) {
    return toProtoForPush(local: local, wireBase: wireSubMessage as pb.Acc?);
  }
}
class BadCompoundWireR3 extends SyncedFieldAdapter {
  pb.Acc? readWireSubMessage(pb.SyncedPreferences wire) => wire.hasAcc ? wire.acc : null;
  pb.Acc toProtoMessageForPush(pb.Acc local, {pb.Acc? wireSubMessage, bool useWire = true}) =>
      useWire && wireSubMessage != null ? (local.deepCopy()..mergeFromMessage(wireSubMessage)) : local;
}
''',
          file: 'lib/core/synced_preferences/fields/r3_adapters.dart',
          rules: const <String>{'synced-field-adapter-wholesale'},
        ).length,
        1,
      );

      // F-081 / F-083 / F-017: capture inside owning onLongPress closure passes, while conditional if(otherAction) capture before sibling opener is flagged.
      expect(
        _lint(
          '''
Widget buildRowR3(BuildContext context, bool mounted, bool otherAction) {
  return InkWell(
    onLongPress: () async {
      final session = _forkCaptureActionSession(context);
      final action = await showMessageBottomSheet(context: context);
      session.dispatch(action, itemMounted: mounted);
    },
    onTap: () async {
      if (otherAction) {
        final s = _forkCaptureActionSession(context);
        s.dispose();
      }
      final res = await showMessageBottomSheet(context: context);
      print(res);
    },
  );
}
''',
          file: 'lib/features/chat/presentation/widgets/messages/row_r3.dart',
          rules: const <String>{'message-row-modal-host'},
        ).length,
        1,
      );

      // F-066: mutation inside positive length guard invalidates bounded batch exemption.
      expect(
        _lint(
          r'''
Future<void> positiveIfMutateR3(List<String> ids, List<String> nextPage, Dio dio) async {
  if (ids.length <= 8) {
    ids.addAll(nextPage);
    await Future.wait(ids.map((id) => dio.get('/items/$id')));
  }
}
''',
          rules: const <String>{'unbounded-parallel-io'},
        ).length,
        1,
      );

      // F-011 (conditional reduced motion initializer), F-012 (pre-await guard), F-016 (loop early exit in gateway catch), F-053 (cascade onDispose).
      expect(
        _lint(
          r'''
Widget animR3(BuildContext context, bool enabled, Widget child) {
  final reducedMotion = enabled ? MediaQuery.disableAnimationsOf(context) : false;
  return reducedMotion ? child : AnimatedSize(duration: context.motion.fast, child: child);
}
@riverpod
class BadNotifierR3 extends _$BadNotifierR3 {
  @override
  Future<void> build(String id) async {
    bool cancelled = false;
    ref.onDispose(() { cancelled = true; });
    final watchedId = ref.watch(userIdProvider);
    await warmCache();
    if (cancelled) return;
    final p = await profileRepo.fetch(watchedId);
    if (!ref.mounted) return;
    print(p);
  }
}
void disposeCascadeR3(Ref ref, AppDatabase db) {
  ref.onDispose(() {
    db..close();
  });
}
''',
          rules: const <String>{
            'reduced-motion-animated-size',
            'notifier-rebuild-mounted',
            'unhandled-async-ondispose',
          },
        ).length,
        3,
      );

      expect(
        _lint(
          '''
void parseItemsR3(List<Object> items) {
  try {
    doWork();
  } catch (e) {
    for (final item in items) {
      if (skip(item)) return;
    }
    ForkGatewayParseSkips.report('items', e);
  }
}
''',
          file: 'dart_sdk/lib/gateway_client/event_parser.dart',
          rules: const <String>{'gateway-parse-skips-and-isolate'},
        ).length,
        1,
      );
    },
  );

  test(
    'Round 4 soundness & dispose idempotency refinements (F-013, F-058, F-066, F-081, F-084, F-090, F-091)',
    () {
      // F-013: State.dispose() intersects non-idempotency early returns while preserving idempotency guards.
      expect(
        _lint(
          '''
class _EarlyReturnState extends State<W> {
  final TextEditingController _ctrl = TextEditingController();
  bool _disposed = false;
  @override
  void dispose() {
    if (shouldSkipEarly) return;
    _ctrl.dispose();
    super.dispose();
  }
}
class _IdempotentDisposeState extends State<W> {
  final TextEditingController _ctrl = TextEditingController();
  bool _disposed = false;
  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _ctrl.dispose();
    super.dispose();
  }
}
''',
          rules: const <String>{'state-and-notifier-dispose'},
        ).length,
        1,
      );

      // F-084: Helper parameter reassignment on conditional branch & direct proto..clear() invalidates merge credit.
      expect(
        _lint(
          '''
class _BadReassignAdapter extends SyncedFieldAdapter {
  pb.Picker _toProto(Object v, pb.Picker proto, bool reset) {
    var result = proto;
    if (reset) result = pb.Picker();
    return result;
  }
  pb.Picker? readWireSubMessage(pb.SyncedPreferences wire) => wire.hasPicker ? wire.picker : null;
  pb.Picker toProtoMessageForPush(Object local, {pb.Picker? wireSubMessage}) {
    final proto = pb.Picker();
    if (wireSubMessage != null) {
      proto.mergeFromMessage(wireSubMessage);
    }
    return _toProto(local, proto, true);
  }
}
class _BadClearAdapter extends SyncedFieldAdapter {
  pb.Picker _toProtoClear(Object v, pb.Picker proto) {
    return proto..clear();
  }
  pb.Picker? readWireSubMessage(pb.SyncedPreferences wire) => wire.hasPicker ? wire.picker : null;
  pb.Picker toProtoMessageForPush(Object local, {pb.Picker? wireSubMessage}) {
    final proto = pb.Picker();
    if (wireSubMessage != null) {
      proto.mergeFromMessage(wireSubMessage);
    }
    return _toProtoClear(local, proto);
  }
}
''',
          file: 'lib/core/synced_preferences/fields/r4_adapters.dart',
          rules: const <String>{'synced-field-adapter-wholesale'},
        ).length,
        2,
      );

      // F-081: Dominating if/else capture where the other branch exits still credits the following opener.
      expect(
        _lint(
          '''
Widget buildRowR4(BuildContext context, bool ready) {
  return InkWell(
    onLongPress: () async {
      ForkMessageActionSession? session;
      if (ready) {
        session = _forkCaptureActionSession(context);
      } else {
        return;
      }
      final action = await showMessageBottomSheet(context: context);
      session.dispatch(action);
    },
  );
}
''',
          file: 'lib/features/chat/presentation/widgets/messages/row_r4.dart',
          rules: const <String>{'message-row-modal-host'},
        ),
        isEmpty,
      );

      // F-090: Unreported `break` / `continue` inside a loop continues to post-loop `ForkGatewayParseSkips.report`,
      // whereas an inner loop return or omitting post-loop report still fails.
      expect(
        _lint(
          '''
void parseBreakR4(List<Object> items) {
  try {
    doWork();
  } catch (e) {
    for (final item in items) {
      if (skip(item)) continue;
      if (match(item)) break;
    }
    ForkGatewayParseSkips.report('items', e);
  }
}
''',
          file: 'dart_sdk/lib/gateway_client/event_parser.dart',
          rules: const <String>{'gateway-parse-skips-and-isolate'},
        ),
        isEmpty,
      );
      expect(
        _lint(
          '''
void parseBreakMissingReportR4(List<Object> items) {
  try {
    doWork();
  } catch (e) {
    for (final item in items) {
      if (match(item)) break;
    }
  }
}
''',
          file: 'dart_sdk/lib/gateway_client/event_parser.dart',
          rules: const <String>{'gateway-parse-skips-and-isolate'},
        ).length,
        1,
      );

      // F-091: An `await` on an exiting retry branch does not invalidate an earlier dominating cancel guard on the surviving path,
      // while a falling-through `await` still invalidates it.
      expect(
        _lint(
          r'''
@riverpod
class SurvivingGuardNotifierR4 extends _$SurvivingGuardNotifierR4 {
  @override
  Future<void> build(String id) async {
    bool cancelled = false;
    ref.onDispose(() { cancelled = true; });
    final watchedId = ref.watch(userIdProvider);
    await warmCache(watchedId);
    if (cancelled) return;
    if (retryNeeded()) {
      await refresh();
      return;
    }
    if (ref.mounted) {
      print(id);
    }
  }
}
@riverpod
class FallthroughAwaitNotifierR4 extends _$FallthroughAwaitNotifierR4 {
  @override
  Future<void> build(String id) async {
    bool cancelled = false;
    ref.onDispose(() { cancelled = true; });
    final watchedId = ref.watch(userIdProvider);
    await warmCache(watchedId);
    if (cancelled) return;
    if (retryNeeded()) {
      await refresh();
    }
    if (ref.mounted) {
      print(id);
    }
  }
}
''',
          rules: const <String>{'notifier-rebuild-mounted'},
        ).length,
        1,
      );

      // F-058: `final raw = message.toJson()` outside a closure is still traced across the closure boundary.
      expect(
        _lint(
          '''
void cacheMsgR4(MessageResponse message, Map<String, dynamic> cache, String id) {
  final raw = message.toJson();
  cache.putIfAbsent(id, () => MessageResponseSchema.fromJson(raw));
}
''',
          rules: const <String>{'sdk-shallow-tojson-roundtrip'},
        ).length,
        1,
      );

      // F-066: Nested mutation before `Future.wait` inside a bounded `if` invalidates the length guard,
      // while a mutation strictly after `Future.wait` stays valid.
      expect(
        _lint(
          r'''
Future<void> fetchBatchedR4(List<String> ids, List<String> nextPage, bool hasMore, Dio dio) async {
  if (ids.length <= 8) {
    if (hasMore) {
      ids.addAll(nextPage);
      await Future.wait(ids.map((id) => dio.get('/items/$id')));
    }
  }
}
Future<void> fetchMutateAfterR4(List<String> ids, List<String> nextPage, bool hasMore, Dio dio) async {
  if (ids.length <= 8) {
    if (hasMore) {
      await Future.wait(ids.map((id) => dio.get('/items/$id')));
      ids.addAll(nextPage);
    }
  }
}
''',
          rules: const <String>{'unbounded-parallel-io'},
        ).length,
        1,
      );
    },
  );

  test(
    'Round 5 soundness & false-positive fixes (F-084, F-093, F-095, F-096, F-097, F-100, F-102)',
    () {
      // F-084 + F-093: Alias .clear() invalidates all aliases including proto; try catch fallthrough reaches post-try return.
      expect(
        _lint(
          '''
class _BadAliasClearR5 extends SyncedFieldAdapter {
  pb.Picker _toProtoAliasClear(Object v, pb.Picker proto) {
    final alias = proto;
    alias.clear();
    return proto;
  }
  pb.Picker? readWireSubMessage(pb.SyncedPreferences wire) => wire.hasPicker ? wire.picker : null;
  pb.Picker toProtoMessageForPush(Object local, {pb.Picker? wireSubMessage}) {
    final proto = pb.Picker();
    if (wireSubMessage != null) {
      proto.mergeFromMessage(wireSubMessage);
    }
    return _toProtoAliasClear(local, proto);
  }
}
class _BadTryCatchR5 extends SyncedFieldAdapter {
  pb.Picker _toProtoTryCatch(Object v, pb.Picker proto) {
    try {
      update(proto);
      return proto;
    } catch (e) {
      log(e);
    }
    return pb.Picker();
  }
  pb.Picker? readWireSubMessage(pb.SyncedPreferences wire) => wire.hasPicker ? wire.picker : null;
  pb.Picker toProtoMessageForPush(Object local, {pb.Picker? wireSubMessage}) {
    final proto = pb.Picker();
    if (wireSubMessage != null) {
      proto.mergeFromMessage(wireSubMessage);
    }
    return _toProtoTryCatch(local, proto);
  }
}
''',
          file: 'lib/core/synced_preferences/fields/r5_adapters.dart',
          rules: const <String>{'synced-field-adapter-wholesale'},
        ).length,
        2,
      );

      // F-095: Inverted disposal guard `if (!_disposed) return;` must NOT exempt cleanup, while `if (_disposed) return;` still passes.
      expect(
        _lint(
          '''
class _InvertedDisposeGuardState extends State<W> {
  final TextEditingController _ctrl = TextEditingController();
  bool _disposed = false;
  @override
  void dispose() {
    if (!_disposed) return;
    _ctrl.dispose();
    super.dispose();
  }
}
class _PositiveDisposeGuardState extends State<W> {
  final TextEditingController _ctrl = TextEditingController();
  bool _disposed = false;
  @override
  void dispose() {
    if (_disposed) return;
    _ctrl.dispose();
    super.dispose();
  }
}
''',
          rules: const <String>{'state-and-notifier-dispose'},
        ).length,
        1,
      );

      // F-096: Synchronous forEach mutating ids inside bounded `if` invalidates the bound.
      expect(
        _lint(
          r'''
Future<void> fetchForEachMutateR5(List<String> ids, List<List<String>> pages, Dio dio) async {
  if (ids.length <= 8) {
    pages.forEach((page) {
      ids.addAll(page);
    });
    await Future.wait(ids.map((id) => dio.get('/items/$id')));
  }
}
''',
          rules: const <String>{'unbounded-parallel-io'},
        ).length,
        1,
      );

      // F-097: Returning await inside try still reaches enclosing finally block holding `ref.mounted`.
      expect(
        _lint(
          r'''
@riverpod
class FinallyAfterReturningAwaitR5 extends _$FinallyAfterReturningAwaitR5 {
  @override
  Future<void> build(String id, bool retry) async {
    bool cancelled = false;
    ref.onDispose(() { cancelled = true; });
    final watchedId = ref.watch(userIdProvider);
    await warmCache(watchedId);
    if (cancelled) return;
    try {
      if (retry) {
        await refresh();
        return;
      }
    } finally {
      if (ref.mounted) {
        print(id);
      }
    }
  }
}
''',
          rules: const <String>{'notifier-rebuild-mounted'},
        ).length,
        1,
      );

      // F-100 + F-102: Conditional/ternary, switch without default, loop, and && short-circuit captures do not credit opener.
      expect(
        _lint(
          '''
Widget buildRowR5(BuildContext context, bool ready, bool needsHost, List<int> items) {
  return InkWell(
    onLongPress: () async {
      ForkMessageActionSession? session;
      if (ready) {
        session = needsHost ? _forkCaptureActionSession(context) : null;
      } else {
        return;
      }
      final action = await showMessageBottomSheet(context: context);
      session?.dispatch(action);
    },
    onTap: () async {
      ForkMessageActionSession? s;
      for (final _ in items) {
        s = _forkCaptureActionSession(context);
      }
      final a = await showMessageBottomSheet(context: context);
      s?.dispatch(a);
    },
  );
}
''',
          file: 'lib/features/chat/presentation/widgets/messages/row_r5.dart',
          rules: const <String>{'message-row-modal-host'},
        ).length,
        2,
      );
    },
  );
}
