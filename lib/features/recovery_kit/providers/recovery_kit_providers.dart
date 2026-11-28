import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/recovery_kit/domain/recovery_kit.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_dart/export.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/features/settings/utils/replacement_session.dart';

part 'recovery_kit_providers.g.dart';

@Riverpod(keepAlive: true)
class PendingRecoveryKit extends _$PendingRecoveryKit {
  ForkReplacementSessionOrigin? _forkPresentedOrigin;

  ForkReplacementSessionOrigin? get forkPendingOrigin => _forkPresentedOrigin;

  @override
  RecoveryKit? build() {
    _forkPresentedOrigin = null;
    ref.listen<String?>(currentUserIdProvider, (
      String? previous,
      String? next,
    ) {
      if (previous != null && previous != next) {
        _forkPresentedOrigin = null;
        state = null;
      }
    });
    ref.listen<int>(forkAuthSessionEpochProvider, (int? previous, int next) {
      if (previous != null && previous != next) {
        _forkPresentedOrigin = null;
        state = null;
      }
    });
    return null;
  }

  void present(RecoveryKit kit, {ForkReplacementSessionOrigin? forkOrigin}) {
    if (state == kit) {
      return;
    }
    _forkPresentedOrigin =
        forkOrigin ?? captureForkReplacementSessionOrigin(ref.container);
    state = kit;
  }

  void clear() {
    _forkPresentedOrigin = null;
    state = null;
  }

  Future<RecoveryKit> create({
    required RecoveryKitReason reason,
    String? password,
    String? username,
    String? discriminator,
  }) async {
    final ForkReplacementSessionOrigin origin =
        forkZoneReplacementSessionOrigin() ??
        captureForkReplacementSessionOrigin(ref.container);
    final RecoveryKitCreateResponse response = await forkRunWithExpectedSession(
      userId: origin.userId,
      sessionEpoch: origin.sessionEpoch,
      action: () => ref
          .read(fluxerClientProvider)
          .users
          .createRecoveryKit(
            body: password == null
                ? const SudoVerificationSchema()
                : SudoVerificationSchema(password: password),
          ),
    );
    String? resolvedUsername = username;
    String? resolvedDiscriminator = discriminator;
    if (ref.mounted && origin.matchesCurrentSession) {
      ref.invalidate(recoveryKitStatusProvider);
      final UserSettingsViewState settings = ref.read(
        userSettingsViewModelProvider,
      );
      if (username == null && settings.username.isNotEmpty) {
        resolvedUsername = settings.username;
        resolvedDiscriminator = settings.discriminator;
      }
    }
    return RecoveryKit(
      recoveryKey: response.recoveryKey,
      createdAt: response.createdAt,
      reason: reason,
      username: resolvedUsername,
      discriminator: resolvedDiscriminator,
    );
  }

  Future<void> createAndPresent({
    required RecoveryKitReason reason,
    String? password,
    String? username,
    String? discriminator,
  }) => forkCreateAndPresent(
    forkOrigin: captureForkReplacementSessionOrigin(ref.container),
    reason: reason,
    password: password,
    username: username,
    discriminator: discriminator,
  );

  // Fork: bind recovery kit creation and presentation to [forkOrigin] across
  // network dispatch and await completion before mutating providers
  // (tyne-chat/tyne#955).
  Future<void> forkCreateAndPresent({
    required ForkReplacementSessionOrigin forkOrigin,
    required RecoveryKitReason reason,
    String? password,
    String? username,
    String? discriminator,
  }) async {
    if (!ref.mounted || !forkOrigin.matchesCurrentSession) {
      return;
    }
    final RecoveryKitCreateResponse response = await forkRunWithExpectedSession(
      userId: forkOrigin.userId,
      sessionEpoch: forkOrigin.sessionEpoch,
      action: () => ref
          .read(fluxerClientProvider)
          .users
          .createRecoveryKit(
            body: password == null
                ? const SudoVerificationSchema()
                : SudoVerificationSchema(password: password),
          ),
    );
    if (!ref.mounted || !forkOrigin.matchesCurrentSession) {
      return;
    }
    ref.invalidate(recoveryKitStatusProvider);
    final UserSettingsViewState settings = ref.read(
      userSettingsViewModelProvider,
    );
    final bool fromSettings = username == null && settings.username.isNotEmpty;
    present(
      RecoveryKit(
        recoveryKey: response.recoveryKey,
        createdAt: response.createdAt,
        reason: reason,
        username: fromSettings ? settings.username : username,
        discriminator: fromSettings ? settings.discriminator : discriminator,
      ),
      forkOrigin: forkOrigin,
    );
  }
}

@riverpod
Future<RecoveryKitStatusResponse> recoveryKitStatus(Ref ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(fluxerClientProvider).users.getRecoveryKitStatus();
}
