// Fork: the HTTP client of the image cache keeps a few requests per host in
// flight, serves the newest first, and times out and retries
// (tyne-chat/tyne#1090).

import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/fork_image_http_client.dart';
import 'package:http/http.dart' as http;

/// One request the server received, answered by the test.
class _Call {
  _Call(this.request) {
    final http.BaseRequest sent = request;
    if (sent is http.Abortable) {
      unawaited(sent.abortTrigger?.then((_) => aborted = true));
    }
  }

  final http.BaseRequest request;
  final Completer<http.StreamedResponse> _answer =
      Completer<http.StreamedResponse>();
  final StreamController<List<int>> body = StreamController<List<int>>();
  bool aborted = false;

  String get name => request.url.pathSegments.last;

  /// Answers with [status]; with [complete], the whole body follows.
  void answer({int status = 200, bool complete = true}) {
    _answer.complete(http.StreamedResponse(body.stream, status));
    if (complete) {
      body.add(<int>[1, 2, 3]);
      unawaited(body.close());
    }
  }

  void fail(Object error) => _answer.completeError(error);
}

/// A server that answers when the test says so.
class _Server extends http.BaseClient {
  final List<_Call> calls = <_Call>[];

  List<String> get names => <String>[for (final _Call call in calls) call.name];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final _Call call = _Call(request);
    calls.add(call);
    return call._answer.future;
  }
}

/// What became of one request made through the client.
class _Outcome {
  http.StreamedResponse? response;
  Object? error;
  List<int>? body;
  Object? bodyError;
}

