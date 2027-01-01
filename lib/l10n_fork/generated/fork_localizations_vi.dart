// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class ForkLocalizationsVi extends ForkLocalizations {
  ForkLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Đổi persona';

  @override
  String get chatAttachmentPanelVoice => 'Thoại';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Nút chuyển nhanh';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Thay thế nút tin nhắn thoại trong khung soạn thảo bằng nút chuyển nhanh để điều hướng thuận tiện';

  @override
  String get userSettingsCheckForUpdates => 'Kiểm tra cập nhật';

  @override
  String get userSettingsCheckingForUpdates => 'Đang kiểm tra cập nhật…';

  @override
  String get userSettingsAppUpToDate => 'Tyne đã được cập nhật';

  @override
  String get userSettingsUpdateAvailableTitle => 'Có bản cập nhật mới';

  @override
  String get userSettingsUpdateDownloadAction => 'Tải về và cài đặt';

  @override
  String get userSettingsUpdateInstallAction => 'Cài đặt bản cập nhật';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Đang tải bản cập nhật ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Không thể kiểm tra hoặc tải xuống bản cập nhật.';

  @override
  String get personaSelectTitle => 'Chọn persona';

  @override
  String get personaSettingsHeader => 'Cài đặt persona';

  @override
  String get personaManageAction => 'Quản lý';

  @override
  String get personaSearchPlaceholder => 'Tìm kiếm persona, thẻ, đại từ...';

  @override
  String get personaModeManual => 'Thủ công';

  @override
  String get personaModeLast => 'Sử dụng lần cuối';

  @override
  String get personaModeManualDescription =>
      'Luôn gửi dưới dạng persona đã chọn cho đến khi thay đổi.';

  @override
  String get personaModeLastDescription =>
      'Tự động chuyển sang persona được sử dụng trong tin nhắn gần nhất của bạn.';

  @override
  String get personaRecentHeader => 'PERSONA GẦN ĐÂY';

  @override
  String personaAllHeader(int count) {
    return 'TẤT CẢ PERSONA ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'KẾT QUẢ TÌM KIẾM ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Tài khoản gốc (Mặc định)';

  @override
  String get personaEmptyState =>
      'Chưa cấu hình persona nào. Hãy tạo một persona qua Quản lý persona.';

  @override
  String get personaEmptySearch => 'Không tìm thấy persona nào phù hợp.';

  @override
  String get personaEditTitle => 'Chỉnh sửa persona';

  @override
  String get personaCreateTitle => 'Tạo persona';

  @override
  String get personaDisplayNameLabel => 'Tên hiển thị';

  @override
  String get personaPronounsLabel => 'Đại từ nhân xưng';

  @override
  String get personaPronounsHint => 'vd. they/them';

  @override
  String get personaAliasesLabel => 'Biệt danh';

  @override
  String get personaAliasLabel => 'Biệt danh';

  @override
  String get personaAliasesHelp => 'Các tên khác để tìm persona này';

  @override
  String personaAddAlias(int count, int max) {
    return 'Thêm biệt danh ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Xóa biệt danh';

  @override
  String get personaBioHint => 'Giới thiệu với người khác về persona này...';

  @override
  String get personaUpdatedToast => 'Đã cập nhật persona';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Không thể cập nhật persona: $error';
  }

  @override
  String get personaSectionTitle => 'Persona';

  @override
  String get personaDisplayNameHint => 'Tên persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Đang gửi dưới dạng $name (Khớp theo thẻ)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Đang gửi dưới dạng $name (Đã khóa)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Đang gửi dưới dạng $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Đang đăng dưới dạng $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Đang gửi dưới dạng @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Chưa gửi: persona của bạn chưa tải xong.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Chưa gửi: persona của bạn chưa tải xong. Gửi dưới tên @$username thay thế?';
  }

  @override
  String get personaSendAsAccountAction => 'Vẫn gửi';

  @override
  String get personaMainAccount => 'Tài khoản chính';

  @override
  String get personaEditPersona => 'Chỉnh sửa persona';

  @override
  String get userSettingsNavPersonas => 'Persona';

  @override
  String get personaSettingsDescription =>
      'Cấu hình chế độ persona đang hoạt động, thẻ hiển thị tùy chỉnh và quản lý các persona riêng lẻ.';

  @override
  String get personaDisplayTagSection => 'Thẻ hiển thị';

  @override
  String get personaDisplayTagDescription =>
      'Thẻ hiển thị sẽ xuất hiện cạnh tất cả tên persona trong tin nhắn. Nếu không có thẻ hiển thị, ảnh đại diện tài khoản của bạn sẽ được hiển thị.';

  @override
  String get personaDisplayTagLabel => 'Văn bản thẻ hiển thị';

  @override
  String get personaDisplayTagHint => 'vd. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Biểu tượng thẻ hiển thị';

  @override
  String get personaUploadTagIcon => 'Tải biểu tượng lên';

  @override
  String get personaChangeTagIcon => 'Đổi biểu tượng';

  @override
  String get personaRemoveTagIcon => 'Xóa biểu tượng';

  @override
  String get personaChatPreviewTitle => 'Xem trước đoạn chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Xin chào! Đây là bản xem trước cách tin nhắn xuất hiện cùng thẻ hiển thị và persona đang hoạt động của bạn.';

  @override
  String get personaListTitle => 'Persona đã cấu hình';

  @override
  String get personaAddButton => 'Thêm persona';

  @override
  String get personaActiveBadge => 'Đang hoạt động';

  @override
  String get personaMakeActive => 'Đặt làm hoạt động';

  @override
  String get personaDeleteTitle => 'Xóa persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Bạn có chắc chắn muốn xóa \"$name\" không? Bạn có thể khôi phục persona đã xóa sau trong Cài đặt › Persona, ở mục Persona đã xóa.';
  }

  @override
  String get personaDeleteConfirm => 'Xóa';

  @override
  String get personaDeletedToast => 'Đã xóa persona';

  @override
  String get personaCreatedToast => 'Đã tạo persona';

  @override
  String personaCreateFailedToast(String error) {
    return 'Không thể tạo persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Đổi ảnh đại diện';

  @override
  String get personaRemoveAvatar => 'Xóa ảnh đại diện';

  @override
  String get personaUploadAvatar => 'Tải ảnh đại diện lên';

  @override
  String get personaTagsLabel => 'Thẻ persona';

  @override
  String get personaAutoTagDisabledLabel => 'Không khớp thẻ của persona này';

  @override
  String get personaAutoTagDisabledDescription =>
      'Nhập một trong các thẻ này sẽ không chuyển sang persona này. Thẻ được gửi đúng như đã viết.';

  @override
  String get personaTagPrefixLabel => 'Tiền tố';

  @override
  String get personaTagSuffixLabel => 'Hậu tố';

  @override
  String get personaVisibilityLabel => 'Chế độ hiển thị';

  @override
  String get personaVisibilityUnlisted => 'Không được liệt kê';

  @override
  String get personaVisibilityPublic => 'Công khai';

  @override
  String get personaVisibilityPrivate => 'Riêng tư';

  @override
  String get personaNameRequired => 'Vui lòng nhập tên hiển thị cho persona';

  @override
  String get personaNameTooLong =>
      'Tên hiển thị của persona phải có từ 100 ký tự trở xuống';

  @override
  String get personaTagPrefixTooLong =>
      'Tiền tố thẻ persona phải có từ 32 ký tự trở xuống';

  @override
  String get personaTagSuffixTooLong =>
      'Hậu tố thẻ persona phải có từ 32 ký tự trở xuống';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Thẻ \'$tag\' đã được \'$name\' sử dụng.';
  }

  @override
  String get chatInsertTimestamp => 'Chèn dấu thời gian';

  @override
  String get chatAttachmentSendVoiceMessage => 'Gửi tin nhắn thoại';

  @override
  String get timestampPickerTitle => 'Chèn dấu thời gian';

  @override
  String get timestampPickerInsert => 'Chèn';

  @override
  String get timestampCopied => 'Đã sao chép dấu thời gian';

  @override
  String get timestampPickerTimeLabel => 'Thời gian';

  @override
  String get timestampPickerDateLabel => 'NGÀY';

  @override
  String get timestampPickerTimeSectionLabel => 'GIỜ';

  @override
  String get timestampPickerTimezoneLabel => 'MÚI GIỜ';

  @override
  String get timestampPickerFormatPreviewLabel => 'XEM TRƯỚC ĐỊNH DẠNG';

  @override
  String get timestampPickerNlpPlaceholder =>
      'ví dụ: ngày mai lúc 3 giờ chiều, trong 2 giờ nữa, bây giờ';

  @override
  String get timestampPickerSearchTimezones => 'Tìm kiếm múi giờ...';

  @override
  String get userProfileTimezoneSettingLabel => 'Múi giờ';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Được sử dụng để hiển thị giờ địa phương trên hồ sơ của bạn.';

  @override
  String get userProfileTimezoneNone => 'Không có';

  @override
  String get chatReactAs => 'Thả cảm xúc dưới tên...';

  @override
  String get emojiCopy => 'Sao chép biểu tượng cảm xúc';

  @override
  String get emojiCopyLink => 'Sao chép liên kết';

  @override
  String get emojiMarkFrequentlyUsed => 'Đánh dấu là thường dùng';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Bỏ đánh dấu thường dùng';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Đánh dấu là persona này thường dùng';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Bỏ đánh dấu persona này thường dùng';

  @override
  String get personaSignatureEmojisLabel => 'Biểu tượng cảm xúc đặc trưng';

  @override
  String get personaSignatureEmojisDescription =>
      'Bày tỏ cảm xúc bằng biểu tượng đặc trưng sẽ luôn phản hồi dưới tư cách nhân cách này, bất kể nhân cách đang hoạt động là gì.';

  @override
  String get personaAddSignatureEmoji => 'Thêm biểu tượng cảm xúc';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Biểu tượng cảm xúc này đã được thêm làm biểu tượng đặc trưng';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Biểu tượng cảm xúc đặc trưng đã được nhân cách \"$name\" sử dụng';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Xóa biểu tượng cảm xúc đặc trưng';

  @override
  String get signalBarLabel => 'Thanh tín hiệu';

  @override
  String get signalBarShow => 'Hiện thanh tín hiệu';

  @override
  String get signalBarHide => 'Ẩn thanh tín hiệu';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Chưa ai bật tín hiệu này';

  @override
  String get signalBarReset => 'Đặt lại tín hiệu cho mọi người';

  @override
  String signalBarTurnOff(String name) {
    return 'Tắt $name';
  }

  @override
  String get signalBarDmTurnOn => 'Bật thanh tín hiệu';

  @override
  String get signalBarDmTurnOff => 'Tắt thanh tín hiệu';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Dùng $domain cho máy chủ mặc định, hoặc URL chính xác của một máy chủ khác.';
  }

  @override
  String get instanceResetToDefault => 'Đặt lại về máy chủ mặc định';

  @override
  String get personaScopeTitle => 'Persona áp dụng cho';

  @override
  String get personaScopeGlobal => 'Mọi nơi';

  @override
  String get personaScopeGlobalDescription => 'Một persona cho mọi kênh.';

  @override
  String get personaScopeChannel => 'Trong từng kênh';

  @override
  String get personaScopeChannelDescription =>
      'Mỗi kênh giữ persona riêng của mình. Kênh mới bắt đầu bằng tài khoản của bạn.';

  @override
  String get personaActiveForChannel => 'Persona đang hoạt động cho kênh này';

  @override
  String get personaPickerChannelOnly => 'Chỉ cho kênh này';

  @override
  String get personaProfilePrivate =>
      'Hồ sơ của persona này ở chế độ riêng tư.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Tệp ảnh quá lớn. Vui lòng chọn tệp có dung lượng nhỏ hơn $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Tìm kiếm KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Không tải được bản cập nhật';

  @override
  String get appUpdateInstallFailed => 'Không cài đặt được bản cập nhật';

  @override
  String get personaChangeMessageFailed =>
      'Không đổi được persona của tin nhắn';

  @override
  String get personaActiveCleared => 'Đã xóa persona đang hoạt động';

  @override
  String get klipyPoweredBy => 'Được cung cấp bởi KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Cặp thẻ \'$pattern\' bị trùng trên persona này';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Thêm cặp thẻ ($count/5)';
  }

  @override
  String get personaTagExampleText => 'văn bản';

  @override
  String get personaPreviewNameFallback => 'Người dùng';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne đã đóng đột ngột. Chia sẻ dữ liệu sự cố và lỗi ẩn danh giúp chúng tôi khắc phục vấn đề nhanh hơn.';

  @override
  String get crashReportingSectionDescription =>
      'Giúp sửa lỗi trong Tyne bằng cách chia sẻ dữ liệu sự cố và hiệu suất. Tùy chọn này tắt theo mặc định.';

  @override
  String get crashReportingDescription =>
      'Báo cáo được gửi đến hệ thống theo dõi lỗi riêng của Tyne, ngay cả khi bạn đăng nhập vào máy chủ khác. Báo cáo không bao gồm tên máy chủ, ID hoặc nội dung tin nhắn.';

  @override
  String get instanceStatusSignalLink =>
      'Tham gia nhóm chat Signal của chúng tôi để nhận thông tin mới';

  @override
  String get instanceOutageBody => 'Đang thử kết nối lại…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain đang được bảo trì. Tyne sẽ tự kết nối lại khi máy chủ hoạt động trở lại.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Không thể chạy /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Tập lệnh có vấn đề.';

  @override
  String guildCommandOneLine(String name) {
    return 'Nội dung bạn gõ sau /$name phải nằm trên một dòng.';
  }

  @override
  String get permissionCreateCommands => 'Tạo lệnh';

  @override
  String get permissionManageCommands => 'Quản lý lệnh';

  @override
  String get permissionUseExternalCommands => 'Dùng lệnh bên ngoài';

  @override
  String get permissionCreateCommandsDescription =>
      'Tạo lệnh cho cộng đồng này, và sửa hoặc xóa lệnh của bạn.';

  @override
  String get permissionManageCommandsDescription =>
      'Sửa hoặc xóa lệnh của bất kỳ ai trong cộng đồng này.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Dùng lệnh từ các cộng đồng khác.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Dùng lệnh từ các cộng đồng khác trong kênh này.';

  @override
  String get guildSettingsCategoryMessageTools => 'Công cụ tin nhắn';

  @override
  String get guildSettingsCommands => 'Lệnh';

  @override
  String get guildCommandsLoadFailed => 'Không thể tải các lệnh.';

  @override
  String get guildCommandsSubtitle =>
      'Tin nhắn mà thành viên có thể đăng bằng cách gõ /name.';

  @override
  String get guildCommandsSlots => 'Ô lệnh';

  @override
  String get guildCommandsNew => 'Lệnh mới';

  @override
  String get guildCommandsSearch => 'Tìm lệnh';

  @override
  String get guildCommandsEmptyTitle => 'Không có lệnh nào';

  @override
  String get guildCommandsEmptyBody => 'Cộng đồng này chưa có lệnh nào.';

  @override
  String get guildCommandsSaved => 'Đã lưu lệnh';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Không thể lưu /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Sửa /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Xóa /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Không thể hoàn tác. Tin nhắn được tạo bằng lệnh này vẫn cho biết lệnh nào đã tạo ra chúng.';

  @override
  String get guildCommandDelete => 'Xóa';

  @override
  String get guildCommandDeleteCommand => 'Xóa lệnh';

  @override
  String get guildCommandSectionCommand => 'Lệnh';

  @override
  String get guildCommandName => 'Tên';

  @override
  String get guildCommandNameInvalid =>
      'Dùng chữ thường, số, - và _, tối đa 32 ký tự.';

  @override
  String get guildCommandNameTaken =>
      'Một lệnh khác hoặc một lệnh có sẵn đã dùng tên này.';

  @override
  String get guildCommandDescription => 'Mô tả';

  @override
  String get guildCommandSectionInput => 'Nhập liệu';

  @override
  String get guildCommandInputNone => 'Không';

  @override
  String get guildCommandInputOptional => 'Không bắt buộc';

  @override
  String get guildCommandInputRequired => 'Bắt buộc';

  @override
  String get guildCommandHint => 'Gợi ý';

  @override
  String get guildCommandMessage => 'Tin nhắn';

  @override
  String get guildCommandInsert => 'Chèn:';

  @override
  String get guildCommandInsertPerson => 'Người chạy lệnh';

  @override
  String get guildCommandInsertInput => 'Nội dung họ gõ';

  @override
  String get guildCommandPreview => 'Xem trước';

  @override
  String get guildCommandSampleInput => 'Nội dung mẫu';

  @override
  String guildCommandMadeWith(String name) {
    return 'Được tạo bằng /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Xóa trống ô tin nhắn để dùng /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Thao tác này sẽ không đăng gì cả, nên lệnh sẽ thất bại.';

  @override
  String get guildCommandUseScriptEditor => 'Dùng trình chỉnh sửa tập lệnh';

  @override
  String get guildCommandUseBasicEditor => 'Dùng trình chỉnh sửa cơ bản';

  @override
  String get guildCommandScript => 'Tập lệnh';

  @override
  String get guildCommandRunAgain => 'Chạy lại';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Không có thẻ nào tên là $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Không có bộ lọc nào tên là $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name không bao giờ được đóng.';
  }

  @override
  String get guildCommandIssueTooLong => 'Tập lệnh quá dài.';

  @override
  String get guildCommandIssueTooLarge => 'Tập lệnh tạo ra quá nhiều văn bản.';

  @override
  String get guildCommandIssueTooSlow => 'Tập lệnh chạy quá lâu.';

  @override
  String get guildCommandIssueInvalid => 'Không thể đọc phần này.';

  @override
  String get guildCommandIssueFailed => 'Phần này đã dừng vì lỗi.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Dòng $line, cột $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Tài liệu tham khảo tập lệnh';

  @override
  String get guildCommandReferencePerson =>
      'Người chạy lệnh, dưới dạng lượt nhắc đến';

  @override
  String get guildCommandReferencePersonName => 'Tên của người chạy lệnh';

  @override
  String get guildCommandReferenceTarget =>
      'Người đầu tiên họ nhắc đến, nếu có';

  @override
  String get guildCommandReferenceTargetName => 'Tên của người đó';

  @override
  String get guildCommandReferenceChannel => 'Kênh, dưới dạng lượt nhắc đến';

  @override
  String get guildCommandReferenceCommunity => 'Tên của cộng đồng này';

  @override
  String get guildCommandExampleRandom => 'Chọn ngẫu nhiên một tùy chọn';

  @override
  String get guildCommandExampleDepends =>
      'Đổi tin nhắn tùy theo nội dung họ gõ';

  @override
  String get guildCommandExampleOneWord => 'Chọn ngẫu nhiên một từ';

  @override
  String get guildCommandExampleWordForNumber => 'Chọn từ theo con số';

  @override
  String get guildCommandExampleOrdinal => 'Viết số dưới dạng 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Hướng dẫn đầy đủ về tập lệnh';

  @override
  String get guildCommandCounters => 'Bộ đếm';

  @override
  String get guildCommandCounterAdd => 'Thêm bộ đếm';

  @override
  String get guildCommandCounterSeparately => 'Đếm riêng cho mỗi:';

  @override
  String get guildCommandCounterPersonMentioned => 'Người được nhắc đến';

  @override
  String get guildCommandCounterChannel => 'Kênh';

  @override
  String get guildCommandCounterPersonas => 'Đếm riêng từng persona';

  @override
  String get guildCommandCounterRemove => 'Xóa bộ đếm';

  @override
  String get guildCommandCounterReset => 'Đặt lại số đếm';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Đặt lại số đếm của $name? Không thể hoàn tác.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Dùng chữ thường, số và _, bắt đầu bằng chữ cái và không dùng tên mà tập lệnh đã dùng.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Dùng trong tập lệnh là $variable. Mỗi lần chạy cộng một trước, nên lần đầu đọc được 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Thông báo cho mọi tin nhắn';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Khi tắt, một cuộc trò chuyện sôi nổi chỉ thông báo một lần, sau đó cập nhật âm thầm cho đến khi bạn đọc hoặc đóng nó.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persona ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Tìm persona của $name';
  }

  @override
  String get personaGallerySearchOwn => 'Tìm persona của bạn';

  @override
  String get personaGallerySortBy => 'Sắp xếp theo';

  @override
  String get personaGallerySortName => 'Tên (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Dùng nhiều nhất';

  @override
  String get personaGallerySortRecentlyUsed => 'Dùng gần đây';

  @override
  String get personaGalleryViewGallery => 'Thư viện';

  @override
  String get personaGalleryViewList => 'Danh sách';

  @override
  String get personaGalleryViewAvatars => 'Ảnh đại diện';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown / $total persona';
  }

  @override
  String get personaGalleryNoMatch =>
      'Không có persona nào khớp với tìm kiếm của bạn.';

  @override
  String get personaGalleryLoadFailed => 'Không thể tải persona.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona công khai',
    );
    return 'Người khác thấy $_temp0.';
  }

  @override
  String get personaGalleryShowHidden =>
      'Hiện persona không được liệt kê và riêng tư';

  @override
  String get personaGalleryManage => 'Quản lý persona';

  @override
  String get personaGalleryNonePublic =>
      'Chưa có persona nào của bạn ở chế độ công khai. Người khác sẽ thấy một persona ở đây khi bạn đặt chế độ hiển thị của nó thành Công khai.';

  @override
  String get personaGalleryNoBio => 'Chưa có tiểu sử.';

  @override
  String personaGalleryCreated(String date) {
    return 'Đã tạo vào $date';
  }

  @override
  String get personaBulkSelect => 'Chọn';

  @override
  String get personaBulkSelectAll => 'Chọn tất cả';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Đã chọn $count';
  }

  @override
  String get personaFilterAll => 'Tất cả';

  @override
  String get personaBulkMakePublic => 'Đặt công khai';

  @override
  String get personaBulkMakeUnlisted => 'Đặt không liệt kê';

  @override
  String get personaBulkMakePrivate => 'Đặt riêng tư';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return 'Đặt $_temp0 thành công khai?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return 'Đặt $_temp0 thành riêng tư?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return 'Xóa $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Người khác sẽ thấy chúng trong danh sách persona của bạn và có thể mở hồ sơ của chúng. Bạn có thể đổi lại bất cứ lúc nào.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Hồ sơ của chúng sẽ bị ẩn với người khác. Tên và ảnh đại diện của chúng vẫn hiện trên tin nhắn và cảm xúc.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Bạn có thể khôi phục persona đã xóa sau trong Cài đặt › Persona, ở mục Persona đã xóa.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona giờ là công khai',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona giờ không được liệt kê',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona giờ là riêng tư',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã xóa $count persona',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'Không thể thay đổi persona. Hãy thử lại.';

  @override
  String get personaFilterEmpty => 'Không có persona nào ở đây.';

  @override
  String get personaGalleryChooseFeatured => 'Chọn persona để giới thiệu';

  @override
  String get personaUndo => 'Hoàn tác';

  @override
  String get personaReactionsTitle => 'Cảm xúc của bạn';

  @override
  String get personaReactionsEveryoneElse => 'NHỮNG NGƯỜI KHÁC';

  @override
  String get personaReactionsCurrent => 'HIỆN TẠI';

  @override
  String get personaReactionsAccount => 'Tài khoản';

  @override
  String get personaReactionsSomeoneElse =>
      'Thả cảm xúc dưới tên người khác...';

  @override
  String get personaReactionsDone => 'Xong';

  @override
  String get personaSettingsReactionsHeader => 'Cảm xúc';

  @override
  String get personaSettingsMultiReactions =>
      'Thả cảm xúc dưới tên nhiều persona cùng lúc';

  @override
  String get personaDuplicateButton => 'Tạo bản sao persona';

  @override
  String personaCopyOf(String name) {
    return 'Bản sao của $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuộc trò chuyện',
    );
    return 'Tín hiệu của bạn ở mọi nơi · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cuộc trò chuyện',
    );
    return 'Đặt ở mọi nơi ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Đặt $label ở mọi nơi';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Tắt tất cả';

  @override
  String get signalsEverywhereRestore => 'Khôi phục…';

  @override
  String get signalsEverywhereNone =>
      'Không có tín hiệu nào của bạn đang bật ở bất kỳ đâu.';

  @override
  String get signalsRestoreTitle => 'Khôi phục tín hiệu của bạn?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Đưa lại những gì bạn đã bật trước khi đặt $label ở mọi nơi vào $time. Những gì đang bật ở đó lúc này sẽ tắt.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Đưa lại những gì bạn đã bật trước khi tắt tất cả vào $time. Những gì đang bật ở đó lúc này sẽ tắt.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Đưa lại những gì bạn đã bật trước lần khôi phục gần nhất vào $time. Những gì đang bật ở đó lúc này sẽ tắt.';
  }

  @override
  String get signalsRestoreNow => 'Hiện tại';

  @override
  String get signalsRestoreAfter => 'Sau';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Bỏ qua vì bạn không thể đăng ở đó nữa: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Khôi phục';

  @override
  String get signalsRestoreUnavailable =>
      'Không thể tải những gì Khôi phục sẽ thay đổi. Hãy thử lại.';

  @override
  String get signalsRestoreNothing => 'Không có gì để khôi phục.';

  @override
  String get signalsProfileMenu => 'Tín hiệu';

  @override
  String get signalsEverywhereTurnOffChat => 'Tắt tín hiệu';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Đưa lại những gì bạn đã bật trước lần thay đổi ở mọi nơi gần nhất vào $time. Những gì đang bật ở đó lúc này sẽ tắt.';
  }

  @override
  String get personaCopyBadge => 'Persona mới';

  @override
  String get deletedPersonasTitle => 'Persona đã xóa';

  @override
  String get deletedPersonasDescription =>
      'Persona đã xóa vẫn hiện trên các tin nhắn cũ của chúng, nhưng không ai chọn được và chúng không bị tính vào giới hạn của bạn. Khôi phục một persona sẽ đưa chính persona đó trở lại, cùng với lịch sử của nó.';

  @override
  String get deletedPersonasShow => 'Hiện persona đã xóa';

  @override
  String get deletedPersonasLoadFailed => 'Không tải được các persona đã xóa.';

  @override
  String get deletedPersonasEmpty => 'Không có persona nào đã xóa.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Đã xóa ngày $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã dùng $count lần',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Khôi phục';

  @override
  String personaRestored(String name) {
    return '$name đã trở lại.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Đã trở lại nhưng không có $items: một persona khác hiện đang dùng chúng.';
  }

  @override
  String get personaRestoreFailed => 'Không khôi phục được persona.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Khôi phục $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Nhãn dán giữ nguyên kích thước gốc, tối đa 2048 pixel mỗi cạnh, và không được vượt quá $maxSize. Ảnh tĩnh lớn hơn sẽ được tự động thu nhỏ và nén. Nhãn dán động và SVG phải đã phù hợp với giới hạn này.';
  }

  @override
  String get importedUserTag => 'Đã nhập';

  @override
  String get importedUserTooltip =>
      'Tài khoản giữ chỗ cho người không có trên Tyne: các tin nhắn này được nhập từ Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name không có trên Tyne: cuộc trò chuyện này được nhập từ Discord và tin nhắn mới sẽ không đến được với họ.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sắp xếp và nhóm';

  @override
  String get guildEmojiSortName => 'Tên (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Mới thêm gần đây';

  @override
  String get guildEmojiGroupSplit => 'Tĩnh và động riêng';

  @override
  String get guildEmojiGroupTogether => 'Tất cả trong một danh sách';

  @override
  String guildEmojiAllSection(int count) {
    return 'Biểu tượng cảm xúc ($count)';
  }

  @override
  String get forwardAs => 'Chuyển tiếp với tư cách';

  @override
  String forwardAsName(String name) {
    return 'Chuyển tiếp với tư cách $name';
  }

  @override
  String get personaGroupNew => 'Nhóm mới';

  @override
  String get personaGroupNameLabel => 'Tên nhóm';

  @override
  String get personaGroupCreate => 'Tạo nhóm';

  @override
  String get personaGroupRename => 'Đổi tên nhóm';

  @override
  String get personaGroupDelete => 'Xóa nhóm';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Xóa nhóm \"$name\"? Các persona trong nhóm vẫn được giữ lại.';
  }

  @override
  String get personaGroupNone => 'Không thuộc nhóm nào';

  @override
  String get personaGroups => 'Nhóm';

  @override
  String get personaGroupAddTo => 'Thêm vào nhóm';

  @override
  String get personaGroupNewEllipsis => 'Nhóm mới…';

  @override
  String get personaGroupSelectMembers => 'Chọn các persona trong nhóm';

  @override
  String get personaGroupsDone => 'Xong';

  @override
  String personaGroupOptions(String name) {
    return 'Tùy chọn cho $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Xóa khỏi “$name”';
  }

  @override
  String get personaGroupFailed => 'Không thể thay đổi nhóm. Hãy thử lại.';

  @override
  String get personaMentionableByLabel => 'Ai có thể nhắc đến';

  @override
  String get personaMentionableByEveryone => 'Mọi người';

  @override
  String get personaMentionableBySelf => 'Chỉ bạn';

  @override
  String get personaMentionableByNobody => 'Không ai';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Bất kỳ ai cũng tìm thấy persona này khi gõ @ hoặc tìm kiếm.';

  @override
  String get personaMentionableBySelfDescription =>
      'Chỉ tài khoản của bạn tìm thấy nó khi gõ @ hoặc tìm kiếm.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Không có trong gợi ý @ và bộ lọc tìm kiếm, kể cả của bạn. Persona vẫn có thể nói, và hồ sơ của nó theo Độ rõ.';

  @override
  String get personaMentionableByFollows => 'Theo Độ rõ cho đến khi bạn chọn.';

  @override
  String get personaMentionableByFollowVisibility => 'Theo Độ rõ';

  @override
  String get personaBulkMentions => 'Lượt nhắc đến';

  @override
  String get personaBulkMentionsEveryone => 'Cho phép mọi người nhắc đến';

  @override
  String get personaBulkMentionsSelf => 'Chỉ cho phép bạn nhắc đến';

  @override
  String get personaBulkMentionsNobody => 'Không cho ai nhắc đến';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Giờ mọi người có thể nhắc đến $count persona',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Giờ chỉ bạn có thể nhắc đến $count persona',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Giờ không ai có thể nhắc đến $count persona',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Việc nhắc đến $count persona giờ theo Độ rõ',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Không ai thấy persona này trong gợi ý nhắc đến';

  @override
  String get bookmarkRemoveConfirmDescription => 'Bỏ lưu tin nhắn này?';

  @override
  String get chatAudioViewCover => 'Xem ảnh bìa';

  @override
  String get mediaViewerShowControls => 'Hiện các nút điều khiển';

  @override
  String get mediaViewerHideControls => 'Ẩn các nút điều khiển';

  @override
  String get personaBlockButton => 'Chặn';

  @override
  String get personaUnblockButton => 'Bỏ chặn';

  @override
  String get personaBlockConfirmTitle => 'Chặn persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Chặn $personaName? Tin nhắn của persona này sẽ được thu gọn, như của người dùng bị chặn. Các persona khác của $ownerName không bị ảnh hưởng.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Bỏ chặn persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Bỏ chặn $personaName?';
  }

  @override
  String get personaBlockFailed => 'Không thể chặn persona. Hãy thử lại.';

  @override
  String get personaUnblockFailed => 'Không thể bỏ chặn persona. Hãy thử lại.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Thêm dấu cách sau biểu tượng cảm xúc';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Tắt để đặt các biểu tượng cảm xúc sát nhau, dùng cho hình ghép từ nhiều biểu tượng cảm xúc.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword =>
      'khoảng cách biểu tượng cảm xúc';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Chính sách quyền riêng tư của ứng dụng Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Bạn đang ngoại tuyến. Tyne sẽ tự kết nối lại khi bạn có mạng trở lại.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Nội dung 18+ đang tắt trên iPhone và iPad. Để xem các cộng đồng và kênh được đánh dấu 18+ tại đây, hãy mở Tyne trên web hoặc trên máy tính, vào \"Quyền riêng tư\" trong phần cài đặt và bật \"Cho phép nội dung 18+ trên iPhone và iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Để chọn \"Hiển thị\" tại đây, hãy mở Tyne trên web hoặc trên máy tính, vào \"Quyền riêng tư\" trong phần cài đặt và bật \"Cho phép nội dung 18+ trên iPhone và iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Có vẻ như bạn đang dùng $processor. Chồng thêm bộ xử lý âm thanh của Tyne lên trên có thể khiến âm lượng lên xuống thất thường hoặc méo tiếng. Đầu vào trực tiếp truyền âm thanh của bạn đi nguyên vẹn.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Việc gửi thông báo khi chạy nền đang bị hạn chế. Hãy cho phép Tyne chạy nền để thông báo đến đúng lúc';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Báo cáo bao gồm nhật ký sự cố, lỗi, dữ liệu hiệu suất, thời gian của các yêu cầu mạng, cùng các màn hình và thao tác chạm dẫn đến sự cố, được liên kết với một ID ngẫu nhiên cho bản cài đặt này. Báo cáo không bao giờ chứa nội dung tin nhắn và chỉ được gửi đến hệ thống theo dõi lỗi riêng của Tyne. Bạn có thể tắt tính năng này bất cứ lúc nào.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Máy chủ này đã lỗi thời so với ứng dụng. Hãy nhờ người quản lý $domain cập nhật máy chủ.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain đang chạy phiên bản máy chủ mới hơn mức ứng dụng này hỗ trợ. Hãy cập nhật ứng dụng rồi thử lại.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain không dùng kết nối bảo mật (https). Tyne chỉ kết nối qua http đến các máy chủ trong mạng cục bộ của bạn.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Mở Tyne và đăng nhập trước.';

  @override
  String get assistantNotFoundTyne => 'Tyne không thể tìm thấy mục đó.';

  @override
  String get assistantFailedTyne => 'Tyne không thể hoàn thành tác vụ đó.';

  @override
  String get assistantOkOpenedTyne => 'Đang mở Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne sẽ yêu cầu mã PIN sau khi chạy nền trong khoảng thời gian bạn chọn. Khóa ứng dụng áp dụng cho mọi tài khoản trên thiết bị này.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne sẽ mở mà không yêu cầu mã PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Mở khóa Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Mở khóa Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Yêu cầu mã PIN để mở Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Bật. Khóa ngay khi bạn rời khỏi Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Yêu cầu mã PIN hoặc $method để mở Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Chưa thể tham gia sân khấu này từ kết nối hiện tại. Hãy khởi động lại Tyne rồi thử lại.';

  @override
  String messageA11yAccount(String name) {
    return 'Tài khoản: $name';
  }

  @override
  String get personaRemoveTagPair => 'Xóa cặp thẻ';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne lưu mỗi mục yêu thích thành một tệp trên điện thoại này và cập nhật các bản sao khi bạn thêm hoặc xóa mục yêu thích. Nếu tệp gốc của một mục yêu thích không còn nữa, bạn có thể khôi phục từ bản sao này.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne lưu mỗi mục yêu thích thành một tệp trong thư mục bạn chọn và cập nhật thư mục khi bạn thêm hoặc xóa mục yêu thích. Nếu tệp gốc của một mục yêu thích không còn nữa, bạn có thể khôi phục từ bản sao này.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Tệp lưu trữ này được tạo bởi phiên bản Tyne mới hơn. Hãy cập nhật ứng dụng và thử lại.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Không thể đọc tệp này. Hãy chọn tệp lưu trữ mục yêu thích của Tyne (.zip) hoặc danh sách liên kết (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne không thể lưu bản sao trên điện thoại này. Hãy thử lại.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne không tìm thấy thư mục. Hãy kết nối lại ổ đĩa hoặc chọn thư mục khác.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne không có quyền ghi vào thư mục này. Hãy chọn thư mục khác hoặc thay đổi quyền của nó.';

  @override
  String get backupCodesGenerateNew => 'Tạo mã mới';

  @override
  String get backupCodesGenerateNewDescription =>
      'Nhận bộ mã dự phòng mới để khôi phục tài khoản. Các mã cũ của bạn sẽ ngừng hoạt động.';

  @override
  String get backupCodesRegenerateTitle => 'Tạo lại mã dự phòng';

  @override
  String get backupCodesRegenerateDescription =>
      'Thao tác này sẽ vô hiệu hóa các mã dự phòng hiện có và tạo mã mới.';

  @override
  String get discardChangesTitle => 'Hủy các thay đổi chưa lưu?';

  @override
  String get discardChangesDescription =>
      'Thay đổi của bạn chưa được lưu. Sau khi hủy, bạn sẽ không thể khôi phục chúng.';

  @override
  String get discardChangesKeepEditing => 'Tiếp tục chỉnh sửa';

  @override
  String get discardChangesConfirm => 'Hủy thay đổi';

  @override
  String personaDraftRestored(String time) {
    return 'Đã khôi phục các thay đổi chưa lưu ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Đã khôi phục các thay đổi chưa lưu ($time), trừ các ảnh mới.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Giữ đăng nhập nhiều tài khoản cùng lúc, trên Tyne và trên các máy chủ khác, với thanh tài khoản, trình chuyển tài khoản và một hộp thư đến chung cho tất cả.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne đang kết nối lại. Hãy thử lại khi bạn có mạng trở lại.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Kết nối bị gián đoạn trong giây lát. Tyne đang đưa bạn trở lại.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne không phản hồi kịp yêu cầu tham gia.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne không thể kết nối tới máy chủ thoại.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kênh có thể đã đầy hoặc cần phiên bản Tyne mới hơn.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne đang bận và chưa thể chuẩn bị $filename. Hãy thử lại sau giây lát.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Không thể gửi $filename. Tyne xóa các thông tin ẩn như vị trí khỏi ảnh và video, nhưng không thể làm vậy với tệp này. Hãy thử lưu một bản sao mới dưới dạng PNG hoặc JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Không thể gửi $filename. Tyne xóa các thông tin ẩn như vị trí khỏi ảnh và video, nhưng không thể làm vậy với tệp này. Hãy thử chuyển đổi tệp sang định dạng khác.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Giữ biểu tượng cảm xúc và ảnh đại diện không dùng trong';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Bao gồm cả biểu tượng cộng đồng.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 năm';

  @override
  String get voiceMinimizeOwnPicture => 'Thu nhỏ hình ảnh của tôi';

  @override
  String get voiceShowOwnPicture => 'Hiện hình ảnh của tôi';
}
