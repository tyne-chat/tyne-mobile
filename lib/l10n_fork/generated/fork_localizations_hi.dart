// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class ForkLocalizationsHi extends ForkLocalizations {
  ForkLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get chatMessageChangePersona => 'परसोना बदलें';

  @override
  String get chatAttachmentPanelVoice => 'वॉइस';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'क्विक स्विचर बटन';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'तेज़ नेविगेशन के लिए इनपुट बॉक्स में वॉइस मैसेज बटन को क्विक स्विचर बटन से बदलें';

  @override
  String get userSettingsCheckForUpdates => 'अपडेट देखें';

  @override
  String get userSettingsCheckingForUpdates => 'अपडेट की जाँच की जा रही है…';

  @override
  String get userSettingsAppUpToDate => 'Tyne अप-टू-डेट है';

  @override
  String get userSettingsUpdateAvailableTitle => 'अपडेट उपलब्ध है';

  @override
  String get userSettingsUpdateDownloadAction => 'डाउनलोड और इंस्टॉल करें';

  @override
  String get userSettingsUpdateInstallAction => 'अपडेट इंस्टॉल करें';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'अपडेट डाउनलोड हो रहा है ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'अपडेट की जाँच करने या डाउनलोड करने में विफल।';

  @override
  String get personaSelectTitle => 'परसोना चुनें';

  @override
  String get personaSettingsHeader => 'परसोना सेटिंग्स';

  @override
  String get personaManageAction => 'मैनेज करें';

  @override
  String get personaSearchPlaceholder => 'परसोना, टैग, प्रोनाउन खोजें...';

  @override
  String get personaModeManual => 'मैनुअल';

  @override
  String get personaModeLast => 'पिछली बार इस्तेमाल किया गया';

  @override
  String get personaModeManualDescription =>
      'बदले जाने तक हमेशा चुने गए परसोना के रूप में भेजता है।';

  @override
  String get personaModeLastDescription =>
      'आपके पिछले मैसेज में इस्तेमाल किए गए परसोना पर अपने आप स्विच हो जाता है।';

  @override
  String get personaRecentHeader => 'हालिया परसोना';

  @override
  String personaAllHeader(int count) {
    return 'सभी परसोना ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'खोज के नतीजे ($count)';
  }

  @override
  String get personaRootAccountLabel => 'रूट अकाउंट (डिफ़ॉल्ट)';

  @override
  String get personaEmptyState =>
      'अभी तक कोई परसोना कॉन्फ़िगर नहीं किया गया है। \'परसोना मैनेज करें\' के ज़रिए एक बनाएं।';

  @override
  String get personaEmptySearch => 'कोई मेल खाने वाला परसोना नहीं मिला।';

  @override
  String get personaEditTitle => 'परसोना एडिट करें';

  @override
  String get personaCreateTitle => 'परसोना बनाएँ';

  @override
  String get personaDisplayNameLabel => 'डिस्प्ले नाम';

  @override
  String get personaPronounsLabel => 'सर्वनाम';

  @override
  String get personaPronounsHint => 'जैसे वह/वे';

  @override
  String get personaAliasesLabel => 'उपनाम';

  @override
  String get personaAliasLabel => 'उपनाम';

  @override
  String get personaAliasesHelp => 'इस परसोना को ढूँढने के लिए दूसरे नाम';

  @override
  String personaAddAlias(int count, int max) {
    return 'उपनाम जोड़ें ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'उपनाम हटाएँ';

  @override
  String get personaBioHint => 'दूसरों को इस परसोना के बारे में बताएं...';

  @override
  String get personaUpdatedToast => 'परसोना अपडेट हो गया';

  @override
  String personaUpdateFailedToast(String error) {
    return 'परसोना अपडेट नहीं हो सका: $error';
  }

  @override
  String get personaSectionTitle => 'परसोना';

  @override
  String get personaDisplayNameHint => 'परसोना का नाम';

  @override
  String personaSendingAsTag(String name) {
    return '$name के तौर पर भेज रहे हैं (टैग द्वारा मैच किया गया)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return '$name के तौर पर भेज रहे हैं (लॉक किया गया)';
  }

  @override
  String personaSendingAs(String name) {
    return '$name के तौर पर भेज रहे हैं';
  }

  @override
  String personaPostingAs(String name) {
    return '$name के तौर पर पोस्ट कर रहे हैं';
  }

  @override
  String personaSendingAsRoot(String username) {
    return '@$username के तौर पर भेज रहे हैं';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'नहीं भेजा गया: आपके परसोना अभी लोड नहीं हुए हैं।';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'नहीं भेजा गया: आपके परसोना अभी लोड नहीं हुए हैं। इसके बजाय @$username के रूप में भेजें?';
  }

  @override
  String get personaSendAsAccountAction => 'फिर भी भेजें';

  @override
  String get personaMainAccount => 'मेन अकाउंट';

  @override
  String get personaEditPersona => 'परसोना एडिट करें';

  @override
  String get userSettingsNavPersonas => 'परसोना';

  @override
  String get personaSettingsDescription =>
      'अपना एक्टिव परसोना मोड, कस्टम डिस्प्ले टैग कॉन्फ़िगर करें और अलग-अलग परसोना मैनेज करें।';

  @override
  String get personaDisplayTagSection => 'डिस्प्ले टैग';

  @override
  String get personaDisplayTagDescription =>
      'डिस्प्ले टैग मैसेज में सभी परसोना नाम के आगे दिखाई देगा। यदि कोई डिस्प्ले टैग सेट नहीं है, तो आपकी अकाउंट प्रोफ़ाइल पिक्चर दिखाई जाएगी।';

  @override
  String get personaDisplayTagLabel => 'डिस्प्ले टैग टेक्स्ट';

  @override
  String get personaDisplayTagHint => 'जैसे SYS';

  @override
  String get personaDisplayTagIconLabel => 'डिस्प्ले टैग आइकॉन';

  @override
  String get personaUploadTagIcon => 'आइकॉन अपलोड करें';

  @override
  String get personaChangeTagIcon => 'आइकॉन बदलें';

  @override
  String get personaRemoveTagIcon => 'आइकॉन हटाएँ';

  @override
  String get personaChatPreviewTitle => 'चैट प्रीव्यू';

  @override
  String get personaChatPreviewSampleMessage =>
      'नमस्ते! यह एक प्रीव्यू है कि आपके डिस्प्ले टैग और एक्टिव परसोना के साथ मैसेज कैसे दिखते हैं।';

  @override
  String get personaListTitle => 'कॉन्फ़िगर किए गए परसोना';

  @override
  String get personaAddButton => 'परसोना जोड़ें';

  @override
  String get personaActiveBadge => 'सक्रिय';

  @override
  String get personaMakeActive => 'एक्टिव सेट करें';

  @override
  String get personaDeleteTitle => 'परसोना डिलीट करें';

  @override
  String personaDeleteMessage(String name) {
    return 'क्या आप वाकई \"$name\" को डिलीट करना चाहते हैं? डिलीट किए गए परसोना को आप बाद में सेटिंग्स › परसोना के “डिलीट किए गए परसोना” सेक्शन से रीस्टोर कर सकते हैं।';
  }

  @override
  String get personaDeleteConfirm => 'मिटाएँ';

  @override
  String get personaDeletedToast => 'परसोना डिलीट हो गया';

  @override
  String get personaCreatedToast => 'परसोना बन गया';

  @override
  String personaCreateFailedToast(String error) {
    return 'परसोना नहीं बनाया जा सका: $error';
  }

  @override
  String get personaChangeAvatar => 'अवतार बदलें';

  @override
  String get personaRemoveAvatar => 'अवतार हटाएँ';

  @override
  String get personaUploadAvatar => 'अवतार अपलोड करें';

  @override
  String get personaTagsLabel => 'परसोना टैग';

  @override
  String get personaAutoTagDisabledLabel => 'इस परसोना के टैग से मिलान न करें';

  @override
  String get personaAutoTagDisabledDescription =>
      'इनमें से कोई टैग लिखने पर इस परसोना पर स्विच नहीं होगा। टैग वैसा ही भेजा जाएगा जैसा लिखा गया है।';

  @override
  String get personaTagPrefixLabel => 'उपसर्ग';

  @override
  String get personaTagSuffixLabel => 'प्रत्यय';

  @override
  String get personaVisibilityLabel => 'विज़िबिलिटी';

  @override
  String get personaVisibilityUnlisted => 'अनलिस्टेड';

  @override
  String get personaVisibilityPublic => 'पब्लिक';

  @override
  String get personaVisibilityPrivate => 'प्राइवेट';

  @override
  String get personaNameRequired => 'कृपया परसोना का डिस्प्ले नाम दर्ज करें';

  @override
  String get personaNameTooLong =>
      'परसोना का डिस्प्ले नाम 100 वर्ण या उससे कम होना चाहिए';

  @override
  String get personaTagPrefixTooLong =>
      'परसोना टैग उपसर्ग 32 वर्ण या उससे कम होना चाहिए';

  @override
  String get personaTagSuffixTooLong =>
      'परसोना टैग प्रत्यय 32 वर्ण या उससे कम होना चाहिए';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'टैग \'$tag\' पहले से ही \'$name\' द्वारा उपयोग में है।';
  }

  @override
  String get chatInsertTimestamp => 'समय टिकट डालें';

  @override
  String get chatAttachmentSendVoiceMessage => 'वॉइस मैसेज भेजें';

  @override
  String get timestampPickerTitle => 'समय टिकट डालें';

  @override
  String get timestampPickerInsert => 'डालें';

  @override
  String get timestampCopied => 'समय टिकट कॉपी किया गया';

  @override
  String get timestampPickerTimeLabel => 'समय';

  @override
  String get timestampPickerDateLabel => 'तारीख';

  @override
  String get timestampPickerTimeSectionLabel => 'समय';

  @override
  String get timestampPickerTimezoneLabel => 'समय क्षेत्र';

  @override
  String get timestampPickerFormatPreviewLabel => 'प्रारूप पूर्वावलोकन';

  @override
  String get timestampPickerNlpPlaceholder =>
      'उदा. कल दोपहर 3 बजे, 2 घंटे में, अभी';

  @override
  String get timestampPickerSearchTimezones => 'समय क्षेत्र खोजें...';

  @override
  String get userProfileTimezoneSettingLabel => 'समय क्षेत्र';

  @override
  String get userProfileTimezoneSettingDescription =>
      'आपकी प्रोफ़ाइल पर आपका स्थानीय समय दिखाने के लिए उपयोग किया जाता है।';

  @override
  String get userProfileTimezoneNone => 'कोई नहीं';

  @override
  String get chatReactAs => 'के रूप में प्रतिक्रिया दें...';

  @override
  String get emojiCopy => 'इमोजी कॉपी करें';

  @override
  String get emojiCopyLink => 'लिंक कॉपी करें';

  @override
  String get emojiMarkFrequentlyUsed => 'अक्सर इस्तेमाल किया गया मार्क करें';

  @override
  String get emojiUnmarkFrequentlyUsed => 'अक्सर इस्तेमाल किया गया मार्क हटाएँ';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'इस परसोना द्वारा अक्सर इस्तेमाल किया गया मार्क करें';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'इस परसोना द्वारा अक्सर इस्तेमाल किया गया मार्क हटाएँ';

  @override
  String get personaSignatureEmojisLabel => 'हस्ताक्षर इमोजी';

  @override
  String get personaSignatureEmojisDescription =>
      'हस्ताक्षर इमोजी के साथ प्रतिक्रिया देने पर हमेशा इस व्यक्तित्व के रूप में प्रतिक्रिया होगी, चाहे कोई भी सक्रिय व्यक्तित्व हो।';

  @override
  String get personaAddSignatureEmoji => 'इमोजी जोड़ें';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'यह इमोजी पहले से ही एक हस्ताक्षर इमोजी के रूप में जोड़ा गया है';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'हस्ताक्षर इमोजी का उपयोग पहले से ही व्यक्तित्व \"$name\" द्वारा किया जा रहा है';
  }

  @override
  String get personaRemoveSignatureEmoji => 'हस्ताक्षर इमोजी हटाएं';

  @override
  String get signalBarLabel => 'सिग्नल बार';

  @override
  String get signalBarShow => 'सिग्नल बार दिखाएँ';

  @override
  String get signalBarHide => 'सिग्नल बार छिपाएँ';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'किसी ने यह सिग्नल चालू नहीं किया है';

  @override
  String get signalBarReset => 'सभी के लिए सिग्नल रीसेट करें';

  @override
  String signalBarTurnOff(String name) {
    return '$name बंद करें';
  }

  @override
  String get signalBarDmTurnOn => 'सिग्नल बार चालू करें';

  @override
  String get signalBarDmTurnOff => 'सिग्नल बार बंद करें';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'डिफ़ॉल्ट इंस्टेंस के लिए $domain का उपयोग करें, या किसी अन्य इंस्टेंस का सटीक URL दर्ज करें।';
  }

  @override
  String get instanceResetToDefault => 'डिफ़ॉल्ट इंस्टेंस पर रीसेट करें';

  @override
  String get personaScopeTitle => 'परसोना यहाँ लागू होता है';

  @override
  String get personaScopeGlobal => 'हर जगह';

  @override
  String get personaScopeGlobalDescription => 'सभी चैनलों के लिए एक परसोना।';

  @override
  String get personaScopeChannel => 'हर चैनल में';

  @override
  String get personaScopeChannelDescription =>
      'हर चैनल अपना परसोना रखता है। नए चैनल आपके अकाउंट से शुरू होते हैं।';

  @override
  String get personaActiveForChannel => 'इस चैनल के लिए सक्रिय परसोना';

  @override
  String get personaPickerChannelOnly => 'केवल इस चैनल के लिए';

  @override
  String get personaProfilePrivate => 'इस परसोना की प्रोफ़ाइल निजी है।';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'छवि फ़ाइल बहुत बड़ी है। कृपया $maxSize से छोटी फ़ाइल चुनें।';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'KLIPY खोजें';

  @override
  String get appUpdateDownloadFailed => 'अपडेट डाउनलोड नहीं हो सका';

  @override
  String get appUpdateInstallFailed => 'अपडेट इंस्टॉल नहीं हो सका';

  @override
  String get personaChangeMessageFailed => 'संदेश का परसोना बदला नहीं जा सका';

  @override
  String get personaActiveCleared => 'सक्रिय परसोना हटा दिया गया';

  @override
  String get klipyPoweredBy => 'KLIPY द्वारा संचालित';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'इस परसोना पर टैग जोड़ी \'$pattern\' दोहराई गई है';
  }

  @override
  String personaAddTagPair(int count) {
    return 'टैग जोड़ी जोड़ें ($count/5)';
  }

  @override
  String get personaTagExampleText => 'टेक्स्ट';

  @override
  String get personaPreviewNameFallback => 'उपयोगकर्ता';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne अप्रत्याशित रूप से बंद हो गया। गुमनाम क्रैश और त्रुटि डेटा साझा करने से हमें समस्याएँ जल्दी ठीक करने में मदद मिलती है।';

  @override
  String get crashReportingSectionDescription =>
      'क्रैश और प्रदर्शन डेटा साझा करके Tyne की गड़बड़ियाँ ठीक करने में मदद करें। यह डिफ़ॉल्ट रूप से बंद है।';

  @override
  String get crashReportingDescription =>
      'रिपोर्ट Tyne के अपने एरर ट्रैकर पर जाती हैं, भले ही आप किसी दूसरे इंस्टेंस में साइन इन हों। इनमें इंस्टेंस के नाम, आईडी या संदेशों की सामग्री शामिल नहीं होती।';

  @override
  String get instanceStatusSignalLink =>
      'अपडेट के लिए हमारी Signal चैट से जुड़ें';

  @override
  String get instanceOutageBody => 'फिर से कनेक्ट करने की कोशिश हो रही है…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain का रखरखाव चल रहा है। इसके वापस आते ही Tyne अपने आप दोबारा कनेक्ट हो जाएगा।';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return '/$name नहीं चल सका: $detail';
  }

  @override
  String get guildCommandBroken => 'इसकी स्क्रिप्ट में कोई समस्या है।';

  @override
  String guildCommandOneLine(String name) {
    return '/$name के बाद आप जो टाइप करें, वह एक पंक्ति में आना चाहिए।';
  }

  @override
  String get permissionCreateCommands => 'कमांड बनाएँ';

  @override
  String get permissionManageCommands => 'कमांड प्रबंधित करें';

  @override
  String get permissionUseExternalCommands => 'बाहरी कमांड इस्तेमाल करें';

  @override
  String get permissionCreateCommandsDescription =>
      'इस कम्युनिटी के लिए कमांड बनाएँ, और अपने कमांड बदलें या मिटाएँ।';

  @override
  String get permissionManageCommandsDescription =>
      'इस कम्युनिटी में किसी के भी कमांड बदलें या मिटाएँ।';

  @override
  String get permissionUseExternalCommandsDescription =>
      'दूसरी कम्युनिटी के कमांड इस्तेमाल करें।';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'इस चैनल में दूसरी कम्युनिटी के कमांड इस्तेमाल करें।';

  @override
  String get guildSettingsCategoryMessageTools => 'संदेश टूल';

  @override
  String get guildSettingsCommands => 'कमांड';

  @override
  String get guildCommandsLoadFailed => 'कमांड लोड नहीं हो सके।';

  @override
  String get guildCommandsSubtitle =>
      'ऐसे मैसेज जिन्हें सदस्य /name टाइप करके पोस्ट कर सकते हैं।';

  @override
  String get guildCommandsSlots => 'कमांड स्लॉट';

  @override
  String get guildCommandsNew => 'नया कमांड';

  @override
  String get guildCommandsSearch => 'कमांड खोजें';

  @override
  String get guildCommandsEmptyTitle => 'कोई कमांड नहीं';

  @override
  String get guildCommandsEmptyBody =>
      'इस कम्युनिटी में अभी कोई कमांड नहीं है।';

  @override
  String get guildCommandsSaved => 'कमांड सेव हो गए';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return '/$name सेव नहीं हो सका: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return '/$name बदलें';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '/$name मिटाएँ?';
  }

  @override
  String get guildCommandDeleteBody =>
      'इसे वापस नहीं किया जा सकता। इससे बने मैसेज अब भी दिखाते हैं कि उन्हें किस कमांड ने बनाया।';

  @override
  String get guildCommandDelete => 'मिटाएँ';

  @override
  String get guildCommandDeleteCommand => 'कमांड मिटाएँ';

  @override
  String get guildCommandSectionCommand => 'कमांड';

  @override
  String get guildCommandName => 'नाम';

  @override
  String get guildCommandNameInvalid =>
      'छोटे अक्षर, अंक, - और _ इस्तेमाल करें, अधिकतम 32 वर्ण।';

  @override
  String get guildCommandNameTaken =>
      'यह नाम पहले से किसी दूसरे कमांड या बिल्ट-इन कमांड का है।';

  @override
  String get guildCommandDescription => 'विवरण';

  @override
  String get guildCommandSectionInput => 'इनपुट';

  @override
  String get guildCommandInputNone => 'कोई नहीं';

  @override
  String get guildCommandInputOptional => 'वैकल्पिक';

  @override
  String get guildCommandInputRequired => 'ज़रूरी';

  @override
  String get guildCommandHint => 'संकेत';

  @override
  String get guildCommandMessage => 'मैसेज';

  @override
  String get guildCommandInsert => 'डालें:';

  @override
  String get guildCommandInsertPerson => 'इस्तेमाल करने वाला व्यक्ति';

  @override
  String get guildCommandInsertInput => 'वे जो टाइप करते हैं';

  @override
  String get guildCommandPreview => 'प्रीव्यू';

  @override
  String get guildCommandSampleInput => 'नमूना इनपुट';

  @override
  String guildCommandMadeWith(String name) {
    return '/$name से बनाया गया';
  }

  @override
  String guildCommandClearBox(String name) {
    return '/$name इस्तेमाल करने के लिए मैसेज बॉक्स खाली करें';
  }

  @override
  String get guildCommandEmptyMessage =>
      'इससे कुछ भी पोस्ट नहीं होगा, इसलिए कमांड विफल हो जाएगा।';

  @override
  String get guildCommandUseScriptEditor => 'स्क्रिप्ट एडिटर इस्तेमाल करें';

  @override
  String get guildCommandUseBasicEditor => 'बेसिक एडिटर इस्तेमाल करें';

  @override
  String get guildCommandScript => 'स्क्रिप्ट';

  @override
  String get guildCommandRunAgain => 'फिर से चलाएँ';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return '$name नाम का कोई टैग नहीं है।';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return '$name नाम का कोई फ़िल्टर नहीं है।';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name कभी बंद नहीं होता।';
  }

  @override
  String get guildCommandIssueTooLong => 'स्क्रिप्ट बहुत लंबी है।';

  @override
  String get guildCommandIssueTooLarge =>
      'स्क्रिप्ट बहुत ज़्यादा टेक्स्ट बना रही है।';

  @override
  String get guildCommandIssueTooSlow =>
      'स्क्रिप्ट चलाने में बहुत ज़्यादा समय लगा।';

  @override
  String get guildCommandIssueInvalid => 'यह हिस्सा पढ़ा नहीं जा सकता।';

  @override
  String get guildCommandIssueFailed => 'यह हिस्सा गड़बड़ी के साथ रुक गया।';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'पंक्ति $line, कॉलम $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'स्क्रिप्ट गाइड';

  @override
  String get guildCommandReferencePerson =>
      'इस्तेमाल करने वाला व्यक्ति, मेंशन के रूप में';

  @override
  String get guildCommandReferencePersonName => 'इस्तेमाल करने वाले का नाम';

  @override
  String get guildCommandReferenceTarget =>
      'पहला व्यक्ति जिसे वे मेंशन करें, अगर कोई हो';

  @override
  String get guildCommandReferenceTargetName => 'उस व्यक्ति का नाम';

  @override
  String get guildCommandReferenceChannel => 'चैनल, मेंशन के रूप में';

  @override
  String get guildCommandReferenceCommunity => 'इस कम्युनिटी का नाम';

  @override
  String get guildCommandExampleRandom => 'कोई एक विकल्प रैंडम तरीके से चुनें';

  @override
  String get guildCommandExampleDepends =>
      'उन्होंने जो टाइप किया, उसके हिसाब से मैसेज बदलें';

  @override
  String get guildCommandExampleOneWord => 'कोई एक शब्द रैंडम तरीके से चुनें';

  @override
  String get guildCommandExampleWordForNumber =>
      'संख्या के हिसाब से शब्द चुनें';

  @override
  String get guildCommandExampleOrdinal =>
      'संख्या को 1st, 2nd, 3rd की तरह लिखें';

  @override
  String get guildCommandFullGuide => 'पूरी स्क्रिप्ट गाइड';

  @override
  String get guildCommandCounters => 'काउंटर';

  @override
  String get guildCommandCounterAdd => 'काउंटर जोड़ें';

  @override
  String get guildCommandCounterSeparately => 'हर एक के लिए अलग गिनें:';

  @override
  String get guildCommandCounterPersonMentioned => 'उल्लेखित व्यक्ति';

  @override
  String get guildCommandCounterChannel => 'चैनल';

  @override
  String get guildCommandCounterPersonas => 'पर्सोना अलग गिनें';

  @override
  String get guildCommandCounterRemove => 'काउंटर हटाएं';

  @override
  String get guildCommandCounterReset => 'गिनती रीसेट करें';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '$name की गिनती रीसेट करें? इसे पूर्ववत नहीं किया जा सकता।';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'छोटे अंग्रेज़ी अक्षर, अंक और _ इस्तेमाल करें, अक्षर से शुरू करें, और ऐसा नाम न लें जो स्क्रिप्ट पहले से इस्तेमाल करती हैं।';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'इसे स्क्रिप्ट में $variable के रूप में इस्तेमाल करें। हर रन पहले एक जोड़ता है, इसलिए पहला रन 1 पढ़ता है।';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'हर संदेश पर अलर्ट करें';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'बंद होने पर, व्यस्त बातचीत एक बार अलर्ट करती है, फिर पढ़ने या हटाने तक चुपचाप अपडेट होती रहती है।';

  @override
  String personaGalleryTitle(int count) {
    return 'परसोना ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return '$name के परसोना खोजें';
  }

  @override
  String get personaGallerySearchOwn => 'अपने परसोना खोजें';

  @override
  String get personaGallerySortBy => 'इसके अनुसार क्रमबद्ध करें';

  @override
  String get personaGallerySortName => 'नाम (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'सबसे ज़्यादा इस्तेमाल किए गए';

  @override
  String get personaGallerySortRecentlyUsed => 'हाल ही में इस्तेमाल किए गए';

  @override
  String get personaGalleryViewGallery => 'गैलरी';

  @override
  String get personaGalleryViewList => 'सूची';

  @override
  String get personaGalleryViewAvatars => 'अवतार';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना',
      one: '$count परसोना',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$total में से $shown परसोना';
  }

  @override
  String get personaGalleryNoMatch => 'आपकी खोज से कोई परसोना मेल नहीं खाता।';

  @override
  String get personaGalleryLoadFailed => 'परसोना लोड नहीं हो सके।';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पब्लिक परसोना',
      one: '$count पब्लिक परसोना',
    );
    return 'दूसरे $_temp0 देखते हैं।';
  }

  @override
  String get personaGalleryShowHidden => 'अनलिस्टेड और प्राइवेट दिखाएँ';

  @override
  String get personaGalleryManage => 'परसोना प्रबंधित करें';

  @override
  String get personaGalleryNonePublic =>
      'आपका कोई भी परसोना अभी पब्लिक नहीं है। जब आप किसी परसोना की दृश्यता पब्लिक पर सेट करते हैं, तब दूसरे उसे यहाँ देखते हैं।';

  @override
  String get personaGalleryNoBio => 'अभी कोई बायो नहीं है।';

  @override
  String personaGalleryCreated(String date) {
    return '$date को बनाया गया';
  }

  @override
  String get personaBulkSelect => 'चुनें';

  @override
  String get personaBulkSelectAll => 'सभी चुनें';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count चुने गए';
  }

  @override
  String get personaFilterAll => 'सभी';

  @override
  String get personaBulkMakePublic => 'पब्लिक बनाएँ';

  @override
  String get personaBulkMakeUnlisted => 'अनलिस्टेड बनाएँ';

  @override
  String get personaBulkMakePrivate => 'प्राइवेट बनाएँ';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना',
      one: '$count परसोना',
    );
    return '$_temp0 को पब्लिक बनाएँ?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना',
      one: '$count परसोना',
    );
    return '$_temp0 को प्राइवेट बनाएँ?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना',
      one: '$count परसोना',
    );
    return '$_temp0 हटाएँ?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'दूसरे लोग उन्हें आपकी परसोना सूची में देखेंगे और उनकी प्रोफ़ाइल खोल सकेंगे। आप इसे कभी भी वापस बदल सकते हैं।';

  @override
  String get personaBulkConfirmPrivateBody =>
      'उनकी प्रोफ़ाइल दूसरों से छिपा दी जाएगी। उनके नाम और अवतार उनके संदेशों और प्रतिक्रियाओं पर दिखते रहेंगे।';

  @override
  String get personaBulkConfirmDeleteBody =>
      'डिलीट किए गए परसोना को आप बाद में सेटिंग्स › परसोना के “डिलीट किए गए परसोना” सेक्शन से रीस्टोर कर सकते हैं।';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना अब पब्लिक हैं',
      one: '$count परसोना अब पब्लिक है',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना अब अनलिस्टेड हैं',
      one: '$count परसोना अब अनलिस्टेड है',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना अब प्राइवेट हैं',
      one: '$count परसोना अब प्राइवेट है',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना हटाए गए',
      one: '$count परसोना हटाया गया',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'परसोना नहीं बदले जा सके। फिर से कोशिश करें।';

  @override
  String get personaFilterEmpty => 'यहाँ कोई परसोना नहीं है।';

  @override
  String get personaGalleryChooseFeatured => 'दिखाने के लिए परसोना चुनें';

  @override
  String get personaUndo => 'पहले जैसा करें';

  @override
  String get personaReactionsTitle => 'आपके रिएक्शन';

  @override
  String get personaReactionsEveryoneElse => 'बाकी सभी';

  @override
  String get personaReactionsCurrent => 'वर्तमान';

  @override
  String get personaReactionsAccount => 'अकाउंट';

  @override
  String get personaReactionsSomeoneElse =>
      'किसी और के रूप में प्रतिक्रिया दें...';

  @override
  String get personaReactionsDone => 'हो गया';

  @override
  String get personaSettingsReactionsHeader => 'रिएक्शन';

  @override
  String get personaSettingsMultiReactions =>
      'एक साथ कई परसोना के रूप में रिएक्ट करें';

  @override
  String get personaDuplicateButton => 'परसोना डुप्लिकेट करें';

  @override
  String personaCopyOf(String name) {
    return '$name की कॉपी';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चैट',
      one: '$count चैट',
    );
    return 'हर जगह आपके सिग्नल · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चैट',
      one: '$count चैट',
    );
    return 'हर जगह सेट करें ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'हर जगह $label सेट करें';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'सब बंद करें';

  @override
  String get signalsEverywhereRestore => 'रीस्टोर करें…';

  @override
  String get signalsEverywhereNone =>
      'आपका कोई भी सिग्नल कहीं भी चालू नहीं है।';

  @override
  String get signalsRestoreTitle => 'अपने सिग्नल रीस्टोर करें?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return '$time पर हर जगह $label सेट करने से पहले जो चालू था, उसे वापस लाता है। वहाँ अभी जो चालू है, वह बंद हो जाएगा।';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return '$time पर सब बंद करने से पहले जो चालू था, उसे वापस लाता है। वहाँ अभी जो चालू है, वह बंद हो जाएगा।';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return '$time पर आपके पिछले रीस्टोर से पहले जो चालू था, उसे वापस लाता है। वहाँ अभी जो चालू है, वह बंद हो जाएगा।';
  }

  @override
  String get signalsRestoreNow => 'अभी';

  @override
  String get signalsRestoreAfter => 'बाद में';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'शामिल नहीं, क्योंकि अब आप वहाँ पोस्ट नहीं कर सकते: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'रीस्टोर करें';

  @override
  String get signalsRestoreUnavailable =>
      'रीस्टोर से क्या बदलेगा, यह लोड नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get signalsRestoreNothing => 'रीस्टोर करने के लिए कुछ नहीं है।';

  @override
  String get signalsProfileMenu => 'सिग्नल';

  @override
  String get signalsEverywhereTurnOffChat => 'सिग्नल बंद करें';

  @override
  String signalsRestoreBeforeChange(String time) {
    return '$time पर हर जगह आपके पिछले बदलाव से पहले जो चालू था, उसे वापस लाता है। वहाँ अभी जो चालू है, वह बंद हो जाएगा।';
  }

  @override
  String get personaCopyBadge => 'नया परसोना';

  @override
  String get deletedPersonasTitle => 'डिलीट किए गए परसोना';

  @override
  String get deletedPersonasDescription =>
      'डिलीट किए गए परसोना अपने पुराने संदेशों पर अब भी दिखते हैं, लेकिन कोई उन्हें चुन नहीं सकता और वे आपकी सीमा में नहीं गिने जाते। किसी परसोना को रीस्टोर करने पर वही परसोना अपने इतिहास के साथ वापस आ जाता है।';

  @override
  String get deletedPersonasShow => 'डिलीट किए गए परसोना दिखाएँ';

  @override
  String get deletedPersonasLoadFailed =>
      'डिलीट किए गए परसोना लोड नहीं हो सके।';

  @override
  String get deletedPersonasEmpty => 'कोई डिलीट किया गया परसोना नहीं है।';

  @override
  String deletedPersonaDeletedAt(String date) {
    return '$date को डिलीट किया गया';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार इस्तेमाल हुआ',
      one: '$count बार इस्तेमाल हुआ',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'रीस्टोर करें';

  @override
  String personaRestored(String name) {
    return '$name वापस आ गया।';
  }

  @override
  String personaRestoredWithout(String items) {
    return '$items के बिना वापस आया: अब ये किसी दूसरे परसोना के पास हैं।';
  }

  @override
  String get personaRestoreFailed => 'परसोना रीस्टोर नहीं हो सका।';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return '$name को रीस्टोर करें';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'स्टिकर अपने मूल आकार में ही रहते हैं, हर तरफ़ अधिकतम 2048 पिक्सल तक, और $maxSize से कम के होने चाहिए। इससे बड़ी स्टैटिक इमेज अपने आप छोटी और कंप्रेस की जाती हैं। एनिमेटेड स्टिकर और SVG पहले से ही सीमा के भीतर होने चाहिए।';
  }

  @override
  String get importedUserTag => 'आयातित';

  @override
  String get importedUserTooltip =>
      'Tyne पर न मौजूद किसी व्यक्ति के लिए प्लेसहोल्डर: ये संदेश Discord से आयात किए गए थे।';

  @override
  String importedDmBarrier(String name) {
    return '$name Tyne पर नहीं हैं: यह बातचीत Discord से आयात की गई थी, और नए संदेश उन तक नहीं पहुँच सकते।';
  }

  @override
  String get guildEmojiSortAndGroup => 'क्रम और समूह';

  @override
  String get guildEmojiSortName => 'नाम (A–Z)';

  @override
  String get guildEmojiSortRecent => 'हाल ही में जोड़े गए';

  @override
  String get guildEmojiGroupSplit => 'गैर-एनिमेटेड और एनिमेटेड अलग-अलग';

  @override
  String get guildEmojiGroupTogether => 'सब एक सूची में';

  @override
  String guildEmojiAllSection(int count) {
    return 'इमोजी ($count)';
  }

  @override
  String get forwardAs => 'इस रूप में फ़ॉरवर्ड करें';

  @override
  String forwardAsName(String name) {
    return '$name के रूप में फ़ॉरवर्ड करें';
  }

  @override
  String get personaGroupNew => 'नया ग्रुप';

  @override
  String get personaGroupNameLabel => 'ग्रुप का नाम';

  @override
  String get personaGroupCreate => 'ग्रुप बनाएँ';

  @override
  String get personaGroupRename => 'ग्रुप का नाम बदलें';

  @override
  String get personaGroupDelete => 'ग्रुप मिटाएँ';

  @override
  String personaGroupDeleteConfirm(String name) {
    return '\"$name\" ग्रुप मिटाएँ? इसमें मौजूद परसोना बने रहेंगे।';
  }

  @override
  String get personaGroupNone => 'किसी ग्रुप में नहीं';

  @override
  String get personaGroups => 'ग्रुप';

  @override
  String get personaGroupAddTo => 'ग्रुप में जोड़ें';

  @override
  String get personaGroupNewEllipsis => 'नया ग्रुप…';

  @override
  String get personaGroupSelectMembers => 'इसमें मौजूद परसोना चुनें';

  @override
  String get personaGroupsDone => 'हो गया';

  @override
  String personaGroupOptions(String name) {
    return '$name के विकल्प';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return '“$name” से हटाएँ';
  }

  @override
  String get personaGroupFailed => 'ग्रुप नहीं बदले जा सके। फिर से कोशिश करें।';

  @override
  String get personaMentionableByLabel => 'कौन मेंशन कर सकता है';

  @override
  String get personaMentionableByEveryone => 'हर कोई';

  @override
  String get personaMentionableBySelf => 'सिर्फ़ आप';

  @override
  String get personaMentionableByNobody => 'कोई नहीं';

  @override
  String get personaMentionableByEveryoneDescription =>
      '@ टाइप करते या खोजते समय कोई भी इस परसोना को ढूँढ सकता है।';

  @override
  String get personaMentionableBySelfDescription =>
      '@ टाइप करते या खोजते समय सिर्फ़ आपका खाता इसे ढूँढता है।';

  @override
  String get personaMentionableByNobodyDescription =>
      '@ सुझावों और खोज फ़िल्टर से बाहर, आपके लिए भी। यह अब भी बोल सकता है, और इसकी प्रोफ़ाइल दृश्यता के अनुसार रहती है।';

  @override
  String get personaMentionableByFollows =>
      'जब तक आप न चुनें, दृश्यता के अनुसार।';

  @override
  String get personaMentionableByFollowVisibility => 'दृश्यता के अनुसार';

  @override
  String get personaBulkMentions => 'मेंशन';

  @override
  String get personaBulkMentionsEveryone => 'सभी को मेंशन करने दें';

  @override
  String get personaBulkMentionsSelf => 'सिर्फ़ आपको मेंशन करने दें';

  @override
  String get personaBulkMentionsNobody => 'किसी को मेंशन न करने दें';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना को अब सभी मेंशन कर सकते हैं',
      one: '$count परसोना को अब सभी मेंशन कर सकते हैं',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना को अब सिर्फ़ आप मेंशन कर सकते हैं',
      one: '$count परसोना को अब सिर्फ़ आप मेंशन कर सकते हैं',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना को अब कोई मेंशन नहीं कर सकता',
      one: '$count परसोना को अब कोई मेंशन नहीं कर सकता',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परसोना के मेंशन अब दृश्यता के अनुसार हैं',
      one: '$count परसोना के मेंशन अब दृश्यता के अनुसार हैं',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'मेंशन सुझावों में यह परसोना किसी को नहीं दिखता';

  @override
  String get bookmarkRemoveConfirmDescription => 'यह बुकमार्क हटाएँ?';

  @override
  String get chatAudioViewCover => 'कवर देखें';

  @override
  String get mediaViewerShowControls => 'कंट्रोल दिखाएँ';

  @override
  String get mediaViewerHideControls => 'कंट्रोल छिपाएँ';

  @override
  String get personaBlockButton => 'ब्लॉक करें';

  @override
  String get personaUnblockButton => 'अनब्लॉक करें';

  @override
  String get personaBlockConfirmTitle => 'परसोना ब्लॉक करें';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '$personaName को ब्लॉक करें? इसके संदेश किसी ब्लॉक किए गए उपयोगकर्ता की तरह समेट दिए जाएँगे। $ownerName के बाकी परसोना पर कोई असर नहीं होगा।';
  }

  @override
  String get personaUnblockConfirmTitle => 'परसोना अनब्लॉक करें';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '$personaName को अनब्लॉक करें?';
  }

  @override
  String get personaBlockFailed =>
      'परसोना ब्लॉक नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get personaUnblockFailed =>
      'परसोना अनब्लॉक नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'इमोजी के बाद स्पेस जोड़ें';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'कई इमोजी से बनी तस्वीरों के लिए इमोजी को एक-दूसरे से सटाकर रखने के लिए इसे बंद करें।';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'इमोजी के बाद स्पेस';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyne ऐप की गोपनीयता नीति';

  @override
  String get gatewayOfflineToastTyne =>
      'आप ऑफ़लाइन हैं। आपके फिर से ऑनलाइन आने पर Tyne अपने आप कनेक्ट हो जाएगा।';

  @override
  String get matureContentAppLockedBodyTyne =>
      'iPhone और iPad पर 18+ सामग्री बंद है। यहाँ 18+ के रूप में मार्क की गई कम्युनिटी और चैनल देखने के लिए, वेब या डेस्कटॉप पर Tyne खोलें, अपनी सेटिंग्स में \"गोपनीयता\" पर जाएँ और \"iPhone और iPad पर 18+ सामग्री की अनुमति दें\" चालू करें।';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'यहाँ \"दिखाएँ\" चुनने के लिए, वेब या डेस्कटॉप पर Tyne खोलें, अपनी सेटिंग्स में \"गोपनीयता\" पर जाएँ और \"iPhone और iPad पर 18+ सामग्री की अनुमति दें\" चालू करें।';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'लगता है आप $processor इस्तेमाल कर रहे हैं। इसके ऊपर Tyne की प्रोसेसिंग भी चलाने से पंपिंग या डिस्टॉर्शन हो सकता है। सीधा इनपुट आपके ऑडियो को बिना बदले आगे भेजता है।';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'बैकग्राउंड डिलीवरी प्रतिबंधित है। Tyne को बैकग्राउंड में चलने की अनुमति दें ताकि सूचनाएँ समय पर पहुँचें';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'रिपोर्ट में क्रैश लॉग, एरर, परफ़ॉर्मेंस डेटा, नेटवर्क अनुरोधों का समय, और समस्या तक ले जाने वाली स्क्रीन और टैप शामिल होते हैं, जो इस इंस्टॉल की एक रैंडम ID से जुड़े होते हैं। इनमें मैसेज की सामग्री कभी शामिल नहीं होती, और ये सिर्फ़ Tyne के अपने एरर ट्रैकर पर जाती हैं। आप इसे कभी भी बंद कर सकते हैं।';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'यह इंस्टेंस इस ऐप के लिए पुराना है। $domain चलाने वाले से इसे अपडेट करने को कहें।';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain पर सर्वर का ऐसा नया वर्शन चलता है जिसका यह ऐप समर्थन नहीं करता। ऐप अपडेट करें और फिर से कोशिश करें।';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain सुरक्षित कनेक्शन (https) का इस्तेमाल नहीं करता। Tyne, http पर सिर्फ़ आपके लोकल नेटवर्क के इंस्टेंस से कनेक्ट होता है।';
  }

  @override
  String get assistantNeedsLoginTyne => 'पहले Tyne खोलें और साइन इन करें।';

  @override
  String get assistantNotFoundTyne => 'Tyne उसे ढूंढ नहीं पाया।';

  @override
  String get assistantFailedTyne => 'Tyne उसे पूरा नहीं कर सका।';

  @override
  String get assistantOkOpenedTyne => 'Tyne खुल रहा है।';

  @override
  String get appLockSettingDescriptionTyne =>
      'आपके चुने गए समय तक बैकग्राउंड में रहने के बाद Tyne आपका PIN माँगता है। ऐप लॉक इस डिवाइस के हर अकाउंट पर लागू होता है।';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne आपका PIN माँगे बिना खुलेगा।';

  @override
  String get appLockUnlockTitleTyne => 'Tyne अनलॉक करें';

  @override
  String get appLockBiometricReasonTyne => 'Tyne अनलॉक करें';

  @override
  String get appLockRowDescriptionTyne => 'Tyne खोलने के लिए PIN माँगें';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'चालू है। Tyne से बाहर निकलते ही लॉक हो जाता है।';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Tyne खोलने के लिए PIN या $method माँगें';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'इस कनेक्शन से अभी इस स्टेज से नहीं जुड़ा जा सकता। Tyne को रीस्टार्ट करें और फिर से कोशिश करें।';

  @override
  String messageA11yAccount(String name) {
    return 'अकाउंट: $name';
  }

  @override
  String get personaRemoveTagPair => 'टैग जोड़ी हटाएँ';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne हर पसंदीदा को इस फ़ोन पर फ़ाइल के रूप में सेव करता है और जब आप पसंदीदा जोड़ते या हटाते हैं तो कॉपियाँ अपडेट करता है। अगर किसी पसंदीदा की मूल फ़ाइल अब उपलब्ध नहीं है, तो आप इस कॉपी से उसे वापस ला सकते हैं।';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne हर पसंदीदा को आपके चुने फ़ोल्डर में फ़ाइल के रूप में सेव करता है और जब आप पसंदीदा जोड़ते या हटाते हैं तो फ़ोल्डर अपडेट करता है। अगर किसी पसंदीदा की मूल फ़ाइल अब उपलब्ध नहीं है, तो आप इस कॉपी से उसे वापस ला सकते हैं।';

  @override
  String get favoriteItemsImportNewerTyne =>
      'यह आर्काइव Tyne के नए वर्शन से बनाया गया है। ऐप अपडेट करें और फिर से कोशिश करें।';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'यह फ़ाइल पढ़ी नहीं जा सकती। Tyne का पसंदीदा आर्काइव (.zip) या लिंक की सूची (.txt) चुनें।';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne इस फ़ोन पर कॉपियाँ सेव नहीं कर पाया। फिर से कोशिश करें।';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne को फ़ोल्डर नहीं मिल रहा। ड्राइव फिर से जोड़ें या कोई दूसरा फ़ोल्डर चुनें।';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne को इस फ़ोल्डर में लिखने की अनुमति नहीं है। कोई दूसरा फ़ोल्डर चुनें या इसकी अनुमतियाँ बदलें।';

  @override
  String get backupCodesGenerateNew => 'नए कोड जनरेट करें';

  @override
  String get backupCodesGenerateNewDescription =>
      'अकाउंट रिकवरी के लिए बैकअप कोड का नया सेट पाएँ। आपके पुराने कोड काम करना बंद कर देंगे।';

  @override
  String get backupCodesRegenerateTitle => 'बैकअप कोड फिर से जनरेट करें';

  @override
  String get backupCodesRegenerateDescription =>
      'इससे आपके मौजूदा बैकअप कोड अमान्य हो जाएँगे और नए कोड जनरेट होंगे।';

  @override
  String get discardChangesTitle => 'सेव न किए गए बदलाव छोड़ दें?';

  @override
  String get discardChangesDescription =>
      'आपके बदलाव सेव नहीं हुए हैं। एक बार छोड़ने के बाद इन्हें वापस नहीं लाया जा सकता।';

  @override
  String get discardChangesKeepEditing => 'एडिट करते रहें';

  @override
  String get discardChangesConfirm => 'बदलाव छोड़ें';

  @override
  String personaDraftRestored(String time) {
    return 'सेव न किए गए बदलाव वापस लाए गए ($time)।';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'सेव न किए गए बदलाव वापस लाए गए ($time), नई तस्वीरों के बिना।';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Tyne व दूसरे इंस्टेंस पर एक साथ कई अकाउंट में साइन इन रहें, साथ में अकाउंट बार, अकाउंट स्विचर और सबके लिए एक ही इनबॉक्स।';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne फिर से कनेक्ट हो रहा है। फिर से ऑनलाइन आने पर दोबारा कोशिश करें।';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'कनेक्शन कुछ पल के लिए टूट गया था। Tyne आपको वापस जोड़ रहा है।';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne ने शामिल होने के अनुरोध का समय पर जवाब नहीं दिया।';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne वॉइस सर्वर से कनेक्ट नहीं हो सका।';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'हो सकता है कि चैनल भरा हो या उसे Tyne का ज़्यादा नया वर्शन चाहिए।';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne अभी व्यस्त है और $filename को तैयार नहीं कर सका। थोड़ी देर में फिर से कोशिश करें।';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename को भेजा नहीं जा सका। Tyne फ़ोटो और वीडियो से लोकेशन जैसी छिपी हुई जानकारी हटा देता है, लेकिन इस फ़ाइल के साथ ऐसा नहीं हो सका। PNG या JPEG के रूप में एक नई कॉपी सेव करके देखें।';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename को भेजा नहीं जा सका। Tyne फ़ोटो और वीडियो से लोकेशन जैसी छिपी हुई जानकारी हटा देता है, लेकिन इस फ़ाइल के साथ ऐसा नहीं हो सका। इसे किसी दूसरे फ़ॉर्मैट में बदलकर देखें।';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'इस्तेमाल न हुए इमोजी और अवतार इतने समय तक रखें';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'इसमें कम्युनिटी आइकॉन भी शामिल हैं।';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 साल';

  @override
  String get voiceMinimizeOwnPicture => 'मेरी तस्वीर छोटी करें';

  @override
  String get voiceShowOwnPicture => 'मेरी तस्वीर दिखाएँ';
}
