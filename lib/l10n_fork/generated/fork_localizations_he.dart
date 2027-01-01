// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hebrew (`he`).
class ForkLocalizationsHe extends ForkLocalizations {
  ForkLocalizationsHe([String locale = 'he']) : super(locale);

  @override
  String get chatMessageChangePersona => 'החלפת פרסונה';

  @override
  String get chatAttachmentPanelVoice => 'קולי';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'כפתור מחליף מהיר';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'החלפת כפתור ההודעה הקולית בשדה הקלט בכפתור מחליף מהיר לניווט קל';

  @override
  String get userSettingsCheckForUpdates => 'בדוק עדכונים';

  @override
  String get userSettingsCheckingForUpdates => 'בודק עדכונים…';

  @override
  String get userSettingsAppUpToDate => 'Tyne מעודכנת';

  @override
  String get userSettingsUpdateAvailableTitle => 'עדכון זמין';

  @override
  String get userSettingsUpdateDownloadAction => 'הורד והתקן';

  @override
  String get userSettingsUpdateInstallAction => 'התקן עדכון';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'מוריד עדכון ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed => 'בדיקת העדכון או הורדתו נכשלה.';

  @override
  String get personaSelectTitle => 'בחר פרסונה';

  @override
  String get personaSettingsHeader => 'הגדרות פרסונה';

  @override
  String get personaManageAction => 'ניהול';

  @override
  String get personaSearchPlaceholder => 'חפש פרסונות, תגיות, כינויי גוף...';

  @override
  String get personaModeManual => 'ידני';

  @override
  String get personaModeLast => 'שימוש אחרון';

  @override
  String get personaModeManualDescription =>
      'שולח תמיד בתור הפרסונה שנבחרה עד לשינוי.';

  @override
  String get personaModeLastDescription =>
      'עובר אוטומטית לפרסונה ששימשה בהודעה האחרונה שלך.';

  @override
  String get personaRecentHeader => 'פרסונות אחרונות';

  @override
  String personaAllHeader(int count) {
    return 'כל הפרסונות ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'תוצאות חיפוש ($count)';
  }

  @override
  String get personaRootAccountLabel => 'חשבון ראשי (ברירת מחדל)';

  @override
  String get personaEmptyState =>
      'עדיין לא הוגדרו פרסונות. צור אחת דרך נהל פרסונות.';

  @override
  String get personaEmptySearch => 'לא נמצאו פרסונות תואמות.';

  @override
  String get personaEditTitle => 'ערוך פרסונה';

  @override
  String get personaCreateTitle => 'צור פרסונה';

  @override
  String get personaDisplayNameLabel => 'שם לתצוגה';

  @override
  String get personaPronounsLabel => 'כינויי גוף';

  @override
  String get personaPronounsHint => 'לדוגמה: הוא/היא';

  @override
  String get personaAliasesLabel => 'כינויים';

  @override
  String get personaAliasLabel => 'כינוי';

  @override
  String get personaAliasesHelp => 'שמות נוספים למציאת הפרסונה הזו';

