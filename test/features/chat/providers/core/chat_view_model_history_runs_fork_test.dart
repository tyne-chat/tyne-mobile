// Fork: tyne-chat/tyne#1425. Random orders of everything that can happen to a
// channel's messages, on the real view model, repository, database and gateway
// handler. After each step in which nothing is under way, the list must be
// right: in order, with no message missing that the phone was told of, and none
// that is gone.
//
// The model of the same thing, `fluxer_app/formal/phone-history/` in tyne,
// proves that the rules are enough; this shows that the app follows them.
//
// HISTORY_RUNS   how many runs (default 60)
// HISTORY_SEED   the first one (default 1); a failure names its own
// HISTORY_OUT    a file to write the runs down in, for `run.sh runs` of the model
// HISTORY_OFTEN  how often some steps happen, if not as below: leave=8,session=0
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/fork_history_recorder.dart';
import '../../../../helpers/fork_message_gap_harness.dart';
import '../../../../helpers/fork_phone_history_harness.dart';

const int _kSteps = 30;

final Map<String, int> _often = <String, int>{
  for (final String step in (Platform.environment['HISTORY_OFTEN'] ?? '').split(
    ',',
  ))
    if (step.split('=') case [final String name, final String weight])
      name: int.parse(weight),
};

class _Run {
  _Run(this.phone, this.random) : _next = phone.server.history.length;

  final PhoneHistory phone;
  final Random random;
  final List<String> story = <String>[];
  final List<Future<void>> _started = <Future<void>>[];
  int _next;

  bool _isScrolling = false;

  /// Whether the server has refused a request in this session.
  bool _wasRefused = false;

  T _one<T>(Iterable<T> from) => from.elementAt(random.nextInt(from.length));

  List<PageCall> get _waiting => <PageCall>[
    for (final PageCall call in phone.server.calls)
      if (!call.isAnswered) call,
  ];

  Iterable<int> get _there => <int>[
    for (final String id in phone.server.historyIds) PhoneHistory.numberOf(id),
  ];

  bool get isAway => phone.state.channelId != kGapChannelId;

  /// What can happen now, each as often as it should.
  Map<String, int> get _steps {
    final PageServer server = phone.server;
    final bool isInBackground = phone.isInBackground;
    return <String, int>{
      'post': 5,
      if (_there.isNotEmpty) 'delete': 4,
      if (server.coming.isNotEmpty) 'hear': 8,
      if (server.leaving.difference(server.coming).isNotEmpty) 'hear gone': 6,
      'write': 2,
      'session': 1,
      if (_waiting.isNotEmpty) 'read': 4,
      if (_waiting.isNotEmpty) 'answer': 8,
      if (_waiting.isNotEmpty) 'fail': 1,
      if (isInBackground) 'to the front': 4,
      if (!isInBackground) ..._readersSteps,
    }..updateAll((String name, int weight) => _often[name] ?? weight);
  }

  Map<String, int> get _readersSteps => <String, int>{
    'to the background': 1,
    if (isAway) 'open': 6,
    if (isAway && _there.isNotEmpty) 'open at': 2,
    if (isAway) 'forget windows': 1,
    if (!isAway) 'leave': 2,
    if (!isAway) 'older': 5,
    if (!isAway) 'newer': 5,
    if (!isAway) 'reload': 1,
    if (!isAway) 'look': 3,
    if (!isAway) 'finger': 3,
    if (!isAway && _there.isNotEmpty) 'jump': 2,
    if (!isAway && phone.state.hasMoreNewerMessages) 'to the newest': 2,
    if (!isAway && phone.shown.length > 100) 'trim': 4,
  };

