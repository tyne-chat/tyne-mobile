// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class ForkLocalizationsUk extends ForkLocalizations {
  ForkLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Змінити персону';

  @override
  String get chatAttachmentPanelVoice => 'Голос';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Кнопка швидкого перемикання';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Замінити кнопку голосового повідомлення в полі введення на кнопку швидкого перемикання';

  @override
  String get userSettingsCheckForUpdates => 'Перевірити наявність оновлень';

  @override
  String get userSettingsCheckingForUpdates => 'Перевірка оновлень…';

  @override
  String get userSettingsAppUpToDate => 'Tyne оновлено до найновішої версії';

  @override
  String get userSettingsUpdateAvailableTitle => 'Доступне оновлення';

  @override
  String get userSettingsUpdateDownloadAction => 'Завантажити та встановити';

  @override
  String get userSettingsUpdateInstallAction => 'Встановити оновлення';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Завантаження оновлення ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Не вдалося перевірити або завантажити оновлення.';

  @override
  String get personaSelectTitle => 'Виберіть персону';

  @override
  String get personaSettingsHeader => 'Налаштування персон';

  @override
  String get personaManageAction => 'Керувати';

  @override
  String get personaSearchPlaceholder => 'Пошук персон, тегів, займенників...';

  @override
  String get personaModeManual => 'Вручну';

  @override
  String get personaModeLast => 'Останнє використання';

  @override
  String get personaModeManualDescription =>
      'Завжди надсилати від імені вибраної персони до зміни.';

  @override
  String get personaModeLastDescription =>
      'Автоматично перемикається на персону, використану в останньому повідомленні.';

  @override
  String get personaRecentHeader => 'НЕДАВНІ ПЕРСОНИ';

  @override
  String personaAllHeader(int count) {
    return 'УСІ ПЕРСОНИ ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'РЕЗУЛЬТАТИ ПОШУКУ ($count)';
  }

  @override
  String get personaRootAccountLabel =>
      'Основний обліковий запис (за замовчуванням)';

  @override
  String get personaEmptyState =>
      'Ще немає налаштованих персон. Створіть їх у меню «Керування персонами».';

  @override
  String get personaEmptySearch => 'Не знайдено відповідних персон.';

  @override
  String get personaEditTitle => 'Редагувати персону';

  @override
  String get personaCreateTitle => 'Створити персону';

  @override
  String get personaDisplayNameLabel => 'Ім\'я для відображення';

  @override
  String get personaPronounsLabel => 'Займенники';

  @override
  String get personaPronounsHint => 'напр. вони/їх';

  @override
  String get personaAliasesLabel => 'Псевдоніми';

  @override
  String get personaAliasLabel => 'Псевдонім';

  @override
  String get personaAliasesHelp =>
      'Інші імена, за якими можна знайти цю персону';

  @override
  String personaAddAlias(int count, int max) {
    return 'Додати псевдонім ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Вилучити псевдонім';

  @override
  String get personaBioHint => 'Розкажіть іншим про цю персону...';

  @override
  String get personaUpdatedToast => 'Персону оновлено';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Не вдалося оновити персону: $error';
  }

  @override
  String get personaSectionTitle => 'Персони';

  @override
  String get personaDisplayNameHint => 'Ім\'я персони';

  @override
  String personaSendingAsTag(String name) {
    return 'Надсилання як $name (за тегом)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Надсилання як $name (закріплено)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Надсилання як $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Публікація як $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Надсилання як @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Не надіслано: ваші персони ще не завантажилися.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Не надіслано: ваші персони ще не завантажилися. Надіслати як @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Усе одно надіслати';

  @override
  String get personaMainAccount => 'Основний обліковий запис';

  @override
  String get personaEditPersona => 'Редагувати персону';

  @override
  String get userSettingsNavPersonas => 'Персони';

  @override
  String get personaSettingsDescription =>
      'Налаштуйте режим активної персони, значок відображення та керуйте окремими персонами.';

  @override
  String get personaDisplayTagSection => 'Значок відображення';

  @override
  String get personaDisplayTagDescription =>
      'Значок відображення з\'явиться поруч з іменами всіх персон у повідомленнях. Якщо значок не встановлено, відображатиметься зображення профілю вашого облікового запису.';

  @override
  String get personaDisplayTagLabel => 'Текст значка відображення';

  @override
  String get personaDisplayTagHint => 'напр. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Піктограма значка відображення';

  @override
  String get personaUploadTagIcon => 'Завантажити іконку';

  @override
  String get personaChangeTagIcon => 'Змінити іконку';

  @override
  String get personaRemoveTagIcon => 'Видалити іконку';

  @override
  String get personaChatPreviewTitle => 'Попередній перегляд чату';

  @override
  String get personaChatPreviewSampleMessage =>
      'Привіт! Це попередній перегляд того, як виглядають повідомлення з вашим значком відображення та активною персоною.';

  @override
  String get personaListTitle => 'Налаштовані персони';

  @override
  String get personaAddButton => 'Додати персону';

  @override
  String get personaActiveBadge => 'Активна';

  @override
  String get personaMakeActive => 'Зробити активною';

  @override
  String get personaDeleteTitle => 'Видалити персону';

  @override
  String personaDeleteMessage(String name) {
    return 'Ви впевнені, що хочете видалити «$name»? Видалені персони можна згодом відновити в розділі «Видалені персони» (Налаштування › Персони).';
  }

  @override
  String get personaDeleteConfirm => 'Видалити';

  @override
  String get personaDeletedToast => 'Персону видалено';

  @override
  String get personaCreatedToast => 'Персону створено';

  @override
  String personaCreateFailedToast(String error) {
    return 'Не вдалося створити персону: $error';
  }

  @override
  String get personaChangeAvatar => 'Змінити аватар';

  @override
  String get personaRemoveAvatar => 'Видалити аватар';

  @override
  String get personaUploadAvatar => 'Завантажити аватар';

  @override
  String get personaTagsLabel => 'Теги персони';

  @override
  String get personaAutoTagDisabledLabel => 'Не розпізнавати теги цієї персони';

  @override
  String get personaAutoTagDisabledDescription =>
      'Введення одного з цих тегів не перемкне на цю персону. Тег буде надіслано так, як написано.';

  @override
  String get personaTagPrefixLabel => 'Префікс';

  @override
  String get personaTagSuffixLabel => 'Суфікс';

  @override
  String get personaVisibilityLabel => 'Видимість';

  @override
  String get personaVisibilityUnlisted => 'Прихована';

  @override
  String get personaVisibilityPublic => 'Публічна';

  @override
  String get personaVisibilityPrivate => 'Приватна';

  @override
  String get personaNameRequired =>
      'Будь ласка, введіть відображуване ім\'я персони';

  @override
  String get personaNameTooLong =>
      'Відображуване ім\'я персони має містити не більше 100 символів';

  @override
  String get personaTagPrefixTooLong =>
      'Префікс тегу персони має містити не більше 32 символів';

  @override
  String get personaTagSuffixTooLong =>
      'Суфікс тегу персони має містити не більше 32 символів';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Тег \'$tag\' уже використовується персоною \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Вставити мітку часу';

  @override
  String get chatAttachmentSendVoiceMessage =>
      'Надіслати голосове повідомлення';

  @override
  String get timestampPickerTitle => 'Вставити мітку часу';

  @override
  String get timestampPickerInsert => 'Вставити';

  @override
  String get timestampCopied => 'Мітку часу скопійовано';

  @override
  String get timestampPickerTimeLabel => 'Час';

  @override
  String get timestampPickerDateLabel => 'ДАТА';

  @override
  String get timestampPickerTimeSectionLabel => 'ЧАС';

  @override
  String get timestampPickerTimezoneLabel => 'ЧАСОВИЙ ПОЯС';

  @override
  String get timestampPickerFormatPreviewLabel => 'ПОПЕРЕДНІЙ ПЕРЕГЛЯД ФОРМАТУ';

  @override
  String get timestampPickerNlpPlaceholder =>
      'напр., завтра о 15:00, через 2 години, зараз';

  @override
  String get timestampPickerSearchTimezones => 'Шукати часові пояси...';

  @override
  String get userProfileTimezoneSettingLabel => 'Часовий пояс';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Використовується для відображення вашого місцевого часу у профілі.';

  @override
  String get userProfileTimezoneNone => 'Немає';

  @override
  String get chatReactAs => 'Відреагувати як...';

  @override
  String get emojiCopy => 'Копіювати емодзі';

  @override
  String get emojiCopyLink => 'Копіювати посилання';

  @override
  String get emojiMarkFrequentlyUsed => 'Позначити як часто вживане';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Зняти позначку «Часто вживане»';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Позначити як часто вживане цією персоною';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Зняти позначку «Часто вживане цією персоною»';

  @override
  String get personaSignatureEmojisLabel => 'Фірмові емодзі';

  @override
  String get personaSignatureEmojisDescription =>
      'Реакція фірмовим емодзі завжди залишається від імені цієї персони, незалежно від активної.';

  @override
  String get personaAddSignatureEmoji => 'Додати емодзі';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Цей емодзі вже додано як фірмовий емодзі';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Фірмовий емодзі вже використовується персоною «$name»';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Видалити фірмовий емодзі';

  @override
  String get signalBarLabel => 'Панель сигналів';

  @override
  String get signalBarShow => 'Показати панель сигналів';

  @override
  String get signalBarHide => 'Сховати панель сигналів';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Ніхто не ввімкнув цей сигнал';

  @override
  String get signalBarReset => 'Скинути сигнал для всіх';

  @override
  String signalBarTurnOff(String name) {
    return 'Вимкнути $name';
  }

  @override
  String get signalBarDmTurnOn => 'Увімкнути панель сигналів';

  @override
  String get signalBarDmTurnOff => 'Вимкнути панель сигналів';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Використовуйте $domain для інстансу за замовчуванням або точну URL-адресу іншого інстансу.';
  }

  @override
  String get instanceResetToDefault => 'Скинути до інстансу за замовчуванням';

  @override
  String get personaScopeTitle => 'Персона діє';

  @override
  String get personaScopeGlobal => 'Усюди';

  @override
  String get personaScopeGlobalDescription => 'Одна персона для всіх каналів.';

  @override
  String get personaScopeChannel => 'У кожному каналі';

  @override
  String get personaScopeChannelDescription =>
      'Кожен канал зберігає свою персону. Нові канали починаються з вашого облікового запису.';

  @override
  String get personaActiveForChannel => 'Активна персона для цього каналу';

  @override
  String get personaPickerChannelOnly => 'Лише для цього каналу';

  @override
  String get personaProfilePrivate => 'Профіль цієї персони приватний.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Файл зображення занадто великий. Будь ласка, виберіть файл розміром менше $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Пошук KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Не вдалося завантажити оновлення';

  @override
  String get appUpdateInstallFailed => 'Не вдалося встановити оновлення';

  @override
  String get personaChangeMessageFailed =>
      'Не вдалося змінити персону повідомлення';

  @override
  String get personaActiveCleared => 'Активну персону скинуто';

  @override
  String get klipyPoweredBy => 'На основі KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Пара тегів \'$pattern\' уже є в цієї персони';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Додати пару тегів ($count/5)';
  }

  @override
  String get personaTagExampleText => 'текст';

  @override
  String get personaPreviewNameFallback => 'Користувач';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne неочікувано закрився. Надсилання анонімних даних про збої та помилки допомагає нам швидше виправляти проблеми.';

  @override
  String get crashReportingSectionDescription =>
      'Допоможіть виправляти помилки в Tyne, надсилаючи дані про збої та продуктивність. Типово вимкнено.';

  @override
  String get crashReportingDescription =>
      'Звіти надходять до власної системи відстеження помилок Tyne, навіть якщо ви ввійшли в інший інстанс. Вони не містять назв інстансів, ідентифікаторів чи вмісту повідомлень.';

  @override
  String get instanceStatusSignalLink =>
      'Приєднуйтеся до нашого чату в Signal, щоб стежити за новинами';

  @override
  String get instanceOutageBody => 'Спроба повторного підключення…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return 'На $domain тривають технічні роботи. Tyne перепідключиться сам, щойно сервер знову запрацює.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Не вдалося виконати /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'У її скрипті є проблема.';

  @override
  String guildCommandOneLine(String name) {
    return 'Текст після /$name має вміщатися в один рядок.';
  }

  @override
  String get permissionCreateCommands => 'Створювати команди';

  @override
  String get permissionManageCommands => 'Керувати командами';

  @override
  String get permissionUseExternalCommands =>
      'Використовувати зовнішні команди';

  @override
  String get permissionCreateCommandsDescription =>
      'Створювати команди для цієї спільноти, а також редагувати й видаляти власні.';

  @override
  String get permissionManageCommandsDescription =>
      'Редагувати й видаляти команди будь-кого в цій спільноті.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Використовувати команди з інших спільнот.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Використовувати команди з інших спільнот у цьому каналі.';

  @override
  String get guildSettingsCategoryMessageTools => 'Інструменти повідомлень';

  @override
  String get guildSettingsCommands => 'Команди';

  @override
  String get guildCommandsLoadFailed => 'Не вдалося завантажити команди.';

  @override
  String get guildCommandsSubtitle =>
      'Повідомлення, які учасники можуть надіслати, ввівши /name.';

  @override
  String get guildCommandsSlots => 'Слоти для команд';

  @override
  String get guildCommandsNew => 'Нова команда';

  @override
  String get guildCommandsSearch => 'Пошук команд';

  @override
  String get guildCommandsEmptyTitle => 'Немає команд';

  @override
  String get guildCommandsEmptyBody => 'Ця спільнота ще не має команд.';

  @override
  String get guildCommandsSaved => 'Команди збережено';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Не вдалося зберегти /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Редагувати /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Видалити /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Цю дію не можна скасувати. Повідомлення, створені цією командою, і далі показують, яка команда їх створила.';

  @override
  String get guildCommandDelete => 'Видалити';

  @override
  String get guildCommandDeleteCommand => 'Видалити команду';

  @override
  String get guildCommandSectionCommand => 'Команда';

  @override
  String get guildCommandName => 'Назва';

  @override
  String get guildCommandNameInvalid =>
      'Використовуйте малі літери, цифри, - і _, не більше 32 символів.';

  @override
  String get guildCommandNameTaken =>
      'Ця назва вже зайнята іншою командою або вбудованою командою.';

  @override
  String get guildCommandDescription => 'Опис';

  @override
  String get guildCommandSectionInput => 'Введення';

  @override
  String get guildCommandInputNone => 'Немає';

  @override
  String get guildCommandInputOptional => 'Необов\'язково';

  @override
  String get guildCommandInputRequired => 'Обов\'язково';

  @override
  String get guildCommandHint => 'Підказка';

  @override
  String get guildCommandMessage => 'Повідомлення';

  @override
  String get guildCommandInsert => 'Вставити:';

  @override
  String get guildCommandInsertPerson => 'Хто її використовує';

  @override
  String get guildCommandInsertInput => 'Що вводять';

  @override
  String get guildCommandPreview => 'Попередній перегляд';

  @override
  String get guildCommandSampleInput => 'Приклад введення';

  @override
  String guildCommandMadeWith(String name) {
    return 'Створено за допомогою /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Очистьте поле повідомлення, щоб використати /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Це нічого не надішле, тому команда не спрацює.';

  @override
  String get guildCommandUseScriptEditor => 'Використати редактор скриптів';

  @override
  String get guildCommandUseBasicEditor => 'Використати простий редактор';

  @override
  String get guildCommandScript => 'Скрипт';

  @override
  String get guildCommandRunAgain => 'Виконати ще раз';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Немає тега з назвою $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Немає фільтра з назвою $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name ніде не закривається.';
  }

  @override
  String get guildCommandIssueTooLong => 'Скрипт задовгий.';

  @override
  String get guildCommandIssueTooLarge => 'Скрипт створює забагато тексту.';

  @override
  String get guildCommandIssueTooSlow => 'Скрипт виконувався задовго.';

  @override
  String get guildCommandIssueInvalid => 'Цю частину не вдається прочитати.';

  @override
  String get guildCommandIssueFailed =>
      'Виконання цієї частини перервалося з помилкою.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Рядок $line, стовпець $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Довідка зі скриптів';

  @override
  String get guildCommandReferencePerson =>
      'Хто її використовує, у вигляді згадки';

  @override
  String get guildCommandReferencePersonName =>
      'Ім’я того, хто її використовує';

  @override
  String get guildCommandReferenceTarget => 'Перша згадана людина, якщо є';

  @override
  String get guildCommandReferenceTargetName => 'Ім’я цієї людини';

  @override
  String get guildCommandReferenceChannel => 'Канал у вигляді згадки';

  @override
  String get guildCommandReferenceCommunity => 'Назва цієї спільноти';

  @override
  String get guildCommandExampleRandom => 'Вибрати випадковий варіант';

  @override
  String get guildCommandExampleDepends =>
      'Змінити повідомлення залежно від введеного';

  @override
  String get guildCommandExampleOneWord => 'Вибрати випадкове слово';

  @override
  String get guildCommandExampleWordForNumber => 'Підібрати слово до числа';

  @override
  String get guildCommandExampleOrdinal => 'Записати число як 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Повний посібник зі скриптів';

  @override
  String get guildCommandCounters => 'Лічильники';

  @override
  String get guildCommandCounterAdd => 'Додати лічильник';

  @override
  String get guildCommandCounterSeparately => 'Рахувати окремо для кожного:';

  @override
  String get guildCommandCounterPersonMentioned => 'Згадана людина';

  @override
  String get guildCommandCounterChannel => 'Канал';

  @override
  String get guildCommandCounterPersonas => 'Рахувати персони окремо';

  @override
  String get guildCommandCounterRemove => 'Вилучити лічильник';

  @override
  String get guildCommandCounterReset => 'Скинути значення';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Скинути значення $name? Це не можна скасувати.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Використовуйте малі літери, цифри та _, починайте з літери й не беріть назву, яку вже використовують скрипти.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Використовуйте його в скрипті як $variable. Кожен запуск спершу додає один, тому перший читає 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Сповіщати про кожне повідомлення';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Якщо вимкнено, активна розмова сповіщає один раз, а потім тихо оновлюється, доки ви її не прочитаєте або не змахнете.';

  @override
  String personaGalleryTitle(int count) {
    return 'Персони ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Пошук у персонах $name';
  }

  @override
  String get personaGallerySearchOwn => 'Пошук у ваших персонах';

  @override
  String get personaGallerySortBy => 'Сортування';

  @override
  String get personaGallerySortName => 'Ім’я (А–Я)';

  @override
  String get personaGallerySortMostUsed => 'Найчастіше використовувані';

  @override
  String get personaGallerySortRecentlyUsed => 'Нещодавно використані';

  @override
  String get personaGalleryViewGallery => 'Галерея';

  @override
  String get personaGalleryViewList => 'Список';

  @override
  String get personaGalleryViewAvatars => 'Аватари';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      many: '$count персон',
      few: '$count персони',
      one: '$count персона',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown з $total персон';
  }

  @override
  String get personaGalleryNoMatch =>
      'Жодна персона не відповідає вашому запиту.';

  @override
  String get personaGalleryLoadFailed => 'Не вдалося завантажити персони.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count публічної персони',
      many: '$count публічних персон',
      few: '$count публічні персони',
      one: '$count публічну персону',
    );
    return 'Інші бачать $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Показати приховані та приватні';

  @override
  String get personaGalleryManage => 'Керування персонами';

  @override
  String get personaGalleryNonePublic =>
      'Жодна з ваших персон ще не публічна. Інші побачать персону тут, коли ви встановите для неї видимість «Публічна».';

  @override
  String get personaGalleryNoBio => 'Опису ще немає.';

  @override
  String personaGalleryCreated(String date) {
    return 'Створено $date';
  }

  @override
  String get personaBulkSelect => 'Вибрати';

  @override
  String get personaBulkSelectAll => 'Вибрати всі';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Вибрано: $count';
  }

  @override
  String get personaFilterAll => 'Усі';

  @override
  String get personaBulkMakePublic => 'Зробити публічними';

  @override
  String get personaBulkMakeUnlisted => 'Зробити прихованими';

  @override
  String get personaBulkMakePrivate => 'Зробити приватними';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони публічними',
      many: '$count персон публічними',
      few: '$count персони публічними',
      one: '$count персону публічною',
    );
    return 'Зробити $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони приватними',
      many: '$count персон приватними',
      few: '$count персони приватними',
      one: '$count персону приватною',
    );
    return 'Зробити $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони',
      many: '$count персон',
      few: '$count персони',
      one: '$count персону',
    );
    return 'Видалити $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Інші бачитимуть їх у вашому списку персон і зможуть відкривати їхні профілі. Ви можете повернути все будь-коли.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Їхні профілі буде приховано від інших. Їхні імена та аватари й далі показуватимуться біля їхніх повідомлень і реакцій.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Видалені персони можна згодом відновити в розділі «Видалені персони» (Налаштування › Персони).';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони тепер публічні',
      many: '$count персон тепер публічні',
      few: '$count персони тепер публічні',
      one: '$count персона тепер публічна',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони тепер приховані',
      many: '$count персон тепер приховані',
      few: '$count персони тепер приховані',
      one: '$count персона тепер прихована',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персони тепер приватні',
      many: '$count персон тепер приватні',
      few: '$count персони тепер приватні',
      one: '$count персона тепер приватна',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видалено $count персони',
      many: 'Видалено $count персон',
      few: 'Видалено $count персони',
      one: 'Видалено $count персону',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Не вдалося змінити персони. Спробуйте ще раз.';

  @override
  String get personaFilterEmpty => 'Тут немає персон.';

  @override
  String get personaGalleryChooseFeatured => 'Вибрати персони для показу';

  @override
  String get personaUndo => 'Скасувати';

  @override
  String get personaReactionsTitle => 'Ваші реакції';

  @override
  String get personaReactionsEveryoneElse => 'УСІ ІНШІ';

  @override
  String get personaReactionsCurrent => 'ПОТОЧНЕ';

  @override
  String get personaReactionsAccount => 'Обліковий запис';

  @override
  String get personaReactionsSomeoneElse => 'Відреагувати як хтось інший...';

  @override
  String get personaReactionsDone => 'Готово';

  @override
  String get personaSettingsReactionsHeader => 'Реакції';

  @override
  String get personaSettingsMultiReactions =>
      'Реагувати одразу як кілька персон';

  @override
  String get personaDuplicateButton => 'Дублювати персону';

  @override
  String personaCopyOf(String name) {
    return 'Копія персони $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чату',
      many: '$count чатів',
      few: '$count чати',
      one: '$count чат',
    );
    return 'Твої сигнали всюди · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чату',
      many: '$count чатів',
      few: '$count чати',
      one: '$count чат',
    );
    return 'Увімкнути всюди ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Увімкнути $label всюди';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Вимкнути всі';

  @override
  String get signalsEverywhereRestore => 'Відновити…';

  @override
  String get signalsEverywhereNone =>
      'Жоден із твоїх сигналів ніде не ввімкнений.';

  @override
  String get signalsRestoreTitle => 'Відновити твої сигнали?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Повертає те, що було ввімкнено до ввімкнення сигналу $label всюди ($time). Те, що ввімкнено там зараз, вимкнеться.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Повертає те, що було ввімкнено до вимкнення всіх сигналів ($time). Те, що ввімкнено там зараз, вимкнеться.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Повертає те, що було ввімкнено до твого останнього відновлення ($time). Те, що ввімкнено там зараз, вимкнеться.';
  }

  @override
  String get signalsRestoreNow => 'Зараз';

  @override
  String get signalsRestoreAfter => 'Після';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Пропущено, бо ти більше не можеш там писати: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Відновити';

  @override
  String get signalsRestoreUnavailable =>
      'Не вдалося завантажити, що змінить «Відновити». Спробуй ще раз.';

  @override
  String get signalsRestoreNothing => 'Немає чого відновлювати.';

  @override
  String get signalsProfileMenu => 'Сигнали';

  @override
  String get signalsEverywhereTurnOffChat => 'Вимкнути сигнали';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Повертає те, що було ввімкнено до твоєї останньої зміни всюди ($time). Те, що ввімкнено там зараз, вимкнеться.';
  }

  @override
  String get personaCopyBadge => 'Нова персона';

  @override
  String get deletedPersonasTitle => 'Видалені персони';

  @override
  String get deletedPersonasDescription =>
      'Видалені персони й далі показуються у своїх старих повідомленнях, але ніхто не може їх вибрати, і вони не враховуються у вашому ліміті. Відновлення повертає ту саму персону разом з її історією.';

  @override
  String get deletedPersonasShow => 'Показати видалені персони';

  @override
  String get deletedPersonasLoadFailed =>
      'Не вдалося завантажити видалені персони.';

  @override
  String get deletedPersonasEmpty => 'Видалених персон немає.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Видалено $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Використано $count раза',
      many: 'Використано $count разів',
      few: 'Використано $count рази',
      one: 'Використано $count раз',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Відновити';

  @override
  String personaRestored(String name) {
    return 'Персону $name відновлено.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Повернулася без $items: тепер вони в іншої персони.';
  }

  @override
  String get personaRestoreFailed => 'Не вдалося відновити персону.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Відновити $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Стікери зберігають свій розмір, до 2048 пікселів з кожного боку, і повинні бути меншими за $maxSize. Більші статичні зображення автоматично зменшуються та стискаються. Анімовані стікери та SVG мають одразу відповідати обмеженню.';
  }

  @override
  String get importedUserTag => 'Імпортовано';

  @override
  String get importedUserTooltip =>
      'Заповнювач для людини, якої немає в Tyne: ці повідомлення імпортовано з Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name немає в Tyne: цю розмову імпортовано з Discord, і нові повідомлення до нього не дійдуть.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Сортування й групування';

  @override
  String get guildEmojiSortName => 'Ім’я (А–Я)';

  @override
  String get guildEmojiSortRecent => 'Нещодавно додані';

  @override
  String get guildEmojiGroupSplit => 'Неанімовані й анімовані окремо';

  @override
  String get guildEmojiGroupTogether => 'Усі в одному списку';

  @override
  String guildEmojiAllSection(int count) {
    return 'Емоджі ($count)';
  }

  @override
  String get forwardAs => 'Переслати як';

  @override
  String forwardAsName(String name) {
    return 'Переслати як $name';
  }

  @override
  String get personaGroupNew => 'Нова група';

  @override
  String get personaGroupNameLabel => 'Назва групи';

  @override
  String get personaGroupCreate => 'Створити групу';

  @override
  String get personaGroupRename => 'Перейменувати групу';

  @override
  String get personaGroupDelete => 'Видалити групу';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Видалити групу «$name»? Персони в ній залишаться.';
  }

  @override
  String get personaGroupNone => 'Поза групами';

  @override
  String get personaGroups => 'Групи';

  @override
  String get personaGroupAddTo => 'Додати до групи';

  @override
  String get personaGroupNewEllipsis => 'Нова група…';

  @override
  String get personaGroupSelectMembers => 'Вибрати персони в ній';

  @override
  String get personaGroupsDone => 'Готово';

  @override
  String personaGroupOptions(String name) {
    return 'Параметри групи $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Прибрати з «$name»';
  }

  @override
  String get personaGroupFailed =>
      'Не вдалося змінити групи. Спробуйте ще раз.';

  @override
  String get personaMentionableByLabel => 'Хто може згадувати';

  @override
  String get personaMentionableByEveryone => 'Усі';

  @override
  String get personaMentionableBySelf => 'Лише ви';

  @override
  String get personaMentionableByNobody => 'Ніхто';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Знайти цю персону через @ або пошук може будь-хто.';

  @override
  String get personaMentionableBySelfDescription =>
      'Знайти її через @ або пошук може лише ваш акаунт.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Не з’являється в підказках @ і фільтрах пошуку, навіть у вас. Персона й далі може писати, а її профіль залежить від видимості.';

  @override
  String get personaMentionableByFollows =>
      'Визначається видимістю, доки ви не оберете.';

  @override
  String get personaMentionableByFollowVisibility => 'За видимістю';

  @override
  String get personaBulkMentions => 'Згадки';

  @override
  String get personaBulkMentionsEveryone => 'Дозволити згадки всім';

  @override
  String get personaBulkMentionsSelf => 'Дозволити згадки лише вам';

  @override
  String get personaBulkMentionsNobody => 'Заборонити згадки всім';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Згадувати $count персони тепер можуть усі',
      many: 'Згадувати $count персон тепер можуть усі',
      few: 'Згадувати $count персони тепер можуть усі',
      one: 'Згадувати $count персону тепер можуть усі',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Згадувати $count персони тепер можете лише ви',
      many: 'Згадувати $count персон тепер можете лише ви',
      few: 'Згадувати $count персони тепер можете лише ви',
      one: 'Згадувати $count персону тепер можете лише ви',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Згадувати $count персони тепер не може ніхто',
      many: 'Згадувати $count персон тепер не може ніхто',
      few: 'Згадувати $count персони тепер не може ніхто',
      one: 'Згадувати $count персону тепер не може ніхто',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Згадки $count персони тепер визначаються видимістю',
      many: 'Згадки $count персон тепер визначаються видимістю',
      few: 'Згадки $count персон тепер визначаються видимістю',
      one: 'Згадки $count персони тепер визначаються видимістю',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Ця персона ні в кого не з’являється в підказках згадок';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Видалити це повідомлення із закладок?';

  @override
  String get chatAudioViewCover => 'Переглянути обкладинку';

  @override
  String get mediaViewerShowControls => 'Показати елементи керування';

  @override
  String get mediaViewerHideControls => 'Сховати елементи керування';

  @override
  String get personaBlockButton => 'Заблокувати';

  @override
  String get personaUnblockButton => 'Розблокувати';

  @override
  String get personaBlockConfirmTitle => 'Заблокувати персону';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Заблокувати $personaName? Її повідомлення буде згорнуто, як у заблокованого користувача. Інших персон $ownerName це не торкнеться.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Розблокувати персону';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Розблокувати $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Не вдалося заблокувати персону. Спробуй ще раз.';

  @override
  String get personaUnblockFailed =>
      'Не вдалося розблокувати персону. Спробуй ще раз.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Додавати пробіл після емодзі';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Вимкніть, щоб ставити емодзі впритул одне до одного, — для картинок із кількох емодзі.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'пробіл після емодзі';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Політика конфіденційності застосунку Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Ви офлайн. Tyne підключиться знову, щойно з\'явиться мережа.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Контент 18+ вимкнено на iPhone та iPad. Щоб переглядати тут спільноти й канали з позначкою 18+, відкрийте Tyne у вебверсії або на комп\'ютері, перейдіть до розділу «Приватність» у налаштуваннях і ввімкніть «Дозволити контент 18+ на iPhone та iPad».';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Щоб вибрати тут «Показувати», відкрийте Tyne у вебверсії або на комп\'ютері, перейдіть до розділу «Приватність» у налаштуваннях і ввімкніть «Дозволити контент 18+ на iPhone та iPad».';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Схоже, ви використовуєте $processor. Якщо додати поверх цього обробку звуку Tyne, можливі стрибки гучності або спотворення. Прямий вхід передає ваш звук без змін.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Доставлення у фоновому режимі обмежено. Дозвольте Tyne працювати у фоновому режимі, щоб сповіщення надходили вчасно';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Звіти містять журнали збоїв, помилки, дані про продуктивність, час виконання мережевих запитів, а також екрани й дотики, що передували проблемі, і прив\'язані до випадкового ID цього встановлення. Вони ніколи не містять вмісту повідомлень і надходять лише до власної системи відстеження помилок Tyne. Ви можете вимкнути це будь-коли.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Цей екземпляр застарів для цього застосунку. Попросіть того, хто керує $domain, оновити його.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain використовує новішу версію сервера, ніж підтримує цей застосунок. Оновіть застосунок і спробуйте ще раз.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain не використовує захищене з\'єднання (https). Tyne підключається через http лише до екземплярів у вашій локальній мережі.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Спершу відкрийте Tyne і ввійдіть.';

  @override
  String get assistantNotFoundTyne => 'Tyne не вдалося знайти це.';

  @override
  String get assistantFailedTyne => 'Tyne не зміг цього зробити.';

  @override
  String get assistantOkOpenedTyne => 'Відкриваю Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne запитує ваш PIN-код, коли застосунок пробуде у фоновому режимі вибраний вами час. Блокування застосунку діє для всіх облікових записів на цьому пристрої.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne відкриватиметься без запиту PIN-коду.';

  @override
  String get appLockUnlockTitleTyne => 'Розблокувати Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Розблокувати Tyne';

  @override
  String get appLockRowDescriptionTyne =>
      'Запитувати PIN-код для відкриття Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Увімкнено. Блокується одразу, щойно ви виходите з Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Запитувати PIN-код або $method для відкриття Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'До цієї трибуни поки що не можна приєднатися через це з\'єднання. Перезапустіть Tyne і спробуйте ще раз.';

  @override
  String messageA11yAccount(String name) {
    return 'Акаунт: $name';
  }

  @override
  String get personaRemoveTagPair => 'Вилучити пару тегів';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne зберігає кожен елемент вибраного як файл на цьому телефоні та оновлює копії, коли ви додаєте або видаляєте вибране. Якщо оригінальний файл елемента більше недоступний, його можна відновити з цієї копії.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne зберігає кожен елемент вибраного як файл у вибраній вами теці та оновлює теку, коли ви додаєте або видаляєте вибране. Якщо оригінальний файл елемента більше недоступний, його можна відновити з цієї копії.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Цей архів створено новішою версією Tyne. Оновіть застосунок і спробуйте ще раз.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Не вдається прочитати цей файл. Виберіть архів вибраного Tyne (.zip) або список посилань (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne не вдалося зберегти копії на цьому телефоні. Спробуйте ще раз.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne не може знайти теку. Знову під\'єднайте диск або виберіть іншу теку.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne не має дозволу записувати в цю теку. Виберіть іншу теку або змініть її дозволи.';

  @override
  String get backupCodesGenerateNew => 'Згенерувати нові коди';

  @override
  String get backupCodesGenerateNewDescription =>
      'Отримайте новий набір резервних кодів для відновлення облікового запису. Старі коди перестануть працювати.';

  @override
  String get backupCodesRegenerateTitle => 'Згенерувати резервні коди повторно';

  @override
  String get backupCodesRegenerateDescription =>
      'Це анулює ваші наявні резервні коди та згенерує нові.';

  @override
  String get discardChangesTitle => 'Відкинути незбережені зміни?';

  @override
  String get discardChangesDescription =>
      'Ваші зміни не збережено. Якщо їх відкинути, повернути їх буде неможливо.';

  @override
  String get discardChangesKeepEditing => 'Продовжити редагування';

  @override
  String get discardChangesConfirm => 'Відкинути зміни';

  @override
  String personaDraftRestored(String time) {
    return 'Незбережені зміни відновлено ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Незбережені зміни відновлено ($time), без нових зображень.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Залишайтеся в кількох облікових записах одночасно, у Tyne та на інших екземплярах, з панеллю облікових записів, їх перемикачем і спільними вхідними для всіх.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne підключається знову. Спробуйте ще раз, щойно з\'явиться мережа.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'З\'єднання на мить перервалося. Tyne повертає вас назад.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne вчасно не відповів на запит приєднання.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne не вдалося зв\'язатися з голосовим сервером.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Можливо, канал заповнений або потребує новішої версії Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne зараз зайнятий і не зміг підготувати файл $filename. Спробуйте ще раз за мить.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Не вдалося надіслати файл $filename. Tyne видаляє з фото й відео приховані дані, як-от місцезнаходження, але із цим файлом це не вдалося. Спробуйте зберегти нову копію у форматі PNG або JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Не вдалося надіслати файл $filename. Tyne видаляє з фото й відео приховані дані, як-от місцезнаходження, але із цим файлом це не вдалося. Спробуйте перетворити його на інший формат.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Зберігати невикористані емодзі й аватари';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Включно з іконками спільнот.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 рік';

  @override
  String get voiceMinimizeOwnPicture => 'Згорнути моє зображення';

  @override
  String get voiceShowOwnPicture => 'Показати моє зображення';
}
