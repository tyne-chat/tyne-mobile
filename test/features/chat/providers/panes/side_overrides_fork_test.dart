// Fork: what the fork's own state does in upstream's split view, where the side pane has a chat view
// model of its own and shares every provider that `kSideScopedProviders` does not name.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/panes/fork_each_chat.dart';
import 'package:fluxer_app/features/chat/providers/panes/open_chats_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/timestamp_insert_provider.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_command_editing.dart';

import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/open_test_database.dart';

final Provider<Ref> _refProvider = Provider<Ref>((Ref ref) => ref);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer root;
  late ProviderContainer side;

  setUp(() {
    final FluxerDatabase db = openTestDatabase();
    root = paginationContainer(
      db,
      PaginatingAdapter(
        messagesByChannel: <String, List<Map<String, Object?>>>{},
      ),
    );
    side = root.read(chatPanesProvider.notifier).side;
    addTearDown(() async {
      root.dispose();
      await db.close();
    });
  });

  test('a timestamp picked in one pane does not reach the other', () {
    side.read(pendingTimestampInsertProvider.notifier).emit(1, 'R');

    expect(side.read(pendingTimestampInsertProvider), isNotNull);
    expect(root.read(pendingTimestampInsertProvider), isNull);
  });

  test('a server command picked in one pane does not reach the other', () {
    side
        .read(pendingGuildCommandInsertProvider.notifier)
        .emit('channel-2', 'hug');

    expect(side.read(pendingGuildCommandInsertProvider), isNotNull);
    expect(root.read(pendingGuildCommandInsertProvider), isNull);
  });

  test('a changed persona is handed to the chat of both panes', () {
    final List<ChatViewModel> chats = <ChatViewModel>[];
    forkForEachChat(root.read(_refProvider), chats.add);

    expect(chats, hasLength(2));
    expect(chats.first, same(root.read(chatViewModelProvider.notifier)));
    expect(chats.last, same(side.read(chatViewModelProvider.notifier)));
  });
}