  Future<void> step() async {
    final Map<String, int> steps = _steps;
    int at = random.nextInt(steps.values.reduce((int a, int b) => a + b));
    final String name = steps.keys.firstWhere((String name) {
      at -= steps[name]!;
      return at < 0;
    });
    final PageServer server = phone.server;
    switch (name) {
      case 'post':
        // A few at once, so that their news can come in any order.
        for (int i = random.nextInt(3); i >= 0; i--) {
          story.add('post $_next');
          server.add(_next++);
        }
      case 'delete':
        final int number = random.nextBool() && phone.shown.any(server.has)
            ? _one(phone.shown.where(server.has))
            : _one(_there);
        story.add('delete $number');
        server.remove(number);
      case 'hear':
        final int number = _one(server.coming);
        final bool write = random.nextBool();
        story.add('hear $number${write ? '' : ', not written yet'}');
        await phone.hear(number, write: write);
      case 'hear gone':
        final int number = _one(server.leaving.difference(server.coming));
        story.add('hear gone $number');
        await phone.hearGone(number);
      case 'write':
        story.add(name);
        await phone.batcher.flush();
      case 'session':
        story.add(name);
        _wasRefused = false;
        await phone.newSession();
      case 'read':
        final PageCall call = _one(_waiting);
        story.add('read ${phone.server.calls.indexOf(call)}');
        await call.read();
      case 'answer' || 'fail':
        final PageCall call = _one(_waiting);
        story.add('$name ${phone.server.calls.indexOf(call)}');
        _wasRefused |= name == 'fail';
        await call.answer(status: name == 'fail' ? 500 : null);
      case 'open':
        _start(name, () => phone.notifier.switchChannel(kGapChannelId));
      case 'open at':
        final int number = _one(_there);
        _start(
          'open at $number',
          () => phone.notifier.switchChannel(
            kGapChannelId,
            targetMessageId: gapHistoryId(number),
          ),
        );
      case 'leave':
        _start(name, () => phone.notifier.switchChannel(kGapOtherChannelId));
      case 'forget windows':
        story.add(name);
        phone.server.recorder?.add('forget');
        phone.notifier.releaseParkedWindows();
      case 'to the background':
        story.add(name);
        phone.isInBackground = true;
      case 'to the front':
        story.add(name);
        phone.isInBackground = false;
      case 'older':
        _start(name, () => phone.notifier.loadMore());
      case 'newer':
        _start(name, () => phone.notifier.loadNewer());
      case 'reload':
        _start(name, () => phone.notifier.reloadCurrentChannel());
      case 'look':
        final bool newest = random.nextBool();
        story.add('look at ${newest ? 'the newest' : 'older ones'}');
        phone.lookAt(newest: newest);
      case 'finger':
        _isScrolling = !_isScrolling;
        story.add('finger ${_isScrolling ? 'down' : 'up'}');
        _scroll();
      case 'jump':
        final int number = _one(_there);
        _start(
          'jump to $number',
          () => phone.notifier.goToRepliedMessage(
            channelId: kGapChannelId,
            messageId: gapHistoryId(number),
          ),
        );
      case 'to the newest':
        _start(name, () => phone.notifier.jumpToLatestMessages());
      case 'trim':
        final List<int> shown = phone.shown;
        final int first = shown[random.nextInt(shown.length ~/ 2)];
        final int last = shown[shown.length - 1 - random.nextInt(50)];
        story.add('trim to $first-$last');
        phone.notifier
          ..trimToNewestWindow()
          ..trimToSpan(
            firstId: gapHistoryId(first),
            lastId: gapHistoryId(last),
          );
    }
    await phone.settle();
    _look();
  }

  void _scroll() => phone.notifier.setUserScrollActive(
    channelId: kGapChannelId,
    active: _isScrolling,
  );

  void _start(String name, Future<void> Function() action) {
    story.add(name);
    final String first = name.split(' ').first;
    if (const <String>{'open', 'leave', 'reload'}.contains(first)) {
      phone.server.recorder?.add(first);
    }
    _started.add(action());
  }

  void _record() {
    final ChatViewState state = phone.state;
    phone.server.recorder?.line(
      flags: isAway
          ? const <String>['closed']
          : <String>[
              'open',
              if (phone.isInBackground) 'waits',
              if (phone.notifier.resyncPending) 'stale',
              if (state.hasMoreMessages) 'moreAbove',
              if (state.hasMoreNewerMessages) 'moreBelow',
            ],
    );
  }