  @override
  String personaAddAlias(int count, int max) {
    return 'הוספת כינוי ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'הסרת הכינוי';

  @override
  String get personaBioHint => 'ספר לאחרים על פרסונה זו...';

  @override
  String get personaUpdatedToast => 'הפרסונה עודכנה';

  @override
  String personaUpdateFailedToast(String error) {
    return 'עדכון הפרסונה נכשל: $error';
  }

  @override
  String get personaSectionTitle => 'פרסונות';

  @override
  String get personaDisplayNameHint => 'שם הפרסונה';

  @override
  String personaSendingAsTag(String name) {
    return 'שולח בתור $name (הותאם לפי תגית)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'שולח בתור $name (נעול)';
  }

  @override
  String personaSendingAs(String name) {
    return 'שולח בתור $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'מפרסם בתור $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'שולח בתור @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'לא נשלח: הפרסונות שלכם עדיין לא נטענו.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'לא נשלח: הפרסונות שלכם עדיין לא נטענו. לשלוח בתור @$username במקום?';
  }

  @override
  String get personaSendAsAccountAction => 'לשלוח בכל זאת';

  @override
  String get personaMainAccount => 'חשבון ראשי';

  @override
  String get personaEditPersona => 'ערוך פרסונה';

  @override
  String get userSettingsNavPersonas => 'פרסונות';

  @override
  String get personaSettingsDescription =>
      'הגדר את מצב הפרסונה הפעילה, תגית תצוגה מותאמת אישית ונהל פרסונות בודדות.';

  @override
  String get personaDisplayTagSection => 'תגית תצוגה';

  @override
  String get personaDisplayTagDescription =>
      'תגית התצוגה תופיע לצד כל שמות הפרסונות בהודעות. אם לא הוגדרה תגית תצוגה, תוצג תמונת הפרופיל של החשבון שלך.';

  @override
  String get personaDisplayTagLabel => 'טקסט תגית תצוגה';

  @override
  String get personaDisplayTagHint => 'לדוגמה: SYS';

  @override
  String get personaDisplayTagIconLabel => 'אייקון תגית תצוגה';

  @override
  String get personaUploadTagIcon => 'העלאת אייקון';

  @override
  String get personaChangeTagIcon => 'שינוי אייקון';

  @override
  String get personaRemoveTagIcon => 'הסר אייקון';

  @override
  String get personaChatPreviewTitle => 'תצוגה מקדימה של הצ\'אט';

  @override
  String get personaChatPreviewSampleMessage =>
      'שלום! זוהי תצוגה מקדימה של איך הודעות ייראו עם תגית התצוגה והפרסונה הפעילה שלך.';

  @override
  String get personaListTitle => 'פרסונות מוגדרות';

  @override
  String get personaAddButton => 'הוסף פרסונה';

  @override
  String get personaActiveBadge => 'פעיל';

  @override
  String get personaMakeActive => 'הגדר כפעיל';

  @override
  String get personaDeleteTitle => 'מחק פרסונה';

  @override
  String personaDeleteMessage(String name) {
    return 'האם אתה בטוח שברצונך למחוק את \"$name\"? אפשר לשחזר פרסונות שנמחקו בהמשך דרך הגדרות › פרסונות, תחת \"פרסונות שנמחקו\".';
  }

  @override
  String get personaDeleteConfirm => 'מחק';

  @override
  String get personaDeletedToast => 'הפרסונה נמחקה';

  @override
  String get personaCreatedToast => 'הפרסונה נוצרה';

  @override
  String personaCreateFailedToast(String error) {
    return 'יצירת הפרסונה נכשלה: $error';
  }

  @override
  String get personaChangeAvatar => 'שנה תמונת פרופיל';

  @override
  String get personaRemoveAvatar => 'הסר תמונת פרופיל';

  @override
  String get personaUploadAvatar => 'העלה תמונת פרופיל';

  @override
  String get personaTagsLabel => 'תגיות פרסונה';

  @override
  String get personaAutoTagDisabledLabel => 'לא לזהות את התגיות של פרסונה זו';

  @override
  String get personaAutoTagDisabledDescription =>
      'הקלדת אחת מהתגיות האלה לא תעביר לפרסונה זו. התגית תישלח כפי שנכתבה.';

  @override
  String get personaTagPrefixLabel => 'קידומת';

  @override
  String get personaTagSuffixLabel => 'סיומת';

  @override
  String get personaVisibilityLabel => 'נראות';

  @override
  String get personaVisibilityUnlisted => 'לא רשום';

  @override
  String get personaVisibilityPublic => 'ציבורי';

  @override
  String get personaVisibilityPrivate => 'פרטי';

  @override
  String get personaNameRequired => 'נא להזין שם תצוגה לפרסונה';

  @override
  String get personaNameTooLong =>
      'שם התצוגה של הפרסונה חייב להכיל עד 100 תווים';

  @override
  String get personaTagPrefixTooLong =>
      'קידומת התגית של הפרסונה חייבת להכיל עד 32 תווים';

  @override
  String get personaTagSuffixTooLong =>
      'סיומת התגית של הפרסונה חייבת להכיל עד 32 תווים';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'התגית \'$tag\' כבר בשימוש על ידי \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'הוספת חותמת זמן';

  @override
  String get chatAttachmentSendVoiceMessage => 'שלח הודעה קולית';

  @override
  String get timestampPickerTitle => 'הוספת חותמת זמן';

  @override
  String get timestampPickerInsert => 'הוספה';

  @override
  String get timestampCopied => 'חותמת הזמן הועתקה';

  @override
  String get timestampPickerTimeLabel => 'שעה';

  @override
  String get timestampPickerDateLabel => 'תאריך';

  @override
  String get timestampPickerTimeSectionLabel => 'שעה';

  @override
  String get timestampPickerTimezoneLabel => 'אזור זמן';

  @override
  String get timestampPickerFormatPreviewLabel => 'תצוגה מקדימה של הפורמט';

  @override
  String get timestampPickerNlpPlaceholder =>
      'לדוגמה: מחר ב-15:00, בעוד שעתיים, עכשיו';

  @override
  String get timestampPickerSearchTimezones => 'חיפוש אזורי זמן...';

  @override
  String get userProfileTimezoneSettingLabel => 'אזור זמן';

  @override
  String get userProfileTimezoneSettingDescription =>
      'משמש להצגת השעה המקומית שלך בפרופיל.';

  @override
  String get userProfileTimezoneNone => 'ללא';

  @override
  String get chatReactAs => 'הגב בתור...';

  @override
  String get emojiCopy => 'העתקת אימוג\'י';

  @override
  String get emojiCopyLink => 'העתקת קישור';

  @override
  String get emojiMarkFrequentlyUsed => 'סימון כנמצא בשימוש תדיר';

  @override
  String get emojiUnmarkFrequentlyUsed => 'ביטול הסימון כנמצא בשימוש תדיר';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'סימון כנמצא בשימוש תדיר אצל פרסונה זו';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'ביטול הסימון כנמצא בשימוש תדיר אצל פרסונה זו';

  @override
  String get personaSignatureEmojisLabel => 'אימוג\'י חתימה';

  @override
  String get personaSignatureEmojisDescription =>
      'תגובה עם אימוג\'י חתימה תגיב תמיד בתור פרסונה זו, ללא קשר לפרסונה הפעילה.';

  @override
  String get personaAddSignatureEmoji => 'הוסף אימוג\'י';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'אימוג\'י זה כבר נוסף כאימוג\'י חתימה';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'אימוג\'י החתימה כבר נמצא בשימוש על ידי הפרסונה \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'הסר אימוג\'י חתימה';

  @override
  String get signalBarLabel => 'סרגל אותות';

  @override
  String get signalBarShow => 'הצגת סרגל האותות';

  @override
  String get signalBarHide => 'הסתרת סרגל האותות';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'אף אחד לא הפעיל את האות הזה';

  @override
  String get signalBarReset => 'איפוס האות לכולם';

  @override
  String signalBarTurnOff(String name) {
    return 'כיבוי $name';
  }

  @override
  String get signalBarDmTurnOn => 'הפעלת סרגל האותות';

  @override
  String get signalBarDmTurnOff => 'כיבוי סרגל האותות';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'השתמשו ב-$domain עבור המופע שמוגדר כברירת מחדל, או בכתובת ה-URL המדויקת של מופע אחר.';
  }

