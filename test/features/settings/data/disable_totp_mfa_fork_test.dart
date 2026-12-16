// Fork: TOTP is turned off with the entered code alone. The server keeps
// backup codes only as hashes and no longer lists them, so upstream's
// disableTotpMfa, which spends a listed backup code, cannot work.
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/settings/data/disable_totp_mfa_fork.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<(String path, Object? body)> requests = <(String, Object?)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final builder = BytesBuilder();
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        builder.add(chunk);
      }
    }
    requests.add((
      options.uri.path,
      jsonDecode(utf8.decode(builder.takeBytes())),
    ));
    if (options.uri.path.endsWith('/users/@me/mfa/totp/disable')) {
      return ResponseBody.fromString('', 204);
    }
    return ResponseBody.fromString('{"code":"NOT_FOUND"}', 404);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'sends the entered code to the disable route and nothing else',
    () async {
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.tyne.test/v1'))
        ..httpClientAdapter = adapter;

      await forkDisableTotpMfa(dio: dio, code: '123456');

      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.$1, '/v1/users/@me/mfa/totp/disable');
      expect(adapter.requests.single.$2, <String, Object?>{'code': '123456'});
    },
  );
}