  void _look() {
    _record();
    if (story.isEmpty || isAway) {
      return;
    }
    // While the server cannot be asked what happened meanwhile, nobody knows. In the background, the
    // lists have not heard of the news.
    final String wrong =
        _waiting.isEmpty &&
            !phone.notifier.resyncPending &&
            !phone.isInBackground
        ? phone.wrong
        : '';
    story.last =
        '${story.last}  -> ${_ranges(phone.shown)}'
        '${phone.state.hasMoreMessages ? '' : ' start'}'
        '${phone.state.hasMoreNewerMessages ? '' : ' end'}'
        '${phone.state.isLoading ? ' loading' : ''}'
        '${phone.state.isSyncingMessages ? ' syncing' : ''}'
        '${_waiting.isEmpty ? '' : ' (${_waiting.length} asked)'}';
    expect(wrong, isEmpty, reason: story.join('\n'));
  }

  /// Answers all that is asked, and has the reader look at the channel.
  Future<void> finish() async {
    addTearDown(() => printOnFailure(story.join('\n')));
    _isScrolling = false;
    _scroll();
    if (phone.isInBackground) {
      await phone.comeToFront();
      _record();
    }
    await phone.settle();
    // One answer after the other: what is asked for meanwhile waits as well.
    for (int i = 0; i < 100 && _waiting.isNotEmpty; i++) {
      await _waiting.first.answer();
      await phone.settle();
      _record();
    }
    expect(
      _waiting,
      isEmpty,
      reason: 'it asks without end\n${story.join('\n')}',
    );
    phone.server.holding = false;
    await _started.wait;
    for (final int number in phone.server.coming.toList()) {
      await phone.hear(number);
      _record();
    }
    for (final int number in phone.server.leaving.toList()) {
      await phone.hearGone(number);
      _record();
    }
    story.add('at the end');
    await phone.settle();
    _look();
    // Now that everything is heard and answered, nothing is still on its way, and the list is right even
    // if the app would check it once more. Only after a refusal it waits for the next session or visit.
    final ChatViewState rest = phone.state;
    expect(
      <String>[
        if (rest.isLoading) 'loading',
        if (rest.isSyncingMessages) 'syncing',
        if (rest.isLoadingMore) 'loading older',
        if (rest.isLoadingNewer) 'loading newer',
        if (!isAway && !_wasRefused) phone.wrong,
      ].where((String fault) => fault.isNotEmpty),
      isEmpty,
      reason: story.join('\n'),
    );
    if (phone.notifier.resyncPending) {
      story.add('session');
      await phone.newSession();
      await waitUntil(() => !phone.notifier.resyncPending, 'the check');
      await phone.settle();
    }
    _look();
    if (isAway) {
      phone.server.recorder?.add('open');
    }
    await phone.open();
    story.add('open');
    _look();
    expect(phone.notifier.resyncPending, isFalse);
    expect(phone.shown.isEmpty, _there.isEmpty, reason: story.join('\n'));
  }

  static String _ranges(List<int> numbers) {
    final List<String> parts = <String>[];
    for (int i = 0; i < numbers.length; i++) {
      final int first = numbers[i];
      while (i + 1 < numbers.length && numbers[i + 1] == numbers[i] + 1) {
        i++;
      }
      parts.add(first == numbers[i] ? '$first' : '$first-${numbers[i]}');
    }
    return '[${parts.join(' ')}]';
  }
}

void main() {
  final int runs = int.parse(Platform.environment['HISTORY_RUNS'] ?? '60');
  final int seed = int.parse(Platform.environment['HISTORY_SEED'] ?? '1');
  final String? out = Platform.environment['HISTORY_OUT'];
  final StringBuffer recordings = StringBuffer();
  if (out != null) {
    tearDownAll(() => File(out).writeAsStringSync('$recordings'));
  }
  for (int i = seed; i < seed + runs; i++) {
    test('run $i', () async {
      final Random random = Random(i);
      final PhoneHistory phone = await PhoneHistory.create(
        historyLength: const <int>[0, 3, 40, 60, 130, 320][random.nextInt(6)],
        isRecorded: out != null,
      );
      phone.server.holding = random.nextInt(4) > 0;
      if (phone.server.recorder case final HistoryRecorder recorder) {
        // Also of a run that fails.
        addTearDown(() => recordings.write(recorder.text('run $i') ?? ''));
      }
      final _Run run = _Run(phone, random);
      for (int step = 0; step < _kSteps; step++) {
        await run.step();
      }
      await run.finish();
    });
  }
}
