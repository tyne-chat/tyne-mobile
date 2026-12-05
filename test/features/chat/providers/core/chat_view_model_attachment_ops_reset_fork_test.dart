// Fork: attachment edits queued on a message do not outlive an account reset.
// The reset releases their callers, and the queue's runner sends nothing more
// and writes nothing into the next account's state (tyne-chat/tyne#1119).
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show ChannelsCompanion, FluxerDatabase;
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';

import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/open_test_database.dart';

const String _channelId = 'channel-1';

Map<String, Object?> _attachment(String id) => <String, Object?>{
  'id': id,
  'filename': '$id.png',
  'size': 1024,
  'flags': 0,
  'url': 'https://cdn.fluxer.app/$id.png',
  'proxy_url': 'https://cdn.fluxer.app/$id.png',
  'content_type': 'image/png',
  'description': null,
};

/// Serves the channel, and holds the first attachment request until
/// [releaseFirst] completes; counts every attachment request.
class _AttachmentAdapter extends PaginatingAdapter {
  _AttachmentAdapter({required super.messagesByChannel});

  final List<String> attachmentRequests = <String>[];
  final Completer<void> releaseFirst = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = options.uri.path;
    final bool delete =
        options.method == 'DELETE' && path.contains('/attachments/');
    final bool patch =
        options.method == 'PATCH' &&
        RegExp(r'/channels/[^/]+/messages/[^/]+$').hasMatch(path);
    if (!delete && !patch) {
      return await super.fetch(options, requestStream, cancelFuture);
    }
    attachmentRequests.add('${options.method} $path');
    if (attachmentRequests.length == 1) {
      await releaseFirst.future;
    }
    if (delete) {
      return ResponseBody.fromString('', 204, statusMessage: 'No Content');
    }
    return ResponseBody.fromString(
      jsonEncode(messagesByChannel[_channelId]!.single),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'an account reset releases queued attachment edits and sends none of them',
    () async {
      final String messageId = paginationSnowflakeForIndex(1);
      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(
          id: _channelId,
          guildId: 'guild-1',
          name: 'general',
          lastMessageId: Value<String?>(messageId),
        ),
      );
      final _AttachmentAdapter adapter = _AttachmentAdapter(
        messagesByChannel: <String, List<Map<String, Object?>>>{
          _channelId: <Map<String, Object?>>[
            <String, Object?>{
              ...paginationMessageJson(
                id: messageId,
                channelId: _channelId,
                authorId: 'me',
              ),
              'attachments': <Map<String, Object?>>[
                _attachment('a1'),
                _attachment('a2'),
              ],
            },
          ],
        },
      );
      final ProviderContainer container = paginationContainer(db, adapter);
      addTearDown(container.dispose);

      final ChatViewModel vm = container.read(chatViewModelProvider.notifier);
      await vm.switchChannel(_channelId);
      await paginationFlushAsync();
      expect(
        container.read(chatViewModelProvider).messages.map((Message m) => m.id),
        <String>[messageId],
      );

      bool firstDone = false;
      bool secondDone = false;
      unawaited(
        vm
            .deleteMessageAttachment(messageId: messageId, attachmentId: 'a1')
            .then((_) => firstDone = true),
      );
      unawaited(
        vm
            .editAttachmentAltText(
              messageId: messageId,
              attachmentId: 'a2',
              description: 'a cat',
            )
            .then((_) => secondDone = true),
      );
      await paginationFlushAsync();
      expect(adapter.attachmentRequests, hasLength(1));

      // Sign-out invalidates the view model; its build() runs the account
      // reset, as an account switch does through its listener.
      container
        ..invalidate(chatViewModelProvider)
        ..read(chatViewModelProvider);
      await paginationFlushAsync();
      expect(
        firstDone,
        isTrue,
        reason: 'the reset releases the request in flight',
      );
      expect(secondDone, isTrue, reason: 'the reset releases the queued edit');

      adapter.releaseFirst.complete();
      await paginationFlushAsync();
      expect(
        adapter.attachmentRequests,
        hasLength(1),
        reason: 'the queued alt text edit must not go out after the reset',
      );
      expect(container.read(chatViewModelProvider).messages, isEmpty);
    },
  );
}
