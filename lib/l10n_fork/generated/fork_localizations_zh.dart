// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class ForkLocalizationsZh extends ForkLocalizations {
  ForkLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get chatMessageChangePersona => '切换人格';

  @override
  String get chatAttachmentPanelVoice => '语音';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => '快速切换按钮';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      '将消息输入框中的语音消息按钮替换为快速切换按钮，以便快速导航';

  @override
  String get userSettingsCheckForUpdates => '检查更新';

  @override
  String get userSettingsCheckingForUpdates => '正在检查更新…';

  @override
  String get userSettingsAppUpToDate => 'Tyne 已是最新版本';

  @override
  String get userSettingsUpdateAvailableTitle => '有可用更新';

  @override
  String get userSettingsUpdateDownloadAction => '下载并安装';

  @override
  String get userSettingsUpdateInstallAction => '安装更新';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return '正在下载更新（$percent%）…';
  }

  @override
  String get userSettingsUpdateFailed => '检查或下载更新失败。';

  @override
  String get personaSelectTitle => '选择人格';

  @override
  String get personaSettingsHeader => '人格设置';

  @override
  String get personaManageAction => '管理';

  @override
  String get personaSearchPlaceholder => '搜索人格、标签、代词...';

  @override
  String get personaModeManual => '手动';

  @override
  String get personaModeLast => '最近使用';

  @override
  String get personaModeManualDescription => '在更改之前，始终以选定的人格发送。';

  @override
  String get personaModeLastDescription => '自动切换到上一条消息中使用的人格。';

  @override
  String get personaRecentHeader => '最近人格';

  @override
  String personaAllHeader(int count) {
    return '所有人格 ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return '搜索结果 ($count)';
  }

  @override
  String get personaRootAccountLabel => '根账户 (默认)';

  @override
  String get personaEmptyState => '尚未配置人格。请通过“管理人格”创建一个。';

  @override
  String get personaEmptySearch => '未找到匹配的人格。';

  @override
  String get personaEditTitle => '编辑人格';

  @override
  String get personaCreateTitle => '创建人格';

  @override
  String get personaDisplayNameLabel => '显示名称';

  @override
  String get personaPronounsLabel => '代词';

  @override
  String get personaPronounsHint => '例如：they/them';

  @override
  String get personaAliasesLabel => '别名';

  @override
  String get personaAliasLabel => '别名';

  @override
  String get personaAliasesHelp => '用来找到此人格的其他名称';

  @override
  String personaAddAlias(int count, int max) {
    return '添加别名 ($count/$max)';
  }

  @override
  String get personaRemoveAlias => '删除别名';

  @override
  String get personaBioHint => '向他人介绍此人格...';

  @override
  String get personaUpdatedToast => '人格已更新';

  @override
  String personaUpdateFailedToast(String error) {
    return '更新人格失败：$error';
  }

  @override
  String get personaSectionTitle => '人格';

  @override
  String get personaDisplayNameHint => '人格名称';

  @override
  String personaSendingAsTag(String name) {
    return '以 $name 发送 (通过标签匹配)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return '以 $name 发送 (已锁定)';
  }

  @override
  String personaSendingAs(String name) {
    return '以 $name 发送';
  }

  @override
  String personaPostingAs(String name) {
    return '以 $name 发布';
  }

  @override
  String personaSendingAsRoot(String username) {
    return '以 @$username 发送';
  }

  @override
  String get personaSendHeldNotLoaded => '未发送：你的人格尚未加载。';

  @override
  String personaSendHeldAskAccount(String username) {
    return '未发送：你的人格尚未加载。改为以 @$username 身份发送？';
  }

  @override
  String get personaSendAsAccountAction => '仍然发送';

  @override
  String get personaMainAccount => '主账户';

  @override
  String get personaEditPersona => '编辑人格';

  @override
  String get userSettingsNavPersonas => '人格';

  @override
  String get personaSettingsDescription => '配置您的活跃人格模式、自定义显示标签，并管理个人人格。';

  @override
  String get personaDisplayTagSection => '显示标签';

  @override
  String get personaDisplayTagDescription =>
      '显示标签将出现在消息中所有人格名称旁边。如果未设置显示标签，将显示您的账户头像。';

  @override
  String get personaDisplayTagLabel => '显示标签文本';

  @override
  String get personaDisplayTagHint => '例如：SYS';

  @override
  String get personaDisplayTagIconLabel => '显示标签图标';

  @override
  String get personaUploadTagIcon => '上传图标';

  @override
  String get personaChangeTagIcon => '更改图标';

  @override
  String get personaRemoveTagIcon => '移除图标';

  @override
  String get personaChatPreviewTitle => '聊天预览';

  @override
  String get personaChatPreviewSampleMessage => '你好！这是带有您的显示标签和活跃人格的消息外观预览。';

  @override
  String get personaListTitle => '已配置的人格';

  @override
  String get personaAddButton => '添加人格';

  @override
  String get personaActiveBadge => '有效';

  @override
  String get personaMakeActive => '设为活跃';

  @override
  String get personaDeleteTitle => '删除人格';

  @override
  String personaDeleteMessage(String name) {
    return '确定要删除“$name”吗？已删除的人格之后可以在“设置 › 人格”的“已删除的人格”中恢复。';
  }

  @override
  String get personaDeleteConfirm => '删除';

  @override
  String get personaDeletedToast => '人格已删除';

  @override
  String get personaCreatedToast => '人格已创建';

  @override
  String personaCreateFailedToast(String error) {
    return '创建人格失败：$error';
  }

  @override
  String get personaChangeAvatar => '更换头像';

  @override
  String get personaRemoveAvatar => '移除头像';

  @override
  String get personaUploadAvatar => '上传头像';

  @override
  String get personaTagsLabel => '人格标签';

  @override
  String get personaAutoTagDisabledLabel => '不匹配此人格的标签';

  @override
  String get personaAutoTagDisabledDescription => '输入这些标签不会切换到此人格。标签将按原样发送。';

  @override
  String get personaTagPrefixLabel => '前缀';

  @override
  String get personaTagSuffixLabel => '后缀';

  @override
  String get personaVisibilityLabel => '可见性';

  @override
  String get personaVisibilityUnlisted => '未列出';

  @override
  String get personaVisibilityPublic => '公开';

  @override
  String get personaVisibilityPrivate => '私密';

  @override
  String get personaNameRequired => '请输入人格显示名称';

  @override
  String get personaNameTooLong => '人格显示名称不能超过 100 个字符';

  @override
  String get personaTagPrefixTooLong => '人格标签前缀不能超过 32 个字符';

  @override
  String get personaTagSuffixTooLong => '人格标签后缀不能超过 32 个字符';

  @override
  String personaTagCollisionError(String tag, String name) {
    return '标签“$tag”已被“$name”使用。';
  }

  @override
  String get chatInsertTimestamp => '插入时间戳';

  @override
  String get chatAttachmentSendVoiceMessage => '发送语音消息';

  @override
  String get timestampPickerTitle => '插入时间戳';

  @override
  String get timestampPickerInsert => '插入';

  @override
  String get timestampCopied => '时间戳已复制';

  @override
  String get timestampPickerTimeLabel => '时间';

  @override
  String get timestampPickerDateLabel => '日期';

  @override
  String get timestampPickerTimeSectionLabel => '时间';

  @override
  String get timestampPickerTimezoneLabel => '时区';

  @override
  String get timestampPickerFormatPreviewLabel => '格式预览';

  @override
  String get timestampPickerNlpPlaceholder => '例如：明天下午3点，2小时后，现在';

  @override
  String get timestampPickerSearchTimezones => '搜索时区...';

  @override
  String get userProfileTimezoneSettingLabel => '时区';

  @override
  String get userProfileTimezoneSettingDescription => '用于在个人资料中显示您的当地时间。';

  @override
  String get userProfileTimezoneNone => '无';

  @override
  String get chatReactAs => '回应身份...';

  @override
  String get emojiCopy => '复制表情';

  @override
  String get emojiCopyLink => '复制链接';

  @override
  String get emojiMarkFrequentlyUsed => '标为常用';

  @override
  String get emojiUnmarkFrequentlyUsed => '取消常用标记';

  @override
  String get emojiMarkFrequentlyUsedByPersona => '标为此人格的常用表情';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona => '取消此人格的常用标记';

  @override
  String get personaSignatureEmojisLabel => '专属表情符号';

  @override
  String get personaSignatureEmojisDescription =>
      '使用专属表情符号回应时，无论当前活跃角色是谁，都将始终以此角色身份回应。';

  @override
  String get personaAddSignatureEmoji => '添加表情符号';

  @override
  String get personaSignatureEmojiAlreadyAdded => '此表情符号已添加为专属表情符号';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return '专属表情符号已被角色“$name”使用';
  }

  @override
  String get personaRemoveSignatureEmoji => '移除专属表情符号';

  @override
  String get signalBarLabel => '信号栏';

  @override
  String get signalBarShow => '显示信号栏';

  @override
  String get signalBarHide => '隐藏信号栏';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label：$names';
  }

  @override
  String get signalBarNobody => '还没有人开启此信号';

  @override
  String get signalBarReset => '为所有人重置信号';

  @override
  String signalBarTurnOff(String name) {
    return '关闭 $name';
  }

  @override
  String get signalBarDmTurnOn => '开启信号栏';

  @override
  String get signalBarDmTurnOff => '关闭信号栏';

  @override
  String instanceUrlHelperDefault(String domain) {
    return '默认实例请使用 $domain，或输入其他实例的准确 URL。';
  }

  @override
  String get instanceResetToDefault => '重置为默认实例';

  @override
  String get personaScopeTitle => '人格适用范围';

  @override
  String get personaScopeGlobal => '所有地方';

  @override
  String get personaScopeGlobalDescription => '所有频道使用同一个人格。';

  @override
  String get personaScopeChannel => '每个频道';

  @override
  String get personaScopeChannelDescription => '每个频道保留各自的人格。新频道以你的账户开始。';

  @override
  String get personaActiveForChannel => '此频道的活跃人格';

  @override
  String get personaPickerChannelOnly => '仅限此频道';

  @override
  String get personaProfilePrivate => '此人格的个人资料为私密。';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return '图片文件过大。请选择小于 $maxSize 的文件。';
  }

  @override
  String get gifPickerSearchKlipyBrand => '搜索 KLIPY';

  @override
  String get appUpdateDownloadFailed => '下载更新失败';

  @override
  String get appUpdateInstallFailed => '安装更新失败';

  @override
  String get personaChangeMessageFailed => '更改消息的人格失败';

  @override
  String get personaActiveCleared => '已清除活跃人格';

  @override
  String get klipyPoweredBy => '由 KLIPY 提供支持';

  @override
  String personaTagPairDuplicate(String pattern) {
    return '此人格上存在重复的标签对“$pattern”';
  }

  @override
  String personaAddTagPair(int count) {
    return '添加标签对（$count/5）';
  }

  @override
  String get personaTagExampleText => '文本';

  @override
  String get personaPreviewNameFallback => '用户';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne 意外关闭。分享匿名的崩溃和错误数据可以帮助我们更快地修复问题。';

  @override
  String get crashReportingSectionDescription =>
      '分享崩溃和性能数据，帮助修复 Tyne 中的错误。此选项默认关闭。';

  @override
  String get crashReportingDescription =>
      '即使你登录的是其他实例，报告也会发送到 Tyne 自己的错误跟踪系统。报告不包含实例名称、ID 或消息内容。';

  @override
  String get instanceStatusSignalLink => '加入我们的 Signal 群聊获取最新消息';

  @override
  String get instanceOutageBody => '正在尝试重新连接…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain 正在维护。恢复后 Tyne 会自动重新连接。';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return '无法运行 /$name：$detail';
  }

  @override
  String get guildCommandBroken => '它的脚本有问题。';

  @override
  String guildCommandOneLine(String name) {
    return '/$name 后输入的内容必须在一行之内。';
  }

  @override
  String get permissionCreateCommands => '创建命令';

  @override
  String get permissionManageCommands => '管理命令';

  @override
  String get permissionUseExternalCommands => '使用外部命令';

  @override
  String get permissionCreateCommandsDescription => '为此社区创建命令，并编辑或删除自己的命令。';

  @override
  String get permissionManageCommandsDescription => '编辑或删除此社区中任何人的命令。';

  @override
  String get permissionUseExternalCommandsDescription => '使用其他社区的命令。';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      '在此频道中使用其他社区的命令。';

  @override
  String get guildSettingsCategoryMessageTools => '消息工具';

  @override
  String get guildSettingsCommands => '命令';

  @override
  String get guildCommandsLoadFailed => '无法加载命令。';

  @override
  String get guildCommandsSubtitle => '成员输入 /name 即可发布的消息。';

  @override
  String get guildCommandsSlots => '命令槽位';

  @override
  String get guildCommandsNew => '新建命令';

  @override
  String get guildCommandsSearch => '搜索命令';

  @override
  String get guildCommandsEmptyTitle => '没有命令';

  @override
  String get guildCommandsEmptyBody => '此社区还没有命令。';

  @override
  String get guildCommandsSaved => '命令已保存';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return '无法保存 /$name：$detail';
  }

  @override
  String guildCommandEdit(String name) {
    return '编辑 /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '删除 /$name？';
  }

  @override
  String get guildCommandDeleteBody => '此操作无法撤销。由它生成的消息仍会显示是哪个命令生成的。';

  @override
  String get guildCommandDelete => '删除';

  @override
  String get guildCommandDeleteCommand => '删除命令';

  @override
  String get guildCommandSectionCommand => '命令';

  @override
  String get guildCommandName => '名称';

  @override
  String get guildCommandNameInvalid => '请使用小写字母、数字、- 和 _，最多 32 个字符。';

  @override
  String get guildCommandNameTaken => '已有其他命令或内置命令使用此名称。';

  @override
  String get guildCommandDescription => '描述';

  @override
  String get guildCommandSectionInput => '输入';

  @override
  String get guildCommandInputNone => '无';

  @override
  String get guildCommandInputOptional => '可选';

  @override
  String get guildCommandInputRequired => '必需';

  @override
  String get guildCommandHint => '提示';

  @override
  String get guildCommandMessage => '消息';

  @override
  String get guildCommandInsert => '插入：';

  @override
  String get guildCommandInsertPerson => '使用者';

  @override
  String get guildCommandInsertInput => '输入的内容';

  @override
  String get guildCommandPreview => '预览';

  @override
  String get guildCommandSampleInput => '示例输入';

  @override
  String guildCommandMadeWith(String name) {
    return '由 /$name 生成';
  }

  @override
  String guildCommandClearBox(String name) {
    return '清空消息框后即可使用 /$name';
  }

  @override
  String get guildCommandEmptyMessage => '这不会发布任何内容，因此命令会失败。';

  @override
  String get guildCommandUseScriptEditor => '使用脚本编辑器';

  @override
  String get guildCommandUseBasicEditor => '使用基础编辑器';

  @override
  String get guildCommandScript => '脚本';

  @override
  String get guildCommandRunAgain => '再次运行';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return '没有名为 $name 的标签。';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return '没有名为 $name 的过滤器。';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name 始终未闭合。';
  }

  @override
  String get guildCommandIssueTooLong => '脚本过长。';

  @override
  String get guildCommandIssueTooLarge => '脚本生成的文本过多。';

  @override
  String get guildCommandIssueTooSlow => '脚本运行时间过长。';

  @override
  String get guildCommandIssueInvalid => '无法读取这部分内容。';

  @override
  String get guildCommandIssueFailed => '这部分因错误而停止。';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return '第 $line 行，第 $column 列：$problem';
  }

  @override
  String get guildCommandReferenceTitle => '脚本参考';

  @override
  String get guildCommandReferencePerson => '使用者（提及形式）';

  @override
  String get guildCommandReferencePersonName => '使用者的名称';

  @override
  String get guildCommandReferenceTarget => '第一个被提及的人（如有）';

  @override
  String get guildCommandReferenceTargetName => '此人的名称';

  @override
  String get guildCommandReferenceChannel => '频道（提及形式）';

  @override
  String get guildCommandReferenceCommunity => '此社区的名称';

  @override
  String get guildCommandExampleRandom => '随机选择一个选项';

  @override
  String get guildCommandExampleDepends => '根据输入的内容更改消息';

  @override
  String get guildCommandExampleOneWord => '随机选择一个词';

  @override
  String get guildCommandExampleWordForNumber => '根据数字选择对应的词';

  @override
  String get guildCommandExampleOrdinal => '将数字写成 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => '完整脚本指南';

  @override
  String get guildCommandCounters => '计数器';

  @override
  String get guildCommandCounterAdd => '添加计数器';

  @override
  String get guildCommandCounterSeparately => '分别计数:';

  @override
  String get guildCommandCounterPersonMentioned => '被提及的人';

  @override
  String get guildCommandCounterChannel => '频道';

  @override
  String get guildCommandCounterPersonas => '分别计数人格';

  @override
  String get guildCommandCounterRemove => '移除计数器';

  @override
  String get guildCommandCounterReset => '重置计数';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '要重置 $name 的计数吗?此操作无法撤销。';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      '请使用小写字母、数字和 _,以字母开头,且不要使用脚本已占用的名称。';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return '在脚本中以 $variable 使用。每次运行会先加一,所以第一次读到的是 1。';
  }

  @override
  String get notificationsAlertEveryMessageLabel => '每条消息都提醒';

  @override
  String get notificationsAlertEveryMessageDescription =>
      '关闭后，活跃的对话只提醒一次，之后静默更新，直到你阅读或清除它。';

  @override
  String personaGalleryTitle(int count) {
    return '人格（$count）';
  }

  @override
  String personaGallerySearchOther(String name) {
    return '搜索 $name 的人格';
  }

  @override
  String get personaGallerySearchOwn => '搜索你的人格';

  @override
  String get personaGallerySortBy => '排序方式';

  @override
  String get personaGallerySortName => '名称（A–Z）';

  @override
  String get personaGallerySortMostUsed => '最常使用';

  @override
  String get personaGallerySortRecentlyUsed => '最近使用';

  @override
  String get personaGalleryViewGallery => '图库';

  @override
  String get personaGalleryViewList => '列表';

  @override
  String get personaGalleryViewAvatars => '头像';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown / $total 个人格';
  }

  @override
  String get personaGalleryNoMatch => '没有与你的搜索匹配的人格。';

  @override
  String get personaGalleryLoadFailed => '无法加载人格。';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个公开人格',
    );
    return '其他人能看到 $_temp0。';
  }

  @override
  String get personaGalleryShowHidden => '显示未列出和私密的人格';

  @override
  String get personaGalleryManage => '管理人格';

  @override
  String get personaGalleryNonePublic =>
      '你还没有公开的人格。将人格的可见性设为“公开”后，其他人就能在这里看到它。';

  @override
  String get personaGalleryNoBio => '还没有简介。';

  @override
  String personaGalleryCreated(String date) {
    return '创建于 $date';
  }

  @override
  String get personaBulkSelect => '选择';

  @override
  String get personaBulkSelectAll => '全选';

  @override
  String personaBulkSelectedCount(int count) {
    return '已选择 $count 个';
  }

  @override
  String get personaFilterAll => '全部';

  @override
  String get personaBulkMakePublic => '设为公开';

  @override
  String get personaBulkMakeUnlisted => '设为未列出';

  @override
  String get personaBulkMakePrivate => '设为私密';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格',
    );
    return '将 $_temp0设为公开？';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格',
    );
    return '将 $_temp0设为私密？';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格',
    );
    return '删除 $_temp0？';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      '其他人会在你的人格列表中看到它们，并能打开它们的资料。你可以随时改回来。';

  @override
  String get personaBulkConfirmPrivateBody =>
      '它们的资料将对他人隐藏。名称和头像仍会显示在它们的消息和回应上。';

  @override
  String get personaBulkConfirmDeleteBody =>
      '已删除的人格之后可以在“设置 › 人格”的“已删除的人格”中恢复。';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格已设为公开',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格已设为未列出',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格已设为私密',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 个人格',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => '无法更改这些人格。请重试。';

  @override
  String get personaFilterEmpty => '这里没有人格。';

  @override
  String get personaGalleryChooseFeatured => '选择要展示的人格';

  @override
  String get personaUndo => '撤销';

  @override
  String get personaReactionsTitle => '你的反应';

  @override
  String get personaReactionsEveryoneElse => '其他人';

  @override
  String get personaReactionsCurrent => '当前';

  @override
  String get personaReactionsAccount => '账号';

  @override
  String get personaReactionsSomeoneElse => '以其他身份回应...';

  @override
  String get personaReactionsDone => '完成';

  @override
  String get personaSettingsReactionsHeader => '反应';

  @override
  String get personaSettingsMultiReactions => '同时以多个人格做出反应';

  @override
  String get personaDuplicateButton => '复制人格';

  @override
  String personaCopyOf(String name) {
    return '$name 的副本';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个聊天',
    );
    return '你在所有地方的信号 · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个聊天',
    );
    return '在所有地方设置（$_temp0）';
  }

  @override
  String signalsEverywhereSet(String label) {
    return '在所有地方设置 $label';
  }

  @override
  String get signalsEverywhereTurnAllOff => '全部关闭';

  @override
  String get signalsEverywhereRestore => '恢复…';

  @override
  String get signalsEverywhereNone => '你没有在任何地方开启信号。';

  @override
  String get signalsRestoreTitle => '要恢复你的信号吗？';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return '恢复你在 $time 将 $label 设置到所有地方之前开启的信号。你现在在那里开启的信号将被关闭。';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return '恢复你在 $time 全部关闭之前开启的信号。你现在在那里开启的信号将被关闭。';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return '恢复你在 $time 上次恢复之前开启的信号。你现在在那里开启的信号将被关闭。';
  }

  @override
  String get signalsRestoreNow => '当前';

  @override
  String get signalsRestoreAfter => '恢复后';

  @override
  String signalsRestoreLeftOut(String chats) {
    return '已跳过，因为你无法再在这些聊天中发言：$chats';
  }

  @override
  String get signalsRestoreConfirm => '恢复';

  @override
  String get signalsRestoreUnavailable => '无法加载“恢复”将更改的内容。请重试。';

  @override
  String get signalsRestoreNothing => '没有可恢复的内容。';

  @override
  String get signalsProfileMenu => '信号';

  @override
  String get signalsEverywhereTurnOffChat => '关闭信号';

  @override
  String signalsRestoreBeforeChange(String time) {
    return '恢复你在 $time 上次在所有地方更改之前开启的信号。你现在在那里开启的信号将被关闭。';
  }

  @override
  String get personaCopyBadge => '新建人格';

  @override
  String get deletedPersonasTitle => '已删除的人格';

  @override
  String get deletedPersonasDescription =>
      '已删除的人格仍会显示在其旧消息上，但没有人能选择它们，也不计入你的数量上限。恢复某个人格会带回同一个人格及其历史记录。';

  @override
  String get deletedPersonasShow => '显示已删除的人格';

  @override
  String get deletedPersonasLoadFailed => '无法加载已删除的人格。';

  @override
  String get deletedPersonasEmpty => '没有已删除的人格。';

  @override
  String deletedPersonaDeletedAt(String date) {
    return '删除于 $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已使用 $count 次',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => '恢复';

  @override
  String personaRestored(String name) {
    return '$name 回来了。';
  }

  @override
  String personaRestoredWithout(String items) {
    return '恢复时缺少 $items：它们现在属于另一个人格。';
  }

  @override
  String get personaRestoreFailed => '无法恢复该人格。';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return '恢复$name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return '贴纸会保留原始尺寸（每边最多 2048 像素），并且大小必须小于 $maxSize。更大的静态图像将自动缩小并压缩。动画贴纸和 SVG 必须已经符合大小限制。';
  }

  @override
  String get importedUserTag => '已导入';

  @override
  String get importedUserTooltip => '不在 Tyne 上的人的占位帐号：这些消息是从 Discord 导入的。';

  @override
  String importedDmBarrier(String name) {
    return '$name 不在 Tyne 上：这段对话是从 Discord 导入的，新消息无法送达对方。';
  }

  @override
  String get guildEmojiSortAndGroup => '排序和分组';

  @override
  String get guildEmojiSortName => '名称（A–Z）';

  @override
  String get guildEmojiSortRecent => '最近添加';

  @override
  String get guildEmojiGroupSplit => '非动态与动态分开';

  @override
  String get guildEmojiGroupTogether => '全部在一个列表中';

  @override
  String guildEmojiAllSection(int count) {
    return '表情（$count）';
  }

  @override
  String get forwardAs => '转发身份';

  @override
  String forwardAsName(String name) {
    return '以 $name 身份转发';
  }

  @override
  String get personaGroupNew => '新建分组';

  @override
  String get personaGroupNameLabel => '分组名称';

  @override
  String get personaGroupCreate => '创建分组';

  @override
  String get personaGroupRename => '重命名分组';

  @override
  String get personaGroupDelete => '删除分组';

  @override
  String personaGroupDeleteConfirm(String name) {
    return '要删除分组“$name”吗？其中的人格会保留。';
  }

  @override
  String get personaGroupNone => '未分组';

  @override
  String get personaGroups => '分组';

  @override
  String get personaGroupAddTo => '添加到分组';

  @override
  String get personaGroupNewEllipsis => '新建分组…';

  @override
  String get personaGroupSelectMembers => '选择其中的人格';

  @override
  String get personaGroupsDone => '完成';

  @override
  String personaGroupOptions(String name) {
    return '$name 的选项';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return '从“$name”中移除';
  }

  @override
  String get personaGroupFailed => '无法更改分组。请重试。';

  @override
  String get personaMentionableByLabel => '谁可以提及';

  @override
  String get personaMentionableByEveryone => '所有人';

  @override
  String get personaMentionableBySelf => '仅你';

  @override
  String get personaMentionableByNobody => '无人';

  @override
  String get personaMentionableByEveryoneDescription => '任何人输入 @ 或搜索时都能找到此人格。';

  @override
  String get personaMentionableBySelfDescription => '仅你的账号在输入 @ 或搜索时能找到它。';

  @override
  String get personaMentionableByNobodyDescription =>
      '不会出现在 @ 建议和搜索筛选中，你的也不例外。它仍可发言，其资料跟随可见性。';

  @override
  String get personaMentionableByFollows => '在你选择之前，跟随可见性。';

  @override
  String get personaMentionableByFollowVisibility => '跟随可见性';

  @override
  String get personaBulkMentions => '提及';

  @override
  String get personaBulkMentionsEveryone => '允许所有人提及';

  @override
  String get personaBulkMentionsSelf => '仅允许你提及';

  @override
  String get personaBulkMentionsNobody => '不允许任何人提及';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '现在所有人都可以提及 $count 个人格',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '现在仅你可以提及 $count 个人格',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '现在任何人都不能提及 $count 个人格',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个人格的提及设置现已跟随可见性',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable => '任何人的提及建议中都不会出现此人格';

  @override
  String get bookmarkRemoveConfirmDescription => '要移除此书签吗？';

  @override
  String get chatAudioViewCover => '查看封面';

  @override
  String get mediaViewerShowControls => '显示控件';

  @override
  String get mediaViewerHideControls => '隐藏控件';

  @override
  String get personaBlockButton => '屏蔽';

  @override
  String get personaUnblockButton => '取消屏蔽';

  @override
  String get personaBlockConfirmTitle => '屏蔽人格';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '要屏蔽$personaName吗？其消息将像已屏蔽用户的消息一样被折叠。$ownerName的其他人格不受影响。';
  }

  @override
  String get personaUnblockConfirmTitle => '解除屏蔽人格';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '要解除屏蔽$personaName吗？';
  }

  @override
  String get personaBlockFailed => '无法屏蔽该人格。请重试。';

  @override
  String get personaUnblockFailed => '无法解除屏蔽该人格。请重试。';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => '在表情后添加空格';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      '关闭后可将表情紧挨着放在一起，用于由多个表情组成的图案。';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => '表情间距';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyne 应用隐私政策';

  @override
  String get gatewayOfflineToastTyne => '你已离线。恢复联网后，Tyne 会自动重新连接。';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+ 内容在 iPhone 和 iPad 上已关闭。如需在这里查看标记为 18+ 的社区和频道，请在网页版或桌面版上打开 Tyne，前往设置中的“隐私”，然后开启“允许在 iPhone 和 iPad 上显示 18+ 内容”。';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      '如需在这里选择“显示”，请在网页版或桌面版上打开 Tyne，前往设置中的“隐私”，然后开启“允许在 iPhone 和 iPad 上显示 18+ 内容”。';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return '看起来你正在使用 $processor。在此基础上再叠加 Tyne 的音频处理可能导致音量忽大忽小或失真。直接输入会原样传递你的音频。';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      '后台投递受限。请允许 Tyne 在后台运行，以便通知按时送达';

  @override
  String get observabilityReportingConsentBodyTyne =>
      '报告包含崩溃日志、错误、性能数据、网络请求耗时，以及导致问题的界面和点按操作，并关联到此次安装的随机 ID。报告绝不包含消息内容，且只会发送到 Tyne 自己的错误追踪系统。你可以随时关闭此功能。';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return '此实例的版本对本应用来说过旧。请联系 $domain 的运营者进行更新。';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain 运行的服务器版本比本应用支持的版本更新。请更新应用后重试。';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain 未使用安全连接（https）。Tyne 仅通过 http 连接你本地网络中的实例。';
  }

  @override
  String get assistantNeedsLoginTyne => '请先打开 Tyne 并登录。';

  @override
  String get assistantNotFoundTyne => 'Tyne 找不到该内容。';

  @override
  String get assistantFailedTyne => 'Tyne 无法完成此操作。';

  @override
  String get assistantOkOpenedTyne => '正在打开 Tyne。';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne 在后台停留达到你选择的时长后，会要求输入 PIN 码。应用锁对此设备上的所有账号生效。';

  @override
  String get appLockTurnOffConfirmBodyTyne => 'Tyne 打开时将不再要求输入 PIN 码。';

  @override
  String get appLockUnlockTitleTyne => '解锁 Tyne';

  @override
  String get appLockBiometricReasonTyne => '解锁 Tyne';

  @override
  String get appLockRowDescriptionTyne => '打开 Tyne 时需要输入 PIN 码';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      '已开启。离开 Tyne 后立即锁定。';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return '打开 Tyne 时需要输入 PIN 码或使用 $method';
  }

  @override
  String get stageJoinClientUnsupportedTyne => '暂时无法通过当前连接加入此舞台。请重启 Tyne 后重试。';

  @override
  String messageA11yAccount(String name) {
    return '账号：$name';
  }

  @override
  String get personaRemoveTagPair => '移除标签对';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne 会把每个收藏作为文件保存到这部手机上，并在你添加或移除收藏时更新这些副本。如果某个收藏的原始文件已不可用，你可以从这份副本恢复。';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne 会把每个收藏作为文件保存到你选择的文件夹中，并在你添加或移除收藏时更新该文件夹。如果某个收藏的原始文件已不可用，你可以从这份副本恢复。';

  @override
  String get favoriteItemsImportNewerTyne => '这个压缩包由更新版本的 Tyne 创建。请更新应用后重试。';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      '无法读取该文件。请选择 Tyne 收藏压缩包 (.zip) 或链接列表 (.txt)。';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne 无法将副本保存到这部手机上。请重试。';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne 找不到该文件夹。请重新连接驱动器或选择其他文件夹。';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne 无权写入此文件夹。请选择其他文件夹或更改其权限。';

  @override
  String get backupCodesGenerateNew => '生成新的备份码';

  @override
  String get backupCodesGenerateNewDescription => '获取一组新的备份码，用于找回账号。旧的备份码将失效。';

  @override
  String get backupCodesRegenerateTitle => '重新生成备份码';

  @override
  String get backupCodesRegenerateDescription => '这会使你现有的备份码失效，并生成新的备份码。';

  @override
  String get discardChangesTitle => '放弃未保存的更改？';

  @override
  String get discardChangesDescription => '你的更改尚未保存。放弃后将无法恢复。';

  @override
  String get discardChangesKeepEditing => '继续编辑';

  @override
  String get discardChangesConfirm => '放弃更改';

  @override
  String personaDraftRestored(String time) {
    return '已恢复未保存的更改（$time）。';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return '已恢复未保存的更改（$time），不含新图片。';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      '在 Tyne 和其他实例上同时保持多个账号登录，并提供账号栏、账号切换器和汇总所有账号的收件箱。';

  @override
  String get voiceErrorGatewayReconnectingTyne => 'Tyne 正在重新连接。恢复联网后请重试。';

  @override
  String get voiceDetailsReconnectingHintTyne => '连接短暂中断。Tyne 正在让你重新加入。';

  @override
  String get voicePanelReasonNoReplyTyne => 'Tyne 未能及时响应加入请求。';

  @override
  String get voicePanelReasonTransportTyne => 'Tyne 无法连接到语音服务器。';

  @override
  String get voiceDetailsAdviceRefusedTyne => '频道可能已满，或者需要较新版本的 Tyne。';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne 正忙，未能准备好 $filename。请稍后重试。';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '无法发送 $filename。Tyne 会移除照片和视频中的位置等隐藏信息，但无法对此文件执行此操作。请尝试另存为 PNG 或 JPEG 格式的新副本。';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '无法发送 $filename。Tyne 会移除照片和视频中的位置等隐藏信息，但无法对此文件执行此操作。请尝试将其转换为其他格式。';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel => '未使用的表情和头像保留时间';

  @override
  String get advancedSettingKeepSmallImagesDescription => '包括社区图标。';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 年';

  @override
  String get voiceMinimizeOwnPicture => '最小化我的画面';

  @override
  String get voiceShowOwnPicture => '显示我的画面';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class ForkLocalizationsZhHant extends ForkLocalizationsZh {
  ForkLocalizationsZhHant() : super('zh_Hant');

  @override
  String get chatMessageChangePersona => '切換人格';

  @override
  String get chatAttachmentPanelVoice => '語音';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => '快速切換按鈕';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      '將訊息輸入框中的語音訊息按鈕替換為快速切換按鈕，以便快速導航';

  @override
  String get userSettingsCheckForUpdates => '檢查更新';

  @override
  String get userSettingsCheckingForUpdates => '正在檢查更新…';

  @override
  String get userSettingsAppUpToDate => 'Tyne 已是最新版本';

  @override
  String get userSettingsUpdateAvailableTitle => '有可用更新';

  @override
  String get userSettingsUpdateDownloadAction => '下載並安裝';

  @override
  String get userSettingsUpdateInstallAction => '安裝更新';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return '正在下載更新（$percent%）…';
  }

  @override
  String get userSettingsUpdateFailed => '檢查或下載更新失敗。';

  @override
  String get personaSelectTitle => '選擇人格';

  @override
  String get personaSettingsHeader => '人格設定';

  @override
  String get personaManageAction => '管理';

  @override
  String get personaSearchPlaceholder => '搜尋人格、標籤、代名詞...';

  @override
  String get personaModeManual => '手動';

  @override
  String get personaModeLast => '最後使用';

  @override
  String get personaModeManualDescription => '在變更之前，一律以選定的人格傳送。';

  @override
  String get personaModeLastDescription => '自動切換至上一則訊息中使用的人格。';

  @override
  String get personaRecentHeader => '最近使用的人格';

  @override
  String personaAllHeader(int count) {
    return '所有人格 ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return '搜尋結果 ($count)';
  }

  @override
  String get personaRootAccountLabel => '根帳號 (預設)';

  @override
  String get personaEmptyState => '尚未設定任何人格。請透過「管理人格」建立一個。';

  @override
  String get personaEmptySearch => '找不到符合的人格。';

  @override
  String get personaEditTitle => '編輯人格';

  @override
  String get personaCreateTitle => '建立人格';

  @override
  String get personaDisplayNameLabel => '顯示名稱';

  @override
  String get personaPronounsLabel => '代名詞';

  @override
  String get personaPronounsHint => '例如：they/them';

  @override
  String get personaAliasesLabel => '別名';

  @override
  String get personaAliasLabel => '別名';

  @override
  String get personaAliasesHelp => '用來找到此人格的其他名稱';

  @override
  String personaAddAlias(int count, int max) {
    return '新增別名 ($count/$max)';
  }

  @override
  String get personaRemoveAlias => '移除別名';

  @override
  String get personaBioHint => '向其他人介紹這個人格...';

  @override
  String get personaUpdatedToast => '人格已更新';

  @override
  String personaUpdateFailedToast(String error) {
    return '更新人格失敗：$error';
  }

  @override
  String get personaSectionTitle => '人格';

  @override
  String get personaDisplayNameHint => '人格名稱';

  @override
  String personaSendingAsTag(String name) {
    return '以 $name 的身分傳送 (透過標籤比對)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return '以 $name 的身分傳送 (已鎖定)';
  }

  @override
  String personaSendingAs(String name) {
    return '以 $name 的身分傳送';
  }

  @override
  String personaPostingAs(String name) {
    return '以 $name 的身分發佈';
  }

  @override
  String personaSendingAsRoot(String username) {
    return '以 @$username 的身分傳送';
  }

  @override
  String get personaSendHeldNotLoaded => '未傳送：你的人格尚未載入。';

  @override
  String personaSendHeldAskAccount(String username) {
    return '未傳送：你的人格尚未載入。改以 @$username 身分傳送？';
  }

  @override
  String get personaSendAsAccountAction => '仍要傳送';

  @override
  String get personaMainAccount => '主帳號';

  @override
  String get personaEditPersona => '編輯人格';

  @override
  String get userSettingsNavPersonas => '人格';

  @override
  String get personaSettingsDescription => '設定您的活躍人格模式、自訂顯示標籤，並管理個人人格。';

  @override
  String get personaDisplayTagSection => '顯示標籤';

  @override
  String get personaDisplayTagDescription =>
      '顯示標籤會出現在訊息中所有人格名稱的旁邊。如果未設定顯示標籤，則會顯示您的帳號大頭貼。';

  @override
  String get personaDisplayTagLabel => '顯示標籤文字';

  @override
  String get personaDisplayTagHint => '例如：SYS';

  @override
  String get personaDisplayTagIconLabel => '顯示標籤圖示';

  @override
  String get personaUploadTagIcon => '上傳圖示';

  @override
  String get personaChangeTagIcon => '更換圖示';

  @override
  String get personaRemoveTagIcon => '移除圖示';

  @override
  String get personaChatPreviewTitle => '聊天預覽';

  @override
  String get personaChatPreviewSampleMessage => '你好！這是帶有您的顯示標籤和活躍人格的訊息外觀預覽。';

  @override
  String get personaListTitle => '已設定的人格';

  @override
  String get personaAddButton => '新增人格';

  @override
  String get personaActiveBadge => '啟用中';

  @override
  String get personaMakeActive => '設為活躍';

  @override
  String get personaDeleteTitle => '刪除人格';

  @override
  String personaDeleteMessage(String name) {
    return '確定要刪除「$name」嗎？已刪除的人格之後可以在「設定 › 人格」的「已刪除的人格」中還原。';
  }

  @override
  String get personaDeleteConfirm => '刪除';

  @override
  String get personaDeletedToast => '人格已刪除';

  @override
  String get personaCreatedToast => '人格已建立';

  @override
  String personaCreateFailedToast(String error) {
    return '建立人格失敗：$error';
  }

  @override
  String get personaChangeAvatar => '更換大頭貼';

  @override
  String get personaRemoveAvatar => '移除大頭貼';

  @override
  String get personaUploadAvatar => '上傳大頭貼';

  @override
  String get personaTagsLabel => '人格標籤';

  @override
  String get personaAutoTagDisabledLabel => '不比對此人格的標籤';

  @override
  String get personaAutoTagDisabledDescription => '輸入這些標籤不會切換到此人格。標籤將依原樣傳送。';

  @override
  String get personaTagPrefixLabel => '前綴';

  @override
  String get personaTagSuffixLabel => '後綴';

  @override
  String get personaVisibilityLabel => '能見度';

  @override
  String get personaVisibilityUnlisted => '不公開';

  @override
  String get personaVisibilityPublic => '公開';

  @override
  String get personaVisibilityPrivate => '私人';

  @override
  String get personaNameRequired => '請輸入人格顯示名稱';

  @override
  String get personaNameTooLong => '人格顯示名稱不得超過 100 個字元';

  @override
  String get personaTagPrefixTooLong => '人格標籤前綴不得超過 32 個字元';

  @override
  String get personaTagSuffixTooLong => '人格標籤後綴不得超過 32 個字元';

  @override
  String personaTagCollisionError(String tag, String name) {
    return '標籤「$tag」已被「$name」使用。';
  }

  @override
  String get chatInsertTimestamp => '插入時間戳記';

  @override
  String get chatAttachmentSendVoiceMessage => '傳送語音訊息';

  @override
  String get timestampPickerTitle => '插入時間戳記';

  @override
  String get timestampPickerInsert => '插入';

  @override
  String get timestampCopied => '已複製時間戳記';

  @override
  String get timestampPickerTimeLabel => '時間';

  @override
  String get timestampPickerDateLabel => '日期';

  @override
  String get timestampPickerTimeSectionLabel => '時間';

  @override
  String get timestampPickerTimezoneLabel => '時區';

  @override
  String get timestampPickerFormatPreviewLabel => '格式預覽';

  @override
  String get timestampPickerNlpPlaceholder => '例如：明天下午3點，2小時後，現在';

  @override
  String get timestampPickerSearchTimezones => '搜尋時區...';

  @override
  String get userProfileTimezoneSettingLabel => '時區';

  @override
  String get userProfileTimezoneSettingDescription => '用於在個人檔案中顯示您的當地時間。';

  @override
  String get userProfileTimezoneNone => '無';

  @override
  String get chatReactAs => '回應身分...';

  @override
  String get emojiCopy => '複製表情符號';

  @override
  String get emojiCopyLink => '複製連結';

  @override
  String get emojiMarkFrequentlyUsed => '標示為常用';

  @override
  String get emojiUnmarkFrequentlyUsed => '取消常用標示';

  @override
  String get emojiMarkFrequentlyUsedByPersona => '標示為此人格的常用表情符號';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona => '取消此人格的常用標示';

  @override
  String get personaSignatureEmojisLabel => '專屬表情符號';

  @override
  String get personaSignatureEmojisDescription =>
      '使用專屬表情符號回應時，無論目前啟用的角色是誰，都會一律以此角色身分回應。';

  @override
  String get personaAddSignatureEmoji => '新增表情符號';

  @override
  String get personaSignatureEmojiAlreadyAdded => '此表情符號已新增為專屬表情符號';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return '專屬表情符號已由角色「$name」使用';
  }

  @override
  String get personaRemoveSignatureEmoji => '移除專屬表情符號';

  @override
  String get signalBarLabel => '訊號列';

  @override
  String get signalBarShow => '顯示訊號列';

  @override
  String get signalBarHide => '隱藏訊號列';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label：$names';
  }

  @override
  String get signalBarNobody => '還沒有人開啟此訊號';

  @override
  String get signalBarReset => '為所有人重設訊號';

  @override
  String signalBarTurnOff(String name) {
    return '關閉 $name';
  }

  @override
  String get signalBarDmTurnOn => '開啟訊號列';

  @override
  String get signalBarDmTurnOff => '關閉訊號列';

  @override
  String instanceUrlHelperDefault(String domain) {
    return '預設執行個體請使用 $domain，或輸入其他執行個體的確切 URL。';
  }

  @override
  String get instanceResetToDefault => '重設為預設執行個體';

  @override
  String get personaScopeTitle => '人格適用範圍';

  @override
  String get personaScopeGlobal => '所有地方';

  @override
  String get personaScopeGlobalDescription => '所有頻道使用同一個人格。';

  @override
  String get personaScopeChannel => '每個頻道';

  @override
  String get personaScopeChannelDescription => '每個頻道保留各自的人格。新頻道以你的帳號開始。';

  @override
  String get personaActiveForChannel => '此頻道使用中的人格';

  @override
  String get personaPickerChannelOnly => '僅限此頻道';

  @override
  String get personaProfilePrivate => '此人格的個人檔案為私人。';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return '圖片檔案過大。請選擇小於 $maxSize 的檔案。';
  }

  @override
  String get gifPickerSearchKlipyBrand => '搜尋 KLIPY';

  @override
  String get appUpdateDownloadFailed => '下載更新失敗';

  @override
  String get appUpdateInstallFailed => '安裝更新失敗';

  @override
  String get personaChangeMessageFailed => '變更訊息的人格失敗';

  @override
  String get personaActiveCleared => '已清除使用中人格';

  @override
  String get klipyPoweredBy => '由 KLIPY 提供技術支援';

  @override
  String personaTagPairDuplicate(String pattern) {
    return '此人格上有重複的標籤組「$pattern」';
  }

  @override
  String personaAddTagPair(int count) {
    return '新增標籤組（$count/5）';
  }

  @override
  String get personaTagExampleText => '文字';

  @override
  String get personaPreviewNameFallback => '使用者';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne 意外關閉。分享匿名的當機與錯誤資料，可以幫助我們更快修正問題。';

  @override
  String get crashReportingSectionDescription =>
      '分享當機與效能資料，協助修正 Tyne 中的錯誤。此選項預設為關閉。';

  @override
  String get crashReportingDescription =>
      '即使你登入的是其他伺服器，報告也會傳送到 Tyne 自己的錯誤追蹤系統。報告不包含伺服器名稱、ID 或訊息內容。';

  @override
  String get instanceStatusSignalLink => '加入我們的 Signal 群組取得最新消息';

  @override
  String get instanceOutageBody => '正在嘗試重新連線…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain 正在維護。恢復後 Tyne 會自動重新連線。';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return '無法執行 /$name：$detail';
  }

  @override
  String get guildCommandBroken => '它的腳本有問題。';

  @override
  String guildCommandOneLine(String name) {
    return '/$name 後輸入的內容必須在一行之內。';
  }

  @override
  String get permissionCreateCommands => '建立指令';

  @override
  String get permissionManageCommands => '管理指令';

  @override
  String get permissionUseExternalCommands => '使用外部指令';

  @override
  String get permissionCreateCommandsDescription => '為此社群建立指令，並編輯或刪除自己的指令。';

  @override
  String get permissionManageCommandsDescription => '編輯或刪除此社群中任何人的指令。';

  @override
  String get permissionUseExternalCommandsDescription => '使用其他社群的指令。';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      '在此頻道中使用其他社群的指令。';

  @override
  String get guildSettingsCategoryMessageTools => '訊息工具';

  @override
  String get guildSettingsCommands => '指令';

  @override
  String get guildCommandsLoadFailed => '無法載入指令。';

  @override
  String get guildCommandsSubtitle => '成員輸入 /name 即可發佈的訊息。';

  @override
  String get guildCommandsSlots => '指令欄位';

  @override
  String get guildCommandsNew => '新增指令';

  @override
  String get guildCommandsSearch => '搜尋指令';

  @override
  String get guildCommandsEmptyTitle => '沒有指令';

  @override
  String get guildCommandsEmptyBody => '此社群還沒有指令。';

  @override
  String get guildCommandsSaved => '指令已儲存';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return '無法儲存 /$name：$detail';
  }

  @override
  String guildCommandEdit(String name) {
    return '編輯 /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '要刪除 /$name 嗎？';
  }

  @override
  String get guildCommandDeleteBody => '此操作無法復原。由它產生的訊息仍會顯示是哪個指令產生的。';

  @override
  String get guildCommandDelete => '刪除';

  @override
  String get guildCommandDeleteCommand => '刪除指令';

  @override
  String get guildCommandSectionCommand => '指令';

  @override
  String get guildCommandName => '名稱';

  @override
  String get guildCommandNameInvalid => '請使用小寫字母、數字、- 和 _，最多 32 個字元。';

  @override
  String get guildCommandNameTaken => '已有其他指令或內建指令使用此名稱。';

  @override
  String get guildCommandDescription => '說明';

  @override
  String get guildCommandSectionInput => '輸入';

  @override
  String get guildCommandInputNone => '無';

  @override
  String get guildCommandInputOptional => '選填';

  @override
  String get guildCommandInputRequired => '必要';

  @override
  String get guildCommandHint => '提示';

  @override
  String get guildCommandMessage => '訊息';

  @override
  String get guildCommandInsert => '插入：';

  @override
  String get guildCommandInsertPerson => '使用者';

  @override
  String get guildCommandInsertInput => '輸入的內容';

  @override
  String get guildCommandPreview => '預覽';

  @override
  String get guildCommandSampleInput => '範例輸入';

  @override
  String guildCommandMadeWith(String name) {
    return '由 /$name 產生';
  }

  @override
  String guildCommandClearBox(String name) {
    return '清空訊息框後即可使用 /$name';
  }

  @override
  String get guildCommandEmptyMessage => '這不會發佈任何內容，因此指令會失敗。';

  @override
  String get guildCommandUseScriptEditor => '使用腳本編輯器';

  @override
  String get guildCommandUseBasicEditor => '使用基本編輯器';

  @override
  String get guildCommandScript => '腳本';

  @override
  String get guildCommandRunAgain => '再次執行';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return '沒有名為 $name 的標籤。';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return '沒有名為 $name 的篩選器。';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name 始終未閉合。';
  }

  @override
  String get guildCommandIssueTooLong => '腳本過長。';

  @override
  String get guildCommandIssueTooLarge => '腳本產生的文字過多。';

  @override
  String get guildCommandIssueTooSlow => '腳本執行時間過長。';

  @override
  String get guildCommandIssueInvalid => '無法讀取這部分內容。';

  @override
  String get guildCommandIssueFailed => '這部分因錯誤而停止。';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return '第 $line 行，第 $column 欄：$problem';
  }

  @override
  String get guildCommandReferenceTitle => '腳本參考資料';

  @override
  String get guildCommandReferencePerson => '使用者（提及形式）';

  @override
  String get guildCommandReferencePersonName => '使用者的名稱';

  @override
  String get guildCommandReferenceTarget => '第一個被提及的人（如有）';

  @override
  String get guildCommandReferenceTargetName => '此人的名稱';

  @override
  String get guildCommandReferenceChannel => '頻道（提及形式）';

  @override
  String get guildCommandReferenceCommunity => '此社群的名稱';

  @override
  String get guildCommandExampleRandom => '隨機選擇一個選項';

  @override
  String get guildCommandExampleDepends => '根據輸入的內容變更訊息';

  @override
  String get guildCommandExampleOneWord => '隨機選擇一個字詞';

  @override
  String get guildCommandExampleWordForNumber => '根據數字選擇對應的字詞';

  @override
  String get guildCommandExampleOrdinal => '將數字寫成 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => '完整腳本指南';

  @override
  String get guildCommandCounters => '計數器';

  @override
  String get guildCommandCounterAdd => '新增計數器';

  @override
  String get guildCommandCounterSeparately => '分別計數:';

  @override
  String get guildCommandCounterPersonMentioned => '被提及的人';

  @override
  String get guildCommandCounterChannel => '頻道';

  @override
  String get guildCommandCounterPersonas => '分別計數人格';

  @override
  String get guildCommandCounterRemove => '移除計數器';

  @override
  String get guildCommandCounterReset => '重設計數';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '要重設 $name 的計數嗎?此操作無法復原。';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      '請使用小寫字母、數字和 _,以字母開頭,且不要使用腳本已占用的名稱。';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return '在腳本中以 $variable 使用。每次執行會先加一,所以第一次讀到的是 1。';
  }

  @override
  String get notificationsAlertEveryMessageLabel => '每則訊息都提醒';

  @override
  String get notificationsAlertEveryMessageDescription =>
      '關閉後，熱絡的對話只會提醒一次，之後靜默更新，直到你閱讀或清除它。';

  @override
  String personaGalleryTitle(int count) {
    return '人格（$count）';
  }

  @override
  String personaGallerySearchOther(String name) {
    return '搜尋 $name 的人格';
  }

  @override
  String get personaGallerySearchOwn => '搜尋你的人格';

  @override
  String get personaGallerySortBy => '排序方式';

  @override
  String get personaGallerySortName => '名稱（A–Z）';

  @override
  String get personaGallerySortMostUsed => '最常使用';

  @override
  String get personaGallerySortRecentlyUsed => '最近使用';

  @override
  String get personaGalleryViewGallery => '圖庫';

  @override
  String get personaGalleryViewList => '列表';

  @override
  String get personaGalleryViewAvatars => '大頭貼';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown / $total 個人格';
  }

  @override
  String get personaGalleryNoMatch => '沒有符合你搜尋的人格。';

  @override
  String get personaGalleryLoadFailed => '無法載入人格。';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個公開人格',
    );
    return '其他人能看到 $_temp0。';
  }

  @override
  String get personaGalleryShowHidden => '顯示不公開和私人的人格';

  @override
  String get personaGalleryManage => '管理人格';

  @override
  String get personaGalleryNonePublic =>
      '你還沒有公開的人格。將人格的可見度設為「公開」後，其他人就能在這裡看到它。';

  @override
  String get personaGalleryNoBio => '還沒有簡介。';

  @override
  String personaGalleryCreated(String date) {
    return '建立於 $date';
  }

  @override
  String get personaBulkSelect => '選取';

  @override
  String get personaBulkSelectAll => '全選';

  @override
  String personaBulkSelectedCount(int count) {
    return '已選擇 $count 個';
  }

  @override
  String get personaFilterAll => '全部';

  @override
  String get personaBulkMakePublic => '設為公開';

  @override
  String get personaBulkMakeUnlisted => '設為不公開';

  @override
  String get personaBulkMakePrivate => '設為私人';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格',
    );
    return '將 $_temp0設為公開？';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格',
    );
    return '將 $_temp0設為私人？';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格',
    );
    return '刪除 $_temp0？';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      '其他人會在你的人格清單中看到它們，並能開啟它們的個人資料。你可以隨時改回來。';

  @override
  String get personaBulkConfirmPrivateBody =>
      '它們的個人資料將對他人隱藏。名稱和頭像仍會顯示在它們的訊息和回應上。';

  @override
  String get personaBulkConfirmDeleteBody =>
      '已刪除的人格之後可以在「設定 › 人格」的「已刪除的人格」中還原。';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格已設為公開',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格已設為不公開',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格已設為私人',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已刪除 $count 個人格',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => '無法變更這些人格。請再試一次。';

  @override
  String get personaFilterEmpty => '這裡沒有人格。';

  @override
  String get personaGalleryChooseFeatured => '選擇要展示的人格';

  @override
  String get personaUndo => '復原';

  @override
  String get personaReactionsTitle => '你的反應';

  @override
  String get personaReactionsEveryoneElse => '其他人';

  @override
  String get personaReactionsCurrent => '目前';

  @override
  String get personaReactionsAccount => '帳號';

  @override
  String get personaReactionsSomeoneElse => '以其他身分回應...';

  @override
  String get personaReactionsDone => '完成';

  @override
  String get personaSettingsReactionsHeader => '反應';

  @override
  String get personaSettingsMultiReactions => '同時以多個人格加上反應';

  @override
  String get personaDuplicateButton => '複製人格';

  @override
  String personaCopyOf(String name) {
    return '$name 的副本';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個聊天',
    );
    return '你在所有地方的訊號 · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個聊天',
    );
    return '在所有地方設定（$_temp0）';
  }

  @override
  String signalsEverywhereSet(String label) {
    return '在所有地方設定 $label';
  }

  @override
  String get signalsEverywhereTurnAllOff => '全部關閉';

  @override
  String get signalsEverywhereRestore => '還原…';

  @override
  String get signalsEverywhereNone => '你沒有在任何地方開啟訊號。';

  @override
  String get signalsRestoreTitle => '要還原你的訊號嗎？';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return '還原你在 $time 將 $label 設定到所有地方之前開啟的訊號。你目前在那裡開啟的訊號將會關閉。';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return '還原你在 $time 全部關閉之前開啟的訊號。你目前在那裡開啟的訊號將會關閉。';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return '還原你在 $time 上次還原之前開啟的訊號。你目前在那裡開啟的訊號將會關閉。';
  }

  @override
  String get signalsRestoreNow => '目前';

  @override
  String get signalsRestoreAfter => '還原後';

  @override
  String signalsRestoreLeftOut(String chats) {
    return '已略過，因為你無法再在這些聊天中發言：$chats';
  }

  @override
  String get signalsRestoreConfirm => '還原';

  @override
  String get signalsRestoreUnavailable => '無法載入「還原」將變更的內容。請再試一次。';

  @override
  String get signalsRestoreNothing => '沒有可還原的內容。';

  @override
  String get signalsProfileMenu => '訊號';

  @override
  String get signalsEverywhereTurnOffChat => '關閉訊號';

  @override
  String signalsRestoreBeforeChange(String time) {
    return '還原你在 $time 上次在所有地方變更之前開啟的訊號。你目前在那裡開啟的訊號將會關閉。';
  }

  @override
  String get personaCopyBadge => '新增人格';

  @override
  String get deletedPersonasTitle => '已刪除的人格';

  @override
  String get deletedPersonasDescription =>
      '已刪除的人格仍會顯示在其舊訊息上，但沒有人能選擇它們，也不計入你的數量上限。還原某個人格會帶回同一個人格及其歷史紀錄。';

  @override
  String get deletedPersonasShow => '顯示已刪除的人格';

  @override
  String get deletedPersonasLoadFailed => '無法載入已刪除的人格。';

  @override
  String get deletedPersonasEmpty => '沒有已刪除的人格。';

  @override
  String deletedPersonaDeletedAt(String date) {
    return '刪除於 $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已使用 $count 次',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => '還原';

  @override
  String personaRestored(String name) {
    return '$name 回來了。';
  }

  @override
  String personaRestoredWithout(String items) {
    return '還原時缺少 $items：它們現在屬於另一個人格。';
  }

  @override
  String get personaRestoreFailed => '無法還原該人格。';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return '還原$name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return '貼圖會保留原始尺寸（每邊最多 2048 像素），且大小必須小於 $maxSize。更大的靜態圖片會自動縮小並進行壓縮。動畫貼圖和 SVG 檔案必須已符合限制。';
  }

  @override
  String get importedUserTag => '已匯入';

  @override
  String get importedUserTooltip => '不在 Tyne 上的人的佔位帳號：這些訊息是從 Discord 匯入的。';

  @override
  String importedDmBarrier(String name) {
    return '$name 不在 Tyne 上：這段對話是從 Discord 匯入的，新訊息無法送達對方。';
  }

  @override
  String get guildEmojiSortAndGroup => '排序與分組';

  @override
  String get guildEmojiSortName => '名稱（A–Z）';

  @override
  String get guildEmojiSortRecent => '最近新增';

  @override
  String get guildEmojiGroupSplit => '非動態與動態分開';

  @override
  String get guildEmojiGroupTogether => '全部列在一起';

  @override
  String guildEmojiAllSection(int count) {
    return '表情符號 ($count)';
  }

  @override
  String get forwardAs => '轉傳身分';

  @override
  String forwardAsName(String name) {
    return '以 $name 身分轉傳';
  }

  @override
  String get personaGroupNew => '新增分組';

  @override
  String get personaGroupNameLabel => '分組名稱';

  @override
  String get personaGroupCreate => '建立分組';

  @override
  String get personaGroupRename => '重新命名分組';

  @override
  String get personaGroupDelete => '刪除分組';

  @override
  String personaGroupDeleteConfirm(String name) {
    return '要刪除分組「$name」嗎？其中的人格會保留。';
  }

  @override
  String get personaGroupNone => '未分組';

  @override
  String get personaGroups => '分組';

  @override
  String get personaGroupAddTo => '新增到分組';

  @override
  String get personaGroupNewEllipsis => '新增分組…';

  @override
  String get personaGroupSelectMembers => '選取其中的人格';

  @override
  String get personaGroupsDone => '完成';

  @override
  String personaGroupOptions(String name) {
    return '$name 的選項';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return '從「$name」移除';
  }

  @override
  String get personaGroupFailed => '無法變更分組。請再試一次。';

  @override
  String get personaMentionableByLabel => '誰可以提及';

  @override
  String get personaMentionableByEveryone => '所有人';

  @override
  String get personaMentionableBySelf => '僅你';

  @override
  String get personaMentionableByNobody => '無人';

  @override
  String get personaMentionableByEveryoneDescription => '任何人輸入 @ 或搜尋時都能找到此人格。';

  @override
  String get personaMentionableBySelfDescription => '僅你的帳號在輸入 @ 或搜尋時能找到它。';

  @override
  String get personaMentionableByNobodyDescription =>
      '不會出現在 @ 建議和搜尋篩選中，你的也不例外。它仍可發言，其個人資料跟隨可見度。';

  @override
  String get personaMentionableByFollows => '在你選擇之前，跟隨可見度。';

  @override
  String get personaMentionableByFollowVisibility => '跟隨可見度';

  @override
  String get personaBulkMentions => '提及';

  @override
  String get personaBulkMentionsEveryone => '允許所有人提及';

  @override
  String get personaBulkMentionsSelf => '僅允許你提及';

  @override
  String get personaBulkMentionsNobody => '不允許任何人提及';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '現在所有人都可以提及 $count 個人格',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '現在僅你可以提及 $count 個人格',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '現在任何人都不能提及 $count 個人格',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個人格的提及設定現已跟隨可見度',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable => '任何人的提及建議中都不會出現此人格';

  @override
  String get bookmarkRemoveConfirmDescription => '要移除此書籤嗎？';

  @override
  String get chatAudioViewCover => '檢視封面';

  @override
  String get mediaViewerShowControls => '顯示控制項';

  @override
  String get mediaViewerHideControls => '隱藏控制項';

  @override
  String get personaBlockButton => '封鎖';

  @override
  String get personaUnblockButton => '解除封鎖';

  @override
  String get personaBlockConfirmTitle => '封鎖人格';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '要封鎖$personaName嗎？其訊息會像已封鎖使用者的訊息一樣被收合。$ownerName的其他人格不受影響。';
  }

  @override
  String get personaUnblockConfirmTitle => '解除封鎖人格';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '要解除封鎖$personaName嗎？';
  }

  @override
  String get personaBlockFailed => '無法封鎖此人格。請再試一次。';

  @override
  String get personaUnblockFailed => '無法解除封鎖此人格。請再試一次。';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => '在表情符號後加入空格';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      '關閉後可將表情符號緊貼在一起，用於由多個表情符號組成的圖案。';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => '表情符號間距';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyne 應用程式隱私權政策';

  @override
  String get gatewayOfflineToastTyne => '您目前離線。恢復連線後，Tyne 會自動重新連線。';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+ 內容在 iPhone 和 iPad 上已關閉。如要在這裡查看標示為 18+ 的社群和頻道，請在網頁版或桌面版開啟 Tyne，前往設定中的「隱私」，並開啟「在 iPhone 和 iPad 上允許 18+ 內容」。';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      '如要在這裡選擇「顯示」，請在網頁版或桌面版開啟 Tyne，前往設定中的「隱私」，並開啟「在 iPhone 和 iPad 上允許 18+ 內容」。';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return '看來您正在使用 $processor。在此之上再疊加 Tyne 的處理，可能會導致音量忽大忽小或失真。直接輸入會原封不動地傳送您的音訊。';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      '背景傳送受到限制。請允許 Tyne 在背景執行，讓通知準時送達';

  @override
  String get observabilityReportingConsentBodyTyne =>
      '報告內容包括當機記錄、錯誤、效能資料、網路請求時間，以及問題發生前的畫面和點按操作，並連結到此次安裝的隨機 ID。報告絕不包含訊息內容，而且只會傳送到 Tyne 自己的錯誤追蹤系統。您可以隨時關閉此功能。';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return '此伺服器的版本對這個應用程式來說太舊了。請聯絡 $domain 的管理者進行更新。';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain 執行的伺服器版本比這個應用程式支援的版本還新。請更新應用程式後再試一次。';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain 未使用安全連線（https）。Tyne 只會透過 http 連線到您區域網路中的伺服器。';
  }

  @override
  String get assistantNeedsLoginTyne => '請先開啟 Tyne 並登入。';

  @override
  String get assistantNotFoundTyne => 'Tyne 找不到該項目。';

  @override
  String get assistantFailedTyne => 'Tyne 無法完成該操作。';

  @override
  String get assistantOkOpenedTyne => '正在開啟 Tyne。';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne 在背景停留達到您選擇的時間後，會要求輸入 PIN。應用程式鎖定會套用到此裝置上的所有帳號。';

  @override
  String get appLockTurnOffConfirmBodyTyne => 'Tyne 開啟時將不再要求輸入 PIN。';

  @override
  String get appLockUnlockTitleTyne => '解鎖 Tyne';

  @override
  String get appLockBiometricReasonTyne => '解鎖 Tyne';

  @override
  String get appLockRowDescriptionTyne => '開啟 Tyne 時需要輸入 PIN';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      '已開啟。離開 Tyne 後立即鎖定。';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return '開啟 Tyne 時需要輸入 PIN 或使用 $method';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      '目前無法透過此連線加入這個舞台。請重新啟動 Tyne 後再試一次。';

  @override
  String messageA11yAccount(String name) {
    return '帳號：$name';
  }

  @override
  String get personaRemoveTagPair => '移除標籤組';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne 會將每個最愛以檔案形式儲存到這支手機，並在您新增或移除最愛時更新這些副本。如果某個最愛的原始檔案已無法使用，您可以從這份副本還原。';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne 會將每個最愛以檔案形式儲存到您選擇的資料夾，並在您新增或移除最愛時更新該資料夾。如果某個最愛的原始檔案已無法使用，您可以從這份副本還原。';

  @override
  String get favoriteItemsImportNewerTyne =>
      '這個壓縮檔由較新版本的 Tyne 建立。請更新應用程式後再試一次。';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      '無法讀取該檔案。請選擇 Tyne 最愛壓縮檔 (.zip) 或連結清單 (.txt)。';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne 無法將副本儲存到這支手機。請再試一次。';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne 找不到資料夾。請重新連接磁碟機或選擇其他資料夾。';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne 沒有寫入此資料夾的權限。請選擇其他資料夾或變更其權限。';

  @override
  String get backupCodesGenerateNew => '產生新的備用碼';

  @override
  String get backupCodesGenerateNewDescription => '取得一組新的備用碼，用於復原帳號。舊的備用碼將會失效。';

  @override
  String get backupCodesRegenerateTitle => '重新產生備用碼';

  @override
  String get backupCodesRegenerateDescription => '這會讓您現有的備用碼失效，並產生新的備用碼。';

  @override
  String get discardChangesTitle => '要捨棄未儲存的變更嗎？';

  @override
  String get discardChangesDescription => '您的變更尚未儲存。捨棄後將無法復原。';

  @override
  String get discardChangesKeepEditing => '繼續編輯';

  @override
  String get discardChangesConfirm => '捨棄變更';

  @override
  String personaDraftRestored(String time) {
    return '已還原未儲存的變更（$time）。';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return '已還原未儲存的變更（$time），不含新圖片。';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      '在 Tyne 和其他執行個體上同時保持多個帳號登入，並提供帳號列、帳號切換器和彙整所有帳號的收件匣。';

  @override
  String get voiceErrorGatewayReconnectingTyne => 'Tyne 正在重新連線。恢復連線後請再試一次。';

  @override
  String get voiceDetailsReconnectingHintTyne => '連線短暫中斷。Tyne 正在讓你重新加入。';

  @override
  String get voicePanelReasonNoReplyTyne => 'Tyne 未能及時回應加入請求。';

  @override
  String get voicePanelReasonTransportTyne => 'Tyne 無法連線到語音伺服器。';

  @override
  String get voiceDetailsAdviceRefusedTyne => '頻道可能已滿，或需要較新版本的 Tyne。';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne 忙碌中，無法備妥 $filename。請稍後再試一次。';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '無法傳送 $filename。Tyne 會移除相片和影片中的位置等隱藏資訊，但無法對這個檔案這麼做。請嘗試另存為 PNG 或 JPEG 格式的新副本。';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '無法傳送 $filename。Tyne 會移除相片和影片中的位置等隱藏資訊，但無法對這個檔案這麼做。請嘗試將它轉換為其他格式。';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel => '未使用的表情符號和大頭貼保留時間';

  @override
  String get advancedSettingKeepSmallImagesDescription => '包括社群圖示。';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 年';

  @override
  String get voiceMinimizeOwnPicture => '最小化我的畫面';

  @override
  String get voiceShowOwnPicture => '顯示我的畫面';
}
