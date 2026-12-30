// Fork: tyne-chat/tyne#1425. Writes down what happens to a channel's history on
// the phone, in the steps of its model (`fluxer_app/formal/phone-history/` in
// tyne), with what the list shows after them:
//
//     hearCreate 7, store 0 | open moreAbove | 3 4 5 7
//
// `Runs.lean` there says whether the model allows it. The model knows nothing
// of what the app does by itself, such as putting a page into the list: that
// is tried out there.
//
// A page has fifty messages, and the model can only follow a few. So messages
// that are neighbours and share all that happens become one.
import 'dart:math';

/// One request to the server, of a page as the model has it: a reload of the
/// window can take several.
class RecordedRequest {
  RecordedRequest._(this._page, this._sharedWith);

  final _Page? _page;

  /// The one before it that goes to the server for both: the app does not ask
  /// for a page that is on its way already, unless a session began meanwhile
  /// or a message came (tyne-chat/tyne#1462).
  final RecordedRequest? _sharedWith;
  bool _isSent = false;
  bool _isRead = false;
  bool _isStored = false;
  bool _hasFailed = false;
}

class _Page {
  _Page(this.number, this.kind);

  final int number;
  final String kind;
  final List<RecordedRequest> requests = <RecordedRequest>[];

  /// How many requests a reload of the window begins with: the app asks around
  /// every 99th message of it (`reconcileParamsListForVisibleWindow`), for two
  /// pages at a time. One more belongs to the next reload.
  int planned = 1;

  /// What the server put into it, and for a reload the window that it is for.
  int? first;
  int? last;

  /// When it was read: how often the server had changed, and in which line.
  int? serverWas;
  int? line;
  _Step? stored;
  bool isOver = false;

  void reach(List<int> messages) {
    for (final int message in messages) {
      first = min(first ?? message, message);
      last = max(last ?? message, message);
    }
  }
}

class _Step {
  _Step(this.words, {this.messages = const <int>[], this.page, this.end});

  /// With the number of the request, if it is about one.
  final String words;

  /// The numbers of messages that follow.
  final List<int> messages;

  /// For the page that the server puts together, whose ends follow.
  final _Page? page;

  /// A last word.
  final String? end;

  List<int> get _ends => switch (page) {
    final _Page page => <int>[?page.first, ?page.last],
    null => messages,
  };

  /// Where a message is not treated as the one before it.
  Iterable<int> get cuts sync* {
    if (page != null) {
      if (page!.first case final int first) {
        yield* <int>[first, page!.last! + 1];
      }
    } else {
      for (final int message in messages) {
        yield* <int>[message, message + 1];
      }
    }
  }

  String text(int Function(int) block) => <String>[
    words,
    for (final int message in _ends) '${block(message)}',
    ?end,
  ].join(' ');
}

typedef _Line = ({List<_Step> steps, List<String> flags, List<int> shown});

class HistoryRecorder {
  HistoryRecorder({required this.historyLength, required this.shown});

  /// So many messages were there before.
  final int historyLength;

  /// The numbers of the messages in the list.
  final List<int> Function() shown;

  final List<_Line> _lines = <_Line>[];
  List<_Step> _steps = <_Step>[];
  final List<_Page> _pages = <_Page>[];
  int _serverIs = 0;
  final Map<String, RecordedRequest> _onItsWay = <String, RecordedRequest>{};
  late int _next = historyLength;

  /// Why the recording ends before the run: the model has no word for that.
  String? ended;

  static const int _requests = 4;
  static const int _messages = 24;

  void add(String step, [int? message]) =>
      _steps.add(_Step(step, messages: <int>[?message]));

  void post(int message) {
    _serverIs++;
    _next = max(_next, message + 1);
    add('post', message);
  }

  void delete(int message) {
    _serverIs++;
    add('delete', message);
  }

  void hearCreate(int message) {
    _onItsWay.clear();
    add('hearCreate', message);
  }

  /// The app has told its lists of [message], and that [previous] was the channel's last message
  /// before. They go by it, though it does not show (tyne-chat/tyne#1463).
  void toldOf(int message, {required int? previous}) {
    final int heard = _steps.lastIndexWhere(
      (_Step step) =>
          step.words == 'hearCreate' && step.messages.single == message,
    );
    _steps[heard] = _Step(
      'hearCreate',
      messages: <int>[message, ?previous],
      end: previous == null ? 'none' : null,
    );
  }

  void newSession(int? last) {
    _onItsWay.clear();
    _steps.add(_Step('newSession', messages: <int>[?last]));
  }

