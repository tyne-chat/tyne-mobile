// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class ForkLocalizationsBg extends ForkLocalizations {
  ForkLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Промяна на персона';

  @override
  String get chatAttachmentPanelVoice => 'Гласово';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Бутон за бързо превключване';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Замяна на бутона за гласово съобщение с бърз превключвател за по-лесна навигация';

  @override
  String get userSettingsCheckForUpdates => 'Проверка за актуализации';

  @override
  String get userSettingsCheckingForUpdates => 'Проверка за актуализации…';

  @override
  String get userSettingsAppUpToDate => 'Tyne е актуален';

  @override
  String get userSettingsUpdateAvailableTitle => 'Налична е актуализация';

  @override
  String get userSettingsUpdateDownloadAction => 'Изтегляне и инсталиране';

  @override
  String get userSettingsUpdateInstallAction => 'Инсталиране на актуализацията';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Изтегляне на актуализация ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Неуспешна проверка или изтегляне на актуализация.';

  @override
  String get personaSelectTitle => 'Изберете персона';

  @override
  String get personaSettingsHeader => 'Настройки на персоните';

  @override
  String get personaManageAction => 'Управление';

  @override
  String get personaSearchPlaceholder =>
      'Търсене на персони, тагове, местоимения...';

  @override
  String get personaModeManual => 'Ръчно';

  @override
  String get personaModeLast => 'Последно използвана';

  @override
  String get personaModeManualDescription =>
      'Винаги се изпраща като избраната персона до извършване на промяна.';

  @override
  String get personaModeLastDescription =>
      'Автоматично превключва към персоната, използвана в последното ви съобщение.';

  @override
  String get personaRecentHeader => 'СКОРОШНИ ПЕРСОНИ';

  @override
  String personaAllHeader(int count) {
    return 'ВСИЧКИ ПЕРСОНИ ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'РЕЗУЛТАТИ ОТ ТЪРСЕНЕТО ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Основен акаунт (По подразбиране)';

  @override
  String get personaEmptyState =>
      'Все още няма конфигурирани персони. Създайте в „Управление на персони“.';

  @override
  String get personaEmptySearch => 'Няма намерени съвпадащи персони.';

  @override
  String get personaEditTitle => 'Редактиране на персона';

  @override
  String get personaCreateTitle => 'Създаване на персона';

  @override
  String get personaDisplayNameLabel => 'Показвано име';

  @override
  String get personaPronounsLabel => 'Местоимения';

  @override
  String get personaPronounsHint => 'напр. те/тях';

  @override
  String get personaAliasesLabel => 'Псевдоними';

  @override
  String get personaAliasLabel => 'Псевдоним';

  @override
  String get personaAliasesHelp =>
      'Други имена, по които да намерите тази персона';

  @override
  String personaAddAlias(int count, int max) {
    return 'Добавяне на псевдоним ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Премахване на псевдонима';

  @override
  String get personaBioHint => 'Разкажете на другите за тази персона...';

  @override
  String get personaUpdatedToast => 'Персоната е обновена';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Неуспешно обновяване на персоната: $error';
  }

  @override
  String get personaSectionTitle => 'Персони';

  @override
  String get personaDisplayNameHint => 'Име на персоната';

  @override
  String personaSendingAsTag(String name) {
    return 'Изпращане като $name (Разпознато по таг)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Изпращане като $name (Фиксирано)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Изпращане като $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Публикуване като $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Изпращане като @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Не е изпратено: персоните ви още не са заредени.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Не е изпратено: персоните ви още не са заредени. Да се изпрати ли като @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Изпрати въпреки това';

  @override
  String get personaMainAccount => 'Основен акаунт';

  @override
  String get personaEditPersona => 'Редактиране на персона';

  @override
  String get userSettingsNavPersonas => 'Персони';

  @override
  String get personaSettingsDescription =>
      'Конфигурирайте режима на активна персона, персонализирания таг за показване и управлявайте отделни персони.';

  @override
  String get personaDisplayTagSection => 'Таг за показване';

  @override
  String get personaDisplayTagDescription =>
      'Тагът за показване ще се появява до имената на всички персони в съобщенията. Ако няма зададен таг, ще се показва профилната снимка на вашия акаунт.';

  @override
  String get personaDisplayTagLabel => 'Текст на тага за показване';

  @override
  String get personaDisplayTagHint => 'напр. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Икона на тага за показване';

  @override
  String get personaUploadTagIcon => 'Качване на икона';

  @override
  String get personaChangeTagIcon => 'Смяна на икона';

  @override
  String get personaRemoveTagIcon => 'Премахване на икона';

  @override
  String get personaChatPreviewTitle => 'Предварителен преглед на чата';

  @override
  String get personaChatPreviewSampleMessage =>
      'Здравейте! Това е предварителен преглед как изглеждат съобщенията с вашия таг за показване и активна персона.';

  @override
  String get personaListTitle => 'Конфигурирани персони';

  @override
  String get personaAddButton => 'Добавяне на персона';

  @override
  String get personaActiveBadge => 'Активен';

  @override
  String get personaMakeActive => 'Задаване като активна';

  @override
  String get personaDeleteTitle => 'Изтриване на персона';

  @override
  String personaDeleteMessage(String name) {
    return 'Наистина ли искате да изтриете „$name“? По-късно можете да възстановите изтритите персони от „Изтрити персони“ в Настройки › Персони.';
  }

  @override
  String get personaDeleteConfirm => 'Изтриване';

  @override
  String get personaDeletedToast => 'Персоната е изтрита';

  @override
  String get personaCreatedToast => 'Персоната е създадена';

  @override
  String personaCreateFailedToast(String error) {
    return 'Неуспешно създаване на персона: $error';
  }

  @override
  String get personaChangeAvatar => 'Смяна на аватара';

  @override
  String get personaRemoveAvatar => 'Премахване на аватара';

  @override
  String get personaUploadAvatar => 'Качване на аватар';

  @override
  String get personaTagsLabel => 'Тагове на персона';

  @override
  String get personaAutoTagDisabledLabel =>
      'Без разпознаване на таговете на тази персона';

  @override
  String get personaAutoTagDisabledDescription =>
      'Въвеждането на някой от тези тагове няма да превключи към тази персона. Тагът се изпраща както е написан.';

  @override
  String get personaTagPrefixLabel => 'Префикс';

  @override
  String get personaTagSuffixLabel => 'Суфикс';

  @override
  String get personaVisibilityLabel => 'Видимост';

  @override
  String get personaVisibilityUnlisted => 'Скрита';

  @override
  String get personaVisibilityPublic => 'Публична';

  @override
  String get personaVisibilityPrivate => 'Лична';

  @override
  String get personaNameRequired => 'Моля, въведете екранно име на персоната';

  @override
  String get personaNameTooLong =>
      'Екранното име на персоната трябва да е до 100 знака';

  @override
  String get personaTagPrefixTooLong =>
      'Префиксът на тага на персоната трябва да е до 32 знака';

  @override
  String get personaTagSuffixTooLong =>
      'Суфиксът на тага на персоната трябва да е до 32 знака';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Тагът \'$tag\' вече се използва от \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Вмъкване на клеймо за време';

  @override
  String get chatAttachmentSendVoiceMessage => 'Изпращане на гласово съобщение';

  @override
  String get timestampPickerTitle => 'Вмъкване на клеймо за време';

  @override
  String get timestampPickerInsert => 'Вмъкване';

  @override
  String get timestampCopied => 'Клеймото за време е копирано';

  @override
  String get timestampPickerTimeLabel => 'Час';

  @override
  String get timestampPickerDateLabel => 'ДАТА';

  @override
  String get timestampPickerTimeSectionLabel => 'ЧАС';

  @override
  String get timestampPickerTimezoneLabel => 'ЧАСОВА ЗОНА';

  @override
  String get timestampPickerFormatPreviewLabel => 'ПРЕГЛЕД НА ФОРМАТА';

  @override
  String get timestampPickerNlpPlaceholder =>
      'напр. утре в 15:00, след 2 часа, сега';

  @override
  String get timestampPickerSearchTimezones => 'Търсене на часови зони...';

  @override
  String get userProfileTimezoneSettingLabel => 'Часова зона';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Използва се за показване на вашето местно време в профила.';

  @override
  String get userProfileTimezoneNone => 'Няма';

  @override
  String get chatReactAs => 'Реагиране като...';

  @override
  String get emojiCopy => 'Копирай емоджи';

  @override
  String get emojiCopyLink => 'Копирай линка';

  @override
  String get emojiMarkFrequentlyUsed => 'Маркиране като често използвано';

  @override
  String get emojiUnmarkFrequentlyUsed =>
      'Премахване на маркировката „Често използвано“';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Маркиране като често използвано от тази персона';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Премахване на маркировката „Често използвано от тази персона“';

  @override
  String get personaSignatureEmojisLabel => 'Подписни емоджита';

  @override
  String get personaSignatureEmojisDescription =>
      'Реагирането с подписано емоджи винаги ще реагира като тази персона, независимо от активната персона.';

  @override
  String get personaAddSignatureEmoji => 'Добавяне на емоджи';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Това емоджи вече е добавено като подписано емоджи';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Подписаното емоджи вече се използва от персона \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Премахване на подписано емоджи';

  @override
  String get signalBarLabel => 'Лента със сигнали';

  @override
  String get signalBarShow => 'Показване на лентата със сигнали';

  @override
  String get signalBarHide => 'Скриване на лентата със сигнали';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Никой не е включил този сигнал';

  @override
  String get signalBarReset => 'Нулиране на сигнала за всички';

  @override
  String signalBarTurnOff(String name) {
    return 'Изключване на $name';
  }

  @override
  String get signalBarDmTurnOn => 'Включване на лентата със сигнали';

  @override
  String get signalBarDmTurnOff => 'Изключване на лентата със сигнали';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Използвайте $domain за инстанцията по подразбиране или точния URL адрес на друга инстанция.';
  }

  @override
  String get instanceResetToDefault =>
      'Възстановяване до инстанцията по подразбиране';

  @override
  String get personaScopeTitle => 'Персоната важи за';

  @override
  String get personaScopeGlobal => 'Навсякъде';

  @override
  String get personaScopeGlobalDescription => 'Една персона за всички канали.';

  @override
  String get personaScopeChannel => 'Във всеки канал';

  @override
  String get personaScopeChannelDescription =>
      'Всеки канал пази своя персона. Новите канали започват с вашия акаунт.';

  @override
  String get personaActiveForChannel => 'Активна персона за този канал';

  @override
  String get personaPickerChannelOnly => 'Само за този канал';

  @override
  String get personaProfilePrivate => 'Профилът на тази персона е частен.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Файлът с изображение е твърде голям. Моля, изберете файл, по-малък от $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Търсене в KLIPY';

  @override
  String get appUpdateDownloadFailed =>
      'Актуализацията не можа да бъде изтеглена';

  @override
  String get appUpdateInstallFailed =>
      'Актуализацията не можа да бъде инсталирана';

  @override
  String get personaChangeMessageFailed =>
      'Персоната на съобщението не можа да бъде променена';

  @override
  String get personaActiveCleared => 'Активната персона е изчистена';

  @override
  String get klipyPoweredBy => 'С технологията на KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Дублирана двойка тагове \'$pattern\' при тази персона';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Добавяне на двойка тагове ($count/5)';
  }

  @override
  String get personaTagExampleText => 'текст';

  @override
  String get personaPreviewNameFallback => 'Потребител';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne се затвори неочаквано. Споделянето на анонимни данни за сривове и грешки ни помага да отстраняваме проблемите по-бързо.';

  @override
  String get crashReportingSectionDescription =>
      'Помогнете за отстраняването на грешки в Tyne, като споделяте данни за сривове и производителност. По подразбиране е изключено.';

  @override
  String get crashReportingDescription =>
      'Отчетите отиват в собствената система за проследяване на грешки на Tyne, дори когато сте влезли в друга инстанция. Те не съдържат имена на инстанции, идентификатори или съдържание на съобщения.';

  @override
  String get instanceStatusSignalLink =>
      'Присъединете се към чата ни в Signal за новини';

  @override
  String get instanceOutageBody => 'Опит за повторно свързване…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain е в процес на поддръжка. Tyne ще се свърже отново сам, щом се върне.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return '/$name не можа да бъде изпълнена: $detail';
  }

  @override
  String get guildCommandBroken => 'Скриптът ѝ има проблем.';

  @override
  String guildCommandOneLine(String name) {
    return 'Текстът след /$name трябва да се побира на един ред.';
  }

  @override
  String get permissionCreateCommands => 'Създаване на команди';

  @override
  String get permissionManageCommands => 'Управление на команди';

  @override
  String get permissionUseExternalCommands => 'Използване на външни команди';

  @override
  String get permissionCreateCommandsDescription =>
      'Създаване на команди за тази общност и редактиране или изтриване на собствените.';

  @override
  String get permissionManageCommandsDescription =>
      'Редактиране или изтриване на командите на всеки в тази общност.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Използване на команди от други общности.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Използване на команди от други общности в този канал.';

  @override
  String get guildSettingsCategoryMessageTools => 'Инструменти за съобщения';

  @override
  String get guildSettingsCommands => 'Команди';

  @override
  String get guildCommandsLoadFailed =>
      'Командите не можаха да бъдат заредени.';

  @override
  String get guildCommandsSubtitle =>
      'Съобщения, които членовете могат да публикуват, като напишат /name.';

  @override
  String get guildCommandsSlots => 'Слотове за команди';

  @override
  String get guildCommandsNew => 'Нова команда';

  @override
  String get guildCommandsSearch => 'Търсене на команди';

  @override
  String get guildCommandsEmptyTitle => 'Няма команди';

  @override
  String get guildCommandsEmptyBody => 'Тази общност все още няма команди.';

  @override
  String get guildCommandsSaved => 'Командите са запазени';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return '/$name не можа да бъде запазена: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Редактиране на /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Изтриване на /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Това не може да бъде отменено. Съобщенията, създадени с нея, продължават да показват коя команда ги е създала.';

  @override
  String get guildCommandDelete => 'Изтриване';

  @override
  String get guildCommandDeleteCommand => 'Изтриване на командата';

  @override
  String get guildCommandSectionCommand => 'Команда';

  @override
  String get guildCommandName => 'Име';

  @override
  String get guildCommandNameInvalid =>
      'Използвайте малки букви, цифри, - и _, до 32 знака.';

  @override
  String get guildCommandNameTaken =>
      'Друга команда или вградена команда вече има това име.';

  @override
  String get guildCommandDescription => 'Описание';

  @override
  String get guildCommandSectionInput => 'Въвеждане';

  @override
  String get guildCommandInputNone => 'Няма';

  @override
  String get guildCommandInputOptional => 'По избор';

  @override
  String get guildCommandInputRequired => 'Задължително';

  @override
  String get guildCommandHint => 'Подсказка';

  @override
  String get guildCommandMessage => 'Съобщение';

  @override
  String get guildCommandInsert => 'Вмъкване:';

  @override
  String get guildCommandInsertPerson => 'Който я използва';

  @override
  String get guildCommandInsertInput => 'Какво въвеждат';

  @override
  String get guildCommandPreview => 'Преглед';

  @override
  String get guildCommandSampleInput => 'Примерен текст';

  @override
  String guildCommandMadeWith(String name) {
    return 'Създадено с /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Изпразнете полето за съобщение, за да използвате /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Това няма да публикува нищо, така че командата ще се провали.';

  @override
  String get guildCommandUseScriptEditor =>
      'Използване на редактора за скриптове';

  @override
  String get guildCommandUseBasicEditor => 'Използване на основния редактор';

  @override
  String get guildCommandScript => 'Скрипт';

  @override
  String get guildCommandRunAgain => 'Изпълни отново';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Няма таг с име $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Няма филтър с име $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name никога не се затваря.';
  }

  @override
  String get guildCommandIssueTooLong => 'Скриптът е твърде дълъг.';

  @override
  String get guildCommandIssueTooLarge =>
      'Скриптът създава твърде много текст.';

  @override
  String get guildCommandIssueTooSlow =>
      'Изпълнението на скрипта отне твърде много време.';

  @override
  String get guildCommandIssueInvalid => 'Тази част не може да се прочете.';

  @override
  String get guildCommandIssueFailed => 'Тази част спря с грешка.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Ред $line, колона $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Справка за скриптове';

  @override
  String get guildCommandReferencePerson =>
      'Човекът, който я използва, като споменаване';

  @override
  String get guildCommandReferencePersonName =>
      'Името на човека, който я използва';

  @override
  String get guildCommandReferenceTarget =>
      'Първият споменат човек, ако има такъв';

  @override
  String get guildCommandReferenceTargetName => 'Името на този човек';

  @override
  String get guildCommandReferenceChannel => 'Каналът като споменаване';

  @override
  String get guildCommandReferenceCommunity => 'Името на тази общност';

  @override
  String get guildCommandExampleRandom => 'Случаен избор на една опция';

  @override
  String get guildCommandExampleDepends =>
      'Промяна на съобщението според въведеното';

  @override
  String get guildCommandExampleOneWord => 'Случаен избор на една дума';

  @override
  String get guildCommandExampleWordForNumber =>
      'Избор на думата според числото';

  @override
  String get guildCommandExampleOrdinal =>
      'Изписване на число като 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Пълно ръководство за скриптове';

  @override
  String get guildCommandCounters => 'Броячи';

  @override
  String get guildCommandCounterAdd => 'Добавяне на брояч';

  @override
  String get guildCommandCounterSeparately => 'Отделно броене за всеки:';

  @override
  String get guildCommandCounterPersonMentioned => 'Споменато лице';

  @override
  String get guildCommandCounterChannel => 'Канал';

  @override
  String get guildCommandCounterPersonas => 'Отделно броене на персоните';

  @override
  String get guildCommandCounterRemove => 'Премахване на брояча';

  @override
  String get guildCommandCounterReset => 'Нулиране на броенето';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Да се нулира ли броенето на $name? Това не може да бъде отменено.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Използвайте малки букви, цифри и _, започнете с буква и изберете име, което скриптовете още не използват.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Използвайте го в скрипт като $variable. Всяко изпълнение първо добавя едно, така че първото чете 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Известие за всяко съобщение';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Когато е изключено, оживен разговор известява веднъж, след което се обновява тихо, докато не бъде прочетен или отхвърлен.';

  @override
  String personaGalleryTitle(int count) {
    return 'Персони ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Търсене в персоните на $name';
  }

  @override
  String get personaGallerySearchOwn => 'Търсене във вашите персони';

  @override
  String get personaGallerySortBy => 'Сортиране по';

  @override
  String get personaGallerySortName => 'Име (А–Я)';

  @override
  String get personaGallerySortMostUsed => 'Най-използвани';

  @override
  String get personaGallerySortRecentlyUsed => 'Наскоро използвани';

  @override
  String get personaGalleryViewGallery => 'Галерия';

  @override
  String get personaGalleryViewList => 'Списък';

  @override
  String get personaGalleryViewAvatars => 'Аватари';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      one: '$count персона',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown от $total персони';
  }

  @override
  String get personaGalleryNoMatch => 'Няма персони, отговарящи на търсенето.';

  @override
  String get personaGalleryLoadFailed => 'Персоните не можаха да се заредят.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count публични персони',
      one: '$count публична персона',
    );
    return 'Другите виждат $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Показване на скритите и личните';

  @override
  String get personaGalleryManage => 'Управление на персоните';

  @override
  String get personaGalleryNonePublic =>
      'Все още нито една от вашите персони не е публична. Другите виждат персона тук, след като зададете видимостта ѝ на „Публична“.';

  @override
  String get personaGalleryNoBio => 'Все още няма описание.';

  @override
  String personaGalleryCreated(String date) {
    return 'Създадена на $date';
  }

  @override
  String get personaBulkSelect => 'Избиране';

  @override
  String get personaBulkSelectAll => 'Избиране на всички';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Избрани: $count';
  }

  @override
  String get personaFilterAll => 'Всички';

  @override
  String get personaBulkMakePublic => 'Направи публични';

  @override
  String get personaBulkMakeUnlisted => 'Направи скрити';

  @override
  String get personaBulkMakePrivate => 'Направи лични';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони публични',
      one: '$count персона публична',
    );
    return 'Да станат ли $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони лични',
      one: '$count персона лична',
    );
    return 'Да станат ли $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      one: '$count персона',
    );
    return 'Изтриване на $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Другите ще ги виждат в списъка ви с персони и ще могат да отварят профилите им. Можете да промените това по всяко време.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Профилите им ще бъдат скрити от другите. Имената и аватарите им ще продължат да се показват при съобщенията и реакциите им.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'По-късно можете да възстановите изтритите персони от „Изтрити персони“ в Настройки › Персони.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони вече са публични',
      one: '$count персона вече е публична',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони вече са скрити',
      one: '$count персона вече е скрита',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони вече са лични',
      one: '$count персона вече е лична',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони са изтрити',
      one: '$count персона е изтрита',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Персоните не можаха да бъдат променени. Опитайте отново.';

  @override
  String get personaFilterEmpty => 'Тук няма персони.';

  @override
  String get personaGalleryChooseFeatured =>
      'Изберете персони, които да покажете';

  @override
  String get personaUndo => 'Отмяна';

  @override
  String get personaReactionsTitle => 'Твоите реакции';

  @override
  String get personaReactionsEveryoneElse => 'ВСИЧКИ ОСТАНАЛИ';

  @override
  String get personaReactionsCurrent => 'ТЕКУЩО';

  @override
  String get personaReactionsAccount => 'Акаунт';

  @override
  String get personaReactionsSomeoneElse => 'Реагиране като някой друг...';

  @override
  String get personaReactionsDone => 'Готово';

  @override
  String get personaSettingsReactionsHeader => 'Реакции';

  @override
  String get personaSettingsMultiReactions =>
      'Реагиране като няколко персони наведнъж';

  @override
  String get personaDuplicateButton => 'Дублиране на персона';

  @override
  String personaCopyOf(String name) {
    return 'Копие на $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чата',
      one: '$count чат',
    );
    return 'Сигналите ти навсякъде · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чата',
      one: '$count чат',
    );
    return 'Включване навсякъде ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Включване на $label навсякъде';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Изключване на всички';

  @override
  String get signalsEverywhereRestore => 'Възстанови…';

  @override
  String get signalsEverywhereNone =>
      'Нито един от сигналите ти не е включен никъде.';

  @override
  String get signalsRestoreTitle => 'Да се възстановят ли сигналите ти?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Връща сигналите, които бяха включени, преди да включиш $label навсякъде ($time). Включените там сега ще се изключат.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Връща сигналите, които бяха включени, преди да изключиш всички ($time). Включените там сега ще се изключат.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Връща сигналите, които бяха включени преди последното ти възстановяване ($time). Включените там сега ще се изключат.';
  }

  @override
  String get signalsRestoreNow => 'Сега';

  @override
  String get signalsRestoreAfter => 'След';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Пропуснати, защото вече не можеш да пишеш там: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Възстанови';

  @override
  String get signalsRestoreUnavailable =>
      'Не можа да се зареди какво ще промени „Възстанови“. Опитай отново.';

  @override
  String get signalsRestoreNothing => 'Няма какво да се възстанови.';

  @override
  String get signalsProfileMenu => 'Сигнали';

  @override
  String get signalsEverywhereTurnOffChat => 'Изключване на сигналите';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Връща сигналите, които бяха включени преди последната ти промяна навсякъде ($time). Включените там сега ще се изключат.';
  }

  @override
  String get personaCopyBadge => 'Нова персона';

  @override
  String get deletedPersonasTitle => 'Изтрити персони';

  @override
  String get deletedPersonasDescription =>
      'Изтритите персони продължават да се показват на старите си съобщения, но никой не може да ги избере и те не се броят към лимита ви. Възстановяването връща същата персона, с цялата ѝ история.';

  @override
  String get deletedPersonasShow => 'Покажи изтритите персони';

  @override
  String get deletedPersonasLoadFailed =>
      'Изтритите персони не можаха да бъдат заредени.';

  @override
  String get deletedPersonasEmpty => 'Няма изтрити персони.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Изтрита на $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Използвана $count пъти',
      one: 'Използвана веднъж',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Възстанови';

  @override
  String personaRestored(String name) {
    return '$name се върна.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Върна се без $items: сега те са на друга персона.';
  }

  @override
  String get personaRestoreFailed => 'Персоната не можа да бъде възстановена.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Възстанови $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Стикерите запазват своя размер, до 2048 пиксела от всяка страна, и трябва да са под $maxSize. По-големите статични изображения се смаляват и компресират автоматично. Анимираните стикери и SVG файловете трябва да се вместват в ограничението още при качването.';
  }

  @override
  String get importedUserTag => 'Импортиран';

  @override
  String get importedUserTooltip =>
      'Заместител на човек, който не е в Tyne: тези съобщения са импортирани от Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name не е в Tyne: този разговор е импортиран от Discord и новите съобщения няма да стигнат до него.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Сортиране и групиране';

  @override
  String get guildEmojiSortName => 'Име (А–Я)';

  @override
  String get guildEmojiSortRecent => 'Наскоро добавени';

  @override
  String get guildEmojiGroupSplit => 'Неанимирани и анимирани поотделно';

  @override
  String get guildEmojiGroupTogether => 'Всички в един списък';

  @override
  String guildEmojiAllSection(int count) {
    return 'Емоджита ($count)';
  }

  @override
  String get forwardAs => 'Препращане като';

  @override
  String forwardAsName(String name) {
    return 'Препращане като $name';
  }

  @override
  String get personaGroupNew => 'Нова група';

  @override
  String get personaGroupNameLabel => 'Име на групата';

  @override
  String get personaGroupCreate => 'Създаване на група';

  @override
  String get personaGroupRename => 'Преименуване на групата';

  @override
  String get personaGroupDelete => 'Изтриване на групата';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Да се изтрие ли групата „$name“? Персоните в нея се запазват.';
  }

  @override
  String get personaGroupNone => 'Извън група';

  @override
  String get personaGroups => 'Групи';

  @override
  String get personaGroupAddTo => 'Добавяне към група';

  @override
  String get personaGroupNewEllipsis => 'Нова група…';

  @override
  String get personaGroupSelectMembers => 'Избиране на персоните в нея';

  @override
  String get personaGroupsDone => 'Готово';

  @override
  String personaGroupOptions(String name) {
    return 'Опции за $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Премахване от „$name“';
  }

  @override
  String get personaGroupFailed =>
      'Групите не можаха да бъдат променени. Опитайте отново.';

  @override
  String get personaMentionableByLabel => 'Кой може да споменава';

  @override
  String get personaMentionableByEveryone => 'Всеки';

  @override
  String get personaMentionableBySelf => 'Само вие';

  @override
  String get personaMentionableByNobody => 'Никой';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Всеки може да намери тази персона, като въведе @ или търси.';

  @override
  String get personaMentionableBySelfDescription =>
      'Само вашият акаунт я намира, когато въвеждате @ или търсите.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Не се показва в предложенията с @ и във филтрите за търсене, дори при вас. Тя пак може да пише, а профилът ѝ следва видимостта.';

  @override
  String get personaMentionableByFollows =>
      'Следва видимостта, докато не изберете.';

  @override
  String get personaMentionableByFollowVisibility => 'Следване на видимостта';

  @override
  String get personaBulkMentions => 'Споменавания';

  @override
  String get personaBulkMentionsEveryone =>
      'Разрешаване на споменавания от всички';

  @override
  String get personaBulkMentionsSelf =>
      'Разрешаване на споменавания само от вас';

  @override
  String get personaBulkMentionsNobody =>
      'Забраняване на споменаванията за всички';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      one: '$count персона',
    );
    return 'Вече всеки може да споменава $_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      one: '$count персона',
    );
    return 'Вече само вие можете да споменавате $_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      one: '$count персона',
    );
    return 'Вече никой не може да споменава $_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      one: '$count персона',
    );
    return 'Споменаванията на $_temp0 вече следват видимостта';
  }

  @override
  String get personaNotMentionable =>
      'Никой не вижда тази персона в предложенията за споменаване';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Да се премахне ли тази отметка?';

  @override
  String get chatAudioViewCover => 'Преглед на обложката';

  @override
  String get mediaViewerShowControls => 'Показване на контролите';

  @override
  String get mediaViewerHideControls => 'Скриване на контролите';

  @override
  String get personaBlockButton => 'Блокиране';

  @override
  String get personaUnblockButton => 'Отблокиране';

  @override
  String get personaBlockConfirmTitle => 'Блокиране на персона';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Да блокираш $personaName? Съобщенията ѝ ще бъдат свити, както тези на блокиран потребител. Другите персони на $ownerName няма да бъдат засегнати.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Отблокиране на персона';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Да отблокираш $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Персоната не можа да бъде блокирана. Опитай отново.';

  @override
  String get personaUnblockFailed =>
      'Персоната не можа да бъде отблокирана. Опитай отново.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Добавяне на интервал след емоджи';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Изключете, за да слагате емоджита плътно едно до друго – за картинки от няколко емоджита.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'интервал след емоджи';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Политика за поверителност на приложението Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Нямаш интернет връзка. Tyne ще се свърже отново, когато връзката се възстанови.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Съдържанието 18+ е изключено на iPhone и iPad. За да виждаш тук общности и канали, маркирани с 18+, отвори Tyne в уеб версията или в настолното приложение, отиди в „Поверителност“ в настройките си и включи „Разрешаване на съдържание 18+ на iPhone и iPad“.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'За да избереш „Показване“ тук, отвори Tyne в уеб версията или в настолното приложение, отиди в „Поверителност“ в настройките си и включи „Разрешаване на съдържание 18+ на iPhone и iPad“.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Изглежда, че използваш $processor. Наслагването на обработката на Tyne отгоре може да причини пулсиране или изкривяване на звука. Директният вход предава звука ти непроменен.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Доставката във фонов режим е ограничена. Разреши на Tyne да работи във фонов режим, за да пристигат известията навреме';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Отчетите съдържат дневници на сривове, грешки, данни за производителността, времена на мрежовите заявки и екраните и докосванията, довели до проблема, свързани със случаен ID за тази инсталация. Те никога не съдържат съдържание на съобщения и отиват само в собствената система за проследяване на грешки на Tyne. Можеш да изключиш това по всяко време.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Тази инстанция е твърде стара за това приложение. Помоли администратора на $domain да я обнови.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain използва по-нова версия на сървъра, отколкото това приложение поддържа. Обнови приложението и опитай отново.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain не използва защитена връзка (https). Tyne се свързва през http само с инстанции в локалната ти мрежа.';
  }

  @override
  String get assistantNeedsLoginTyne =>
      'Първо отворете Tyne и влезте в профила си.';

  @override
  String get assistantNotFoundTyne => 'Tyne не можа да намери това.';

  @override
  String get assistantFailedTyne => 'Tyne не можа да изпълни това.';

  @override
  String get assistantOkOpenedTyne => 'Отварям Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne иска твоя ПИН код, след като е бил във фонов режим за избраното от теб време. Заключването на приложението важи за всеки акаунт на това устройство.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne ще се отваря, без да иска ПИН кода ти.';

  @override
  String get appLockUnlockTitleTyne => 'Отключване на Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Отключване на Tyne';

  @override
  String get appLockRowDescriptionTyne =>
      'Изискване на ПИН код за отваряне на Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Включено. Заключва се веднага щом излезеш от Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Изискване на ПИН код или $method за отваряне на Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Все още не можеш да се присъединиш към тази сцена през тази връзка. Рестартирай Tyne и опитай отново.';

  @override
  String messageA11yAccount(String name) {
    return 'Акаунт: $name';
  }

  @override
  String get personaRemoveTagPair => 'Премахване на двойката тагове';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne запазва всеки любим елемент като файл на този телефон и обновява копията, когато добавяш или премахваш любими. Ако оригиналният файл на любим елемент вече не е наличен, можеш да го възстановиш от това копие.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne запазва всеки любим елемент като файл в папка по твой избор и обновява папката, когато добавяш или премахваш любими. Ако оригиналният файл на любим елемент вече не е наличен, можеш да го възстановиш от това копие.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Този архив е създаден с по-нова версия на Tyne. Обнови приложението и опитай отново.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Този файл не може да бъде прочетен. Избери архив с любими от Tyne (.zip) или списък с връзки (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne не успя да запази копия на този телефон. Опитай отново.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne не може да намери папката. Свържи отново диска или избери друга папка.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne няма право да записва в тази папка. Избери друга папка или промени разрешенията ѝ.';

  @override
  String get backupCodesGenerateNew => 'Генериране на нови кодове';

  @override
  String get backupCodesGenerateNewDescription =>
      'Получи нов набор резервни кодове за възстановяване на акаунта. Старите ти кодове спират да работят.';

  @override
  String get backupCodesRegenerateTitle => 'Генериране на нови резервни кодове';

  @override
  String get backupCodesRegenerateDescription =>
      'Това ще направи невалидни съществуващите ти резервни кодове и ще генерира нови.';

  @override
  String get discardChangesTitle => 'Да се отхвърлят ли незапазените промени?';

  @override
  String get discardChangesDescription =>
      'Промените ти не са запазени. След като ги отхвърлиш, не могат да бъдат върнати.';

  @override
  String get discardChangesKeepEditing => 'Продължи редактирането';

  @override
  String get discardChangesConfirm => 'Отхвърли промените';

  @override
  String personaDraftRestored(String time) {
    return 'Незапазените промени са възстановени ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Незапазените промени са възстановени ($time), без новите снимки.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Използвай няколко акаунта едновременно, в Tyne и в други инстанции, с лента с акаунти, превключвател на акаунти и една обща входяща кутия за всички.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne се свързва отново. Опитай пак, когато връзката се възстанови.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Връзката прекъсна за момент. Tyne те връща обратно.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne не отговори навреме на заявката за включване.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne не успя да се свърже с гласовия сървър.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Каналът може да е пълен или да изисква по-нова версия на Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne е зает и не успя да подготви $filename. Опитай отново след малко.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Файлът $filename не беше изпратен. Tyne премахва скритите данни, например местоположението, от снимки и видеа, но не успя да го направи за този файл. Опитай да запазиш ново копие като PNG или JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Файлът $filename не беше изпратен. Tyne премахва скритите данни, например местоположението, от снимки и видеа, но не успя да го направи за този файл. Опитай да го преобразуваш в друг формат.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Пазене на неизползвани емоджита и аватари за';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Включва иконите на общности.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 година';

  @override
  String get voiceMinimizeOwnPicture => 'Минимизиране на моето изображение';

  @override
  String get voiceShowOwnPicture => 'Показване на моето изображение';
}
