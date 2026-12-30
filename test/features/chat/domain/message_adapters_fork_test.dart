// Fork: tyne-chat/tyne#1484. A pinned message comes in a type of its own, and
// what it says beyond upstream's fields (the persona, the server command, the
// version) was left out.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/data/fork_answered_list.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_dart/export.dart';

void main() {
  test('a pinned message says all that the message itself does', () {
    final ChannelPinResponseMessage pinned = ChannelPinResponseMessage.fromJson(
      <String, Object?>{
        'id': '1456075198955520000',
        'channel_id': '1456075198955520001',
        'author': <String, Object?>{
          'id': '1456075198955520002',
          'username': 'monty',
          'discriminator': '0001',
          'global_name': 'Monty',
          'avatar': 'a1',
          'avatar_color': 1,
          'flags': 0,
        },
        'type': 0,
        'flags': 4,
        'content': 'hello',
        'timestamp': '2026-12-27T20:00:00.000Z',
        'edited_timestamp': '2026-12-27T20:01:00.000Z',
        'pinned': true,
        'mention_everyone': true,
        'tts': true,
        'mentions': const <Object?>[],
        'mention_roles': <String>['1456075198955520003'],
        'embeds': <Object?>[
          <String, Object?>{'type': 'rich', 'title': 'song'},
        ],
        'nonce': '7',
        'version': 3,
        'subprofile': <String, Object?>{
          'id': '1456075198955520004',
          'name': 'Fox',
          'avatar': 'a2',
          'display_tag_text': 'den',
          'display_tag_icon': '🦊',
        },
        'command': <String, Object?>{
          'id': '1456075198955520005',
          'guild_id': '1456075198955520006',
          'name': 'roll',
        },
      },
    );
    final Message message = Message.fromPinnedMessage(pinned);
    final Message itself = Message.fromSdk(forkPinnedCopy(pinned));

    expect(
      <Object?>[message.personaName, message.personaTag, message.commandName],
      <String>['Fox', 'den', 'roll'],
    );
    // Everything that is stored of a message, and then what is not.
    expect(message.toCompanion(), itself.toCompanion());
    expect(
      <Object?>[message.version, message.tts, message.commandGuildId],
      <Object?>[itself.version, itself.tts, itself.commandGuildId],
    );
    expect(message.version, 3);
  });
}
