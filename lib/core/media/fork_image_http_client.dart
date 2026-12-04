// Fork: the HTTP client of the image cache (tyne-chat/tyne#1090).
//
// `cached_network_image_ce` sends every download the moment it is asked for,
// through `package:http`'s default client: one new connection per request, no
// limit, no timeout, no retry. A screen of images on an empty cache (the emoji
// picker of a large server above all) opened hundreds of connections at once.
// Networks let only a few new connections through at a time, so most stalled
// for seconds or timed out after two minutes, and the media proxy answered the
// requests that did arrive together with untransformed originals.
//
// This client keeps a few requests per host in flight and holds the rest:
//
// - The newest requests go first. What was asked for last is what is on screen
//   now; what the user scrolled past sinks down and loads once the queue is
//   quiet. Requests made in the same moment (one frame's worth of images) keep
//   their order.
// - Still images go before animated ones (tyne-chat/tyne#1091). A still takes
//   the media proxy a few milliseconds and an animation ten times as long, and
//   the emoji picker asks for a screen's animations just after its stills:
//   being newer, they went first and held every place while the stills of the
//   same screen waited.
// - Waiting for the first answer and for the next part of a body both have a
//   time limit.
// - A request that could not connect, got no answer in time or got a 502, 503
//   or 504 is sent again, a limited number of times, before the caller hears
//   of it.

import 'dart:async';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Requests in flight per host. Browsers use 6 for HTTP/1.1.
const int kForkImageRequestsPerHost = 6;

/// How long connecting to a host may take.
const Duration kForkImageConnectTimeout = Duration(seconds: 10);

/// How long a request in flight may wait for the start of the answer.
const Duration kForkImageAnswerTimeout = Duration(seconds: 20);

/// How long a body may go without the next part arriving.
const Duration kForkImageBodyIdleTimeout = Duration(seconds: 20);

/// How often a request is sent before its failure goes to the caller.
const int kForkImageMaxAttempts = 3;

/// Requests that arrive within this long of the first of their group are one
/// group: they keep their order, and a newer group goes before them.
const Duration kForkImageGroupWindow = Duration(milliseconds: 100);

/// Whether [url] asks for an animated rendition, which the media proxy takes
/// much longer to make than a still: such requests wait while stills do.
bool isForkAnimatedImageUrl(Uri url) =>
    url.queryParameters['animated'] == 'true';

/// A request for something nobody is waiting for yet (stills fetched ahead of
/// their use, tyne-chat/tyne#1095): like an animated image, it lets every
/// other waiting request of its host go first.
class ForkImageRequestAhead extends http.Request {
  ForkImageRequestAhead(super.method, super.url);
}

/// The pause before sending a request again, after its [attempt]th failure.
Duration forkImageRetryDelay(int attempt) =>
    Duration(milliseconds: 500 * attempt);

/// The client the image cache manager downloads with.
http.Client createForkImageHttpClient() => ForkImageHttpClient(
  IOClient(
    HttpClient()
      ..connectionTimeout = kForkImageConnectTimeout
      // A backstop: this client never has more in flight per host.
      ..maxConnectionsPerHost = kForkImageRequestsPerHost,
  ),
);

class ForkImageHttpClient extends http.BaseClient {
  ForkImageHttpClient(
    this._inner, {
    this.requestsPerHost = kForkImageRequestsPerHost,
    this.answerTimeout = kForkImageAnswerTimeout,
    this.bodyIdleTimeout = kForkImageBodyIdleTimeout,
    this.maxAttempts = kForkImageMaxAttempts,
    this.groupWindow = kForkImageGroupWindow,
    this.retryDelay = forkImageRetryDelay,
    this.waitsForOthers = isForkAnimatedImageUrl,
  });

  final http.Client _inner;
  final int requestsPerHost;
  final Duration answerTimeout;
  final Duration bodyIdleTimeout;
  final int maxAttempts;
  final Duration groupWindow;
  final Duration Function(int attempt) retryDelay;

  /// Whether a request for this url lets every other waiting request of its
  /// host go first.
  final bool Function(Uri url) waitsForOthers;

  final Map<String, _HostQueue> _hosts = <String, _HostQueue>{};
  bool _closed = false;

