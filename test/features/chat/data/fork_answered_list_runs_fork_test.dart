// Fork: tyne-chat/tyne#1412. One message and a list that asks for it by itself,
// a channel's pins or my mentions, in random orders of everything that can
// happen to them: once nothing is on its way any more, the list must have what
// the server has. The server is played here, by the rules of a TLA+ model
// (fluxer_app/formal/tla/Lists.tla in tyne); the event handler, the
// repositories, the providers and the database are the real ones.
//
// With SHOWN_OUT=<folder> it also writes down every step, as
// <folder>/phone-pins.tla and phone-mentions.tla, for tyne's
// fluxer_app/formal/run.sh, which says whether the model allows what the app
// did. SHOWN_RUNS and SHOWN_SEED choose how many runs, and which. The web's twin
// is ForkListRuns.test.ts.
@Tags(['slow'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/features/chat/data/channel_pins_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/channel/details_providers.dart';
import 'package:fluxer_app/features/notifications/providers/notifications_providers.dart';

import '../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../helpers/fork_held_server.dart';
import '../../../helpers/fork_late_answer_harness.dart';
import '../../../helpers/fork_message_gap_harness.dart';

final int _runs = int.parse(Platform.environment['SHOWN_RUNS'] ?? '100');
final int _seed = int.parse(Platform.environment['SHOWN_SEED'] ?? '1');
final String? _out = Platform.environment['SHOWN_OUT'];

/// As in the model's trace-phone-pins.cfg: how often the message changes.
const int _kChanges = 5;

/// A run has fifty steps at most, unless the app keeps on asking.
const int _kLongest = 200;

/// The app takes a page of mentions for the last one unless it is full.
const int _kFullPage = 50;

/// The message after [v] changes, of which number [text] last touched its text.
class _Copy {
  const _Copy(this.v, this.text, {required this.there, this.pinned = false});

  final int v;
  final int text;
  final bool there;
  final bool pinned;
}

const _Copy _nothing = _Copy(0, 0, there: false);

/// A change that is stored and not announced yet: the version it [made], and the
/// [copy] it will announce.
class _Due {
  _Due(this.made) : copy = made;

  final _Copy made;
  _Copy copy;
  bool read = false;

  /// A send and an edit read the message again before they announce it.
  bool get mustRead => !read && made.there && made.v == made.text;
}

class _Request {
  _Request(this.call, {required this.more});

  final HeldCall call;
  final bool more;

  /// What the server answers, once it has read its list: the message or its
  /// absence, and what is further down, `nothing`, `others` or `it`.
  ({_Copy copy, String next})? answer;
}

String _tla(bool value) => value ? 'TRUE' : 'FALSE';

/// The list as the app has it, and how the app asks for it.
abstract class _List {
  _List(this.held);

  final HeldScene held;

  ProviderContainer get container => held.scene.container;

  String get name;
  List<HeldCall> get calls;
  bool get isLoaded;

  /// Whether the list can be closed, or somebody can ask for it once more.
  bool get closes;
  bool get asksAgain;
  Future<Iterable<Message>> entries();
  void open();
  void close();
  void askAgain();
  void more();
  Object page(List<Map<String, Object?>> messages, {required bool hasMore});
}

class _Pins extends _List {
  _Pins(super.held);

  ProviderSubscription<AsyncValue<ChannelPinsState>>? _open;

  @override
  String get name => 'pins';
  @override
  List<HeldCall> get calls => held.server.pins;
  @override
  bool get closes => true;
  @override
  bool get asksAgain => false;
  @override
  bool get isLoaded => _open?.read().hasValue ?? false;
  @override
  Future<Iterable<Message>> entries() async => <Message>[
    for (final PinnedMessageEntry entry
        in _open?.read().value?.items ?? const <PinnedMessageEntry>[])
      entry.message,
  ];
  @override
  void open() =>
      _open = container.listen(channelPinsProvider(kGapChannelId), (_, _) {});
  @override
  void close() {
    _open?.close();
    _open = null;
  }

  @override
  void askAgain() => throw UnsupportedError('pins have nothing to pull down');
  @override
  void more() => unawaited(
    container.read(channelPinsProvider(kGapChannelId).notifier).loadMore(),
  );
  @override
  Object page(List<Map<String, Object?>> messages, {required bool hasMore}) =>
      <String, Object?>{
        'items': <Object?>[
          for (final Map<String, Object?> message in messages)
            <String, Object?>{
              'message': <String, Object?>{...message, 'pinned': true},
              'pinned_at': message['timestamp'],
            },
        ],
        'has_more': hasMore,
      };
}

class _Mentions extends _List {
  _Mentions(super.held) {
    container.listen(mentionFeedCoordinatorProvider, (_, _) {});
  }

  MentionFeedCoordinator get _feed =>
      container.read(mentionFeedCoordinatorProvider.notifier);

  @override
  String get name => 'mentions';
  @override
  List<HeldCall> get calls => held.server.mentions;
  @override
  bool get closes => false;
  @override
  bool get asksAgain => true;
  @override
  bool get isLoaded => container.read(mentionFeedCoordinatorProvider).fetched;

  /// The feed is a list of ids, and shows what the database has of them.
  @override
  Future<Iterable<Message>> entries() async => <Message>[
    for (final NotificationMentionFeedData row
        in await held.scene.db.notificationDao.getMentionFeedOrdered())
      if (row.messageId == HeldScene.messageId)
        ?await lateAnswerStored(held.scene, row.messageId),
  ];
  @override
  void open() => unawaited(_feed.refresh());
  @override
  void close() => throw UnsupportedError('the feed is never emptied');
  @override
  void askAgain() => unawaited(_feed.refresh());
  @override
  void more() =>
      unawaited(_feed.loadMorePage(beforeMessageId: gapHistoryId(0)));
  @override
  Object page(List<Map<String, Object?>> messages, {required bool hasMore}) =>
      messages;
}

class _Run {
  _Run(this._of, this._number) : _random = Random(_seed * 100000 + _number);

  final _List Function(HeldScene held) _of;
  final int _number;
  final Random _random;
  late final HeldScene _held;
  late final _List _list;

  final List<String> lines = <String>[];

  /// What was wrong with the list once nothing was on its way any more.
  String? wrong;

  _Copy _row = _nothing;
  final List<_Due> _due = <_Due>[];
  final List<_Copy> _live = <_Copy>[];
  bool _online = true;
  int _breaks = 0;
  late final bool _mayBreak = _random.nextDouble() < 0.4;

  /// The message is on the server's list, as far as that depends on a worker.
  late bool _filed = _isPins;
  bool _open = false;
  int _closes = 0;
  int _pulls = 0;

  /// What is further down than the list is loaded.
  String _beyond = 'nothing';

  /// The request that counts, and those that do not any more.
  _Request? _request;
  final List<_Request> _overtaken = <_Request>[];
  int _taken = 0;

  bool get _isPins => _list.name == 'pins';

  // ---- The server ----

  Map<String, Object?> _wire(_Copy copy) => <String, Object?>{
    ...paginationMessageJson(
      id: HeldScene.messageId,
      channelId: kGapChannelId,
      authorId: 'other',
    ),
    'content': 'text ${copy.text}',
    'pinned': copy.pinned,
    'edited_timestamp': copy.text > 1
        ? DateTime.utc(2026, 12, 27, 20, copy.text, 0, 123).toIso8601String()
        : null,
    'version': copy.v,
    'mentions': <Object?>[
      if (!_isPins)
        <String, Object?>{
          'id': 'me',
          'username': 'user-me',
          'discriminator': '0001',
          'flags': 0,
        },
    ],
    // They say which copy it is, and have to come and go with the rest.
    'embeds': <Object?>[
      <String, Object?>{'type': 'rich', 'title': 'v${copy.v}'},
    ],
    if (copy.v.isOdd) 'subprofile': <String, Object?>{'id': '7', 'name': 'Fox'},
  };

  List<Map<String, Object?>> _others(int count, int Function(int index) at) =>
      <Map<String, Object?>>[
        for (int i = 0; i < count; i++)
          <String, Object?>{
            ...paginationMessageJson(
              id: gapHistoryId(at(i)),
              channelId: kGapChannelId,
              authorId: 'other',
            ),
            'version': 1,
          },
      ];

  bool get _onServer => _row.there && _filed && (!_isPins || _row.pinned);

  Object _page(_Request request) {
    final (:_Copy copy, :String next) = request.answer!;
    final List<Map<String, Object?>> message = <Map<String, Object?>>[
      if (copy.there) _wire(copy),
    ];
    if (request.more) {
      return _list.page(<Map<String, Object?>>[
        ...message,
        ..._others(1, (_) => -1000),
      ], hasMore: false);
    }
    final int length = next == 'nothing' || _isPins ? 2 : _kFullPage;
    return _list.page(<Map<String, Object?>>[
      ...message,
      if (next == 'it')
        ..._others(length, (int i) => 1000 - i)
      else
        ..._others(length - message.length, (int i) => -1 - i),
    ], hasMore: next != 'nothing');
  }

  bool _possible(String kind) {
    if (_row.v >= _kChanges) {
      return false;
    }
    if (kind == 'send') {
      return _row.v == 0;
    }
    return _row.there &&
        !_due.any(
          (_Due d) =>
              d.made.v == 1 || (kind == 'embed' && d.made.v == _row.text),
        );
  }

  void _store(String kind) {
    final int v = _row.v + 1;
    _row = _Copy(
      v,
      kind == 'send' || kind == 'edit' ? v : _row.text,
      there: kind != 'delete',
      pinned: kind == 'pin' ? !_row.pinned : _row.pinned,
    );
    if (kind != 'embed') {
      _due.add(_Due(_row));
    } else if (_online) {
      _live.add(_row);
    }
  }

  // ---- The app ----

  Future<void> _hear(_Copy copy) async {
    if (!copy.there) {
      await (_random.nextBool()
          ? lateAnswerGatewayDelete(_held.scene, HeldScene.messageId)
          : lateAnswerGatewayDeleteBulk(_held.scene, <String>[
              HeldScene.messageId,
            ]));
    } else if (copy.v == 1) {
      await lateAnswerGatewayCreate(_held.scene, _wire(copy));
    } else {
      await lateAnswerGatewayUpdate(_held.scene, _wire(copy));
    }
  }

  /// Which copy [message] is.
  _Copy _copyOf(Message? message) {
    if (message == null) {
      return _nothing;
    }
    final int v = int.parse(message.embeds.single.title!.substring(1));
    expect(
      message.personaName,
      v.isOdd ? 'Fox' : null,
      reason: 'run $_number: two copies are mixed\n${lines.join('\n')}',
    );
    return _Copy(v, int.parse(message.content.split(' ').last), there: true);
  }

  Future<_Copy> get _seen async {
    final List<Message> copies = <Message>[
      for (final Message message in await _list.entries())
        if (message.id == HeldScene.messageId) message,
    ];
    expect(copies.length, lessThan(2), reason: 'run $_number: listed twice');
    return _copyOf(copies.firstOrNull);
  }

  /// Does [act], and notes what the list and the database have after it.
  Future<void> _step(
    String name,
    String detail,
    Future<void> Function() act,
  ) async {
    await act();
    await paginationFlushAsync();
    while (_taken < _list.calls.length) {
      if (_request case final _Request last) {
        _overtaken.add(last);
      }
      _request = _Request(_list.calls[_taken++], more: name == 'more');
    }
    String tla(_Copy copy) =>
        '[v |-> ${copy.v}, text |-> ${copy.text}, there |-> ${_tla(copy.there)}]';
    final _Copy stored = _copyOf(
      await lateAnswerStored(_held.scene, HeldScene.messageId),
    );
    lines.add(
      '[o |-> "$name"$detail, open |-> ${_tla(_open)}, '
      'loaded |-> ${_tla(_list.isLoaded)}, seen |-> ${tla(await _seen)}, '
      'stored |-> ${tla(stored)}]',
    );
  }

  // ---- The run ----

  /// Everything that can happen next.
  List<Future<void> Function()> _acts() {
    final List<Future<void> Function()> acts = <Future<void> Function()>[];
    void may(String name, String detail, Future<void> Function() act) =>
        acts.add(() => _step(name, detail, act));

    for (final String kind in <String>[
      'send',
      'edit',
      'embed',
      'pin',
      'delete',
    ]) {
      if (_possible(kind) && (kind != 'delete' || _random.nextDouble() < 0.3)) {
        may('change', ', k |-> "$kind"', () async => _store(kind));
      }
    }
    if (_row.v > 0 && !_filed) {
      may('file', '', () async => _filed = true);
    }
    for (final _Due change in _due) {
      final String which = ', v |-> ${change.made.v}';
      if (change.mustRead) {
        may('reread', which, () async {
          change
            ..read = true
            ..copy = _row.there ? _row : change.copy;
        });
      } else {
        may('announce', which, () async {
          _due.remove(change);
          if (_online) {
            _live.add(change.copy);
          }
        });
      }
    }
    if (_live.isNotEmpty) {
      may('hear', '', () => _hear(_live.removeAt(0)));
    }
    _mayAsk(may);
    if (_request case final _Request request) {
      _mayAnswer(request, may);
    }
    for (final _Request late in _overtaken) {
      if (late.answer case (:final _Copy copy, next: _)) {
        may('late', ', v |-> ${copy.v}', () async {
          _overtaken.remove(late);
          late.call.answer(_page(late));
        });
      } else {
        may('serve late', '', () async {
          late.answer = (copy: _onServer ? _row : _nothing, next: 'nothing');
        });
      }
    }
    if (_online && _mayBreak && _breaks == 0 && _random.nextDouble() < 0.15) {
      may('break', '', () async {
        _online = false;
        _breaks++;
        _live.clear();
      });
    }
    // By the time the app is back, the server has filed what was sent meanwhile.
    if (!_online && (_row.v == 0 || _filed)) {
      may('reconnect', '', () async {
        _online = true;
        if (_request case final _Request last) {
          _overtaken.add(last);
          _request = null;
        }
        _held.beginSession();
      });
    }
    return acts;
  }

  void _mayAsk(void Function(String, String, Future<void> Function()) may) {
    // As in the model, one request at a time is overtaken by another.
    final bool mayOvertake = _online && _overtaken.isEmpty;
    if (mayOvertake && !_open) {
      may('open', '', () async {
        _open = true;
        _list.open();
      });
    }
    if (_open && _list.closes && _closes < 2) {
      may('close', '', () async {
        _open = false;
        _closes++;
        _beyond = 'nothing';
        _list.close();
      });
    }
    if (mayOvertake && _open && _list.asksAgain && _pulls < 2) {
      may('again', '', () async {
        _pulls++;
        _list.askAgain();
      });
    }
    if (_online &&
        _open &&
        _request == null &&
        _list.isLoaded &&
        _beyond != 'nothing') {
      may('more', '', () async => _list.more());
    }
  }

  void _mayAnswer(
    _Request request,
    void Function(String, String, Future<void> Function()) may,
  ) {
    if (request.answer case (copy: _, :final String next)) {
      may('answer', '', () async {
        _request = null;
        _beyond = _open ? next : 'nothing';
        request.call.answer(_page(request));
      });
      return;
    }
    final bool isOld =
        !_due.any((_Due d) => d.made.v == 1) &&
        !_live.any((_Copy copy) => copy.v == 1);
    final bool mayBeBeyond = _onServer && (_isPins || isOld);
    for (final String next in <String>[
      'nothing',
      if (!request.more) 'others',
      if (!request.more && mayBeBeyond) 'it',
    ]) {
      may('serve', ', next |-> "$next"', () async {
        final bool has =
            _onServer && next != 'it' && (!request.more || _beyond == 'it');
        request.answer = (copy: has ? _row : _nothing, next: next);
      });
    }
  }

  Future<void> play() async {
    _held = await HeldScene.create(historyLength: 3);
    _list = _of(_held);
    while (true) {
      final List<Future<void> Function()> acts = _acts();
      if (acts.isEmpty) {
        wrong = await _whatIsWrong();
        break;
      }
      if (lines.length == _kLongest) {
        wrong = 'does not come to rest';
        break;
      }
      await acts[_random.nextInt(acts.length)]();
    }
    await _finish();
  }

  Future<String?> _whatIsWrong() async {
    if (!_open) {
      return null;
    }
    if (!_list.isLoaded) {
      return 'waits for nothing';
    }
    final _Copy seen = await _seen;
    if (!seen.there) {
      // The open pins do not follow what others pin (tyne-chat/tyne#1483).
      return _onServer && _beyond != 'it' && !_isPins
          ? 'lacks v${_row.v}'
          : null;
    }
    if (_beyond == 'it') {
      return 'has the message above its place';
    }
    return !_row.there || seen.v != _row.v || seen.text != _row.text
        ? 'has v${seen.v}, the server v${_row.v} (${_row.there})'
        : null;
  }

  /// Lets go what is still out, so that nothing of this run reaches the next.
  Future<void> _finish() async {
    if (_open && _list.closes) {
      _list.close();
    }
    Iterable<HeldCall> waiting() =>
        _list.calls.where((HeldCall call) => !call.isAnswered);
    while (waiting().isNotEmpty) {
      waiting().first.refuse();
      await paginationFlushAsync();
    }
    _held.scene.container.dispose();
    await _held.scene.db.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const int atOnce = 25;

  for (final (String name, _List Function(HeldScene held) of)
      in <(String, _List Function(HeldScene held))>[
        ('pins', _Pins.new),
        ('mentions', _Mentions.new),
      ]) {
    final List<_Run> runs = <_Run>[];
    group(name, () {
      for (int first = 1; first <= _runs; first += atOnce) {
        final int last = min(first + atOnce - 1, _runs);
        test('have what the server has once nothing is on its way, '
            'runs $first to $last', () async {
          for (int number = first; number <= last; number++) {
            final _Run run = _Run(of, number);
            await run.play();
            runs.add(run);
            expect(
              run.wrong,
              isNull,
              reason: 'run $number of seed $_seed:\n${run.lines.join('\n')}',
            );
          }
        });
      }

      tearDownAll(() {
        if (_out case final String folder) {
          final String traces = <String>[
            for (final _Run run in runs) '<<\n  ${run.lines.join(',\n  ')}>>',
          ].join(',\n');
          Directory(folder).createSync(recursive: true);
          File('$folder/phone-$name.tla').writeAsStringSync(
            '---- MODULE Traces ----\n\\* model: phone-$name\n'
            'EXTENDS Naturals\nTraces == <<\n$traces\n>>\n====\n',
          );
        }
      });
    });
  }
}