void main() {
  late _Server server;
  late ForkImageHttpClient client;

  setUp(() {
    server = _Server();
    client = ForkImageHttpClient(server);
  });

  /// Asks for `https://<host>/<name>` and reads the body of the answer.
  _Outcome get(
    String name, {
    String host = 'media.example',
    Future<void>? abort,
    bool read = true,
    bool ahead = false,
  }) {
    final _Outcome outcome = _Outcome();
    final Uri url = Uri.parse('https://$host/$name');
    final http.BaseRequest request = ahead
        ? ForkImageRequestAhead('GET', url)
        : abort == null
        ? http.Request('GET', url)
        : http.AbortableRequest('GET', url, abortTrigger: abort);
    unawaited(
      client
          .send(request)
          .then((http.StreamedResponse response) async {
            outcome.response = response;
            if (!read) {
              return;
            }
            try {
              outcome.body = await response.stream
                  .expand((List<int> c) => c)
                  .toList();
            } on Object catch (error) {
              outcome.bodyError = error;
            }
          })
          .catchError((Object error) {
            outcome.error = error;
          }),
    );
    return outcome;
  }

  test('six requests per host are in flight, the rest wait; each request is '
      'sent once', () {
    fakeAsync((FakeAsync async) {
      final List<_Outcome> outcomes = <_Outcome>[
        for (int i = 0; i < 20; i += 1) get('a$i'),
      ];
      for (int i = 0; i < 3; i += 1) {
        outcomes.add(get('b$i', host: 'other.example'));
      }
      async.flushMicrotasks();

      expect(server.calls, hasLength(9), reason: '6 for one host, 3 for other');
      expect(client.inFlight, 9);
      expect(client.waiting, 14);

      // Answering one lets exactly one more through.
      server.calls.first.answer();
      async.flushMicrotasks();
      expect(server.calls, hasLength(10));

      // Answer everything as it comes.
      for (int i = 1; i < server.calls.length; i += 1) {
        server.calls[i].answer();
        async.flushMicrotasks();
        expect(client.inFlight, lessThanOrEqualTo(9));
      }
      expect(server.calls, hasLength(23), reason: 'one request per image');
      expect(outcomes.every((_Outcome o) => o.body?.length == 3), isTrue);
      expect(client.inFlight, 0);
      expect(client.waiting, 0);
    });
  });

  test('the newest group of waiting requests goes first, in the order it was '
      'asked for', () {
    fakeAsync((FakeAsync async) {
      for (int i = 0; i < 6; i += 1) {
        get('first$i');
      }
      // Scrolled past: asked for while all six places are taken.
      get('old1');
      get('old2');
      get('old3');
      async.elapse(const Duration(milliseconds: 300));
      // On screen now.
      get('new1');
      get('new2');
      async.flushMicrotasks();
      expect(server.calls, hasLength(6));

      for (int i = 0; i < 5; i += 1) {
        server.calls[i].answer();
        async.flushMicrotasks();
      }
      expect(server.names.sublist(6), <String>[
        'new1',
        'new2',
        'old1',
        'old2',
        'old3',
      ]);
    });
  });

  // tyne-chat/tyne#1091: a screen's animations are asked for just after its
  // stills and, being newer, held every place while the stills waited.
  test('stills go before animated images, whatever was asked for last', () {
    fakeAsync((FakeAsync async) {
      for (int i = 0; i < 6; i += 1) {
        get('first$i');
      }
      get('still1');
      get('still2');
      async.elapse(const Duration(milliseconds: 300));
      get('moving1?animated=true');
      get('moving2?animated=true');
      async.elapse(const Duration(milliseconds: 300));
      get('still3');
      async.flushMicrotasks();
      expect(client.waiting, 5);

      for (int i = 0; i < 5; i += 1) {
        server.calls[i].answer();
        async.flushMicrotasks();
      }
      expect(server.names.sublist(6), <String>[
        'still3',
        'still1',
        'still2',
        'moving1',
        'moving2',
      ]);
      expect(client.waiting, 0);
    });
  });

  // tyne-chat/tyne#1095: what is fetched ahead of its use is on nobody's
  // screen.
  test('a request nobody waits for lets the waiting ones go first, and is '
      'sent again like any other', () {
    fakeAsync((FakeAsync async) {
      for (int i = 0; i < 6; i += 1) {
        get('first$i');
      }
      get('still1');
      async.elapse(const Duration(milliseconds: 300));
      final _Outcome ahead = get('ahead', ahead: true);
      async.elapse(const Duration(milliseconds: 300));
      get('still2');
      async.flushMicrotasks();

      for (int i = 0; i < 3; i += 1) {
        server.calls[i].answer();
        async.flushMicrotasks();
      }
      expect(server.names.sublist(6), <String>['still2', 'still1', 'ahead']);

      server.calls.last.answer(status: 503);
      async.elapse(forkImageRetryDelay(1));
      expect(server.names.last, 'ahead');
      server.calls.last.answer();
      async.flushMicrotasks();
      expect(ahead.body, <int>[1, 2, 3]);
    });
  });

  test('a place is given back when the body ends in an error, is cancelled, '
      'or is never read', () {
    fakeAsync((FakeAsync async) {
      final _Outcome failing = get('failing');
      final _Outcome unread = get('unread', read: false);
      final _Outcome cancelled = get('cancelled', read: false);
      async.flushMicrotasks();

      server.calls[0].answer(complete: false);
      server.calls[0].body.addError(const SocketException('reset'));
      server.calls[1].answer(complete: false);
      server.calls[2].answer(complete: false);
      async.flushMicrotasks();
      expect(failing.bodyError, isA<SocketException>());
      expect(client.inFlight, 2);

      unawaited(cancelled.response!.stream.listen((_) {}).cancel());
      async.flushMicrotasks();
      expect(client.inFlight, 1);

      async.elapse(kForkImageBodyIdleTimeout);
      expect(client.inFlight, 0, reason: 'the body nobody read');
      expect(unread.response, isNotNull);
    });
  });

  test(
    'a body that stops arriving ends with a timeout and frees its place',
    () {
      fakeAsync((FakeAsync async) {
        final _Outcome stalled = get('stalled');
        async.flushMicrotasks();
        server.calls.single.answer(complete: false);
        server.calls.single.body.add(<int>[1]);
        async.elapse(kForkImageBodyIdleTimeout - const Duration(seconds: 1));
        expect(stalled.bodyError, isNull);
        server.calls.single.body.add(<int>[2]);
        async.elapse(kForkImageBodyIdleTimeout - const Duration(seconds: 1));
        expect(
          stalled.bodyError,
          isNull,
          reason: 'each part restarts the limit',
        );

        async.elapse(const Duration(seconds: 2));
        expect(stalled.bodyError, isA<TimeoutException>());
        expect(client.inFlight, 0);
        expect(server.calls.single.aborted, isTrue);
      });
    },
  );

  test('a request that could not connect is sent again and then succeeds', () {
    fakeAsync((FakeAsync async) {
      final _Outcome outcome = get('emoji');
      async.flushMicrotasks();
      server.calls[0].fail(
        http.ClientException('Connection timed out', Uri.parse('https://x')),
      );
      async.flushMicrotasks();
      expect(server.calls, hasLength(1), reason: 'it waits before it retries');
      expect(client.inFlight, 0, reason: 'and holds no place meanwhile');

      async.elapse(forkImageRetryDelay(1));
      expect(server.calls, hasLength(2));
      server.calls[1].answer();
      async.flushMicrotasks();
      expect(outcome.body, <int>[1, 2, 3]);
      expect(outcome.error, isNull);
    });
  });

  test('a failing server is asked three times, then the error goes to the '
      'caller', () {
    fakeAsync((FakeAsync async) {
      final _Outcome outcome = get('emoji');
      for (int attempt = 1; attempt <= kForkImageMaxAttempts; attempt += 1) {
        async.flushMicrotasks();
        expect(server.calls, hasLength(attempt));
        server.calls.last.fail(const SocketException('Connection refused'));
        async.elapse(forkImageRetryDelay(attempt));
      }
      async.elapse(const Duration(minutes: 5));

      expect(server.calls, hasLength(kForkImageMaxAttempts));
      expect(outcome.error, isA<SocketException>());
      expect(client.inFlight, 0);
    });
  });

  test('a server that does not answer is given up on after three tries', () {
    fakeAsync((FakeAsync async) {
      final _Outcome outcome = get('emoji');
      async.elapse(const Duration(minutes: 5));

      expect(server.calls, hasLength(kForkImageMaxAttempts));
      expect(server.calls.every((_Call call) => call.aborted), isTrue);
      expect(outcome.error, isA<TimeoutException>());
      expect(client.inFlight, 0);
    });
  });

  test('502, 503 and 504 are tried again; other answers are returned as they '
      'are', () {
    fakeAsync((FakeAsync async) {
      final _Outcome busy = get('busy');
      final _Outcome missing = get('missing');
      async.flushMicrotasks();
      server.calls[0].answer(status: 503);
      server.calls[1].answer(status: 404);
      async.flushMicrotasks();
      expect(missing.response?.statusCode, 404);
      expect(busy.response, isNull);

      async.elapse(forkImageRetryDelay(1));
      expect(server.calls, hasLength(3));
      server.calls[2].answer();
      async.flushMicrotasks();
      expect(busy.response?.statusCode, 200);
      expect(client.inFlight, 0);
    });
  });

  test('the last try returns a 503 to the caller instead of an error', () {
    fakeAsync((FakeAsync async) {
      final _Outcome busy = get('busy');
      for (int attempt = 1; attempt <= kForkImageMaxAttempts; attempt += 1) {
        async.flushMicrotasks();
        server.calls.last.answer(status: 503);
        async.elapse(forkImageRetryDelay(attempt));
      }
      expect(server.calls, hasLength(kForkImageMaxAttempts));
      expect(busy.response?.statusCode, 503);
    });
  });

  test('a request the caller aborts while it waits is never sent', () {
    fakeAsync((FakeAsync async) {
      for (int i = 0; i < 6; i += 1) {
        get('first$i');
      }
      final Completer<void> abort = Completer<void>();
      final _Outcome waiting = get('waiting', abort: abort.future);
      async.flushMicrotasks();
      expect(client.waiting, 1);

      abort.complete();
      async.flushMicrotasks();
      expect(waiting.error, isA<http.RequestAbortedException>());
      expect(client.waiting, 0);

      server.calls.first.answer();
      async.flushMicrotasks();
      expect(server.names, isNot(contains('waiting')));
    });
  });

  test('a request the caller aborts in flight is not sent again', () {
    fakeAsync((FakeAsync async) {
      final Completer<void> abort = Completer<void>();
      final _Outcome outcome = get('emoji', abort: abort.future);
      async.flushMicrotasks();
      abort.complete();
      async.flushMicrotasks();
      expect(server.calls.single.aborted, isTrue);
      server.calls.single.fail(
        http.RequestAbortedException(Uri.parse('https://x')),
      );
      async.elapse(const Duration(minutes: 5));

      expect(server.calls, hasLength(1));
      expect(outcome.error, isA<http.RequestAbortedException>());
      expect(client.inFlight, 0);
    });
  });
}