  /// Somebody asks for a page. [query] tells it from others, and [before] or
  /// [after] is the message that it is asked from.
  RecordedRequest ask(
    String query, {
    required bool isAround,
    int? before,
    int? after,
  }) {
    final String caller = StackTrace.current.toString();
    final bool goesOn = caller.contains('forkFindGoneEnds');
    final bool isCheck = goesOn || caller.contains('_loadReconcilePages');
    _Page? page;
    if (isCheck && _steps.isNotEmpty) {
      page = _pages
          .where(
            (_Page page) =>
                page.kind == 'check' &&
                (goesOn
                    ? page.stored == _steps.last
                    : page.requests.length < page.planned &&
                          (page.stored == _steps.last ||
                              _steps.last.words == 'ask ${page.number} check')),
          )
          .firstOrNull;
      _steps.remove(page?.stored);
      page?.stored = null;
    }
    if (page == null) {
      final int number = Iterable<int>.generate(_requests).firstWhere(
        (int number) => _pages.every((_Page page) => page.number != number),
        orElse: () => _requests,
      );
      if (number == _requests) {
        _end('more than $_requests requests at once');
      } else if (goesOn) {
        _end('a question about the ends of the window on its own');
      } else if (before != null &&
          caller.contains('refreshMessagesFromNetwork')) {
        _end('the newest page asked for once more');
      }
      final String kind = isCheck
          ? 'check'
          : isAround
          ? 'around'
          : before != null
          ? 'older'
          : after != null
          ? 'newer'
          : 'latest';
      page = _Page(number, kind);
      _pages.add(page);
      if (isCheck) {
        final List<int> window = shown();
        page
          ..reach(window)
          ..planned = max(1, ((window.length - 1) / 99).ceil());
      }
      if (caller.contains('_serverHasNothingPastTail')) {
        add('peek $number');
      } else {
        final int? cursor = isCheck ? null : before ?? after;
        add('ask $number $kind', cursor);
      }
    }
    if (_onItsWay[query]?._isRead ?? false) {
      _end('a request that shares a page read before');
    }
    final RecordedRequest request = RecordedRequest._(page, _onItsWay[query]);
    _onItsWay[query] ??= request;
    page.requests.add(request);
    return request;
  }

  Iterable<RecordedRequest> get _waiting => <RecordedRequest>[
    for (final _Page page in _pages)
      if (!page.isOver)
        for (final RecordedRequest request in page.requests)
          if (!request._isStored && !request._hasFailed) request,
  ];

  /// The request goes to the server: whose is it?
  RecordedRequest? sent(String query) {
    final RecordedRequest? request = _onItsWay[query];
    return request == null || request._isSent
        ? null
        : (request.._isSent = true);
  }

  /// The server puts together the answer to [request], and to those that share
  /// it: a page of [messages].
  void read(RecordedRequest? request, List<int> messages) {
    if (request == null) {
      return;
    }
    for (final RecordedRequest one in _waiting) {
      if (one != request && one._sharedWith != request) {
        continue;
      }
      one._isRead = true;
      final _Page page = one._page!;
      if (page.serverWas == null) {
        page
          ..serverWas = _serverIs
          ..line = _lines.length;
        _steps.add(_Step('read ${page.number}', page: page));
      } else if (page.serverWas != _serverIs) {
        _end('a page put together from two states of the server');
        if (page.line! < _lines.length) {
          _lines.length = page.line!;
        }
      }
      page.reach(messages);
    }
  }

  void _over(RecordedRequest request) =>
      _onItsWay.removeWhere((_, RecordedRequest one) => one == request);

  /// The database has the page.
  void stored(RecordedRequest request) {
    request._isStored = true;
    _over(request);
    final _Page page = request._page!;
    if (!page.isOver &&
        page.requests.every((RecordedRequest one) => one._isStored)) {
      page.stored = _Step('store ${page.number}');
      _steps.add(page.stored!);
    }
    _endIfFailed(page);
  }

  void failed(RecordedRequest request) {
    request._hasFailed = true;
    _over(request);
    _endIfFailed(request._page!);
  }

  /// A reload that asks for two pages waits for both, even when one has failed.
  void _endIfFailed(_Page page) {
    if (!page.isOver &&
        page.requests.any((RecordedRequest one) => one._hasFailed) &&
        page.requests.every(
          (RecordedRequest one) => one._hasFailed || one._isStored,
        )) {
      page.isOver = true;
      add('fail ${page.number}');
    }
  }

  /// All that these steps led to has happened.
  void line({required List<String> flags}) {
    if (ended == null) {
      _lines.add((steps: _steps, flags: flags, shown: shown()));
    }
    _steps = <_Step>[];
    _pages.removeWhere((_Page page) => page.isOver || page.stored != null);
  }

  void _end(String why) => ended ??= why;

  /// The recording, or null when it has more messages than the model can follow.
  String? text(String name) {
    final List<_Step> before = <_Step>[
      _Step(
        'newSession',
        messages: <int>[if (historyLength > 0) historyLength - 1],
      ),
    ];
    final List<_Line> lines = <_Line>[
      (steps: before, flags: const <String>['closed'], shown: const <int>[]),
      ..._lines,
    ];
    final Set<int> cuts = <int>{
      if (historyLength > 0) 0,
      for (final _Line line in lines) ...<int>[
        for (final _Step step in line.steps) ...step.cuts,
        for (int i = 0; i < line.shown.length; i++) ...<int>[
          if (i == 0 || line.shown[i - 1] != line.shown[i] - 1) line.shown[i],
          if (i == line.shown.length - 1 ||
              line.shown[i + 1] != line.shown[i] + 1)
            line.shown[i] + 1,
        ],
      ],
    };
    final List<int> starts = cuts.where((int cut) => cut < _next).toList()
      ..sort();
    int block(int message) =>
        starts.lastIndexWhere((int start) => start <= message);
    final int count = starts.length;
    if (count > _messages) {
      return null;
    }
    final Set<int> old = <int>{
      for (int i = 0; i < historyLength; i++) block(i),
    };
    final StringBuffer out = StringBuffer('$name\n');
    for (final _Line line in lines) {
      final List<int> blocks = <int>[];
      for (final int message in line.shown) {
        final int its = block(message);
        if (blocks.lastOrNull != its) {
          blocks.add(its);
        }
      }
      out.writeln(
        '${<String>[if (identical(line.steps, before))
          for (final int message in old) 'post $message', for (final _Step step in line.steps) step.text(block)].join(', ')} | ${line.flags.join(' ')} | ${blocks.join(' ')}',
      );
    }
    return out.toString();
  }
}
