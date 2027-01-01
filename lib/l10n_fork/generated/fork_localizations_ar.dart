// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class ForkLocalizationsAr extends ForkLocalizations {
  ForkLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get chatMessageChangePersona => 'تغيير الشخصية';

  @override
  String get chatAttachmentPanelVoice => 'صوتي';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'زر التبديل السريع';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'استبدال زر الرسالة الصوتية في حقل الإدخال بزر التبديل السريع للتنقل السهل';

  @override
  String get userSettingsCheckForUpdates => 'التحقق من وجود تحديثات';

  @override
  String get userSettingsCheckingForUpdates => 'جارٍ التحقق من وجود تحديثات…';

  @override
  String get userSettingsAppUpToDate => 'Tyne محدّث لأحدث إصدار';

  @override
  String get userSettingsUpdateAvailableTitle => 'تحديث متوفر';

  @override
  String get userSettingsUpdateDownloadAction => 'تنزيل وتثبيت';

  @override
  String get userSettingsUpdateInstallAction => 'تثبيت التحديث';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'جارٍ تنزيل التحديث ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed => 'فشل التحقق من التحديث أو تنزيله.';

  @override
  String get personaSelectTitle => 'اختيار الشخصية';

  @override
  String get personaSettingsHeader => 'إعدادات الشخصية';

  @override
  String get personaManageAction => 'إدارة';

  @override
  String get personaSearchPlaceholder => 'ابحث عن شخصيات، علامات، ضمائر...';

  @override
  String get personaModeManual => 'يدوي';

  @override
  String get personaModeLast => 'آخر استخدام';

  @override
  String get personaModeManualDescription =>
      'يرسل دائمًا بالشخصية المحددة حتى يتم تغييرها.';

  @override
  String get personaModeLastDescription =>
      'التبديل تلقائيًا إلى الشخصية المستخدمة في رسالتك الأخيرة.';

  @override
  String get personaRecentHeader => 'الشخصيات الأخيرة';

  @override
  String personaAllHeader(int count) {
    return 'كل الشخصيات ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'نتائج البحث ($count)';
  }

  @override
  String get personaRootAccountLabel => 'الحساب الأساسي (افتراضي)';

  @override
  String get personaEmptyState =>
      'لم يتم تكوين شخصيات بعد. أنشئ واحدة عبر إدارة الشخصيات.';

  @override
  String get personaEmptySearch => 'لم يتم العثور على شخصيات مطابقة.';

  @override
  String get personaEditTitle => 'تعديل الشخصية';

  @override
  String get personaCreateTitle => 'إنشاء شخصية';

  @override
  String get personaDisplayNameLabel => 'اسم العرض';

  @override
  String get personaPronounsLabel => 'الضمائر';

  @override
  String get personaPronounsHint => 'مثال: هو/هي';

  @override
  String get personaAliasesLabel => 'أسماء بديلة';

  @override
  String get personaAliasLabel => 'اسم بديل';

  @override
  String get personaAliasesHelp => 'أسماء أخرى للعثور على هذه الشخصية';

  @override
  String personaAddAlias(int count, int max) {
    return 'إضافة اسم بديل ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'إزالة الاسم البديل';

  @override
  String get personaBioHint => 'أخبر الآخرين عن هذه الشخصية...';

  @override
  String get personaUpdatedToast => 'تم تحديث الشخصية';

  @override
  String personaUpdateFailedToast(String error) {
    return 'فشل تحديث الشخصية: $error';
  }

  @override
  String get personaSectionTitle => 'الشخصيات';

  @override
  String get personaDisplayNameHint => 'اسم الشخصية';

  @override
  String personaSendingAsTag(String name) {
    return 'إرسال باسم $name (تمت المطابقة بواسطة العلامة)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'إرسال باسم $name (مثبّت)';
  }

  @override
  String personaSendingAs(String name) {
    return 'إرسال باسم $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'النشر باسم $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'إرسال باسم @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'لم تُرسَل: لم يكتمل تحميل شخصياتك بعد.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'لم تُرسَل: لم يكتمل تحميل شخصياتك بعد. هل تريد إرسالها باسم @$username بدلًا من ذلك؟';
  }

  @override
  String get personaSendAsAccountAction => 'إرسال على أي حال';

  @override
  String get personaMainAccount => 'الحساب الرئيسي';

  @override
  String get personaEditPersona => 'تعديل الشخصية';

  @override
  String get userSettingsNavPersonas => 'الشخصيات';

  @override
  String get personaSettingsDescription =>
      'تكوين وضع الشخصية النشطة، وعلامة العرض المخصصة، وإدارة الشخصيات الفردية.';

  @override
  String get personaDisplayTagSection => 'علامة العرض';

  @override
  String get personaDisplayTagDescription =>
      'ستظهر علامة العرض بجوار جميع أسماء الشخصيات في الرسائل. إذا لم يتم تعيين علامة عرض، فستظهر صورة ملف تعريف حسابك.';

  @override
  String get personaDisplayTagLabel => 'نص علامة العرض';

  @override
  String get personaDisplayTagHint => 'مثل: SYS';

  @override
  String get personaDisplayTagIconLabel => 'أيقونة علامة العرض';

  @override
  String get personaUploadTagIcon => 'تحميل أيقونة';

  @override
  String get personaChangeTagIcon => 'تغيير الأيقونة';

  @override
  String get personaRemoveTagIcon => 'إزالة الأيقونة';

  @override
  String get personaChatPreviewTitle => 'معاينة الدردشة';

  @override
  String get personaChatPreviewSampleMessage =>
      'مرحبًا! هذه معاينة لكيفية ظهور الرسائل مع علامة العرض والشخصية النشطة.';

  @override
  String get personaListTitle => 'الشخصيات المكونة';

  @override
  String get personaAddButton => 'إضافة شخصية';

  @override
  String get personaActiveBadge => 'نشط';

  @override
  String get personaMakeActive => 'تعيين كنشط';

  @override
  String get personaDeleteTitle => 'حذف الشخصية';

  @override
  String personaDeleteMessage(String name) {
    return 'هل أنت متأكد أنك تريد حذف \"$name\"؟ يمكنك استعادة الشخصيات المحذوفة لاحقًا من الإعدادات › الشخصيات، ضمن «الشخصيات المحذوفة».';
  }

  @override
  String get personaDeleteConfirm => 'حذف';

  @override
  String get personaDeletedToast => 'تم حذف الشخصية';

  @override
  String get personaCreatedToast => 'تم إنشاء الشخصية';

  @override
  String personaCreateFailedToast(String error) {
    return 'فشل إنشاء الشخصية: $error';
  }

  @override
  String get personaChangeAvatar => 'تغيير الصورة الرمزية';

  @override
  String get personaRemoveAvatar => 'إزالة الصورة الرمزية';

  @override
  String get personaUploadAvatar => 'تحميل الصورة الرمزية';

  @override
  String get personaTagsLabel => 'علامات الشخصية';

  @override
  String get personaAutoTagDisabledLabel => 'عدم مطابقة علامات هذه الشخصية';

  @override
  String get personaAutoTagDisabledDescription =>
      'كتابة إحدى هذه العلامات لن تبدّل إلى هذه الشخصية. تُرسَل العلامة كما كُتبت.';

  @override
  String get personaTagPrefixLabel => 'البادئة';

  @override
  String get personaTagSuffixLabel => 'اللاحقة';

  @override
  String get personaVisibilityLabel => 'الرؤية';

  @override
  String get personaVisibilityUnlisted => 'غير مدرج';

  @override
  String get personaVisibilityPublic => 'عام';

  @override
  String get personaVisibilityPrivate => 'خاص';

  @override
  String get personaNameRequired => 'يرجى إدخال اسم عرض الشخصية';

  @override
  String get personaNameTooLong => 'يجب أن يكون اسم عرض الشخصية 100 حرف أو أقل';

  @override
  String get personaTagPrefixTooLong =>
      'يجب أن تكون بادئة علامة الشخصية 32 حرفًا أو أقل';

  @override
  String get personaTagSuffixTooLong =>
      'يجب أن تكون لاحقة علامة الشخصية 32 حرفًا أو أقل';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'العلامة \'$tag\' مستخدمة بالفعل بواسطة \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'إدراج طابع زمني';

  @override
  String get chatAttachmentSendVoiceMessage => 'إرسال رسالة صوتية';

  @override
  String get timestampPickerTitle => 'إدراج طابع زمني';

  @override
  String get timestampPickerInsert => 'إدراج';

  @override
  String get timestampCopied => 'تم نسخ الطابع الزمني';

  @override
  String get timestampPickerTimeLabel => 'الوقت';

  @override
  String get timestampPickerDateLabel => 'التاريخ';

  @override
  String get timestampPickerTimeSectionLabel => 'الوقت';

  @override
  String get timestampPickerTimezoneLabel => 'المنطقة الزمنية';

  @override
  String get timestampPickerFormatPreviewLabel => 'معاينة التنسيق';

  @override
  String get timestampPickerNlpPlaceholder =>
      'مثال: غدًا في 3 مساءً، خلال ساعتين، الآن';

  @override
  String get timestampPickerSearchTimezones => 'البحث في المناطق الزمنية...';

  @override
  String get userProfileTimezoneSettingLabel => 'المنطقة الزمنية';

  @override
  String get userProfileTimezoneSettingDescription =>
      'تُستخدم لعرض وقتك المحلي في ملفك الشخصي.';

  @override
  String get userProfileTimezoneNone => 'بلا';

  @override
  String get chatReactAs => 'تفاعل باسم...';

  @override
  String get emojiCopy => 'نسخ الرمز التعبيري';

  @override
  String get emojiCopyLink => 'نسخ الرابط';

  @override
  String get emojiMarkFrequentlyUsed => 'وضع علامة «مستخدم كثيرًا»';

  @override
  String get emojiUnmarkFrequentlyUsed => 'إزالة علامة «مستخدم كثيرًا»';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'وضع علامة «مستخدم كثيرًا» لهذه الشخصية';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'إزالة علامة «مستخدم كثيرًا» لهذه الشخصية';

  @override
  String get personaSignatureEmojisLabel => 'الرموز التعبيرية المميزة';

  @override
  String get personaSignatureEmojisDescription =>
      'التفاعل برمز تعبيري مميز سيتفاعل دائمًا بهذه الشخصية، بغض النظر عن الشخصية النشطة.';

  @override
  String get personaAddSignatureEmoji => 'إضافة إيموجي';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'تمت إضافة هذا الرمز التعبيري بالفعل كرمز مميز';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'الرمز التعبيري المميز مستخدم بالفعل من قبل الشخصية \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'إزالة الرمز التعبيري المميز';

  @override
  String get signalBarLabel => 'شريط الإشارات';

  @override
  String get signalBarShow => 'إظهار شريط الإشارات';

  @override
  String get signalBarHide => 'إخفاء شريط الإشارات';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'لم يُفعّل أحد هذه الإشارة';

  @override
  String get signalBarReset => 'إعادة تعيين الإشارة للجميع';

  @override
  String signalBarTurnOff(String name) {
    return 'إيقاف $name';
  }

  @override
  String get signalBarDmTurnOn => 'تشغيل شريط الإشارات';

  @override
  String get signalBarDmTurnOff => 'إيقاف شريط الإشارات';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'استخدم $domain للمثيل الافتراضي، أو عنوان URL الدقيق لمثيل آخر.';
  }

  @override
  String get instanceResetToDefault => 'إعادة الضبط إلى المثيل الافتراضي';

  @override
  String get personaScopeTitle => 'الشخصية تنطبق على';

  @override
  String get personaScopeGlobal => 'في كل مكان';

  @override
  String get personaScopeGlobalDescription => 'شخصية واحدة لكل القنوات.';

  @override
  String get personaScopeChannel => 'في كل قناة';

  @override
  String get personaScopeChannelDescription =>
      'كل قناة تحتفظ بشخصيتها الخاصة. القنوات الجديدة تبدأ بحسابك.';

  @override
  String get personaActiveForChannel => 'الشخصية النشطة لهذه القناة';

  @override
  String get personaPickerChannelOnly => 'لهذه القناة فقط';

  @override
  String get personaProfilePrivate => 'الملف الشخصي لهذه الشخصية خاص.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'ملف الصورة كبير جدًا. يرجى اختيار ملف أصغر من $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'ابحث في KLIPY';

  @override
  String get appUpdateDownloadFailed => 'تعذّر تنزيل التحديث';

  @override
  String get appUpdateInstallFailed => 'تعذّر تثبيت التحديث';

  @override
  String get personaChangeMessageFailed => 'تعذّر تغيير شخصية الرسالة';

  @override
  String get personaActiveCleared => 'تمت إزالة الشخصية النشطة';

  @override
  String get klipyPoweredBy => 'بدعم من KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'زوج العلامات \'$pattern\' مكرر في هذه الشخصية';
  }

  @override
  String personaAddTagPair(int count) {
    return 'إضافة زوج علامات ($count/5)';
  }

  @override
  String get personaTagExampleText => 'نص';

  @override
  String get personaPreviewNameFallback => 'مستخدم';

  @override
  String get crashReportingConsentSubtitle =>
      'أُغلق Tyne بشكل غير متوقع. تساعدنا مشاركة بيانات الأعطال والأخطاء المجهولة على إصلاح المشكلات بشكل أسرع.';

  @override
  String get crashReportingSectionDescription =>
      'ساعد في إصلاح أخطاء Tyne بمشاركة بيانات الأعطال والأداء. هذا الخيار معطّل افتراضيًا.';

  @override
  String get crashReportingDescription =>
      'تُرسَل التقارير إلى متتبّع الأخطاء الخاص بـ Tyne، حتى عند تسجيل الدخول إلى خادم آخر. ولا تتضمن أسماء الخوادم أو المعرّفات أو محتوى الرسائل.';

  @override
  String get instanceStatusSignalLink =>
      'انضم إلى دردشتنا على Signal لمتابعة آخر الأخبار';

  @override
  String get instanceOutageBody => 'جارٍ محاولة إعادة الاتصال…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain قيد الصيانة. سيعيد Tyne الاتصال تلقائيًا فور عودته.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'تعذر تنفيذ /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'هناك مشكلة في نصه البرمجي.';

  @override
  String guildCommandOneLine(String name) {
    return 'يجب أن يتسع ما تكتبه بعد /$name في سطر واحد.';
  }

  @override
  String get permissionCreateCommands => 'إنشاء أوامر';

  @override
  String get permissionManageCommands => 'إدارة الأوامر';

  @override
  String get permissionUseExternalCommands => 'استخدام الأوامر الخارجية';

  @override
  String get permissionCreateCommandsDescription =>
      'إنشاء أوامر لهذا المجتمع وتعديل أوامرك أو حذفها.';

  @override
  String get permissionManageCommandsDescription =>
      'تعديل أوامر أي شخص في هذا المجتمع أو حذفها.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'استخدام أوامر من مجتمعات أخرى.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'استخدام أوامر من مجتمعات أخرى في هذه القناة.';

  @override
  String get guildSettingsCategoryMessageTools => 'أدوات الرسائل';

  @override
  String get guildSettingsCommands => 'الأوامر';

  @override
  String get guildCommandsLoadFailed => 'تعذر تحميل الأوامر.';

  @override
  String get guildCommandsSubtitle => 'رسائل يمكن للأعضاء نشرها بكتابة /name.';

  @override
  String get guildCommandsSlots => 'خانات الأوامر';

  @override
  String get guildCommandsNew => 'أمر جديد';

  @override
  String get guildCommandsSearch => 'البحث عن الأوامر';

  @override
  String get guildCommandsEmptyTitle => 'لا توجد أوامر';

  @override
  String get guildCommandsEmptyBody => 'لا توجد أوامر في هذا المجتمع بعد.';

  @override
  String get guildCommandsSaved => 'تم حفظ الأوامر';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'تعذر حفظ /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'تعديل /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'حذف /$name؟';
  }

  @override
  String get guildCommandDeleteBody =>
      'لا يمكن التراجع عن هذا. ستظل الرسائل التي صُنعت به تُظهر الأمر الذي صنعها.';

  @override
  String get guildCommandDelete => 'حذف';

  @override
  String get guildCommandDeleteCommand => 'حذف الأمر';

  @override
  String get guildCommandSectionCommand => 'الأمر';

  @override
  String get guildCommandName => 'الاسم';

  @override
  String get guildCommandNameInvalid =>
      'استخدم أحرفًا صغيرة وأرقامًا و- و_، بحد أقصى 32 حرفًا.';

  @override
  String get guildCommandNameTaken =>
      'هناك أمر آخر أو أمر مدمج يحمل هذا الاسم بالفعل.';

  @override
  String get guildCommandDescription => 'الوصف';

  @override
  String get guildCommandSectionInput => 'الإدخال';

  @override
  String get guildCommandInputNone => 'لا شيء';

  @override
  String get guildCommandInputOptional => 'اختياري';

  @override
  String get guildCommandInputRequired => 'مطلوب';

  @override
  String get guildCommandHint => 'تلميح';

  @override
  String get guildCommandMessage => 'رسالة';

  @override
  String get guildCommandInsert => 'إدراج:';

  @override
  String get guildCommandInsertPerson => 'من يستخدمه';

  @override
  String get guildCommandInsertInput => 'ما يكتبونه';

  @override
  String get guildCommandPreview => 'معاينة';

  @override
  String get guildCommandSampleInput => 'إدخال تجريبي';

  @override
  String guildCommandMadeWith(String name) {
    return 'صُنعت باستخدام /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'أفرغ مربع الرسالة لاستخدام /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'لن يؤدي هذا إلى نشر أي شيء، لذا سيفشل الأمر.';

  @override
  String get guildCommandUseScriptEditor => 'استخدام محرر النصوص البرمجية';

  @override
  String get guildCommandUseBasicEditor => 'استخدام المحرر الأساسي';

  @override
  String get guildCommandScript => 'النص البرمجي';

  @override
  String get guildCommandRunAgain => 'تنفيذ مرة أخرى';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'لا توجد علامة باسم $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'لا يوجد فلتر باسم $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return 'لم يُغلق $name أبدًا.';
  }

  @override
  String get guildCommandIssueTooLong => 'النص البرمجي طويل جدًا.';

  @override
  String get guildCommandIssueTooLarge =>
      'ينتج النص البرمجي نصًا أكثر من المسموح به.';

  @override
  String get guildCommandIssueTooSlow =>
      'استغرق تنفيذ النص البرمجي وقتًا طويلًا جدًا.';

  @override
  String get guildCommandIssueInvalid => 'تعذرت قراءة هذا الجزء.';

  @override
  String get guildCommandIssueFailed => 'توقف هذا الجزء بسبب خطأ.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'السطر $line، العمود $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'مرجع النص البرمجي';

  @override
  String get guildCommandReferencePerson => 'من يستخدمه، كإشارة';

  @override
  String get guildCommandReferencePersonName => 'اسم من يستخدمه';

  @override
  String get guildCommandReferenceTarget => 'أول شخص يشيرون إليه، إن وُجد';

  @override
  String get guildCommandReferenceTargetName => 'اسم ذلك الشخص';

  @override
  String get guildCommandReferenceChannel => 'القناة، كإشارة';

  @override
  String get guildCommandReferenceCommunity => 'اسم هذا المجتمع';

  @override
  String get guildCommandExampleRandom => 'اختيار خيار واحد عشوائيًا';

  @override
  String get guildCommandExampleDepends => 'تغيير الرسالة حسب ما كتبوه';

  @override
  String get guildCommandExampleOneWord => 'اختيار كلمة واحدة عشوائيًا';

  @override
  String get guildCommandExampleWordForNumber => 'اختيار الكلمة المناسبة للعدد';

  @override
  String get guildCommandExampleOrdinal => 'كتابة الرقم بالشكل 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'الدليل الكامل للنصوص البرمجية';

  @override
  String get guildCommandCounters => 'العدّادات';

  @override
  String get guildCommandCounterAdd => 'إضافة عدّاد';

  @override
  String get guildCommandCounterSeparately => 'احسب بشكل منفصل لكل:';

  @override
  String get guildCommandCounterPersonMentioned => 'الشخص المذكور';

  @override
  String get guildCommandCounterChannel => 'القناة';

  @override
  String get guildCommandCounterPersonas => 'احتساب الشخصيات بشكل منفصل';

  @override
  String get guildCommandCounterRemove => 'إزالة العدّاد';

  @override
  String get guildCommandCounterReset => 'إعادة تعيين العدد';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'هل تريد إعادة تعيين أعداد $name؟ لا يمكن التراجع عن هذا.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'استخدم أحرفًا إنجليزية صغيرة وأرقامًا و_، مع البدء بحرف، واختر اسمًا لا تستخدمه النصوص البرمجية.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'استخدمه في نص برمجي بالشكل $variable. يضيف كل تشغيل واحدًا أولًا، لذا يقرأ التشغيل الأول 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'تنبيه لكل رسالة';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'عند الإيقاف، تنبّهك المحادثة النشطة مرة واحدة، ثم تتحدّث بهدوء حتى تقرأها أو تتجاهلها.';

  @override
  String personaGalleryTitle(int count) {
    return 'الشخصيات ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'ابحث في شخصيات $name';
  }

  @override
  String get personaGallerySearchOwn => 'ابحث في شخصياتك';

  @override
  String get personaGallerySortBy => 'ترتيب حسب';

  @override
  String get personaGallerySortName => 'الاسم (أ–ي)';

  @override
  String get personaGallerySortMostUsed => 'الأكثر استخدامًا';

  @override
  String get personaGallerySortRecentlyUsed => 'المستخدمة مؤخرًا';

  @override
  String get personaGalleryViewGallery => 'معرض';

  @override
  String get personaGalleryViewList => 'قائمة';

  @override
  String get personaGalleryViewAvatars => 'الصور الرمزية';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتان',
      one: 'شخصية واحدة',
      zero: 'لا شخصيات',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown من $total شخصية';
  }

  @override
  String get personaGalleryNoMatch => 'لا توجد شخصيات تطابق بحثك.';

  @override
  String get personaGalleryLoadFailed => 'تعذّر تحميل الشخصيات.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية عامة',
      many: '$count شخصية عامة',
      few: '$count شخصيات عامة',
      two: 'شخصيتين عامتين',
      one: 'شخصية عامة واحدة',
      zero: 'لا شخصيات عامة',
    );
    return 'يرى الآخرون $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'إظهار غير المدرجة والخاصة';

  @override
  String get personaGalleryManage => 'إدارة الشخصيات';

  @override
  String get personaGalleryNonePublic =>
      'لا توجد أي شخصية عامة من شخصياتك بعد. يرى الآخرون الشخصية هنا بعد أن تضبط ظهورها على «عام».';

  @override
  String get personaGalleryNoBio => 'لا توجد نبذة بعد.';

  @override
  String personaGalleryCreated(String date) {
    return 'أُنشئت في $date';
  }

  @override
  String get personaBulkSelect => 'تحديد';

  @override
  String get personaBulkSelectAll => 'تحديد الكل';

  @override
  String personaBulkSelectedCount(int count) {
    return 'تم تحديد $count';
  }

  @override
  String get personaFilterAll => 'الكل';

  @override
  String get personaBulkMakePublic => 'اجعلها عامة';

  @override
  String get personaBulkMakeUnlisted => 'اجعلها غير مدرجة';

  @override
  String get personaBulkMakePrivate => 'اجعلها خاصة';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتين',
      one: 'شخصية واحدة',
      zero: 'لا شخصيات',
    );
    return 'جعل $_temp0 عامة؟';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتين',
      one: 'شخصية واحدة',
      zero: 'لا شخصيات',
    );
    return 'جعل $_temp0 خاصة؟';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتين',
      one: 'شخصية واحدة',
      zero: 'لا شخصيات',
    );
    return 'حذف $_temp0؟';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'سيراها الآخرون في قائمة شخصياتك ويمكنهم فتح ملفاتها الشخصية. يمكنك تغيير ذلك في أي وقت.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'ستُخفى ملفاتها الشخصية عن الآخرين. ستظل أسماؤها وصورها الرمزية تظهر على رسائلها وتفاعلاتها.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'يمكنك استعادة الشخصيات المحذوفة لاحقًا من الإعدادات › الشخصيات، ضمن «الشخصيات المحذوفة».';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أصبحت $count شخصية عامة',
      many: 'أصبحت $count شخصية عامة',
      few: 'أصبحت $count شخصيات عامة',
      two: 'أصبحت شخصيتان عامتين',
      one: 'أصبحت شخصية واحدة عامة',
      zero: 'لا شخصيات عامة الآن',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أصبحت $count شخصية غير مدرجة',
      many: 'أصبحت $count شخصية غير مدرجة',
      few: 'أصبحت $count شخصيات غير مدرجة',
      two: 'أصبحت شخصيتان غير مدرجتين',
      one: 'أصبحت شخصية واحدة غير مدرجة',
      zero: 'لا شخصيات غير مدرجة الآن',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أصبحت $count شخصية خاصة',
      many: 'أصبحت $count شخصية خاصة',
      few: 'أصبحت $count شخصيات خاصة',
      two: 'أصبحت شخصيتان خاصتين',
      one: 'أصبحت شخصية واحدة خاصة',
      zero: 'لا شخصيات خاصة الآن',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حُذفت $count شخصية',
      many: 'حُذفت $count شخصية',
      few: 'حُذفت $count شخصيات',
      two: 'حُذفت شخصيتان',
      one: 'حُذفت شخصية واحدة',
      zero: 'لم تُحذف أي شخصية',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'تعذّر تغيير الشخصيات. حاول مرة أخرى.';

  @override
  String get personaFilterEmpty => 'لا توجد شخصيات هنا.';

  @override
  String get personaGalleryChooseFeatured => 'اختر الشخصيات التي تريد إبرازها';

  @override
  String get personaUndo => 'تراجع';

  @override
  String get personaReactionsTitle => 'تفاعلاتك';

  @override
  String get personaReactionsEveryoneElse => 'الآخرون';

  @override
  String get personaReactionsCurrent => 'الحالي';

  @override
  String get personaReactionsAccount => 'الحساب';

  @override
  String get personaReactionsSomeoneElse => 'تفاعل باسم شخص آخر...';

  @override
  String get personaReactionsDone => 'تم';

  @override
  String get personaSettingsReactionsHeader => 'التفاعلات';

  @override
  String get personaSettingsMultiReactions =>
      'التفاعل بعدة شخصيات في الوقت نفسه';

  @override
  String get personaDuplicateButton => 'تكرار الشخصية';

  @override
  String personaCopyOf(String name) {
    return 'نسخة من $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
      zero: 'لا محادثات',
    );
    return 'إشاراتك في كل مكان · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محادثة',
      many: '$count محادثة',
      few: '$count محادثات',
      two: 'محادثتان',
      one: 'محادثة واحدة',
      zero: 'لا محادثات',
    );
    return 'تعيين في كل مكان ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'تعيين $label في كل مكان';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'إيقاف الكل';

  @override
  String get signalsEverywhereRestore => 'استعادة…';

  @override
  String get signalsEverywhereNone =>
      'لا توجد أي إشارة من إشاراتك مفعّلة في أي مكان.';

  @override
  String get signalsRestoreTitle => 'استعادة إشاراتك؟';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'يعيد ما كان مفعّلًا لديك قبل تعيين $label في كل مكان في $time. سيتوقف ما هو مفعّل لديك هناك الآن.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'يعيد ما كان مفعّلًا لديك قبل أن توقف الكل في $time. سيتوقف ما هو مفعّل لديك هناك الآن.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'يعيد ما كان مفعّلًا لديك قبل آخر استعادة في $time. سيتوقف ما هو مفعّل لديك هناك الآن.';
  }

  @override
  String get signalsRestoreNow => 'الآن';

  @override
  String get signalsRestoreAfter => 'بعد';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'لم تُشمل لأنك لم تعد تستطيع الكتابة فيها: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'استعادة';

  @override
  String get signalsRestoreUnavailable =>
      'تعذّر تحميل ما ستغيّره الاستعادة. حاول مرة أخرى.';

  @override
  String get signalsRestoreNothing => 'لا يوجد ما يمكن استعادته.';

  @override
  String get signalsProfileMenu => 'الإشارات';

  @override
  String get signalsEverywhereTurnOffChat => 'إيقاف الإشارات';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'يعيد ما كان مفعّلًا لديك قبل آخر تغيير أجريته في كل مكان في $time. سيتوقف ما هو مفعّل لديك هناك الآن.';
  }

  @override
  String get personaCopyBadge => 'شخصية جديدة';

  @override
  String get deletedPersonasTitle => 'الشخصيات المحذوفة';

  @override
  String get deletedPersonasDescription =>
      'تظل الشخصيات المحذوفة ظاهرة على رسائلها القديمة، لكن لا يمكن لأحد اختيارها ولا تُحتسب ضمن حدّك. استعادة إحداها تعيد الشخصية نفسها، مع سجلها.';

  @override
  String get deletedPersonasShow => 'عرض الشخصيات المحذوفة';

  @override
  String get deletedPersonasLoadFailed => 'تعذّر تحميل الشخصيات المحذوفة.';

  @override
  String get deletedPersonasEmpty => 'لا توجد شخصيات محذوفة.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'حُذفت في $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استُخدمت $count مرة',
      many: 'استُخدمت $count مرة',
      few: 'استُخدمت $count مرات',
      two: 'استُخدمت مرتين',
      one: 'استُخدمت مرة واحدة',
      zero: 'لم تُستخدم بعد',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'استعادة';

  @override
  String personaRestored(String name) {
    return 'عادت $name.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'عادت بدون $items: أصبحت الآن لدى شخصية أخرى.';
  }

  @override
  String get personaRestoreFailed => 'تعذّرت استعادة الشخصية.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'استعادة $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'تحتفظ الملصقات بحجمها الأصلي، حتى 2048 بكسل لكل جانب، ويجب أن يكون حجمها أقل من $maxSize. تُصغَّر الصور الثابتة الأكبر وتُضغط تلقائيًا. أما الملصقات المتحركة وملفات SVG فيجب أن تكون ضمن الحد مسبقًا.';
  }

  @override
  String get importedUserTag => 'مستورد';

  @override
  String get importedUserTooltip =>
      'حساب بديل لشخص غير موجود على Tyne: استُوردت هذه الرسائل من Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name ليس على Tyne: استُوردت هذه المحادثة من Discord، ولن تصله الرسائل الجديدة.';
  }

  @override
  String get guildEmojiSortAndGroup => 'الفرز والتجميع';

  @override
  String get guildEmojiSortName => 'الاسم (أ–ي)';

  @override
  String get guildEmojiSortRecent => 'المضافة حديثًا';

  @override
  String get guildEmojiGroupSplit => 'غير المتحركة والمتحركة منفصلة';

  @override
  String get guildEmojiGroupTogether => 'الكل في قائمة واحدة';

  @override
  String guildEmojiAllSection(int count) {
    return 'الرموز التعبيرية ($count)';
  }

  @override
  String get forwardAs => 'إعادة التوجيه باسم';

  @override
  String forwardAsName(String name) {
    return 'إعادة التوجيه باسم $name';
  }

  @override
  String get personaGroupNew => 'مجموعة جديدة';

  @override
  String get personaGroupNameLabel => 'اسم المجموعة';

  @override
  String get personaGroupCreate => 'إنشاء المجموعة';

  @override
  String get personaGroupRename => 'إعادة تسمية المجموعة';

  @override
  String get personaGroupDelete => 'حذف المجموعة';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'هل تريد حذف المجموعة «$name»؟ ستبقى الشخصيات التي فيها.';
  }

  @override
  String get personaGroupNone => 'ليست في مجموعة';

  @override
  String get personaGroups => 'المجموعات';

  @override
  String get personaGroupAddTo => 'إضافة إلى مجموعة';

  @override
  String get personaGroupNewEllipsis => 'مجموعة جديدة…';

  @override
  String get personaGroupSelectMembers => 'تحديد الشخصيات التي فيها';

  @override
  String get personaGroupsDone => 'تم';

  @override
  String personaGroupOptions(String name) {
    return 'خيارات $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'إزالة من “$name”';
  }

  @override
  String get personaGroupFailed => 'تعذّر تغيير المجموعات. حاول مرة أخرى.';

  @override
  String get personaMentionableByLabel => 'من يمكنه الإشارة';

  @override
  String get personaMentionableByEveryone => 'الجميع';

  @override
  String get personaMentionableBySelf => 'أنت فقط';

  @override
  String get personaMentionableByNobody => 'لا أحد';

  @override
  String get personaMentionableByEveryoneDescription =>
      'يمكن لأي شخص العثور على هذه الشخصية عند كتابة @ أو البحث.';

  @override
  String get personaMentionableBySelfDescription =>
      'حسابك وحده يجدها عند كتابة @ أو البحث.';

  @override
  String get personaMentionableByNobodyDescription =>
      'لا تظهر في اقتراحات @ ولا في عوامل تصفية البحث، حتى لديك. ما زال بإمكانها التحدث، وملفها الشخصي يتبع الظهور.';

  @override
  String get personaMentionableByFollows => 'تتبع الظهور حتى تختار.';

  @override
  String get personaMentionableByFollowVisibility => 'اتباع الظهور';

  @override
  String get personaBulkMentions => 'الإشارات';

  @override
  String get personaBulkMentionsEveryone => 'السماح بالإشارة من الجميع';

  @override
  String get personaBulkMentionsSelf => 'السماح بالإشارة منك فقط';

  @override
  String get personaBulkMentionsNobody => 'منع الإشارة من الجميع';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتين',
      one: 'شخصية واحدة',
      zero: '$count شخصية',
    );
    return 'أصبحت الإشارة إلى $_temp0 متاحة للجميع';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتين',
      one: 'شخصية واحدة',
      zero: '$count شخصية',
    );
    return 'أصبحت الإشارة إلى $_temp0 متاحة لك فقط';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتين',
      one: 'شخصية واحدة',
      zero: '$count شخصية',
    );
    return 'أصبحت الإشارة إلى $_temp0 ممنوعة على الجميع';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصية',
      many: '$count شخصية',
      few: '$count شخصيات',
      two: 'شخصيتين',
      one: 'شخصية واحدة',
      zero: '$count شخصية',
    );
    return 'أصبحت الإشارة إلى $_temp0 تتبع الظهور';
  }

  @override
  String get personaNotMentionable =>
      'لا تظهر هذه الشخصية لأحد في اقتراحات الإشارة';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'هل تريد إزالة هذه الإشارة المرجعية؟';

  @override
  String get chatAudioViewCover => 'عرض الغلاف';

  @override
  String get mediaViewerShowControls => 'إظهار عناصر التحكم';

  @override
  String get mediaViewerHideControls => 'إخفاء عناصر التحكم';

  @override
  String get personaBlockButton => 'حظر';

  @override
  String get personaUnblockButton => 'إلغاء الحظر';

  @override
  String get personaBlockConfirmTitle => 'حظر الشخصية';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'هل تريد حظر $personaName؟ ستُطوى رسائلها كما تُطوى رسائل المستخدم المحظور. لن تتأثر شخصيات $ownerName الأخرى.';
  }

  @override
  String get personaUnblockConfirmTitle => 'إلغاء حظر الشخصية';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'هل تريد إلغاء حظر $personaName؟';
  }

  @override
  String get personaBlockFailed => 'تعذّر حظر الشخصية. حاول مرة أخرى.';

  @override
  String get personaUnblockFailed => 'تعذّر إلغاء حظر الشخصية. حاول مرة أخرى.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'إضافة مسافة بعد الرمز التعبيري';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'أوقف هذا الخيار لوضع الرموز التعبيرية متلاصقة، للصور المكوّنة من عدة رموز تعبيرية.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'تباعد الرموز التعبيرية';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'سياسة خصوصية تطبيق Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'أنت غير متصل بالإنترنت. سيعيد Tyne الاتصال عند عودتك إلى الإنترنت.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'محتوى 18+ معطّل على iPhone وiPad. لعرض المجتمعات والقنوات المصنّفة 18+ هنا، افتح Tyne على الويب أو على سطح المكتب، وانتقل إلى «الخصوصية» في إعداداتك وفعّل «السماح بمحتوى 18+ على iPhone وiPad».';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'لاختيار «إظهار» هنا، افتح Tyne على الويب أو على سطح المكتب، وانتقل إلى «الخصوصية» في إعداداتك وفعّل «السماح بمحتوى 18+ على iPhone وiPad».';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'يبدو أنك تستخدم $processor. قد تؤدي إضافة معالجة Tyne فوقه إلى تذبذب مستوى الصوت أو تشويهه. يمرّر الإدخال المباشر صوتك كما هو دون أي تعديل.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'التوصيل في الخلفية مقيّد. اسمح لـ Tyne بالعمل في الخلفية لتصل الإشعارات في وقتها';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'تتضمن التقارير سجلات الأعطال والأخطاء وبيانات الأداء وأوقات طلبات الشبكة والشاشات والنقرات التي سبقت المشكلة، مرتبطةً بمعرّف عشوائي لهذا التثبيت. لا تتضمن أبدًا محتوى الرسائل، ولا تُرسل إلا إلى أداة تتبع الأخطاء الخاصة بـ Tyne. يمكنك إيقاف هذا في أي وقت.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'هذا المثيل قديم بالنسبة لهذا التطبيق. اطلب من المسؤول عن $domain تحديثه.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return 'يعمل $domain بإصدار خادم أحدث مما يدعمه هذا التطبيق. حدّث التطبيق، ثم حاول مرة أخرى.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return 'لا يستخدم $domain اتصالاً آمنًا (https). يتصل Tyne عبر http فقط بالمثيلات الموجودة على شبكتك المحلية.';
  }

  @override
  String get assistantNeedsLoginTyne => 'افتح Tyne وسجّل الدخول أولاً.';

  @override
  String get assistantNotFoundTyne => 'لم يتمكن Tyne من العثور على ذلك.';

  @override
  String get assistantFailedTyne => 'تعذر على Tyne إكمال ذلك.';

  @override
  String get assistantOkOpenedTyne => 'جارٍ فتح Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'يطلب Tyne رمز PIN بعد بقائه في الخلفية للمدة التي تختارها. ينطبق قفل التطبيق على جميع الحسابات على هذا الجهاز.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'سيفتح Tyne دون أن يطلب منك رمز PIN.';

  @override
  String get appLockUnlockTitleTyne => 'فتح قفل Tyne';

  @override
  String get appLockBiometricReasonTyne => 'فتح قفل Tyne';

  @override
  String get appLockRowDescriptionTyne => 'طلب رمز PIN لفتح Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'مفعّل. يُقفل فور مغادرتك Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'طلب رمز PIN أو $method لفتح Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'لا يمكن الانضمام إلى قناة المسرح هذه من هذا الاتصال بعد. أعد تشغيل Tyne وحاول مرة أخرى.';

  @override
  String messageA11yAccount(String name) {
    return 'الحساب: $name';
  }

  @override
  String get personaRemoveTagPair => 'إزالة زوج العلامات';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'يحفظ Tyne كل مفضلة كملف على هذا الهاتف، ويحدّث النسخ عندما تضيف مفضلات أو تزيلها. إذا لم يعد الملف الأصلي لمفضلة متاحًا، يمكنك استعادته من هذه النسخة.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'يحفظ Tyne كل مفضلة كملف في مجلد تختاره، ويحدّث المجلد عندما تضيف مفضلات أو تزيلها. إذا لم يعد الملف الأصلي لمفضلة متاحًا، يمكنك استعادته من هذه النسخة.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'أُنشئ هذا الأرشيف بإصدار أحدث من Tyne. حدّث التطبيق وحاول مرة أخرى.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'تتعذّر قراءة هذا الملف. اختر أرشيف مفضلة من Tyne (.zip) أو قائمة روابط (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'تعذّر على Tyne حفظ النسخ على هذا الهاتف. حاول مرة أخرى.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'لا يستطيع Tyne العثور على المجلد. أعد توصيل القرص أو اختر مجلدًا آخر.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'لا يملك Tyne إذنًا بالكتابة في هذا المجلد. اختر مجلدًا آخر أو غيّر أذوناته.';

  @override
  String get backupCodesGenerateNew => 'إنشاء رموز جديدة';

  @override
  String get backupCodesGenerateNewDescription =>
      'احصل على مجموعة جديدة من الرموز الاحتياطية لاستعادة الحساب. ستتوقف رموزك القديمة عن العمل.';

  @override
  String get backupCodesRegenerateTitle => 'إنشاء رموز احتياطية جديدة';

  @override
  String get backupCodesRegenerateDescription =>
      'سيؤدي هذا إلى إبطال رموزك الاحتياطية الحالية وإنشاء رموز جديدة.';

  @override
  String get discardChangesTitle => 'تجاهل التغييرات غير المحفوظة؟';

  @override
  String get discardChangesDescription =>
      'لم تُحفظ تغييراتك. بعد تجاهلها لا يمكن استعادتها.';

  @override
  String get discardChangesKeepEditing => 'متابعة التعديل';

  @override
  String get discardChangesConfirm => 'تجاهل التغييرات';

  @override
  String personaDraftRestored(String time) {
    return 'تمت استعادة التغييرات غير المحفوظة ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'تمت استعادة التغييرات غير المحفوظة ($time)، دون الصور الجديدة.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'احتفظ بتسجيل الدخول إلى عدة حسابات في الوقت نفسه، على Tyne وعلى مثيلات أخرى، مع شريط للحسابات ومبدّل للحسابات وصندوق وارد واحد لها جميعًا.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'يعيد Tyne الاتصال الآن. حاول مرة أخرى عند عودتك إلى الإنترنت.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'انقطع الاتصال للحظة. يعيدك Tyne إلى المكالمة الآن.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'لم يستجب Tyne لطلب الانضمام في الوقت المناسب.';

  @override
  String get voicePanelReasonTransportTyne =>
      'تعذّر على Tyne الوصول إلى خادم الصوت.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'قد تكون القناة ممتلئة، أو قد تتطلب إصدارًا أحدث من Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne مشغول ولم يتمكن من تجهيز $filename. حاول مرة أخرى بعد قليل.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'تعذّر إرسال $filename. يزيل Tyne التفاصيل المخفية، مثل الموقع، من الصور ومقاطع الفيديو، ولم يتمكن من ذلك مع هذا الملف. جرّب حفظ نسخة جديدة بتنسيق PNG أو JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'تعذّر إرسال $filename. يزيل Tyne التفاصيل المخفية، مثل الموقع، من الصور ومقاطع الفيديو، ولم يتمكن من ذلك مع هذا الملف. جرّب تحويله إلى تنسيق آخر.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'الاحتفاظ بالرموز التعبيرية والصور الرمزية غير المستخدمة لمدة';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'يشمل أيقونات المجتمعات.';

  @override
  String get advancedSettingKeepSmallImagesYear => 'سنة واحدة';

  @override
  String get voiceMinimizeOwnPicture => 'تصغير صورتي';

  @override
  String get voiceShowOwnPicture => 'إظهار صورتي';
}
