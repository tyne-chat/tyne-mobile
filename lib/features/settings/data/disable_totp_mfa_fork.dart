import 'package:dio/dio.dart';

/// Turns off TOTP with the code the person entered.
///
/// The server proves sudo mode with the same code and then turns TOTP off, in one request. Upstream's
/// `disableTotpMfa` instead lists the backup codes and spends an unused one, which no longer works:
/// the server keeps backup codes only as hashes and does not list them.
Future<void> forkDisableTotpMfa({
  required Dio dio,
  required String code,
}) async {
  await dio.post<void>(
    '/users/@me/mfa/totp/disable',
    data: <String, dynamic>{'code': code},
  );
}
