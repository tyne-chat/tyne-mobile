import 'dart:async';
import 'dart:io';

import 'package:fluxer_app/core/providers/app/startup_gateway_fallback_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_reconnect_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_session_recovery_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/share/shared_media_payload.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:flutter/foundation.dart' show protected;

part 'pending_share_provider.g.dart';

bool isPendingShareReady({
  required bool isAuthenticated,
  required bool isShellReady,
  required bool isConnectionFailed,
}) {
  return isAuthenticated && isShellReady && !isConnectionFailed;
}

/// On Android the plugin reports the link that opened the app as a `url`
/// share. The deep link handler owns those, so only real shares remain.
List<SharedMediaFile> withoutLaunchLinks(
  List<SharedMediaFile> files, {
  required bool isAndroid,
}) {
  if (!isAndroid) {
    return files;
  }
  return files
      .where((SharedMediaFile file) => file.type != SharedMediaType.url)
      .toList(growable: false);
}

@Riverpod(keepAlive: true)
class PendingShare extends _$PendingShare {
  StreamSubscription<List<SharedMediaFile>>? _mediaSubscription;
  // Fork: generation fence against overlapping getInitialMedia() futures across rebuilds/disposal (tyne-chat/tyne#955).
  int _forkListenGeneration = 0;

  @override
  SharedMediaPayload? build() {
    final int listenGeneration = ++_forkListenGeneration;
    unawaited(_mediaSubscription?.cancel());
    _mediaSubscription = null;
    ref.onDispose(() {
      _forkListenGeneration++;
      // safety-lint-ignore[unhandled-async-ondispose]: TODO(tyne-chat/tyne#990) handle subscription cancel error in disposing zone
      unawaited(_mediaSubscription?.cancel() ?? Future<void>.value());
      _mediaSubscription = null;
    });
    if (!forkIsMobilePlatform) {
      return null;
    }

    unawaited(_listenToMedia(listenGeneration));

    ref
      ..listen<bool>(shellDataReadyProvider, (_, bool next) {
        if (next) {
          flushIfReady();
        }
      })
      ..listen<bool>(authStateProvider, (_, bool next) {
        if (next) {
          flushIfReady();
        }
      })
      ..listen<bool>(gatewayConnectionFailedProvider, (_, bool next) {
        if (!next) {
          flushIfReady();
        }
      })
      ..listen<int>(gatewaySessionRecoveryProvider, (int? previous, int next) {
        if (next > 0 && previous != next) {
          flushIfReady();
        }
      });
    return null;
  }

  Future<void> _listenToMedia(int generation) async {
    await _mediaSubscription?.cancel();
    if (!ref.mounted || generation != _forkListenGeneration) {
      return;
    }

    unawaited(
      ReceiveSharingIntent.instance.getInitialMedia().then((
        List<SharedMediaFile> received,
      ) {
        if (!ref.mounted || generation != _forkListenGeneration) {
          return;
        }
        _handleMedia(received);
      }),
    );

    final StreamSubscription<List<SharedMediaFile>> sub = ReceiveSharingIntent
        .instance
        .getMediaStream()
        .listen(
          (List<SharedMediaFile> received) {
            if (!ref.mounted || generation != _forkListenGeneration) {
              return;
            }
            _handleMedia(received);
          },
          onError: (Object error) {
            talker.warning('[PendingShare] Media stream error: $error');
          },
        );
    if (!ref.mounted || generation != _forkListenGeneration) {
      unawaited(sub.cancel());
      return;
    }
    _mediaSubscription = sub;
    // safety-lint-ignore[unhandled-async-ondispose]: TODO(tyne-chat/tyne#990) handle subscription cancel error in disposing zone
    ref.onDispose(() => unawaited(sub.cancel()));
  }

  void _handleMedia(List<SharedMediaFile> received) {
    final List<SharedMediaFile> files = withoutLaunchLinks(
      received,
      isAndroid: Platform.isAndroid,
    );
    if (files.isEmpty) {
      return;
    }
    store(SharedMediaPayload(files: files, message: files.first.message));
  }

  void store(SharedMediaPayload payload) {
    if (!payload.hasContent) {
      talker.info('[PendingShare] Ignored shared payload with no content');
      return;
    }
    state = payload;
    talker.info(
      '[PendingShare] Queued share with ${payload.files.length} item(s)',
    );
    flushIfReady();
  }

  void clear() {
    state = null;
    unawaited(ReceiveSharingIntent.instance.reset());
  }

  void flushIfReady() {
    final SharedMediaPayload? pending = state;
    if (pending == null) {
      return;
    }
    if (!isPendingShareReady(
      isAuthenticated: ref.read(authStateProvider),
      isShellReady: ref.read(shellDataReadyProvider),
      isConnectionFailed: ref.read(gatewayConnectionFailedProvider),
    )) {
      return;
    }
    talker.info('[PendingShare] Ready to present share sheet');
  }

  // Fork: overridable platform check so tests subclass PendingShare cleanly without static hooks (tyne-chat/tyne#955).
  @protected
  bool get forkIsMobilePlatform => Platform.isIOS || Platform.isAndroid;
}
