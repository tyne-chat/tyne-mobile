import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/attachments/uploading_attachment_utils.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_send_match.dart';

final DateTime _sentAt = DateTime.utc(2026, 12, 17, 1, 50);

Message _message({
  String? nonce,
  List<Attachment> attachments = const <Attachment>[],
  Duration after = Duration.zero,
}) => Message(
  id: '1',
  channelId: 'channel-1',
  authorId: 'me',
  authorName: 'Me',
  content: '',
  timestamp: _sentAt.add(after),
  clientNonce: nonce,
  attachments: attachments,
);

/// A pending send of the file [title], or of several files when null.
Message _pending(String? title, {String nonce = 'a'}) => _message(
  nonce: nonce,
  attachments: <Attachment>[
    Attachment(
      id: kUploadingAttachmentPlaceholderId,
      filename: title ?? 'Uploading 2 files',
      title: title,
      url: '',
    ),
  ],
);

Message _delivered(
  List<String> files, {
  String? nonce,
  Duration after = Duration.zero,
}) => _message(
  nonce: nonce,
  after: after,
  attachments: <Attachment>[
    for (final String file in files)
      Attachment(id: file, filename: file, url: 'https://x.test/$file'),
  ],
);

void main() {
  test('two known nonces decide, whatever the files', () {
    final Message pending = _pending('a.png');
    expect(
      forkIsSameSend(pending, _delivered(<String>['b.png'], nonce: 'a')),
      isTrue,
    );
    expect(
      forkIsSameSend(pending, _delivered(<String>['a.png'], nonce: 'b')),
      isFalse,
    );
  });

  test('a file is known by its name, as the server writes it', () {
    final Message pending = _pending('Été à la mer: 1/2?.PNG');
    expect(
      forkIsSameSend(pending, _delivered(<String>['Été_à_la_mer_1_2.PNG'])),
      isTrue,
    );
    expect(
      forkIsSameSend(pending, _delivered(<String>['Été_à_la_mer_1_3.PNG'])),
      isFalse,
    );
    expect(forkIsSameSend(pending, _delivered(const <String>[])), isFalse);
  });

  test('a file may take long to upload, but arrives after it was sent', () {
    bool? arrives(Duration after) => forkIsSameSend(
      _pending('a.png'),
      _delivered(<String>['a.png'], after: after),
    );
    expect(arrives(const Duration(minutes: 20)), isTrue);
    expect(arrives(const Duration(hours: 1)), isFalse);
    expect(arrives(const Duration(seconds: -20)), isTrue);
    expect(arrives(const Duration(minutes: -1)), isFalse);
  });

  test('several files are not one file, and otherwise not decided here', () {
    expect(
      forkIsSameSend(_pending(null), _delivered(<String>['a.png'])),
      isFalse,
    );
    expect(
      forkIsSameSend(_pending(null), _delivered(<String>['a.png', 'b.png'])),
      isNull,
    );
  });

  test('a send without files is left to the rule on its text', () {
    expect(
      forkIsSameSend(_message(nonce: 'a'), _delivered(const <String>[])),
      isNull,
    );
  });
}
