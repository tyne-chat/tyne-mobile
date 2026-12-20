typedef ChannelIdResolver = String? Function(String channelName);
typedef UserIdResolver = String? Function(String tag);

class SearchParseContext {
  const SearchParseContext({
    this.knownPersonas,
    this.currentUserId,
    this.resolveChannelByName,
    this.resolveUserByTag,
    this.firstDayOfWeek = DateTime.monday,
  });

  /// Fork: the personas a typed name can stand for (tyne-chat/tyne#46).
  final Iterable<Map<String, dynamic>> Function()? knownPersonas;

  final String? currentUserId;
  final int firstDayOfWeek;
  final ChannelIdResolver? resolveChannelByName;
  final UserIdResolver? resolveUserByTag;
}