  @override
  String get instanceResetToDefault => 'איפוס למופע ברירת המחדל';

  @override
  String get personaScopeTitle => 'הפרסונה חלה על';

  @override
  String get personaScopeGlobal => 'בכל מקום';

  @override
  String get personaScopeGlobalDescription => 'פרסונה אחת לכל הערוצים.';

  @override
  String get personaScopeChannel => 'בכל ערוץ';

  @override
  String get personaScopeChannelDescription =>
      'כל ערוץ שומר על הפרסונה שלו. ערוצים חדשים מתחילים כחשבון שלכם.';

  @override
  String get personaActiveForChannel => 'הפרסונה הפעילה לערוץ הזה';

  @override
  String get personaPickerChannelOnly => 'רק לערוץ הזה';

  @override
  String get personaProfilePrivate => 'הפרופיל של הפרסונה הזו פרטי.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'קובץ התמונה גדול מדי. בחר קובץ שגודלו קטן מ-$maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'חפש ב-KLIPY';

  @override
  String get appUpdateDownloadFailed => 'הורדת העדכון נכשלה';

  @override
  String get appUpdateInstallFailed => 'התקנת העדכון נכשלה';

  @override
  String get personaChangeMessageFailed => 'שינוי הפרסונה של ההודעה נכשל';

  @override
  String get personaActiveCleared => 'הפרסונה הפעילה נוקתה';

