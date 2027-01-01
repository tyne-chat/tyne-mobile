// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class ForkLocalizationsTh extends ForkLocalizations {
  ForkLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get chatMessageChangePersona => 'เปลี่ยน Persona';

  @override
  String get chatAttachmentPanelVoice => 'เสียง';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'ปุ่มตัวสลับด่วน';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'แทนที่ปุ่มข้อความเสียงในช่องพิมพ์ด้วยปุ่มตัวสลับด่วนเพื่อการนำทางที่รวดเร็ว';

  @override
  String get userSettingsCheckForUpdates => 'ตรวจหาอัปเดต';

  @override
  String get userSettingsCheckingForUpdates => 'กำลังตรวจหาอัปเดต…';

  @override
  String get userSettingsAppUpToDate => 'Tyne เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get userSettingsUpdateAvailableTitle => 'มีอัปเดตใหม่';

  @override
  String get userSettingsUpdateDownloadAction => 'ดาวน์โหลดและติดตั้ง';

  @override
  String get userSettingsUpdateInstallAction => 'ติดตั้งอัปเดต';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'กำลังดาวน์โหลดอัปเดต ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed => 'ตรวจหาหรือดาวน์โหลดอัปเดตไม่สำเร็จ';

  @override
  String get personaSelectTitle => 'เลือก Persona';

  @override
  String get personaSettingsHeader => 'การตั้งค่า Persona';

  @override
  String get personaManageAction => 'จัดการ';

  @override
  String get personaSearchPlaceholder => 'ค้นหา Persona, แท็ก, คำสรรพนาม...';

  @override
  String get personaModeManual => 'ดำเนินการเอง';

  @override
  String get personaModeLast => 'ใช้งานล่าสุด';

  @override
  String get personaModeManualDescription =>
      'ส่งในชื่อ Persona ที่เลือกไว้เสมอจนกว่าจะมีการเปลี่ยนแปลง';

  @override
  String get personaModeLastDescription =>
      'สลับไปยัง Persona ที่ใช้ในข้อความล่าสุดของคุณโดยอัตโนมัติ';

  @override
  String get personaRecentHeader => 'PERSONA ล่าสุด';

  @override
  String personaAllHeader(int count) {
    return 'PERSONA ทั้งหมด ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'ผลการค้นหา ($count)';
  }

  @override
  String get personaRootAccountLabel => 'บัญชีหลัก (ค่าเริ่มต้น)';

  @override
  String get personaEmptyState =>
      'ยังไม่ได้ตั้งค่า Persona สร้างได้ผ่านจัดการ Persona';

  @override
  String get personaEmptySearch => 'ไม่พบ Persona ที่ตรงกัน';

  @override
  String get personaEditTitle => 'แก้ไข Persona';

  @override
  String get personaCreateTitle => 'สร้าง Persona';

  @override
  String get personaDisplayNameLabel => 'ชื่อที่แสดง';

  @override
  String get personaPronounsLabel => 'คำสรรพนาม';

  @override
  String get personaPronounsHint => 'เช่น they/them';

  @override
  String get personaAliasesLabel => 'ชื่อแฝง';

  @override
  String get personaAliasLabel => 'ชื่อแฝง';

  @override
  String get personaAliasesHelp => 'ชื่ออื่นที่ใช้ค้นหา Persona นี้';

  @override
  String personaAddAlias(int count, int max) {
    return 'เพิ่มชื่อแฝง ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'ลบชื่อแฝง';

  @override
  String get personaBioHint => 'บอกเล่าเกี่ยวกับ Persona นี้ให้ผู้อื่นรู้...';

  @override
  String get personaUpdatedToast => 'อัปเดต Persona แล้ว';

  @override
  String personaUpdateFailedToast(String error) {
    return 'อัปเดต Persona ไม่สำเร็จ: $error';
  }

  @override
  String get personaSectionTitle => 'Persona';

  @override
  String get personaDisplayNameHint => 'ชื่อ Persona';

  @override
  String personaSendingAsTag(String name) {
    return 'กำลังส่งในชื่อ $name (ตรงกับแท็ก)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'กำลังส่งในชื่อ $name (ล็อคแล้ว)';
  }

  @override
  String personaSendingAs(String name) {
    return 'กำลังส่งในชื่อ $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'กำลังโพสต์ในชื่อ $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'กำลังส่งในชื่อ @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'ยังไม่ได้ส่ง: Persona ของคุณยังโหลดไม่เสร็จ';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'ยังไม่ได้ส่ง: Persona ของคุณยังโหลดไม่เสร็จ ส่งในฐานะ @$username แทนไหม';
  }

  @override
  String get personaSendAsAccountAction => 'ส่งเลย';

  @override
  String get personaMainAccount => 'บัญชีหลัก';

  @override
  String get personaEditPersona => 'แก้ไข Persona';

  @override
  String get userSettingsNavPersonas => 'Persona';

  @override
  String get personaSettingsDescription =>
      'กำหนดค่าโหมด Persona ที่ใช้งานอยู่ แท็กแสดงผลแบบกำหนดเอง และจัดการแต่ละ Persona';

  @override
  String get personaDisplayTagSection => 'แท็กแสดงผล';

  @override
  String get personaDisplayTagDescription =>
      'แท็กแสดงผลจะปรากฏถัดจากชื่อ Persona ทั้งหมดในข้อความ หากไม่ได้ตั้งค่าแท็กแสดงผล จะแสดงรูปโปรไฟล์บัญชีของคุณแทน';

  @override
  String get personaDisplayTagLabel => 'ข้อความแท็กแสดงผล';

  @override
  String get personaDisplayTagHint => 'เช่น SYS';

  @override
  String get personaDisplayTagIconLabel => 'ไอคอนแท็กแสดงผล';

  @override
  String get personaUploadTagIcon => 'อัปโหลดไอคอน';

  @override
  String get personaChangeTagIcon => 'เปลี่ยนไอคอน';

  @override
  String get personaRemoveTagIcon => 'ลบไอคอน';

  @override
  String get personaChatPreviewTitle => 'ตัวอย่างแชท';

  @override
  String get personaChatPreviewSampleMessage =>
      'สวัสดี! นี่คือตัวอย่างลักษณะข้อความที่แสดงพร้อมแท็กแสดงผลและ Persona ที่ใช้งานอยู่ของคุณ';

  @override
  String get personaListTitle => 'Persona ที่ตั้งค่าไว้';

  @override
  String get personaAddButton => 'เพิ่ม Persona';

  @override
  String get personaActiveBadge => 'ใช้งานอยู่';

  @override
  String get personaMakeActive => 'ตั้งเป็นใช้งานอยู่';

  @override
  String get personaDeleteTitle => 'ลบ Persona';

  @override
  String personaDeleteMessage(String name) {
    return 'คุณแน่ใจหรือไม่ว่าต้องการลบ \"$name\"? คุณกู้คืน Persona ที่ถูกลบได้ภายหลังที่ การตั้งค่า › Persona ในส่วน Persona ที่ถูกลบ';
  }

  @override
  String get personaDeleteConfirm => 'ลบ';

  @override
  String get personaDeletedToast => 'ลบ Persona แล้ว';

  @override
  String get personaCreatedToast => 'สร้าง Persona แล้ว';

  @override
  String personaCreateFailedToast(String error) {
    return 'สร้าง Persona ไม่สำเร็จ: $error';
  }

  @override
  String get personaChangeAvatar => 'เปลี่ยนรูปโปรไฟล์';

  @override
  String get personaRemoveAvatar => 'ลบรูปโปรไฟล์';

  @override
  String get personaUploadAvatar => 'อัปโหลดรูปโปรไฟล์';

  @override
  String get personaTagsLabel => 'แท็ก Persona';

  @override
  String get personaAutoTagDisabledLabel => 'ไม่จับคู่แท็กของ Persona นี้';

  @override
  String get personaAutoTagDisabledDescription =>
      'การพิมพ์แท็กเหล่านี้จะไม่สลับไปใช้ Persona นี้ แท็กจะถูกส่งตามที่พิมพ์';

  @override
  String get personaTagPrefixLabel => 'คำนำหน้า';

  @override
  String get personaTagSuffixLabel => 'คำต่อท้าย';

  @override
  String get personaVisibilityLabel => 'การมองเห็น';

  @override
  String get personaVisibilityUnlisted => 'ไม่แสดงในรายการ';

  @override
  String get personaVisibilityPublic => 'สาธารณะ';

  @override
  String get personaVisibilityPrivate => 'ส่วนตัว';

  @override
  String get personaNameRequired => 'โปรดป้อนชื่อที่แสดงของ Persona';

  @override
  String get personaNameTooLong =>
      'ชื่อที่แสดงของ Persona ต้องมีความยาวไม่เกิน 100 ตัวอักษร';

  @override
  String get personaTagPrefixTooLong =>
      'คำนำหน้าแท็ก Persona ต้องมีความยาวไม่เกิน 32 ตัวอักษร';

  @override
  String get personaTagSuffixTooLong =>
      'คำต่อท้ายแท็ก Persona ต้องมีความยาวไม่เกิน 32 ตัวอักษร';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'แท็ก \'$tag\' ถูกใช้งานโดย \'$name\' แล้ว';
  }

  @override
  String get chatInsertTimestamp => 'แทรกการประทับเวลา';

  @override
  String get chatAttachmentSendVoiceMessage => 'ส่งข้อความเสียง';

  @override
  String get timestampPickerTitle => 'แทรกการประทับเวลา';

  @override
  String get timestampPickerInsert => 'แทรก';

  @override
  String get timestampCopied => 'คัดลอกการประทับเวลาแล้ว';

  @override
  String get timestampPickerTimeLabel => 'เวลา';

  @override
  String get timestampPickerDateLabel => 'วันที่';

  @override
  String get timestampPickerTimeSectionLabel => 'เวลา';

  @override
  String get timestampPickerTimezoneLabel => 'เขตเวลา';

  @override
  String get timestampPickerFormatPreviewLabel => 'ดูตัวอย่างรูปแบบ';

  @override
  String get timestampPickerNlpPlaceholder =>
      'เช่น พรุ่งนี้ 15.00 น., อีก 2 ชั่วโมง, ตอนนี้';

  @override
  String get timestampPickerSearchTimezones => 'ค้นหาเขตเวลา...';

  @override
  String get userProfileTimezoneSettingLabel => 'เขตเวลา';

  @override
  String get userProfileTimezoneSettingDescription =>
      'ใช้เพื่อแสดงเวลาท้องถิ่นของคุณในโปรไฟล์';

  @override
  String get userProfileTimezoneNone => 'ไม่มี';

  @override
  String get chatReactAs => 'แสดงความรู้สึกในฐานะ...';

  @override
  String get emojiCopy => 'คัดลอกอิโมจิ';

  @override
  String get emojiCopyLink => 'คัดลอกลิงก์';

  @override
  String get emojiMarkFrequentlyUsed => 'ทำเครื่องหมายว่าใช้บ่อย';

  @override
  String get emojiUnmarkFrequentlyUsed => 'ยกเลิกเครื่องหมายว่าใช้บ่อย';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'ทำเครื่องหมายว่า Persona นี้ใช้บ่อย';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'ยกเลิกเครื่องหมายว่า Persona นี้ใช้บ่อย';

  @override
  String get personaSignatureEmojisLabel => 'อีโมจิประจำตัว';

  @override
  String get personaSignatureEmojisDescription =>
      'การแสดงความรู้สึกด้วยอีโมจิประจำตัวจะแสดงความรู้สึกในฐานะตัวตนนี้เสมอ ไม่ว่าจะใช้ตัวตนใดอยู่ก็ตาม';

  @override
  String get personaAddSignatureEmoji => 'เพิ่มอีโมจิ';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'อีโมจินี้ถูกเพิ่มเป็นอีโมจิประจำตัวแล้ว';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'อีโมจิประจำตัวถูกใช้งานแล้วโดยตัวตน \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'ลบอีโมจิประจำตัว';

  @override
  String get signalBarLabel => 'แถบสัญญาณ';

  @override
  String get signalBarShow => 'แสดงแถบสัญญาณ';

  @override
  String get signalBarHide => 'ซ่อนแถบสัญญาณ';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'ยังไม่มีใครเปิดสัญญาณนี้';

  @override
  String get signalBarReset => 'รีเซ็ตสัญญาณสำหรับทุกคน';

  @override
  String signalBarTurnOff(String name) {
    return 'ปิด $name';
  }

  @override
  String get signalBarDmTurnOn => 'เปิดแถบสัญญาณ';

  @override
  String get signalBarDmTurnOff => 'ปิดแถบสัญญาณ';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'ใช้ $domain สำหรับอินสแตนซ์เริ่มต้น หรือใส่ URL ที่ถูกต้องของอินสแตนซ์อื่น';
  }

  @override
  String get instanceResetToDefault => 'รีเซ็ตเป็นอินสแตนซ์เริ่มต้น';

  @override
  String get personaScopeTitle => 'Persona มีผลกับ';

  @override
  String get personaScopeGlobal => 'ทุกที่';

  @override
  String get personaScopeGlobalDescription => 'Persona เดียวสำหรับทุกช่อง';

  @override
  String get personaScopeChannel => 'ในแต่ละช่อง';

  @override
  String get personaScopeChannelDescription =>
      'แต่ละช่องเก็บ Persona ของตัวเอง ช่องใหม่จะเริ่มต้นเป็นบัญชีของคุณ';

  @override
  String get personaActiveForChannel => 'Persona ที่ใช้งานอยู่สำหรับช่องนี้';

  @override
  String get personaPickerChannelOnly => 'เฉพาะช่องนี้';

  @override
  String get personaProfilePrivate => 'โปรไฟล์ของ Persona นี้เป็นส่วนตัว';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'ไฟล์รูปภาพมีขนาดใหญ่เกินไป โปรดเลือกไฟล์ที่มีขนาดเล็กกว่า $maxSize';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'ค้นหา KLIPY';

  @override
  String get appUpdateDownloadFailed => 'ดาวน์โหลดอัปเดตไม่สำเร็จ';

  @override
  String get appUpdateInstallFailed => 'ติดตั้งอัปเดตไม่สำเร็จ';

  @override
  String get personaChangeMessageFailed =>
      'เปลี่ยน Persona ของข้อความไม่สำเร็จ';

  @override
  String get personaActiveCleared => 'ล้าง Persona ที่ใช้งานอยู่แล้ว';

  @override
  String get klipyPoweredBy => 'ขับเคลื่อนโดย KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'คู่แท็ก \'$pattern\' ซ้ำใน Persona นี้';
  }

  @override
  String personaAddTagPair(int count) {
    return 'เพิ่มคู่แท็ก ($count/5)';
  }

  @override
  String get personaTagExampleText => 'ข้อความ';

  @override
  String get personaPreviewNameFallback => 'ผู้ใช้';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne ปิดตัวลงโดยไม่คาดคิด การแชร์ข้อมูลการขัดข้องและข้อผิดพลาดแบบไม่ระบุตัวตนช่วยให้เราแก้ไขปัญหาได้เร็วขึ้น';

  @override
  String get crashReportingSectionDescription =>
      'ช่วยแก้ไขข้อบกพร่องใน Tyne โดยการแชร์ข้อมูลการขัดข้องและประสิทธิภาพ ตัวเลือกนี้ปิดอยู่โดยค่าเริ่มต้น';

  @override
  String get crashReportingDescription =>
      'รายงานจะถูกส่งไปยังระบบติดตามข้อผิดพลาดของ Tyne เอง แม้ว่าคุณจะลงชื่อเข้าใช้อินสแตนซ์อื่นอยู่ก็ตาม รายงานไม่มีชื่ออินสแตนซ์ ID หรือเนื้อหาข้อความ';

  @override
  String get instanceStatusSignalLink =>
      'เข้าร่วมแชท Signal ของเราเพื่อรับข่าวสาร';

  @override
  String get instanceOutageBody => 'กำลังพยายามเชื่อมต่อใหม่…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain กำลังปิดปรับปรุง Tyne จะเชื่อมต่อใหม่เองเมื่อกลับมาใช้งานได้';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'ไม่สามารถเรียกใช้ /$name ได้: $detail';
  }

  @override
  String get guildCommandBroken => 'สคริปต์ของคำสั่งนี้มีปัญหา';

  @override
  String guildCommandOneLine(String name) {
    return 'ข้อความที่คุณพิมพ์หลัง /$name ต้องอยู่ในบรรทัดเดียว';
  }

  @override
  String get permissionCreateCommands => 'สร้างคำสั่ง';

  @override
  String get permissionManageCommands => 'จัดการคำสั่ง';

  @override
  String get permissionUseExternalCommands => 'ใช้คำสั่งจากภายนอก';

  @override
  String get permissionCreateCommandsDescription =>
      'สร้างคำสั่งสำหรับคอมมูนิตี้นี้ และแก้ไขหรือลบคำสั่งของคุณเอง';

  @override
  String get permissionManageCommandsDescription =>
      'แก้ไขหรือลบคำสั่งของใครก็ได้ในคอมมูนิตี้นี้';

  @override
  String get permissionUseExternalCommandsDescription =>
      'ใช้คำสั่งจากคอมมูนิตี้อื่น';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'ใช้คำสั่งจากคอมมูนิตี้อื่นในช่องนี้';

  @override
  String get guildSettingsCategoryMessageTools => 'เครื่องมือข้อความ';

  @override
  String get guildSettingsCommands => 'คำสั่ง';

  @override
  String get guildCommandsLoadFailed => 'ไม่สามารถโหลดคำสั่งได้';

  @override
  String get guildCommandsSubtitle => 'ข้อความที่สมาชิกโพสต์ได้โดยพิมพ์ /name';

  @override
  String get guildCommandsSlots => 'ช่องคำสั่ง';

  @override
  String get guildCommandsNew => 'คำสั่งใหม่';

  @override
  String get guildCommandsSearch => 'ค้นหาคำสั่ง';

  @override
  String get guildCommandsEmptyTitle => 'ไม่มีคำสั่ง';

  @override
  String get guildCommandsEmptyBody => 'คอมมูนิตี้นี้ยังไม่มีคำสั่ง';

  @override
  String get guildCommandsSaved => 'บันทึกคำสั่งแล้ว';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'ไม่สามารถบันทึก /$name ได้: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'แก้ไข /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'ลบ /$name ไหม';
  }

  @override
  String get guildCommandDeleteBody =>
      'การดำเนินการนี้ย้อนกลับไม่ได้ ข้อความที่สร้างด้วยคำสั่งนี้จะยังแสดงว่าคำสั่งใดสร้างข้อความนั้น';

  @override
  String get guildCommandDelete => 'ลบ';

  @override
  String get guildCommandDeleteCommand => 'ลบคำสั่ง';

  @override
  String get guildCommandSectionCommand => 'คำสั่ง';

  @override
  String get guildCommandName => 'ชื่อ';

  @override
  String get guildCommandNameInvalid =>
      'ใช้ตัวพิมพ์เล็ก ตัวเลข - และ _ ไม่เกิน 32 ตัวอักษร';

  @override
  String get guildCommandNameTaken =>
      'มีคำสั่งอื่นหรือคำสั่งในตัวที่ใช้ชื่อนี้อยู่แล้ว';

  @override
  String get guildCommandDescription => 'คำอธิบาย';

  @override
  String get guildCommandSectionInput => 'การป้อนข้อความ';

  @override
  String get guildCommandInputNone => 'ไม่มี';

  @override
  String get guildCommandInputOptional => 'ไม่บังคับ';

  @override
  String get guildCommandInputRequired => 'จำเป็น';

  @override
  String get guildCommandHint => 'คำแนะนำ';

  @override
  String get guildCommandMessage => 'ข้อความ';

  @override
  String get guildCommandInsert => 'แทรก:';

  @override
  String get guildCommandInsertPerson => 'ผู้ที่เรียกใช้';

  @override
  String get guildCommandInsertInput => 'สิ่งที่พวกเขาพิมพ์';

  @override
  String get guildCommandPreview => 'ตัวอย่าง';

  @override
  String get guildCommandSampleInput => 'ข้อความตัวอย่าง';

  @override
  String guildCommandMadeWith(String name) {
    return 'สร้างด้วย /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'ล้างช่องข้อความเพื่อใช้ /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'จะไม่มีอะไรถูกโพสต์ ดังนั้นคำสั่งจะล้มเหลว';

  @override
  String get guildCommandUseScriptEditor => 'ใช้ตัวแก้ไขสคริปต์';

  @override
  String get guildCommandUseBasicEditor => 'ใช้ตัวแก้ไขพื้นฐาน';

  @override
  String get guildCommandScript => 'สคริปต์';

  @override
  String get guildCommandRunAgain => 'เรียกใช้อีกครั้ง';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'ไม่มีแท็กชื่อ $name';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'ไม่มีตัวกรองชื่อ $name';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return 'ไม่มีการปิด $name';
  }

  @override
  String get guildCommandIssueTooLong => 'สคริปต์ยาวเกินไป';

  @override
  String get guildCommandIssueTooLarge => 'สคริปต์สร้างข้อความมากเกินไป';

  @override
  String get guildCommandIssueTooSlow => 'สคริปต์ใช้เวลาทำงานนานเกินไป';

  @override
  String get guildCommandIssueInvalid => 'อ่านส่วนนี้ไม่ได้';

  @override
  String get guildCommandIssueFailed => 'ส่วนนี้หยุดทำงานเพราะเกิดข้อผิดพลาด';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'บรรทัด $line คอลัมน์ $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'ข้อมูลอ้างอิงสคริปต์';

  @override
  String get guildCommandReferencePerson => 'ผู้ที่เรียกใช้ในรูปแบบการกล่าวถึง';

  @override
  String get guildCommandReferencePersonName => 'ชื่อของผู้ที่เรียกใช้';

  @override
  String get guildCommandReferenceTarget => 'บุคคลแรกที่พวกเขากล่าวถึง หากมี';

  @override
  String get guildCommandReferenceTargetName => 'ชื่อของบุคคลนั้น';

  @override
  String get guildCommandReferenceChannel => 'ช่องในรูปแบบการกล่าวถึง';

  @override
  String get guildCommandReferenceCommunity => 'ชื่อของคอมมูนิตี้นี้';

  @override
  String get guildCommandExampleRandom => 'สุ่มเลือกหนึ่งตัวเลือก';

  @override
  String get guildCommandExampleDepends =>
      'เปลี่ยนข้อความตามสิ่งที่พวกเขาพิมพ์';

  @override
  String get guildCommandExampleOneWord => 'สุ่มเลือกหนึ่งคำ';

  @override
  String get guildCommandExampleWordForNumber => 'เลือกคำตามตัวเลข';

  @override
  String get guildCommandExampleOrdinal => 'เขียนตัวเลขแบบ 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'คู่มือสคริปต์ฉบับเต็ม';

  @override
  String get guildCommandCounters => 'ตัวนับ';

  @override
  String get guildCommandCounterAdd => 'เพิ่มตัวนับ';

  @override
  String get guildCommandCounterSeparately => 'นับแยกสำหรับแต่ละ:';

  @override
  String get guildCommandCounterPersonMentioned => 'คนที่ถูกกล่าวถึง';

  @override
  String get guildCommandCounterChannel => 'ช่อง';

  @override
  String get guildCommandCounterPersonas => 'นับเพอร์โซนาแยกกัน';

  @override
  String get guildCommandCounterRemove => 'ลบตัวนับ';

  @override
  String get guildCommandCounterReset => 'รีเซ็ตจำนวน';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'รีเซ็ตจำนวนของ $name หรือไม่ การดำเนินการนี้ย้อนกลับไม่ได้';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'ใช้อักษรอังกฤษตัวเล็ก ตัวเลข และ _ ขึ้นต้นด้วยตัวอักษร และอย่าใช้ชื่อที่สคริปต์ใช้อยู่แล้ว';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'ใช้ในสคริปต์เป็น $variable การรันแต่ละครั้งจะบวกหนึ่งก่อน การรันครั้งแรกจึงอ่านได้ 1';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'แจ้งเตือนทุกข้อความ';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'เมื่อปิดไว้ บทสนทนาที่คึกคักจะแจ้งเตือนเพียงครั้งเดียว แล้วอัปเดตอย่างเงียบ ๆ จนกว่าคุณจะอ่านหรือปิดการแจ้งเตือน';

  @override
  String personaGalleryTitle(int count) {
    return 'Persona ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'ค้นหา Persona ของ $name';
  }

  @override
  String get personaGallerySearchOwn => 'ค้นหา Persona ของคุณ';

  @override
  String get personaGallerySortBy => 'เรียงตาม';

  @override
  String get personaGallerySortName => 'ชื่อ (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'ใช้บ่อยที่สุด';

  @override
  String get personaGallerySortRecentlyUsed => 'ใช้ล่าสุด';

  @override
  String get personaGalleryViewGallery => 'แกลเลอรี';

  @override
  String get personaGalleryViewList => 'รายการ';

  @override
  String get personaGalleryViewAvatars => 'รูปโปรไฟล์';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return 'Persona $shown จาก $total รายการ';
  }

  @override
  String get personaGalleryNoMatch => 'ไม่มี Persona ที่ตรงกับการค้นหาของคุณ';

  @override
  String get personaGalleryLoadFailed => 'โหลด Persona ไม่ได้';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona สาธารณะ $count รายการ',
    );
    return 'ผู้อื่นเห็น $_temp0';
  }

  @override
  String get personaGalleryShowHidden => 'แสดงที่ไม่แสดงในรายการและส่วนตัว';

  @override
  String get personaGalleryManage => 'จัดการ Persona';

  @override
  String get personaGalleryNonePublic =>
      'ยังไม่มี Persona ของคุณที่เป็นสาธารณะ ผู้อื่นจะเห็น Persona ที่นี่เมื่อคุณตั้งค่าการมองเห็นเป็นสาธารณะ';

  @override
  String get personaGalleryNoBio => 'ยังไม่มีประวัติ';

  @override
  String personaGalleryCreated(String date) {
    return 'สร้างเมื่อ $date';
  }

  @override
  String get personaBulkSelect => 'เลือก';

  @override
  String get personaBulkSelectAll => 'เลือกทั้งหมด';

  @override
  String personaBulkSelectedCount(int count) {
    return 'เลือกแล้ว $count รายการ';
  }

  @override
  String get personaFilterAll => 'ทั้งหมด';

  @override
  String get personaBulkMakePublic => 'ตั้งเป็นสาธารณะ';

  @override
  String get personaBulkMakeUnlisted => 'ตั้งเป็นไม่แสดงในรายการ';

  @override
  String get personaBulkMakePrivate => 'ตั้งเป็นส่วนตัว';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona $count รายการ',
    );
    return 'ตั้ง $_temp0 เป็นสาธารณะใช่ไหม';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona $count รายการ',
    );
    return 'ตั้ง $_temp0 เป็นส่วนตัวใช่ไหม';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona $count รายการ',
    );
    return 'ลบ $_temp0 ใช่ไหม';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'ผู้อื่นจะเห็นในรายการ Persona ของคุณและเปิดโปรไฟล์ได้ คุณเปลี่ยนกลับได้ทุกเมื่อ';

  @override
  String get personaBulkConfirmPrivateBody =>
      'โปรไฟล์จะถูกซ่อนจากผู้อื่น ชื่อและอวตารยังแสดงในข้อความและความรู้สึกที่แสดง';

  @override
  String get personaBulkConfirmDeleteBody =>
      'คุณกู้คืน Persona ที่ถูกลบได้ภายหลังที่ การตั้งค่า › Persona ในส่วน Persona ที่ถูกลบ';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona $count รายการเป็นสาธารณะแล้ว',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona $count รายการไม่แสดงในรายการแล้ว',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Persona $count รายการเป็นส่วนตัวแล้ว',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลบ Persona $count รายการแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'เปลี่ยน Persona ไม่ได้ ลองอีกครั้ง';

  @override
  String get personaFilterEmpty => 'ไม่มี Persona ที่นี่';

  @override
  String get personaGalleryChooseFeatured => 'เลือก Persona ที่จะแสดง';

  @override
  String get personaUndo => 'เลิกทำ';

  @override
  String get personaReactionsTitle => 'รีแอ็กชันของคุณ';

  @override
  String get personaReactionsEveryoneElse => 'คนอื่นทั้งหมด';

  @override
  String get personaReactionsCurrent => 'ปัจจุบัน';

  @override
  String get personaReactionsAccount => 'บัญชี';

  @override
  String get personaReactionsSomeoneElse => 'แสดงความรู้สึกในฐานะคนอื่น...';

  @override
  String get personaReactionsDone => 'เสร็จสิ้น';

  @override
  String get personaSettingsReactionsHeader => 'รีแอ็กชัน';

  @override
  String get personaSettingsMultiReactions =>
      'รีแอ็กชันในฐานะหลาย Persona พร้อมกัน';

  @override
  String get personaDuplicateButton => 'ทำซ้ำ Persona';

  @override
  String personaCopyOf(String name) {
    return 'สำเนาของ $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แชต',
    );
    return 'สัญญาณของคุณทุกที่ · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แชต',
    );
    return 'ตั้งทุกที่ ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'ตั้ง $label ทุกที่';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'ปิดทั้งหมด';

  @override
  String get signalsEverywhereRestore => 'กู้คืน…';

  @override
  String get signalsEverywhereNone => 'ไม่มีสัญญาณของคุณเปิดอยู่ที่ใดเลย';

  @override
  String get signalsRestoreTitle => 'กู้คืนสัญญาณของคุณหรือไม่';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'นำสิ่งที่คุณเปิดไว้ก่อนตั้ง $label ทุกที่เมื่อ $time กลับมา สิ่งที่เปิดอยู่ที่นั่นตอนนี้จะถูกปิด';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'นำสิ่งที่คุณเปิดไว้ก่อนปิดทั้งหมดเมื่อ $time กลับมา สิ่งที่เปิดอยู่ที่นั่นตอนนี้จะถูกปิด';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'นำสิ่งที่คุณเปิดไว้ก่อนการกู้คืนครั้งล่าสุดเมื่อ $time กลับมา สิ่งที่เปิดอยู่ที่นั่นตอนนี้จะถูกปิด';
  }

  @override
  String get signalsRestoreNow => 'ตอนนี้';

  @override
  String get signalsRestoreAfter => 'หลังกู้คืน';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'ข้ามไป เนื่องจากคุณโพสต์ที่นั่นไม่ได้แล้ว: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'กู้คืน';

  @override
  String get signalsRestoreUnavailable =>
      'โหลดสิ่งที่การกู้คืนจะเปลี่ยนไม่ได้ ลองอีกครั้ง';

  @override
  String get signalsRestoreNothing => 'ไม่มีอะไรให้กู้คืน';

  @override
  String get signalsProfileMenu => 'สัญญาณ';

  @override
  String get signalsEverywhereTurnOffChat => 'ปิดสัญญาณ';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'นำสิ่งที่คุณเปิดไว้ก่อนการเปลี่ยนแปลงทุกที่ครั้งล่าสุดเมื่อ $time กลับมา สิ่งที่เปิดอยู่ที่นั่นตอนนี้จะถูกปิด';
  }

  @override
  String get personaCopyBadge => 'Persona ใหม่';

  @override
  String get deletedPersonasTitle => 'Persona ที่ถูกลบ';

  @override
  String get deletedPersonasDescription =>
      'Persona ที่ถูกลบยังคงแสดงในข้อความเก่า แต่ไม่มีใครเลือกได้และไม่นับรวมในขีดจำกัดของคุณ การกู้คืนจะนำ Persona เดิมกลับมาพร้อมประวัติ';

  @override
  String get deletedPersonasShow => 'แสดง Persona ที่ถูกลบ';

  @override
  String get deletedPersonasLoadFailed => 'โหลด Persona ที่ถูกลบไม่สำเร็จ';

  @override
  String get deletedPersonasEmpty => 'ไม่มี Persona ที่ถูกลบ';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'ลบเมื่อ $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ใช้แล้ว $count ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'กู้คืน';

  @override
  String personaRestored(String name) {
    return '$name กลับมาแล้ว';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'กลับมาโดยไม่มี $items: ตอนนี้ Persona อื่นใช้อยู่';
  }

  @override
  String get personaRestoreFailed => 'กู้คืน Persona ไม่สำเร็จ';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'กู้คืน $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'สติกเกอร์จะคงขนาดเดิมไว้ สูงสุด 2048 พิกเซลต่อด้าน และต้องมีขนาดไม่เกิน $maxSize ภาพนิ่งที่ใหญ่กว่านั้นจะถูกย่อขนาดและบีบอัดโดยอัตโนมัติ สติกเกอร์เคลื่อนไหวและ SVG ต้องมีขนาดไม่เกินที่กำหนดอยู่แล้ว';
  }

  @override
  String get importedUserTag => 'นำเข้า';

  @override
  String get importedUserTooltip =>
      'บัญชีแทนของคนที่ไม่ได้อยู่ใน Tyne: ข้อความเหล่านี้นำเข้ามาจาก Discord';

  @override
  String importedDmBarrier(String name) {
    return '$name ไม่ได้อยู่ใน Tyne: บทสนทนานี้นำเข้ามาจาก Discord และข้อความใหม่จะไปไม่ถึง';
  }

  @override
  String get guildEmojiSortAndGroup => 'เรียงและจัดกลุ่ม';

  @override
  String get guildEmojiSortName => 'ชื่อ (A–Z)';

  @override
  String get guildEmojiSortRecent => 'เพิ่มล่าสุด';

  @override
  String get guildEmojiGroupSplit => 'แยกแบบไม่เคลื่อนไหวและเคลื่อนไหว';

  @override
  String get guildEmojiGroupTogether => 'ทั้งหมดในรายการเดียว';

  @override
  String guildEmojiAllSection(int count) {
    return 'อิโมจิ ($count)';
  }

  @override
  String get forwardAs => 'ส่งต่อในนาม';

  @override
  String forwardAsName(String name) {
    return 'ส่งต่อในนาม $name';
  }

  @override
  String get personaGroupNew => 'กลุ่มใหม่';

  @override
  String get personaGroupNameLabel => 'ชื่อกลุ่ม';

  @override
  String get personaGroupCreate => 'สร้างกลุ่ม';

  @override
  String get personaGroupRename => 'เปลี่ยนชื่อกลุ่ม';

  @override
  String get personaGroupDelete => 'ลบกลุ่ม';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'ลบกลุ่ม \"$name\" ใช่ไหม Persona ในกลุ่มจะยังอยู่';
  }

  @override
  String get personaGroupNone => 'ไม่อยู่ในกลุ่มใด';

  @override
  String get personaGroups => 'กลุ่ม';

  @override
  String get personaGroupAddTo => 'เพิ่มเข้ากลุ่ม';

  @override
  String get personaGroupNewEllipsis => 'กลุ่มใหม่…';

  @override
  String get personaGroupSelectMembers => 'เลือก Persona ในกลุ่มนี้';

  @override
  String get personaGroupsDone => 'เสร็จสิ้น';

  @override
  String personaGroupOptions(String name) {
    return 'ตัวเลือกสำหรับ $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'นำออกจาก “$name”';
  }

  @override
  String get personaGroupFailed => 'เปลี่ยนกลุ่มไม่ได้ ลองอีกครั้ง';

  @override
  String get personaMentionableByLabel => 'อนุญาตให้กล่าวถึงโดย';

  @override
  String get personaMentionableByEveryone => 'ทุกคน';

  @override
  String get personaMentionableBySelf => 'เฉพาะคุณ';

  @override
  String get personaMentionableByNobody => 'ไม่มีใคร';

  @override
  String get personaMentionableByEveryoneDescription =>
      'ทุกคนจะพบ Persona นี้เมื่อพิมพ์ @ หรือค้นหา';

  @override
  String get personaMentionableBySelfDescription =>
      'มีเพียงบัญชีของคุณที่พบเมื่อพิมพ์ @ หรือค้นหา';

  @override
  String get personaMentionableByNobodyDescription =>
      'ไม่แสดงในคำแนะนำ @ และตัวกรองการค้นหา รวมถึงของคุณด้วย Persona นี้ยังพูดได้ และโปรไฟล์เป็นไปตามการมองเห็น';

  @override
  String get personaMentionableByFollows =>
      'เป็นไปตามการมองเห็นจนกว่าคุณจะเลือก';

  @override
  String get personaMentionableByFollowVisibility => 'ตามการมองเห็น';

  @override
  String get personaBulkMentions => 'การกล่าวถึง';

  @override
  String get personaBulkMentionsEveryone => 'อนุญาตให้ทุกคนกล่าวถึง';

  @override
  String get personaBulkMentionsSelf => 'อนุญาตให้คุณกล่าวถึงเท่านั้น';

  @override
  String get personaBulkMentionsNobody => 'ไม่อนุญาตให้ใครกล่าวถึง';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ทุกคนกล่าวถึง Persona $count รายการได้แล้ว',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีเพียงคุณที่กล่าวถึง Persona $count รายการได้แล้ว',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ไม่มีใครกล่าวถึง Persona $count รายการได้แล้ว',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การกล่าวถึง Persona $count รายการเป็นไปตามการมองเห็นแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'ไม่มีใครเห็น Persona นี้ในคำแนะนำการกล่าวถึง';

  @override
  String get bookmarkRemoveConfirmDescription => 'ลบบุ๊กมาร์กนี้ใช่ไหม';

  @override
  String get chatAudioViewCover => 'ดูภาพปก';

  @override
  String get mediaViewerShowControls => 'แสดงตัวควบคุม';

  @override
  String get mediaViewerHideControls => 'ซ่อนตัวควบคุม';

  @override
  String get personaBlockButton => 'บล็อก';

  @override
  String get personaUnblockButton => 'เลิกบล็อก';

  @override
  String get personaBlockConfirmTitle => 'บล็อก Persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'บล็อก $personaName ไหม ข้อความของ Persona นี้จะถูกยุบไว้ เหมือนผู้ใช้ที่ถูกบล็อก Persona อื่นของ $ownerName จะไม่ได้รับผลกระทบ';
  }

  @override
  String get personaUnblockConfirmTitle => 'เลิกบล็อก Persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'เลิกบล็อก $personaName ไหม';
  }

  @override
  String get personaBlockFailed => 'บล็อก Persona ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get personaUnblockFailed => 'เลิกบล็อก Persona ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'เว้นวรรคหลังอีโมจิ';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'ปิดเพื่อวางอีโมจิติดกัน สำหรับภาพที่ประกอบจากอีโมจิหลายตัว';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'ระยะห่างอีโมจิ';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'นโยบายความเป็นส่วนตัวของแอป Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'คุณออฟไลน์อยู่ Tyne จะเชื่อมต่อใหม่เมื่อคุณกลับมาออนไลน์';

  @override
  String get matureContentAppLockedBodyTyne =>
      'เนื้อหา 18+ ปิดอยู่บน iPhone และ iPad หากต้องการดูคอมมูนิตี้และช่องที่ระบุว่าเป็น 18+ ที่นี่ ให้เปิด Tyne บนเว็บหรือบนเดสก์ท็อป ไปที่ \"ความเป็นส่วนตัว\" ในการตั้งค่า แล้วเปิด \"อนุญาตเนื้อหา 18+ บน iPhone และ iPad\"';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'หากต้องการเลือก \"แสดง\" ที่นี่ ให้เปิด Tyne บนเว็บหรือบนเดสก์ท็อป ไปที่ \"ความเป็นส่วนตัว\" ในการตั้งค่า แล้วเปิด \"อนุญาตเนื้อหา 18+ บน iPhone และ iPad\"';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'ดูเหมือนว่าคุณกำลังใช้ $processor การซ้อนการประมวลผลของ Tyne ลงไปอีกชั้นอาจทำให้เกิดเสียงปั๊มหรือเสียงผิดเพี้ยนได้ อินพุตโดยตรงจะส่งเสียงของคุณผ่านไปโดยไม่มีการเปลี่ยนแปลง';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'การส่งในเบื้องหลังถูกจำกัด อนุญาตให้ Tyne ทำงานในเบื้องหลังเพื่อให้การแจ้งเตือนมาถึงตรงเวลา';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'รายงานประกอบด้วยบันทึกข้อขัดข้อง ข้อผิดพลาด ข้อมูลประสิทธิภาพ ระยะเวลาของคำขอเครือข่าย และหน้าจอกับการแตะที่นำไปสู่ปัญหา ซึ่งเชื่อมโยงกับรหัสสุ่มของการติดตั้งนี้ รายงานจะไม่มีเนื้อหาข้อความเลย และจะส่งไปยังระบบติดตามข้อผิดพลาดของ Tyne เองเท่านั้น คุณปิดตัวเลือกนี้ได้ทุกเมื่อ';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'อินสแตนซ์นี้ล้าสมัยเกินไปสำหรับแอปนี้ โปรดขอให้ผู้ดูแล $domain อัปเดตอินสแตนซ์';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain ใช้เซิร์ฟเวอร์เวอร์ชันที่ใหม่กว่าที่แอปนี้รองรับ โปรดอัปเดตแอปแล้วลองอีกครั้ง';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain ไม่ได้ใช้การเชื่อมต่อที่ปลอดภัย (https) Tyne จะเชื่อมต่อผ่าน http เฉพาะกับอินสแตนซ์ในเครือข่ายภายในของคุณเท่านั้น';
  }

  @override
  String get assistantNeedsLoginTyne => 'เปิด Tyne และลงชื่อเข้าใช้ก่อน';

  @override
  String get assistantNotFoundTyne => 'Tyne ไม่พบรายการนั้น';

  @override
  String get assistantFailedTyne => 'Tyne ทำสิ่งนั้นไม่สำเร็จ';

  @override
  String get assistantOkOpenedTyne => 'กำลังเปิด Tyne';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne จะขอรหัส PIN ของคุณหลังจากอยู่ในเบื้องหลังครบตามระยะเวลาที่คุณเลือก การล็อกแอปมีผลกับทุกบัญชีในอุปกรณ์นี้';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne จะเปิดขึ้นโดยไม่ขอรหัส PIN ของคุณ';

  @override
  String get appLockUnlockTitleTyne => 'ปลดล็อก Tyne';

  @override
  String get appLockBiometricReasonTyne => 'ปลดล็อก Tyne';

  @override
  String get appLockRowDescriptionTyne => 'ต้องใช้รหัส PIN เพื่อเปิด Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'เปิดอยู่ ล็อกทันทีที่คุณออกจาก Tyne';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'ต้องใช้รหัส PIN หรือ $method เพื่อเปิด Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'ยังเข้าร่วมเวทีนี้จากการเชื่อมต่อนี้ไม่ได้ รีสตาร์ท Tyne แล้วลองอีกครั้ง';

  @override
  String messageA11yAccount(String name) {
    return 'บัญชี: $name';
  }

  @override
  String get personaRemoveTagPair => 'ลบคู่แท็ก';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne บันทึกรายการโปรดแต่ละรายการเป็นไฟล์ในโทรศัพท์เครื่องนี้ และอัปเดตสำเนาเมื่อคุณเพิ่มหรือนำรายการโปรดออก หากไฟล์ต้นฉบับของรายการโปรดไม่พร้อมใช้งานแล้ว คุณกู้คืนได้จากสำเนานี้';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne บันทึกรายการโปรดแต่ละรายการเป็นไฟล์ในโฟลเดอร์ที่คุณเลือก และอัปเดตโฟลเดอร์เมื่อคุณเพิ่มหรือนำรายการโปรดออก หากไฟล์ต้นฉบับของรายการโปรดไม่พร้อมใช้งานแล้ว คุณกู้คืนได้จากสำเนานี้';

  @override
  String get favoriteItemsImportNewerTyne =>
      'ไฟล์เก็บถาวรนี้สร้างโดย Tyne เวอร์ชันใหม่กว่า โปรดอัปเดตแอปแล้วลองอีกครั้ง';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'อ่านไฟล์นี้ไม่ได้ เลือกไฟล์เก็บถาวรรายการโปรดของ Tyne (.zip) หรือรายการลิงก์ (.txt)';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne บันทึกสำเนาลงในโทรศัพท์เครื่องนี้ไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne หาโฟลเดอร์ไม่พบ เชื่อมต่อไดรฟ์อีกครั้งหรือเลือกโฟลเดอร์อื่น';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne ไม่ได้รับอนุญาตให้เขียนลงโฟลเดอร์นี้ เลือกโฟลเดอร์อื่นหรือเปลี่ยนสิทธิ์ของโฟลเดอร์';

  @override
  String get backupCodesGenerateNew => 'สร้างรหัสใหม่';

  @override
  String get backupCodesGenerateNewDescription =>
      'รับรหัสสำรองชุดใหม่สำหรับกู้คืนบัญชี รหัสเดิมของคุณจะใช้ไม่ได้อีก';

  @override
  String get backupCodesRegenerateTitle => 'สร้างรหัสสำรองใหม่';

  @override
  String get backupCodesRegenerateDescription =>
      'การดำเนินการนี้จะทำให้รหัสสำรองที่คุณมีอยู่เป็นโมฆะและสร้างรหัสใหม่ขึ้นมา';

  @override
  String get discardChangesTitle => 'ทิ้งการเปลี่ยนแปลงที่ยังไม่ได้บันทึกไหม';

  @override
  String get discardChangesDescription =>
      'การเปลี่ยนแปลงของคุณยังไม่ได้บันทึก เมื่อทิ้งแล้วจะเรียกคืนไม่ได้';

  @override
  String get discardChangesKeepEditing => 'แก้ไขต่อ';

  @override
  String get discardChangesConfirm => 'ทิ้งการเปลี่ยนแปลง';

  @override
  String personaDraftRestored(String time) {
    return 'กู้คืนการเปลี่ยนแปลงที่ยังไม่ได้บันทึกแล้ว ($time)';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'กู้คืนการเปลี่ยนแปลงที่ยังไม่ได้บันทึกแล้ว ($time) ยกเว้นรูปภาพใหม่';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'ลงชื่อเข้าใช้หลายบัญชีไว้พร้อมกัน ทั้งบน Tyne และอินสแตนซ์อื่น พร้อมแถบบัญชี ตัวสลับบัญชี และกล่องข้อความเดียวสำหรับทุกบัญชี';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne กำลังเชื่อมต่อใหม่ ลองอีกครั้งเมื่อคุณกลับมาออนไลน์';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'การเชื่อมต่อหลุดไปชั่วครู่ Tyne กำลังพาคุณกลับเข้าไป';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne ไม่ตอบรับคำขอเข้าร่วมภายในเวลาที่กำหนด';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์เสียงได้';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'ช่องอาจเต็ม หรืออาจต้องใช้ Tyne เวอร์ชันที่ใหม่กว่า';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne กำลังยุ่งและเตรียม $filename ไม่สำเร็จ ลองอีกครั้งในอีกสักครู่';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'ส่ง $filename ไม่สำเร็จ Tyne จะลบข้อมูลที่ซ่อนอยู่ เช่น ตำแหน่งที่ตั้ง ออกจากรูปภาพและวิดีโอ แต่ทำกับไฟล์นี้ไม่ได้ ลองบันทึกสำเนาใหม่เป็น PNG หรือ JPEG';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'ส่ง $filename ไม่สำเร็จ Tyne จะลบข้อมูลที่ซ่อนอยู่ เช่น ตำแหน่งที่ตั้ง ออกจากรูปภาพและวิดีโอ แต่ทำกับไฟล์นี้ไม่ได้ ลองแปลงเป็นรูปแบบอื่น';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'เก็บอีโมจิและรูปโปรไฟล์ที่ไม่ได้ใช้ไว้เป็นเวลา';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'รวมถึงไอคอนคอมมูนิตี้';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 ปี';

  @override
  String get voiceMinimizeOwnPicture => 'ย่อภาพของฉัน';

  @override
  String get voiceShowOwnPicture => 'แสดงภาพของฉัน';
}
