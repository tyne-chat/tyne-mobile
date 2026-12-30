// Fork: tyne-chat/tyne#1405. One message, in random orders of everything that
// can happen to it: once nothing is on its way any more, the chat must show what
// the server has. The server is played here, by the rules of a TLA+ model
// (fluxer_app/formal/tla/Shown.tla in tyne); the view model, the repository and
// the database are the real ones.
//
// With SHOWN_OUT=<folder> it also writes down every step, as <folder>/phone.tla,
// for tyne's fluxer_app/formal/run.sh, which says whether the model allows what
// the app did. SHOWN_RUNS and SHOWN_SEED choose how many runs, and which. The
// web's twin is ForkShownRuns.test.ts.
@Tags(['slow'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_held_server.dart';
import '../../../../helpers/fork_late_answer_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';

final int _runs = int.parse(Platform.environment['SHOWN_RUNS'] ?? '100');
final int _seed = int.parse(Platform.environment['SHOWN_SEED'] ?? '1');
final String? _out = Platform.environment['SHOWN_OUT'];

/// As in the model's trace-phone.cfg: how often the message changes, and how
/// many requests the app makes.
const int _kChanges = 5;
const int _kRequests = 6;

/// The message after [v] changes, of which number [text] last touched its text.
class _Copy {
  const _Copy(
    this.v,
    this.text,
    this.content, {
    required this.there,
    this.pinned = false,
    this.nonce,
  });

  final int v;
  final int text;
  final String content;
  final bool there;
  final bool pinned;
  final String? nonce;
}

const _Copy _nothing = _Copy(0, 0, '', there: false);

/// A change that is stored and not announced yet: the version it [made], and the
/// [copy] it will announce.
class _Due {
  _Due(this.made, this.by) : copy = made;

  final _Copy made;
  _Copy copy;
  final _Request? by;
  bool read = false;

  /// A send and an edit read the message again before they announce it, and other
  /// changes may come in between.
  bool get mustRead => !read && made.there && made.v == made.text;
}

class _Request {
  _Request(this.number, this.call, this.done);

  final int number;

  /// What the app asked. Once a send is answered, it can ask for the message in
  /// its place.
  HeldCall call;

  /// Ends once the app has done with the answer what it does with it.
  final Future<void> Function() done;
  String stage = 'asked';
  _Copy copy = _nothing;

  /// A new session began after the app asked.
  bool overtaken = false;

  String get kind => call.kind;
}

String _tla(bool value) => value ? 'TRUE' : 'FALSE';

String _editedAt(int text) =>
    DateTime.utc(2026, 12, 27, 20, text, 0, 123).toIso8601String();

class _Run {
  _Run(this._number) : _random = Random(_seed * 100000 + _number);

  final int _number;
  final Random _random;
  late final HeldScene _held;

  final List<String> lines = <String>[];

  /// What was wrong on the screen once nothing was on its way any more.
  String? wrong;

  /// Whether the run got there, with the channel open.
  bool rested = false;

  _Copy _row = _nothing;
  final List<_Due> _due = <_Due>[];
  final List<_Copy> _live = <_Copy>[];
  final List<_Request> _requests = <_Request>[];

  /// Which change made a text that the server has.
  final Map<String, int> _textOf = <String, int>{};
  bool _open = false;
  bool _online = true;
  late final bool _mayBreak = _random.nextBool();

  /// Whether the message is mine. Otherwise somebody else may send it first.
  late final bool _mine = _random.nextBool();
  int _breaks = 0;

  /// The connection came back while a page was out: another one follows it.
  bool _again = false;

  ChatViewState get _state => lateAnswerState(_held.scene);

  Iterable<_Request> get _outstanding =>
      _requests.where((_Request r) => r.stage != 'done');

  bool _isOut(String kind) => _outstanding.any((_Request r) => r.kind == kind);

  // ---- The server ----

  Map<String, Object?> _wire(_Copy copy) => <String, Object?>{
    ...paginationMessageJson(
      id: HeldScene.messageId,
      channelId: kGapChannelId,
      authorId: 'me',
    ),
    'content': copy.content,
    'nonce': copy.nonce,
    'pinned': copy.pinned,
    'edited_timestamp': copy.text > 1 ? _editedAt(copy.text) : null,
    'version': copy.v,
    // Says which copy it is, and has to come and go with the rest.
    'embeds': <Object?>[
      <String, Object?>{'type': 'rich', 'title': 'v${copy.v}'},
    ],
  };

  List<Map<String, Object?>> _page(HeldCall call, _Copy copy) {
    // After a reconnect the phone may ask only for what is newer than its newest
    // message.
    final Object? after = call.body['after'];
    return <Map<String, Object?>>[
      for (final Map<String, Object?> message in _held.page(
        copy.there ? _wire(copy) : null,
      ))
        if (after == null ||
            BigInt.parse(message['id']! as String) >
                BigInt.parse(after as String))
          message,
    ];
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

  void _store(String kind, {_Request? by, String? content, String? nonce}) {
    final int v = _row.v + 1;
    final bool text = kind == 'send' || kind == 'edit';
    _row = _Copy(
      v,
      text ? v : _row.text,
      text ? content ?? 'text $v' : _row.content,
      there: kind != 'delete',
      pinned: kind == 'pin' ? !_row.pinned : _row.pinned,
      nonce: nonce ?? _row.nonce,
    );
    _textOf[_row.content] = _row.text;
    if (kind != 'embed') {
      _due.add(_Due(_row, by));
    } else if (_online) {
      _live.add(_row);
    }
  }

  // ---- What the list shows ----

  Message? get _shown {
    final List<Message> copies = <Message>[
      for (final Message m in _state.messages)
        if (m.id == HeldScene.messageId &&
            m.deliveryState == MessageDeliveryState.sent)
          m,
    ];
    expect(copies.length, lessThan(2), reason: 'run $_number: listed twice');
    return copies.firstOrNull;
  }

  /// A text of mine that the server has not confirmed counts as [_kChanges] plus
  /// the number of the edit.
  int _textShown(Message message) {
    final int? text = _textOf[message.content];
    final bool confirmed =
        text != null &&
        (text == 1 ||
            !message.content.startsWith('mine') ||
            // The database keeps edit times to the second.
            message.editedTimestamp
                    ?.difference(DateTime.parse(_editedAt(text)))
                    .inSeconds ==
                0);
    return confirmed
        ? text
        : _kChanges + int.parse(message.content.split(' ').last);
  }

  /// [message] in the model's words.
  String _copyOf(Message? message) {
    final String v = message?.embeds.single.title?.substring(1) ?? '0';
    final int text = message == null ? 0 : _textShown(message);
    return '[v |-> $v, text |-> $text, there |-> ${_tla(message != null)}]';
  }

  Future<Message?> get _stored =>
      lateAnswerStored(_held.scene, HeldScene.messageId);

  /// Notes a step, with what the list shows and what the database has after it.
  Future<void> _line(String step, [String detail = '']) async {
    final String stored = _copyOf(await _stored);
    lines.add(
      '[o |-> "$step"$detail, open |-> ${_tla(_open)}, '
      'seen |-> ${_copyOf(_shown)}, stored |-> $stored]',
    );
  }

  // ---- The app ----

  /// Nobody waits for a page that the app asks for by itself.
  Future<void> _pageShown() => waitUntil(
    () => !_state.isLoading && !_state.isSyncingMessages,
    'run $_number: the page to be shown',
  );

  /// Notes the request that [start] makes.
  Future<void> _asks(String kind, Future<void>? Function() start) async {
    final int before = _held.server.calls.length;
    final Future<void>? done = start();
    await waitUntil(
      () => _held.server.calls.length > before,
      'run $_number: the $kind to be asked, after ${lines.lastOrNull}',
    );
    _note(_held.server.calls.last, done == null ? _pageShown : () => done);
    expect(_requests.last.kind, kind);
    await paginationFlushAsync();
  }

  void _note(HeldCall call, Future<void> Function() done) {
    expect(call.body['before'], isNull, reason: 'run $_number: older messages');
    _requests.add(_Request(_requests.length + 1, call, done));
  }

  Future<void> _ask(String kind, Future<void> Function() start) async {
    await _asks(kind, start);
    await _line('ask', ', k |-> "$kind"');
  }

  Future<void> _hear(_Copy copy) async {
    if (!copy.there) {
      await lateAnswerGatewayDelete(_held.scene, HeldScene.messageId);
    } else if (copy.v == 1) {
      await lateAnswerGatewayCreate(_held.scene, _wire(copy));
    } else {
      await lateAnswerGatewayUpdate(_held.scene, _wire(copy));
    }
  }

  Future<void> _answer(_Request request) async {
    final bool page = request.kind == 'page';
    request.stage = 'done';
    _open = _open || page;
    final int looks = _held.server.looks.length;
    final bool asksAgain =
        request.overtaken &&
        (request.kind == 'send' || request.kind == 'look') &&
        request.copy.there;
    Future<void> arrive() async {
      if (request.copy.there || page) {
        request.call.answer(
          page ? _page(request.call, request.copy) : _wire(request.copy),
        );
      } else {
        request.call.notFound();
      }
      await request.done();
      if (asksAgain) {
        await waitUntil(
          () => _held.server.looks.length > looks,
          'run $_number: the app to ask for the message',
        );
        request
          ..call = _held.server.looks.last
          ..copy = _nothing
          ..overtaken = false
          ..stage = 'asked';
      }
      await paginationFlushAsync();
      expect(
        _held.server.looks,
        hasLength(asksAgain ? looks + 1 : looks),
        reason: 'run $_number: how often the app asks for the message',
      );
    }

    if (page && _again) {
      _again = false;
      await _asks('page', () {
        unawaited(arrive());
        return null;
      });
    } else {
      await arrive();
    }
  }

  Future<void> _reconnect() async {
    _online = true;
    if (_open) {
      await _held.readNewest();
    }
    if (_row.there) {
      // The new session tells which message is the channel's newest.
      await _held.scene.db.channelDao.upsertChannel(
        ChannelsCompanion.insert(
          id: kGapChannelId,
          guildId: 'guild-1',
          name: 'lounge',
          lastMessageId: Value<String?>(HeldScene.messageId),
        ),
      );
    }
    for (final _Request request in _outstanding) {
      request.overtaken = true;
    }
    _again = _isOut('page');
    if (_again || !_open) {
      _held.beginSession();
      await paginationFlushAsync();
    } else {
      await _asks('page', () {
        _held.beginSession();
        return null;
      });
    }
  }

  // ---- The run ----

  /// Everything that can happen next.
  List<Future<void> Function()> _acts() {
    final bool room =
        _kRequests - _requests.length >
        1 - _breaks + (_online ? 0 : 1) + (_again ? 1 : 0);
    return <Future<void> Function()>[
      for (final String kind in <String>[
        'send',
        'edit',
        'embed',
        'pin',
        'delete',
      ])
        if (_possible(kind) &&
            !(kind == 'send' && (_mine || _isOut('send'))) &&
            (kind != 'delete' || _random.nextDouble() < 0.4))
          () async {
            _store(kind, nonce: kind == 'send' ? 'elsewhere' : null);
            await _line('change', ', k |-> "$kind"');
          },
      for (final _Due change in _due)
        if (change.mustRead)
          () async {
            change
              ..read = true
              ..copy = _row.there ? _row : change.copy;
            change.by?.copy = change.copy;
            await _line('reread', ', v |-> ${change.made.v}');
          }
        else
          () async {
            _due.remove(change);
            if (_online) {
              _live.add(change.copy);
            }
            change.by?.stage = 'answered';
            await _line('announce', ', v |-> ${change.made.v}');
          },
      if (room && _online && !_isOut('page'))
        () => _ask(
          'page',
          () => _open
              ? _held.scene.notifier.reloadCurrentChannel()
              : _held.scene.notifier.switchChannel(kGapChannelId),
        ),
      if (room && _open && _row.v == 0 && !_isOut('send'))
        () => _ask(
          'send',
          () => _held.scene.notifier.sendMessage(text: 'mine s'),
        ),
      if (room && _open && _shown != null && _row.v < _kChanges)
        () async {
          final int number = _requests.length + 1;
          await _ask('edit', () async {
            _held.scene.notifier.startEdit(_shown!);
            await _held.scene.notifier.saveEditedMessage(text: 'mine $number');
          });
        },
      for (final _Request request in _outstanding) ..._actsOf(request),
      if (_live.isNotEmpty)
        () async {
          await _hear(_live.removeAt(0));
          await _line('hear');
        },
      if (_online && _mayBreak && _breaks == 0)
        () async {
          _breaks++;
          _online = false;
          _live.clear();
          await _line('break');
        },
      if (!_online)
        () async {
          await _reconnect();
          await _line('reconnect');
        },
    ];
  }

  /// What the server can do with [request], and the answer that arrives.
  List<Future<void> Function()> _actsOf(_Request request) {
    final String which = ', r |-> ${request.number}';
    final String kind = request.kind;
    final bool asked = request.stage == 'asked';
    return <Future<void> Function()>[
      if (asked && (kind == 'page' || kind == 'look'))
        () async {
          request
            ..copy = _row
            ..stage = 'answered';
          await _line('serve', which);
        },
      if (asked && (kind == 'send' || kind == 'edit') && _possible(kind))
        () async {
          _store(
            kind,
            by: request,
            content: request.call.body['content']! as String,
            nonce: request.call.body['nonce'] as String?,
          );
          request
            ..copy = _row
            ..stage = 'stored';
          await _line('serve', which);
        },
      if (asked &&
          kind == 'edit' &&
          (!_possible('edit') || _random.nextDouble() < 0.15))
        () async {
          request.stage = 'done';
          request.call.refuse();
          await request.done();
          await paginationFlushAsync();
          await _line('refuse', which);
        },
      if (request.stage == 'answered')
        () async {
          await _answer(request);
          await _line('answer', which);
        },
    ];
  }

  Future<void> play() async {
    _held = await HeldScene.create(historyLength: 3);
    while (true) {
      // Now and then the app asks for one more page by itself after a reconnect.
      while (_held.server.calls.length > _requests.length) {
        _note(_held.server.calls[_requests.length], _pageShown);
        expect(_requests.last.kind, 'page');
        await _line('ask', ', k |-> "page"');
      }
      if (_requests.length > _kRequests) {
        lines.clear(); // more than the model counts
        break;
      }
      // Reconnected right after opening, the phone does not know yet that the
      // reader is at the newest message. Then it asks only about the stretch of
      // history that it shows, and neither adds nor removes anything below it.
      // The model has no such stretches, so the run ends here.
      if (_requests.lastOrNull?.call.body['around'] != null) {
        break;
      }
      final List<Future<void> Function()> acts = _acts();
      if (acts.isEmpty) {
        rested = _open;
        wrong = _open ? await _whatIsWrong() : null;
        break;
      }
      await acts[_random.nextInt(acts.length)]();
    }
    await _finish();
  }

  Future<String?> _whatIsWrong() async {
    final String? onScreen = _unlikeTheServer(_shown);
    if (onScreen != null) {
      return 'the screen $onScreen';
    }
    final String? inDatabase = _unlikeTheServer(await _stored);
    if (inDatabase != null) {
      return 'the database $inDatabase';
    }
    return _state.messages.any(
          (Message m) => m.deliveryState != MessageDeliveryState.sent,
        )
        ? 'still shows the pending copy'
        : null;
  }

  String? _unlikeTheServer(Message? message) {
    if ((message != null) != _row.there) {
      return '${message == null ? 'lacks' : 'has'} the message, unlike the '
          'server';
    }
    if (message != null &&
        (message.embeds.single.title != 'v${_row.v}' ||
            message.content != _row.content)) {
      return 'has ${message.embeds.single.title} "${message.content}", the '
          'server v${_row.v} "${_row.content}"';
    }
    return null;
  }

  /// Lets go what is still out, so that nothing of this run reaches the next.
  Future<void> _finish() async {
    Iterable<HeldCall> waiting() => <HeldCall>[
      ..._held.server.calls,
      ..._held.server.looks,
    ].where((HeldCall call) => !call.isAnswered);
    while (waiting().isNotEmpty) {
      for (final HeldCall call in waiting().toList()) {
        if (call.kind == 'page') {
          call.answer(_page(call, _row));
        } else if (call.kind == 'look' && _row.there) {
          call.answer(_wire(_row));
        } else {
          call.refuse();
        }
      }
      await paginationFlushAsync();
      // The app may have asked for one more page.
      if (waiting().isEmpty) {
        await _pageShown();
        await paginationFlushAsync();
      }
    }
    await Future.wait<void>(<Future<void>>[
      for (final _Request request in _requests) request.done(),
    ]);
    await paginationFlushAsync();
    _held.scene.container.dispose();
    await _held.scene.db.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const int atOnce = 25;
  final List<_Run> runs = <_Run>[];

  for (int first = 1; first <= _runs; first += atOnce) {
    final int last = min(first + atOnce - 1, _runs);
    test('the chat shows what the server has once nothing is on its way, '
        'runs $first to $last', () async {
      for (int number = first; number <= last; number++) {
        final _Run run = _Run(number);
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
    expect(
      runs.where((_Run run) => run.rested).length,
      greaterThan(_runs ~/ 2),
      reason: 'runs that opened the channel and came to rest',
    );
    if (_out case final String folder) {
      final String traces = <String>[
        for (final _Run run in runs)
          if (run.lines.isNotEmpty) '<<\n  ${run.lines.join(',\n  ')}>>',
      ].join(',\n');
      Directory(folder).createSync(recursive: true);
      File('$folder/phone.tla').writeAsStringSync(
        '---- MODULE Traces ----\n\\* model: phone\nEXTENDS Naturals\n'
        'Traces == <<\n$traces\n>>\n====\n',
      );
    }
  });
}
