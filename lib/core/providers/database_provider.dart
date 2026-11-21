import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/device/device_database.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/database/fork_database_close.dart';

part 'database_provider.g.dart';

final Provider<String?> sessionAccountIdProvider = Provider<String?>(
  (Ref ref) => null,
);

@Riverpod(keepAlive: true)
DeviceDatabase deviceDatabase(Ref ref) {
  final DeviceDatabase database = DeviceDatabase();
  // Fork: close() fails late when the database never opened (tyne-chat/tyne#823).
  ref.onDispose(database.closeOnDispose);
  return database;
}

@Riverpod(keepAlive: true)
FluxerDatabase fluxerDatabase(Ref ref) {
  final FluxerDatabase database = openAccountDatabase(
    ref.read(deviceDatabaseProvider),
    ref.read(sessionAccountIdProvider),
  );
  // Fork: close() fails late when the database never opened (tyne-chat/tyne#823).
  ref.onDispose(database.closeOnDispose);
  return database;
}

FluxerDatabase openAccountDatabase(DeviceDatabase device, String? accountId) =>
    accountId == null
    ? FluxerDatabase.signedOut()
    : FluxerDatabase.account(
        accountId,
        takeStagedPreferences: stagedPreferencesTaker(device, accountId),
      );

StagedPreferencesTaker stagedPreferencesTaker(
  DeviceDatabase device,
  String accountId,
) => (Future<void> Function(Map<String, Object?> values) adopt) async {
  final Map<String, Object?>? staged = await device.pendingPreferencesDao
      .getFor(accountId);
  if (staged == null) {
    return;
  }
  await adopt(staged);
  await device.pendingPreferencesDao.remove(accountId);
};
