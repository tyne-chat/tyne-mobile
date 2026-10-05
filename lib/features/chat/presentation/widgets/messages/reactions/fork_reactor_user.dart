import 'package:fluxer_dart/export.dart';

/// A poll voter in the form the reactor row takes. Upstream's row is shared by
/// the reactions sheet and the poll voter list; the fork's row shows a
/// reaction's persona, which a voter does not have (tyne-chat/tyne#1212).
ReactionUserItemResponse forkReactorUserFromPartial(UserPartialResponse user) =>
    ReactionUserItemResponse(
      id: user.id,
      username: user.username,
      discriminator: user.discriminator,
      globalName: user.globalName,
      avatar: user.avatar,
      avatarColor: user.avatarColor,
      flags: user.flags,
      bot: user.bot,
      system: user.system,
      mentionFlags: user.mentionFlags,
    );