  @override
  String get klipyPoweredBy => 'מופעל על ידי KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'זוג התגיות \'$pattern\' כפול בפרסונה זו';
  }

  @override
  String personaAddTagPair(int count) {
    return 'הוספת זוג תגיות ($count/5)';
  }

  @override
  String get personaTagExampleText => 'טקסט';

  @override
  String get personaPreviewNameFallback => 'משתמש';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne נסגרה באופן בלתי צפוי. שיתוף נתוני קריסות ושגיאות אנונימיים עוזר לנו לתקן בעיות מהר יותר.';

  @override
  String get crashReportingSectionDescription =>
      'עזור לתקן באגים ב-Tyne באמצעות שיתוף נתוני קריסות וביצועים. האפשרות כבויה כברירת מחדל.';

  @override
  String get crashReportingDescription =>
      'הדיווחים נשלחים למערכת מעקב השגיאות של Tyne עצמה, גם כשאתה מחובר למופע אחר. הם לא כוללים שמות מופעים, מזהים או תוכן הודעות.';

  @override
  String get instanceStatusSignalLink => 'הצטרפו לצ׳אט שלנו ב-Signal לעדכונים';

  @override
  String get instanceOutageBody => 'מתבצע ניסיון להתחבר מחדש…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain נמצא בתחזוקה. Tyne תתחבר מחדש מעצמה ברגע שהוא יחזור.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'לא ניתן היה להריץ את /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'יש בעיה בסקריפט שלה.';

  @override
  String guildCommandOneLine(String name) {
    return 'מה שמקלידים אחרי /$name חייב להיכנס בשורה אחת.';
  }

  @override
  String get permissionCreateCommands => 'יצירת פקודות';

  @override
  String get permissionManageCommands => 'ניהול פקודות';

  @override
  String get permissionUseExternalCommands => 'שימוש בפקודות חיצוניות';

  @override
  String get permissionCreateCommandsDescription =>
      'יצירת פקודות לקהילה הזו, ועריכה או מחיקה של הפקודות שלך.';

  @override
  String get permissionManageCommandsDescription =>
      'עריכה או מחיקה של הפקודות של כל אחד בקהילה הזו.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'שימוש בפקודות מקהילות אחרות.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'שימוש בפקודות מקהילות אחרות בערוץ הזה.';

  @override
  String get guildSettingsCategoryMessageTools => 'כלי הודעות';

  @override
  String get guildSettingsCommands => 'פקודות';

  @override
  String get guildCommandsLoadFailed => 'לא ניתן היה לטעון את הפקודות.';

  @override
  String get guildCommandsSubtitle =>
      'הודעות שחברים יכולים לפרסם על ידי הקלדת /name.';

  @override
  String get guildCommandsSlots => 'מקומות לפקודות';

  @override
  String get guildCommandsNew => 'פקודה חדשה';

  @override
  String get guildCommandsSearch => 'חיפוש פקודות';

  @override
  String get guildCommandsEmptyTitle => 'אין פקודות';

  @override
  String get guildCommandsEmptyBody => 'לקהילה הזו אין עדיין פקודות.';

  @override
  String get guildCommandsSaved => 'הפקודות נשמרו';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'לא ניתן היה לשמור את /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'עריכת /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'למחוק את /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'אי אפשר לבטל את הפעולה. הודעות שנוצרו איתה עדיין מראות איזו פקודה יצרה אותן.';

  @override
  String get guildCommandDelete => 'מחק';

  @override
  String get guildCommandDeleteCommand => 'מחיקת הפקודה';

  @override
  String get guildCommandSectionCommand => 'פקודה';

  @override
  String get guildCommandName => 'שם';

  @override
  String get guildCommandNameInvalid =>
      'השתמשו באותיות קטנות, ספרות, - ו-_, עד 32 תווים.';

  @override
  String get guildCommandNameTaken =>
      'לפקודה אחרת או לפקודה מובנית כבר יש את השם הזה.';

  @override
  String get guildCommandDescription => 'תיאור';

  @override
  String get guildCommandSectionInput => 'קלט';

  @override
  String get guildCommandInputNone => 'ללא';

  @override
  String get guildCommandInputOptional => 'אופציונלי';

  @override
  String get guildCommandInputRequired => 'נדרש';

  @override
  String get guildCommandHint => 'רמז';

  @override
  String get guildCommandMessage => 'הודעה';

  @override
  String get guildCommandInsert => 'הוספה:';

  @override
  String get guildCommandInsertPerson => 'מי שמשתמש בה';

  @override
  String get guildCommandInsertInput => 'מה שהם מקלידים';

  @override
  String get guildCommandPreview => 'תצוגה מקדימה';

  @override
  String get guildCommandSampleInput => 'קלט לדוגמה';

  @override
  String guildCommandMadeWith(String name) {
    return 'נוצרה עם /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'רוקנו את תיבת ההודעה כדי להשתמש ב-/$name';
  }

  @override
  String get guildCommandEmptyMessage => 'זה לא יפרסם כלום, ולכן הפקודה תיכשל.';

  @override
  String get guildCommandUseScriptEditor => 'שימוש בעורך הסקריפטים';

  @override
  String get guildCommandUseBasicEditor => 'שימוש בעורך הבסיסי';

  @override
  String get guildCommandScript => 'סקריפט';

  @override
  String get guildCommandRunAgain => 'הרצה חוזרת';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'אין תגית בשם $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'אין מסנן בשם $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return 'הקטע $name אף פעם לא נסגר.';
  }

  @override
  String get guildCommandIssueTooLong => 'הסקריפט ארוך מדי.';

  @override
  String get guildCommandIssueTooLarge => 'הסקריפט יוצר יותר מדי טקסט.';

  @override
  String get guildCommandIssueTooSlow => 'הרצת הסקריפט ארכה יותר מדי זמן.';

  @override
  String get guildCommandIssueInvalid => 'אי אפשר לקרוא את החלק הזה.';

  @override
  String get guildCommandIssueFailed => 'החלק הזה נעצר עם שגיאה.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'שורה $line, עמודה $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'מדריך סקריפטים';

  @override
  String get guildCommandReferencePerson => 'מי שמשתמש בה, כאזכור';

  @override
  String get guildCommandReferencePersonName => 'השם של מי שמשתמש בה';

  @override
  String get guildCommandReferenceTarget => 'האדם הראשון שמוזכר, אם יש';

  @override
  String get guildCommandReferenceTargetName => 'השם של אותו אדם';

  @override
  String get guildCommandReferenceChannel => 'הערוץ, כאזכור';

  @override
  String get guildCommandReferenceCommunity => 'השם של הקהילה הזו';

  @override
  String get guildCommandExampleRandom => 'בחירת אפשרות אחת באקראי';

  @override
  String get guildCommandExampleDepends => 'שינוי ההודעה לפי מה שהקלידו';

  @override
  String get guildCommandExampleOneWord => 'בחירת מילה אחת באקראי';

  @override
  String get guildCommandExampleWordForNumber => 'בחירת המילה לפי מספר';

  @override
  String get guildCommandExampleOrdinal => 'כתיבת מספר כמו 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'המדריך המלא לסקריפטים';

  @override
  String get guildCommandCounters => 'מונים';

  @override
  String get guildCommandCounterAdd => 'הוספת מונה';

  @override
  String get guildCommandCounterSeparately => 'ספירה נפרדת לכל:';

  @override
  String get guildCommandCounterPersonMentioned => 'האדם שאוזכר';

  @override
  String get guildCommandCounterChannel => 'ערוץ';

  @override
  String get guildCommandCounterPersonas => 'ספירה נפרדת של פרסונות';

  @override
  String get guildCommandCounterRemove => 'הסרת מונה';

  @override
  String get guildCommandCounterReset => 'איפוס ספירות';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'לאפס את הספירות של $name? אי אפשר לבטל פעולה זו.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'יש להשתמש באותיות לטיניות קטנות, ספרות ו־_, להתחיל באות ולבחור שם שסקריפטים לא משתמשים בו.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'אפשר להשתמש בו בסקריפט בתור $variable. כל הרצה מוסיפה אחד קודם, כך שההרצה הראשונה קוראת 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'התראה על כל הודעה';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'כשהאפשרות כבויה, שיחה פעילה מתריעה פעם אחת ואז מתעדכנת בשקט עד שתקרא אותה או תסגור אותה.';

  @override
  String personaGalleryTitle(int count) {
    return 'פרסונות ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'חיפוש בפרסונות של $name';
  }

  @override
  String get personaGallerySearchOwn => 'חיפוש בפרסונות שלכם';

  @override
  String get personaGallerySortBy => 'מיון לפי';

  @override
  String get personaGallerySortName => 'שם (א–ת)';

  @override
  String get personaGallerySortMostUsed => 'הנפוצות ביותר';

  @override
  String get personaGallerySortRecentlyUsed => 'בשימוש לאחרונה';

  @override
  String get personaGalleryViewGallery => 'גלריה';

  @override
  String get personaGalleryViewList => 'רשימה';

  @override
  String get personaGalleryViewAvatars => 'תמונות פרופיל';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות',
      two: '$count פרסונות',
      one: 'פרסונה אחת',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown מתוך $total פרסונות';
  }

  @override
  String get personaGalleryNoMatch => 'אין פרסונות שתואמות לחיפוש.';

  @override
  String get personaGalleryLoadFailed => 'לא ניתן היה לטעון את הפרסונות.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות ציבוריות',
      two: '$count פרסונות ציבוריות',
      one: 'פרסונה ציבורית אחת',
    );
    return 'אחרים רואים $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'הצגת לא רשומות ופרטיות';

  @override
  String get personaGalleryManage => 'ניהול פרסונות';

  @override
  String get personaGalleryNonePublic =>
      'אף אחת מהפרסונות שלכם עדיין לא ציבורית. אחרים יראו פרסונה כאן אחרי שתגדירו את הנראות שלה כ\"ציבורי\".';

  @override
  String get personaGalleryNoBio => 'עדיין אין ביו.';

  @override
  String personaGalleryCreated(String date) {
    return 'נוצרה ב-$date';
  }

  @override
  String get personaBulkSelect => 'בחירה';

  @override
  String get personaBulkSelectAll => 'בחירת הכול';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count נבחרו';
  }

  @override
  String get personaFilterAll => 'הכול';

  @override
  String get personaBulkMakePublic => 'הפיכה לציבוריות';

  @override
  String get personaBulkMakeUnlisted => 'הפיכה ללא רשומות';

  @override
  String get personaBulkMakePrivate => 'הפיכה לפרטיות';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות לציבוריות',
      two: '$count פרסונות לציבוריות',
      one: 'פרסונה אחת לציבורית',
    );
    return 'להפוך $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות לפרטיות',
      two: '$count פרסונות לפרטיות',
      one: 'פרסונה אחת לפרטית',
    );
    return 'להפוך $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות',
      two: '$count פרסונות',
      one: 'פרסונה אחת',
    );
    return 'למחוק $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'אחרים יראו אותן ברשימת הפרסונות שלכם ויוכלו לפתוח את הפרופילים שלהן. אפשר לשנות זאת בחזרה בכל עת.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'הפרופילים שלהן יוסתרו מאחרים. השמות והאווטרים שלהן ימשיכו להופיע בהודעות ובתגובות שלהן.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'אפשר לשחזר פרסונות שנמחקו בהמשך דרך הגדרות › פרסונות, תחת \"פרסונות שנמחקו\".';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות ציבוריות עכשיו',
      two: '$count פרסונות ציבוריות עכשיו',
      one: 'פרסונה אחת ציבורית עכשיו',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות לא רשומות עכשיו',
      two: '$count פרסונות לא רשומות עכשיו',
      one: 'פרסונה אחת לא רשומה עכשיו',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות פרטיות עכשיו',
      two: '$count פרסונות פרטיות עכשיו',
      one: 'פרסונה אחת פרטית עכשיו',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count פרסונות נמחקו',
      two: '$count פרסונות נמחקו',
      one: 'פרסונה אחת נמחקה',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'לא ניתן היה לשנות את הפרסונות. נסו שוב.';

  @override
  String get personaFilterEmpty => 'אין כאן פרסונות.';

  @override
  String get personaGalleryChooseFeatured => 'בחירת פרסונות להצגה';

  @override
  String get personaUndo => 'ביטול';

  @override
  String get personaReactionsTitle => 'הריאקציות שלך';

  @override
  String get personaReactionsEveryoneElse => 'כל השאר';

  @override
  String get personaReactionsCurrent => 'נוכחי';

  @override
  String get personaReactionsAccount => 'חשבון';

  @override
  String get personaReactionsSomeoneElse => 'הגב בתור מישהו אחר...';

  @override
  String get personaReactionsDone => 'בוצע';

  @override
  String get personaSettingsReactionsHeader => 'ריאקציות';

  @override
  String get personaSettingsMultiReactions => 'הגב בתור כמה פרסונות בבת אחת';

  @override
  String get personaDuplicateButton => 'שכפול פרסונה';

  @override
  String personaCopyOf(String name) {
    return 'עותק של $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שיחות',
      two: 'שתי שיחות',
      one: 'שיחה אחת',
    );
    return 'האותות שלכם בכל מקום · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שיחות',
      two: 'שתי שיחות',
      one: 'שיחה אחת',
    );
    return 'הפעלה בכל מקום ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'הפעלת $label בכל מקום';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'כיבוי הכול';

  @override
  String get signalsEverywhereRestore => 'שחזור…';

  @override
  String get signalsEverywhereNone => 'אף אחד מהאותות שלכם לא מופעל באף מקום.';

  @override
  String get signalsRestoreTitle => 'לשחזר את האותות שלכם?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'מחזיר את מה שהיה מופעל לפני הפעלת $label בכל מקום ב-$time. מה שמופעל שם עכשיו ייכבה.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'מחזיר את מה שהיה מופעל לפני כיבוי הכול ב-$time. מה שמופעל שם עכשיו ייכבה.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'מחזיר את מה שהיה מופעל לפני השחזור האחרון ב-$time. מה שמופעל שם עכשיו ייכבה.';
  }

  @override
  String get signalsRestoreNow => 'עכשיו';

  @override
  String get signalsRestoreAfter => 'אחרי';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'לא נכללו, כי כבר אין לכם אפשרות לכתוב שם: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'שחזור';

  @override
  String get signalsRestoreUnavailable =>
      'לא ניתן היה לטעון מה השחזור ישנה. נסו שוב.';

  @override
  String get signalsRestoreNothing => 'אין מה לשחזר.';

  @override
  String get signalsProfileMenu => 'אותות';

  @override
  String get signalsEverywhereTurnOffChat => 'כיבוי האותות';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'מחזיר את מה שהיה מופעל לפני השינוי האחרון בכל מקום ב-$time. מה שמופעל שם עכשיו ייכבה.';
  }

  @override
  String get personaCopyBadge => 'פרסונה חדשה';

  @override
  String get deletedPersonasTitle => 'פרסונות שנמחקו';

  @override
  String get deletedPersonasDescription =>
      'פרסונות שנמחקו עדיין מוצגות בהודעות הישנות שלהן, אבל אי אפשר לבחור בהן והן לא נספרות במגבלה שלכם. שחזור של פרסונה מחזיר את אותה פרסונה, עם ההיסטוריה שלה.';

  @override
  String get deletedPersonasShow => 'הצגת פרסונות שנמחקו';

  @override
  String get deletedPersonasLoadFailed =>
      'לא ניתן היה לטעון את הפרסונות שנמחקו.';

  @override
  String get deletedPersonasEmpty => 'אין פרסונות שנמחקו.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'נמחקה בתאריך $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count שימושים',
      two: 'שני שימושים',
      one: 'שימוש אחד',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'שחזור';

  @override
  String personaRestored(String name) {
    return '$name שוב כאן.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'חזרה בלי $items: הם שייכים עכשיו לפרסונה אחרת.';
  }

  @override
  String get personaRestoreFailed => 'לא ניתן היה לשחזר את הפרסונה.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'שחזור $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'מדבקות שומרות על הגודל המקורי שלהן, עד 2048 פיקסלים בכל צד, וצריכות להיות קטנות מ-$maxSize. תמונות סטטיות גדולות יותר יוקטנו ויידחסו באופן אוטומטי. מדבקות מונפשות וקבצי SVG צריכים לעמוד במגבלה כבר מראש.';
  }

  @override
  String get importedUserTag => 'מיובא';

  @override
  String get importedUserTooltip =>
      'ממלא מקום למישהו שאינו ב-Tyne: ההודעות האלה יובאו מ-Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name לא נמצא/ת ב-Tyne: השיחה הזו יובאה מ-Discord, והודעות חדשות לא יגיעו אליו/ה.';
  }

  @override
  String get guildEmojiSortAndGroup => 'מיון וקיבוץ';

  @override
  String get guildEmojiSortName => 'שם (א–ת)';

  @override
  String get guildEmojiSortRecent => 'נוספו לאחרונה';

  @override
  String get guildEmojiGroupSplit => 'לא מונפשים ומונפשים בנפרד';

  @override
  String get guildEmojiGroupTogether => 'הכול ברשימה אחת';

  @override
  String guildEmojiAllSection(int count) {
    return 'אימוג\'י ($count)';
  }

  @override
  String get forwardAs => 'העברה בתור';

  @override
  String forwardAsName(String name) {
    return 'העברה בתור $name';
  }

  @override
  String get personaGroupNew => 'קבוצה חדשה';

  @override
  String get personaGroupNameLabel => 'שם הקבוצה';

  @override
  String get personaGroupCreate => 'יצירת קבוצה';

  @override
  String get personaGroupRename => 'שינוי שם הקבוצה';

  @override
  String get personaGroupDelete => 'מחיקת הקבוצה';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'למחוק את הקבוצה \"$name\"? הפרסונות שבה יישמרו.';
  }

  @override
  String get personaGroupNone => 'לא בקבוצה';

  @override
  String get personaGroups => 'קבוצות';

  @override
  String get personaGroupAddTo => 'הוספה לקבוצה';

  @override
  String get personaGroupNewEllipsis => 'קבוצה חדשה…';

  @override
  String get personaGroupSelectMembers => 'בחירת הפרסונות שבה';

  @override
  String get personaGroupsDone => 'סיום';

  @override
  String personaGroupOptions(String name) {
    return 'אפשרויות עבור $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'הסרה מ־“$name”';
  }

  @override
  String get personaGroupFailed => 'לא ניתן היה לשנות את הקבוצות. נסו שוב.';

  @override
  String get personaMentionableByLabel => 'מי יכול לאזכר';

  @override
  String get personaMentionableByEveryone => 'כולם';

  @override
  String get personaMentionableBySelf => 'רק אתם';

  @override
  String get personaMentionableByNobody => 'אף אחד';

  @override
  String get personaMentionableByEveryoneDescription =>
      'כל אחד יכול למצוא את הפרסונה הזו בהקלדת @ או בחיפוש.';

  @override
  String get personaMentionableBySelfDescription =>
      'רק החשבון שלכם מוצא אותה בהקלדת @ או בחיפוש.';

  @override
  String get personaMentionableByNobodyDescription =>
      'מוסתרת מהצעות @ וממסנני חיפוש, גם אצלכם. היא עדיין יכולה לדבר, והפרופיל שלה נקבע לפי הנראות.';

  @override
  String get personaMentionableByFollows => 'לפי הנראות עד שתבחרו.';

  @override
  String get personaMentionableByFollowVisibility => 'לפי הנראות';

  @override
  String get personaBulkMentions => 'אזכורים';

  @override
  String get personaBulkMentionsEveryone => 'לאפשר אזכורים לכולם';

  @override
  String get personaBulkMentionsSelf => 'לאפשר אזכורים רק לכם';

  @override
  String get personaBulkMentionsNobody => 'לא לאפשר אזכורים לאף אחד';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'כולם יכולים עכשיו לאזכר $count פרסונות',
      two: 'כולם יכולים עכשיו לאזכר $count פרסונות',
      one: 'כולם יכולים עכשיו לאזכר פרסונה אחת',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'רק אתם יכולים עכשיו לאזכר $count פרסונות',
      two: 'רק אתם יכולים עכשיו לאזכר $count פרסונות',
      one: 'רק אתם יכולים עכשיו לאזכר פרסונה אחת',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'אף אחד לא יכול עכשיו לאזכר $count פרסונות',
      two: 'אף אחד לא יכול עכשיו לאזכר $count פרסונות',
      one: 'אף אחד לא יכול עכשיו לאזכר פרסונה אחת',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'אזכורים של $count פרסונות נקבעים עכשיו לפי הנראות',
      two: 'אזכורים של $count פרסונות נקבעים עכשיו לפי הנראות',
      one: 'אזכורים של פרסונה אחת נקבעים עכשיו לפי הנראות',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'אף אחד לא מקבל את הפרסונה הזו בהצעות אזכור';

  @override
  String get bookmarkRemoveConfirmDescription => 'להסיר את הסימנייה הזו?';

  @override
  String get chatAudioViewCover => 'הצגת העטיפה';

  @override
  String get mediaViewerShowControls => 'הצגת הפקדים';

  @override
  String get mediaViewerHideControls => 'הסתרת הפקדים';

  @override
  String get personaBlockButton => 'חסימה';

  @override
  String get personaUnblockButton => 'בטל חסימה';

  @override
  String get personaBlockConfirmTitle => 'חסימת פרסונה';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'לחסום את $personaName? ההודעות שלה יקופלו, כמו של משתמש חסום. הפרסונות האחרות של $ownerName לא יושפעו.';
  }

  @override
  String get personaUnblockConfirmTitle => 'ביטול חסימת פרסונה';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'לבטל את החסימה של $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'לא ניתן היה לחסום את הפרסונה. אפשר לנסות שוב.';

  @override
  String get personaUnblockFailed =>
      'לא ניתן היה לבטל את חסימת הפרסונה. אפשר לנסות שוב.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'הוספת רווח אחרי אימוג\'י';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'כבו כדי להצמיד אימוג\'ים זה לזה, לתמונות שמורכבות מכמה אימוג\'ים.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'ריווח אימוג\'י';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'מדיניות הפרטיות של אפליקציית Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'אין חיבור לאינטרנט. Tyne תתחבר מחדש כשהחיבור יחזור.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'תוכן 18+ כבוי ב-iPhone וב-iPad. כדי לצפות כאן בקהילות ובערוצים שמסומנים 18+, פתח את Tyne בדפדפן או במחשב, עבור אל \"פרטיות\" בהגדרות והפעל את \"אפשר תוכן 18+ ב-iPhone וב-iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'כדי לבחור כאן \"הצגה\", פתח את Tyne בדפדפן או במחשב, עבור אל \"פרטיות\" בהגדרות והפעל את \"אפשר תוכן 18+ ב-iPhone וב-iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'נראה שנעשה שימוש ב-$processor. הוספת העיבוד של Tyne מעליו עלולה לגרום לתנודות בעוצמה או לעיוות. קלט ישיר מעביר את האודיו שלך ללא שינוי.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'המסירה ברקע מוגבלת. אפשר ל-Tyne לפעול ברקע כדי שההתראות יגיעו בזמן';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'הדוחות כוללים יומני קריסה, שגיאות, נתוני ביצועים, זמני בקשות רשת ואת המסכים וההקשות שהובילו לבעיה, ומקושרים למזהה אקראי של ההתקנה הזו. הם אף פעם לא כוללים תוכן הודעות, והם נשלחים רק למערכת מעקב השגיאות של Tyne עצמה. אפשר לכבות את זה בכל עת.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'המופע הזה לא מעודכן עבור האפליקציה. בקש ממי שמפעיל את $domain לעדכן אותו.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain מריץ גרסת שרת חדשה יותר ממה שהאפליקציה הזו תומכת בה. עדכן את האפליקציה ונסה שוב.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain לא משתמש בחיבור מאובטח (https). Tyne מתחברת דרך http רק למופעים ברשת המקומית שלך.';
  }

  @override
  String get assistantNeedsLoginTyne => 'פתח את Tyne והיכנס קודם.';

  @override
  String get assistantNotFoundTyne => 'Tyne לא מצאה את זה.';

  @override
  String get assistantFailedTyne => 'Tyne לא הצליחה להשלים זאת.';

  @override
  String get assistantOkOpenedTyne => 'פותח את Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne מבקשת את קוד ה-PIN שלך אחרי שהייתה ברקע למשך הזמן שבחרת. נעילת האפליקציה חלה על כל החשבונות במכשיר הזה.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne תיפתח בלי לבקש את קוד ה-PIN שלך.';

  @override
  String get appLockUnlockTitleTyne => 'ביטול הנעילה של Tyne';

  @override
  String get appLockBiometricReasonTyne => 'ביטול הנעילה של Tyne';

  @override
  String get appLockRowDescriptionTyne => 'דרישת קוד PIN לפתיחת Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'מופעלת. ננעלת ברגע שיוצאים מ-Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'דרישת קוד PIN או $method לפתיחת Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'עדיין אי אפשר להצטרף לבמה הזו מהחיבור הזה. הפעל מחדש את Tyne ונסה שוב.';

  @override
  String messageA11yAccount(String name) {
    return 'חשבון: $name';
  }

  @override
  String get personaRemoveTagPair => 'הסרת זוג תגיות';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne שומרת כל מועדף כקובץ בטלפון הזה ומעדכנת את העותקים כשמוסיפים או מסירים מועדפים. אם הקובץ המקורי של מועדף כבר לא זמין, אפשר לשחזר אותו מהעותק הזה.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne שומרת כל מועדף כקובץ בתיקייה שבוחרים ומעדכנת את התיקייה כשמוסיפים או מסירים מועדפים. אם הקובץ המקורי של מועדף כבר לא זמין, אפשר לשחזר אותו מהעותק הזה.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'הארכיון הזה נוצר בגרסה חדשה יותר של Tyne. יש לעדכן את האפליקציה ולנסות שוב.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'לא ניתן לקרוא את הקובץ. יש לבחור ארכיון מועדפים של Tyne (.zip) או רשימת קישורים (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne לא הצליחה לשמור עותקים בטלפון הזה. יש לנסות שוב.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne לא מוצאת את התיקייה. יש לחבר מחדש את הכונן או לבחור תיקייה אחרת.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'ל-Tyne אין הרשאה לכתוב בתיקייה הזו. יש לבחור תיקייה אחרת או לשנות את ההרשאות שלה.';

  @override
  String get backupCodesGenerateNew => 'יצירת קודים חדשים';

  @override
  String get backupCodesGenerateNewDescription =>
      'קבלת סט חדש של קודי גיבוי לשחזור החשבון. הקודים הישנים יפסיקו לעבוד.';

  @override
  String get backupCodesRegenerateTitle => 'יצירה מחדש של קודי גיבוי';

  @override
  String get backupCodesRegenerateDescription =>
      'פעולה זו תבטל את קודי הגיבוי הקיימים שלך ותיצור קודים חדשים.';

  @override
  String get discardChangesTitle => 'לבטל את השינויים שלא נשמרו?';

  @override
  String get discardChangesDescription =>
      'השינויים לא נשמרו. אחרי הביטול לא ניתן יהיה לשחזר אותם.';

  @override
  String get discardChangesKeepEditing => 'להמשיך לערוך';

  @override
  String get discardChangesConfirm => 'ביטול השינויים';

  @override
  String personaDraftRestored(String time) {
    return 'השינויים שלא נשמרו שוחזרו ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'השינויים שלא נשמרו שוחזרו ($time), בלי התמונות החדשות.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'הישארו מחוברים לכמה חשבונות בו־זמנית, ב־Tyne ובמופעים אחרים, עם סרגל חשבונות, מעבר מהיר בין חשבונות ותיבת דואר נכנס אחת לכולם.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne מתחברת מחדש. אפשר לנסות שוב כשהחיבור יחזור.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'החיבור נותק לרגע. Tyne מחזירה אותך לשיחה.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne לא הגיבה בזמן לבקשת ההצטרפות.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne לא הצליחה להתחבר לשרת הקול.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'ייתכן שהערוץ מלא, או שנדרשת בו גרסה חדשה יותר של Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne עמוסה ולא הצליחה להכין את $filename. יש לנסות שוב בעוד רגע.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'לא ניתן היה לשלוח את $filename. Tyne מסירה מתמונות ומסרטונים פרטים נסתרים, כמו מיקום, ולא הצליחה לעשות זאת בקובץ הזה. אפשר לנסות לשמור עותק חדש בפורמט PNG או JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'לא ניתן היה לשלוח את $filename. Tyne מסירה מתמונות ומסרטונים פרטים נסתרים, כמו מיקום, ולא הצליחה לעשות זאת בקובץ הזה. אפשר לנסות להמיר אותו לפורמט אחר.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'שמירת אימוג\'ים ותמונות פרופיל שלא בשימוש למשך';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'כולל אייקונים של קהילות.';

  @override
  String get advancedSettingKeepSmallImagesYear => 'שנה';

  @override
  String get voiceMinimizeOwnPicture => 'מזעור התמונה שלי';

  @override
  String get voiceShowOwnPicture => 'הצגת התמונה שלי';
}