  /// The requests waiting for a place, over all hosts.
  int get waiting => _hosts.values.fold(
    0,
    (int sum, _HostQueue queue) =>
        sum + queue.waiting.length + queue.waitingLast.length,
  );

  /// The requests in flight, over all hosts.
  int get inFlight =>
      _hosts.values.fold(0, (int sum, _HostQueue queue) => sum + queue.active);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final Future<void>? callerAbort = request is http.Abortable
        ? request.abortTrigger
        : null;
    // Only a request with its body in memory can be sent twice.
    final bool repeatable = request is http.Request;
    final int attempts = repeatable ? maxAttempts : 1;
    for (int attempt = 1; ; attempt += 1) {
      final void Function() release = await _acquire(
        request.url,
        callerAbort,
        last: request is ForkImageRequestAhead || waitsForOthers(request.url),
      );
      final _Attempt current = _Attempt(callerAbort);
      try {
        final http.StreamedResponse response = await _inner
            .send(repeatable ? _copy(request, current.abort) : request)
            .timeout(
              answerTimeout,
              onTimeout: () {
                current.cancel();
                throw TimeoutException(
                  'No answer from ${request.url.host} in time',
                  answerTimeout,
                );
              },
            );
        if (attempt < attempts &&
            _isBusyStatus(response.statusCode) &&
            !current.abortedByCaller) {
          _discard(response);
          release();
        } else {
          return _guard(response, release, current);
        }
      } on Object catch (error) {
        release();
        if (attempt >= attempts ||
            current.abortedByCaller ||
            !_isTransient(error)) {
          rethrow;
        }
      }
      await Future<void>.delayed(retryDelay(attempt));
    }
  }

  @override
  void close() {
    _closed = true;
    for (final _HostQueue queue in _hosts.values) {
      for (final _Waiting entry in <_Waiting>[
        ...queue.waiting,
        ...queue.waitingLast,
      ]) {
        entry.fail(http.ClientException('The client was closed', entry.url));
      }
      queue
        ..waiting.clear()
        ..waitingLast.clear();
    }
    _inner.close();
  }

  static bool _isBusyStatus(int status) =>
      status == HttpStatus.badGateway ||
      status == HttpStatus.serviceUnavailable ||
      status == HttpStatus.gatewayTimeout;

  static bool _isTransient(Object error) =>
      error is! http.RequestAbortedException &&
      (error is TimeoutException ||
          error is SocketException ||
          error is TlsException ||
          error is http.ClientException);

  static http.BaseRequest _copy(http.Request original, Future<void> abort) {
    return http.AbortableRequest(
        original.method,
        original.url,
        abortTrigger: abort,
      )
      ..headers.addAll(original.headers)
      ..followRedirects = original.followRedirects
      ..maxRedirects = original.maxRedirects
      ..persistentConnection = original.persistentConnection
      ..bodyBytes = original.bodyBytes;
  }

  /// Reads nothing more of [response] and lets its connection go.
  static void _discard(http.StreamedResponse response) {
    unawaited(
      response.stream
          .listen(null, onError: (Object _, StackTrace _) {})
          .cancel(),
    );
  }

  /// Completes with the function that gives the place back, once [url]'s host
  /// has a place free.
  Future<void Function()> _acquire(
    Uri url,
    Future<void>? callerAbort, {
    required bool last,
  }) {
    if (_closed) {
      throw http.ClientException('The client was closed', url);
    }
    final _HostQueue queue = _hosts.putIfAbsent(
      '${url.scheme}://${url.host}:${url.port}',
      _HostQueue.new,
    );
    void Function() releaser() {
      bool released = false;
      return () {
        if (released) {
          return;
        }
        released = true;
        queue.active -= 1;
        _serve(queue);
      };
    }

    if (queue.active < requestsPerHost) {
      queue.active += 1;
      return Future<void Function()>.value(releaser());
    }
    final DateTime now = clock.now();
    final DateTime? groupStart = queue.groupStart;
    if (groupStart == null || now.difference(groupStart) > groupWindow) {
      queue
        ..groupStart = now
        ..group += 1;
    }
    final _Waiting entry = _Waiting(url, queue.group, releaser);
    final List<_Waiting> line = (last ? queue.waitingLast : queue.waiting)
      ..add(entry);
    if (callerAbort != null) {
      unawaited(
        callerAbort.then((_) {
          if (line.remove(entry)) {
            entry.fail(http.RequestAbortedException(url));
          }
        }),
      );
    }
    return entry.granted.future;
  }

  void _serve(_HostQueue queue) {
    while (queue.active < requestsPerHost) {
      final List<_Waiting> line = queue.waiting.isNotEmpty
          ? queue.waiting
          : queue.waitingLast;
      if (line.isEmpty) {
        return;
      }
      // The newest group, and within it the request that came first: groups
      // are in order of arrival, so the newest is a run at the end.
      final int newest = line.last.group;
      int index = line.length - 1;
      while (index > 0 && line[index - 1].group == newest) {
        index -= 1;
      }
      final _Waiting entry = line.removeAt(index);
      queue.active += 1;
      entry.grant();
    }
  }

  /// [response] with a body that gives the place back when it ends, is
  /// cancelled, or stops arriving.
  http.StreamedResponse _guard(
    http.StreamedResponse response,
    void Function() release,
    _Attempt attempt,
  ) {
    late final StreamController<List<int>> controller;
    // Cancelled when the body ends, stalls or is cancelled, in the handlers
    // below; the lint looks only at this function's own statements.
    // ignore: cancel_subscriptions
    StreamSubscription<List<int>>? subscription;
    Timer? idle;
    bool ended = false;

    void end() {
      if (ended) {
        return;
      }
      ended = true;
      idle?.cancel();
      release();
    }

    void stalled() {
      if (ended) {
        return;
      }
      attempt.cancel();
      final StreamSubscription<List<int>>? current = subscription;
      subscription = null;
      end();
      if (current != null) {
        unawaited(current.cancel());
      } else {
        _discard(response);
      }
      if (!controller.isClosed) {
        controller.addError(
          TimeoutException(
            'The answer from ${response.request?.url.host} stopped arriving',
            bodyIdleTimeout,
          ),
        );
        unawaited(controller.close());
      }
    }

    void arm() {
      idle?.cancel();
      idle = Timer(bodyIdleTimeout, stalled);
    }

    controller = StreamController<List<int>>(
      sync: true,
      onListen: () {
        if (ended) {
          return;
        }
        arm();
        subscription = response.stream.listen(
          (List<int> chunk) {
            arm();
            controller.add(chunk);
          },
          onError: (Object error, StackTrace stack) {
            subscription = null;
            end();
            controller.addError(error, stack);
            unawaited(controller.close());
          },
          onDone: () {
            subscription = null;
            end();
            unawaited(controller.close());
          },
          cancelOnError: true,
        );
      },
      onPause: () {
        idle?.cancel();
        subscription?.pause();
      },
      onResume: () {
        if (!ended) {
          arm();
        }
        subscription?.resume();
      },
      onCancel: () {
        final StreamSubscription<List<int>>? current = subscription;
        subscription = null;
        end();
        return current?.cancel();
      },
    );
    // A body nobody reads must not keep its place for ever.
    arm();
    return http.StreamedResponse(
      controller.stream,
      response.statusCode,
      contentLength: response.contentLength,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }
}

class _HostQueue {
  int active = 0;
  final List<_Waiting> waiting = <_Waiting>[];

  /// The requests that let every one in [waiting] go first.
  final List<_Waiting> waitingLast = <_Waiting>[];
  int group = 0;
  DateTime? groupStart;
}

class _Waiting {
  _Waiting(this.url, this.group, this._releaser);

  final Uri url;
  final int group;
  final void Function() Function() _releaser;
  final Completer<void Function()> granted = Completer<void Function()>();

  void grant() => granted.complete(_releaser());

  void fail(Object error) => granted.completeError(error);
}

/// One sending of a request: its abort signal fires when the caller aborts or
/// this client gives up on it.
class _Attempt {
  _Attempt(Future<void>? callerAbort) {
    if (callerAbort != null) {
      unawaited(
        callerAbort.then((_) {
          abortedByCaller = true;
          cancel();
        }),
      );
    }
  }

  final Completer<void> _abort = Completer<void>();
  bool abortedByCaller = false;

  Future<void> get abort => _abort.future;

  void cancel() {
    if (!_abort.isCompleted) {
      _abort.complete();
    }
  }
}
