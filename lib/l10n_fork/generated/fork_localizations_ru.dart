// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ForkLocalizationsRu extends ForkLocalizations {
  ForkLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Сменить персону';

  @override
  String get chatAttachmentPanelVoice => 'Голос';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Кнопка быстрого переключения';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Заменить кнопку голосового сообщения в поле ввода на кнопку быстрого переключения для удобной навигации';

  @override
  String get userSettingsCheckForUpdates => 'Проверить обновления';

  @override
  String get userSettingsCheckingForUpdates => 'Проверка обновлений…';

  @override
  String get userSettingsAppUpToDate => 'Tyne обновлен до последней версии';

  @override
  String get userSettingsUpdateAvailableTitle => 'Доступно обновление';

  @override
  String get userSettingsUpdateDownloadAction => 'Скачать и установить';

  @override
  String get userSettingsUpdateInstallAction => 'Установить обновление';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Скачивание обновления ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Не удалось проверить или скачать обновление.';

  @override
  String get personaSelectTitle => 'Выберите персону';

  @override
  String get personaSettingsHeader => 'Настройки персон';

  @override
  String get personaManageAction => 'Управление';

  @override
  String get personaSearchPlaceholder => 'Поиск персон, тегов, местоимений...';

  @override
  String get personaModeManual => 'Вручную';

  @override
  String get personaModeLast => 'Последнее использование';

  @override
  String get personaModeManualDescription =>
      'Всегда отправлять от имени выбранной персоны до изменения.';

  @override
  String get personaModeLastDescription =>
      'Автоматически переключается на персону, использованную в последнем сообщении.';

  @override
  String get personaRecentHeader => 'НЕДАВНИЕ ПЕРСОНЫ';

  @override
  String personaAllHeader(int count) {
    return 'ВСЕ ПЕРСОНЫ ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'РЕЗУЛЬТАТЫ ПОИСКА ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Основной аккаунт (по умолчанию)';

  @override
  String get personaEmptyState =>
      'Персоны ещё не настроены. Создайте персону в меню «Управление персонами».';

  @override
  String get personaEmptySearch => 'Подходящих персон не найдено.';

  @override
  String get personaEditTitle => 'Редактировать персону';

  @override
  String get personaCreateTitle => 'Создать персону';

  @override
  String get personaDisplayNameLabel => 'Отображаемое имя';

  @override
  String get personaPronounsLabel => 'Местоимения';

  @override
  String get personaPronounsHint => 'напр. они/их';

  @override
  String get personaAliasesLabel => 'Псевдонимы';

  @override
  String get personaAliasLabel => 'Псевдоним';

  @override
  String get personaAliasesHelp =>
      'Другие имена, по которым можно найти эту персону';

  @override
  String personaAddAlias(int count, int max) {
    return 'Добавить псевдоним ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Удалить псевдоним';

  @override
  String get personaBioHint => 'Расскажите другим об этой персоне...';

  @override
  String get personaUpdatedToast => 'Персона обновлена';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Не удалось обновить персону: $error';
  }

  @override
  String get personaSectionTitle => 'Персоны';

  @override
  String get personaDisplayNameHint => 'Имя персоны';

  @override
  String personaSendingAsTag(String name) {
    return 'Отправка от имени $name (по тегу)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Отправка от имени $name (зафиксировано)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Отправка от имени $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Публикация от имени $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Отправка как @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Не отправлено: ваши персоны ещё не загрузились.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Не отправлено: ваши персоны ещё не загрузились. Отправить от имени @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Всё равно отправить';

  @override
  String get personaMainAccount => 'Основной аккаунт';

  @override
  String get personaEditPersona => 'Редактировать персону';

  @override
  String get userSettingsNavPersonas => 'Персоны';

  @override
  String get personaSettingsDescription =>
      'Настройте режим активной персоны, отображаемый тег и управляйте отдельными персонами.';

  @override
  String get personaDisplayTagSection => 'Отображаемый тег';

  @override
  String get personaDisplayTagDescription =>
      'Отображаемый тег будет появляться рядом со всеми именами персон в сообщениях. Если тег не задан, будет показываться аватар вашего аккаунта.';

  @override
  String get personaDisplayTagLabel => 'Текст отображаемого тега';

  @override
  String get personaDisplayTagHint => 'напр. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Иконка отображаемого тега';

  @override
  String get personaUploadTagIcon => 'Загрузить значок';

  @override
  String get personaChangeTagIcon => 'Изменить значок';

  @override
  String get personaRemoveTagIcon => 'Удалить значок';

  @override
  String get personaChatPreviewTitle => 'Предпросмотр чата';

  @override
  String get personaChatPreviewSampleMessage =>
      'Привет! Это пример того, как выглядят сообщения с вашим отображаемым тегом и активной персоной.';

  @override
  String get personaListTitle => 'Настроенные персоны';

  @override
  String get personaAddButton => 'Добавить персону';

  @override
  String get personaActiveBadge => 'Активна';

  @override
  String get personaMakeActive => 'Сделать активной';

  @override
  String get personaDeleteTitle => 'Удалить персону';

  @override
  String personaDeleteMessage(String name) {
    return 'Вы уверены, что хотите удалить «$name»? Удалённые персоны можно потом восстановить в разделе «Удалённые персоны» (Настройки › Персоны).';
  }

  @override
  String get personaDeleteConfirm => 'Удалить';

  @override
  String get personaDeletedToast => 'Персона удалена';

  @override
  String get personaCreatedToast => 'Персона создана';

  @override
  String personaCreateFailedToast(String error) {
    return 'Не удалось создать персону: $error';
  }

  @override
  String get personaChangeAvatar => 'Изменить аватар';

  @override
  String get personaRemoveAvatar => 'Удалить аватар';

  @override
  String get personaUploadAvatar => 'Загрузить аватар';

  @override
  String get personaTagsLabel => 'Теги персоны';

  @override
  String get personaAutoTagDisabledLabel => 'Не распознавать теги этой персоны';

  @override
  String get personaAutoTagDisabledDescription =>
      'Ввод одного из этих тегов не переключит на эту персону. Тег будет отправлен так, как написан.';

  @override
  String get personaTagPrefixLabel => 'Префикс';

  @override
  String get personaTagSuffixLabel => 'Суффикс';

  @override
  String get personaVisibilityLabel => 'Видимость';

  @override
  String get personaVisibilityUnlisted => 'Скрытая';

  @override
  String get personaVisibilityPublic => 'Публичная';

  @override
  String get personaVisibilityPrivate => 'Приватная';

  @override
  String get personaNameRequired =>
      'Пожалуйста, введите отображаемое имя персоны';

  @override
  String get personaNameTooLong =>
      'Отображаемое имя персоны должно содержать не более 100 символов';

  @override
  String get personaTagPrefixTooLong =>
      'Префикс тега персоны должен содержать не более 32 символов';

  @override
  String get personaTagSuffixTooLong =>
      'Суффикс тега персоны должен содержать не более 32 символов';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Тег «$tag» уже используется персоной «$name».';
  }

  @override
  String get chatInsertTimestamp => 'Вставить метку времени';

  @override
  String get chatAttachmentSendVoiceMessage => 'Отправить голосовое сообщение';

  @override
  String get timestampPickerTitle => 'Вставить метку времени';

  @override
  String get timestampPickerInsert => 'Вставить';

  @override
  String get timestampCopied => 'Метка времени скопирована';

  @override
  String get timestampPickerTimeLabel => 'Время';

  @override
  String get timestampPickerDateLabel => 'ДАТА';

  @override
  String get timestampPickerTimeSectionLabel => 'ВРЕМЯ';

  @override
  String get timestampPickerTimezoneLabel => 'ЧАСОВОЙ ПОЯС';

  @override
  String get timestampPickerFormatPreviewLabel => 'ПРЕДПРОСМОТР ФОРМАТА';

  @override
  String get timestampPickerNlpPlaceholder =>
      'напр., завтра в 15:00, через 2 часа, сейчас';

  @override
  String get timestampPickerSearchTimezones => 'Поиск часовых поясов...';

  @override
  String get userProfileTimezoneSettingLabel => 'Часовой пояс';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Используется для отображения вашего местного времени в профиле.';

  @override
  String get userProfileTimezoneNone => 'Нет';

  @override
  String get chatReactAs => 'Реагировать как...';

  @override
  String get emojiCopy => 'Скопировать эмодзи';

  @override
  String get emojiCopyLink => 'Скопировать ссылку';

  @override
  String get emojiMarkFrequentlyUsed => 'Отметить как часто используемое';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Снять отметку «Часто используемое»';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Отметить как часто используемое этой персоной';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Снять отметку «Часто используемое этой персоной»';

  @override
  String get personaSignatureEmojisLabel => 'Фирменные эмодзи';

  @override
  String get personaSignatureEmojisDescription =>
      'Реакция фирменным эмодзи всегда ставится от имени этой персоны независимо от активной.';

  @override
  String get personaAddSignatureEmoji => 'Добавить эмодзи';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Этот эмодзи уже добавлен как фирменный эмодзи';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Фирменный эмодзи уже используется персоной «$name»';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Удалить фирменный эмодзи';

  @override
  String get signalBarLabel => 'Панель сигналов';

  @override
  String get signalBarShow => 'Показать панель сигналов';

  @override
  String get signalBarHide => 'Скрыть панель сигналов';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Никто не включил этот сигнал';

  @override
  String get signalBarReset => 'Сбросить сигнал для всех';

  @override
  String signalBarTurnOff(String name) {
    return 'Выключить $name';
  }

  @override
  String get signalBarDmTurnOn => 'Включить панель сигналов';

  @override
  String get signalBarDmTurnOff => 'Выключить панель сигналов';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Используйте $domain для инстанса по умолчанию или точный URL другого инстанса.';
  }

  @override
  String get instanceResetToDefault => 'Сбросить до инстанса по умолчанию';

  @override
  String get personaScopeTitle => 'Персона действует';

  @override
  String get personaScopeGlobal => 'Везде';

  @override
  String get personaScopeGlobalDescription => 'Одна персона для всех каналов.';

  @override
  String get personaScopeChannel => 'В каждом канале';

  @override
  String get personaScopeChannelDescription =>
      'Каждый канал хранит свою персону. Новые каналы начинаются с вашего аккаунта.';

  @override
  String get personaActiveForChannel => 'Активная персона для этого канала';

  @override
  String get personaPickerChannelOnly => 'Только для этого канала';

  @override
  String get personaProfilePrivate => 'Профиль этой персоны приватный.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Файл изображения слишком большой. Пожалуйста, выберите файл размером менее $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Поиск KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Не удалось скачать обновление';

  @override
  String get appUpdateInstallFailed => 'Не удалось установить обновление';

  @override
  String get personaChangeMessageFailed =>
      'Не удалось изменить персону сообщения';

  @override
  String get personaActiveCleared => 'Активная персона сброшена';

  @override
  String get klipyPoweredBy => 'При поддержке KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Пара тегов «$pattern» уже есть у этой персоны';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Добавить пару тегов ($count/5)';
  }

  @override
  String get personaTagExampleText => 'текст';

  @override
  String get personaPreviewNameFallback => 'Пользователь';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne неожиданно закрылся. Отправка анонимных данных о сбоях и ошибках помогает нам быстрее устранять проблемы.';

  @override
  String get crashReportingSectionDescription =>
      'Помогите исправлять ошибки в Tyne, отправляя данные о сбоях и производительности. По умолчанию выключено.';

  @override
  String get crashReportingDescription =>
      'Отчёты отправляются в собственную систему отслеживания ошибок Tyne, даже если вы вошли на другом сервере. Они не содержат названий серверов, идентификаторов или содержимого сообщений.';

  @override
  String get instanceStatusSignalLink =>
      'Присоединяйтесь к нашему чату в Signal, чтобы следить за новостями';

  @override
  String get instanceOutageBody => 'Попытка переподключения…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return 'На $domain идут технические работы. Tyne переподключится сам, как только сервер снова заработает.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Не удалось выполнить /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'В её скрипте есть проблема.';

  @override
  String guildCommandOneLine(String name) {
    return 'Текст после /$name должен помещаться в одну строку.';
  }

  @override
  String get permissionCreateCommands => 'Создавать команды';

  @override
  String get permissionManageCommands => 'Управлять командами';

  @override
  String get permissionUseExternalCommands => 'Использовать внешние команды';

  @override
  String get permissionCreateCommandsDescription =>
      'Создавать команды для этого сообщества, а также изменять и удалять свои.';

  @override
  String get permissionManageCommandsDescription =>
      'Изменять и удалять команды любых участников этого сообщества.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Использовать команды из других сообществ.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Использовать команды из других сообществ в этом канале.';

  @override
  String get guildSettingsCategoryMessageTools => 'Инструменты сообщений';

  @override
  String get guildSettingsCommands => 'Команды';

  @override
  String get guildCommandsLoadFailed => 'Не удалось загрузить команды.';

  @override
  String get guildCommandsSubtitle =>
      'Сообщения, которые участники могут отправить, введя /name.';

  @override
  String get guildCommandsSlots => 'Слоты для команд';

  @override
  String get guildCommandsNew => 'Новая команда';

  @override
  String get guildCommandsSearch => 'Поиск команд';

  @override
  String get guildCommandsEmptyTitle => 'Нет команд';

  @override
  String get guildCommandsEmptyBody => 'У этого сообщества пока нет команд.';

  @override
  String get guildCommandsSaved => 'Команды сохранены';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Не удалось сохранить /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Изменить /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Удалить /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Это действие нельзя отменить. Сообщения, созданные этой командой, по-прежнему показывают, какая команда их создала.';

  @override
  String get guildCommandDelete => 'Удалить';

  @override
  String get guildCommandDeleteCommand => 'Удалить команду';

  @override
  String get guildCommandSectionCommand => 'Команда';

  @override
  String get guildCommandName => 'Название';

  @override
  String get guildCommandNameInvalid =>
      'Используйте строчные буквы, цифры, - и _, не более 32 символов.';

  @override
  String get guildCommandNameTaken =>
      'Это имя уже занято другой командой или встроенной командой.';

  @override
  String get guildCommandDescription => 'Описание';

  @override
  String get guildCommandSectionInput => 'Ввод';

  @override
  String get guildCommandInputNone => 'Нет';

  @override
  String get guildCommandInputOptional => 'Необязательно';

  @override
  String get guildCommandInputRequired => 'Обязательно';

  @override
  String get guildCommandHint => 'Подсказка';

  @override
  String get guildCommandMessage => 'Сообщение';

  @override
  String get guildCommandInsert => 'Вставить:';

  @override
  String get guildCommandInsertPerson => 'Кто её использует';

  @override
  String get guildCommandInsertInput => 'Что вводят';

  @override
  String get guildCommandPreview => 'Предпросмотр';

  @override
  String get guildCommandSampleInput => 'Пример ввода';

  @override
  String guildCommandMadeWith(String name) {
    return 'Создано с помощью /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Очистите поле сообщения, чтобы использовать /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Это ничего не отправит, поэтому команда не сработает.';

  @override
  String get guildCommandUseScriptEditor => 'Использовать редактор скриптов';

  @override
  String get guildCommandUseBasicEditor => 'Использовать простой редактор';

  @override
  String get guildCommandScript => 'Скрипт';

  @override
  String get guildCommandRunAgain => 'Выполнить ещё раз';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Нет тега с именем $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Нет фильтра с именем $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name нигде не закрывается.';
  }

  @override
  String get guildCommandIssueTooLong => 'Скрипт слишком длинный.';

  @override
  String get guildCommandIssueTooLarge =>
      'Скрипт создаёт слишком много текста.';

  @override
  String get guildCommandIssueTooSlow => 'Скрипт выполнялся слишком долго.';

  @override
  String get guildCommandIssueInvalid => 'Эту часть не удаётся прочитать.';

  @override
  String get guildCommandIssueFailed =>
      'Выполнение этой части прервалось с ошибкой.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Строка $line, столбец $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Справка по скриптам';

  @override
  String get guildCommandReferencePerson =>
      'Кто её использует, в виде упоминания';

  @override
  String get guildCommandReferencePersonName => 'Имя того, кто её использует';

  @override
  String get guildCommandReferenceTarget =>
      'Первый упомянутый человек, если есть';

  @override
  String get guildCommandReferenceTargetName => 'Имя этого человека';

  @override
  String get guildCommandReferenceChannel => 'Канал в виде упоминания';

  @override
  String get guildCommandReferenceCommunity => 'Название этого сообщества';

  @override
  String get guildCommandExampleRandom => 'Выбрать случайный вариант';

  @override
  String get guildCommandExampleDepends =>
      'Изменить сообщение в зависимости от введённого';

  @override
  String get guildCommandExampleOneWord => 'Выбрать случайное слово';

  @override
  String get guildCommandExampleWordForNumber => 'Подобрать слово к числу';

  @override
  String get guildCommandExampleOrdinal => 'Записать число как 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Полное руководство по скриптам';

  @override
  String get guildCommandCounters => 'Счётчики';

  @override
  String get guildCommandCounterAdd => 'Добавить счётчик';

  @override
  String get guildCommandCounterSeparately => 'Считать отдельно для каждого:';

  @override
  String get guildCommandCounterPersonMentioned => 'Упомянутый человек';

  @override
  String get guildCommandCounterChannel => 'Канал';

  @override
  String get guildCommandCounterPersonas => 'Считать персоны отдельно';

  @override
  String get guildCommandCounterRemove => 'Удалить счётчик';

  @override
  String get guildCommandCounterReset => 'Сбросить значения';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Сбросить значения $name? Это нельзя отменить.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Используйте строчные буквы, цифры и _, начинайте с буквы и не берите имя, которое уже используют скрипты.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Используйте его в скрипте как $variable. Каждый запуск сначала прибавляет один, поэтому первый читает 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Уведомлять о каждом сообщении';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Если выключено, активный разговор уведомляет один раз, а затем обновляется беззвучно, пока вы его не прочитаете или не смахнёте.';

  @override
  String personaGalleryTitle(int count) {
    return 'Персоны ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Поиск по персонам $name';
  }

  @override
  String get personaGallerySearchOwn => 'Поиск по вашим персонам';

  @override
  String get personaGallerySortBy => 'Сортировка';

  @override
  String get personaGallerySortName => 'Имя (А–Я)';

  @override
  String get personaGallerySortMostUsed => 'Самые используемые';

  @override
  String get personaGallerySortRecentlyUsed => 'Недавно использованные';

  @override
  String get personaGalleryViewGallery => 'Галерея';

  @override
  String get personaGalleryViewList => 'Список';

  @override
  String get personaGalleryViewAvatars => 'Аватары';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персоны',
      many: '$count персон',
      few: '$count персоны',
      one: '$count персона',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown из $total персон';
  }

  @override
  String get personaGalleryNoMatch =>
      'Ни одна персона не подходит под ваш запрос.';

  @override
  String get personaGalleryLoadFailed => 'Не удалось загрузить персоны.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count публичной персоны',
      many: '$count публичных персон',
      few: '$count публичные персоны',
      one: '$count публичную персону',
    );
    return 'Другие видят $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Показать скрытые и приватные';

  @override
  String get personaGalleryManage => 'Управление персонами';

  @override
  String get personaGalleryNonePublic =>
      'Ни одна из ваших персон пока не публичная. Другие увидят персону здесь, когда вы выберете для неё видимость «Публичная».';

  @override
  String get personaGalleryNoBio => 'Описания пока нет.';

  @override
  String personaGalleryCreated(String date) {
    return 'Создана $date';
  }

  @override
  String get personaBulkSelect => 'Выбрать';

  @override
  String get personaBulkSelectAll => 'Выбрать все';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get personaFilterAll => 'Все';

  @override
  String get personaBulkMakePublic => 'Сделать публичными';

  @override
  String get personaBulkMakeUnlisted => 'Сделать скрытыми';

  @override
  String get personaBulkMakePrivate => 'Сделать приватными';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персоны публичными',
      many: '$count персон публичными',
      few: '$count персоны публичными',
      one: '$count персону публичной',
    );
    return 'Сделать $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персоны приватными',
      many: '$count персон приватными',
      few: '$count персоны приватными',
      one: '$count персону приватной',
    );
    return 'Сделать $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персоны',
      many: '$count персон',
      few: '$count персоны',
      one: '$count персону',
    );
    return 'Удалить $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Другие увидят их в вашем списке персон и смогут открыть их профили. Вы можете вернуть всё в любой момент.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Их профили будут скрыты от других. Их имена и аватары по-прежнему будут видны у их сообщений и реакций.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Удалённые персоны можно потом восстановить в разделе «Удалённые персоны» (Настройки › Персоны).';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персоны теперь публичные',
      many: '$count персон теперь публичные',
      few: '$count персоны теперь публичные',
      one: '$count персона теперь публичная',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персоны теперь скрытые',
      many: '$count персон теперь скрытые',
      few: '$count персоны теперь скрытые',
      one: '$count персона теперь скрытая',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count персоны теперь приватные',
      many: '$count персон теперь приватные',
      few: '$count персоны теперь приватные',
      one: '$count персона теперь приватная',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count персоны',
      many: 'Удалено $count персон',
      few: 'Удалены $count персоны',
      one: 'Удалена $count персона',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Не удалось изменить персоны. Попробуйте ещё раз.';

  @override
  String get personaFilterEmpty => 'Здесь нет персон.';

  @override
  String get personaGalleryChooseFeatured => 'Выбрать персоны для показа';

  @override
  String get personaUndo => 'Отменить';

  @override
  String get personaReactionsTitle => 'Ваши реакции';

  @override
  String get personaReactionsEveryoneElse => 'ВСЕ ОСТАЛЬНЫЕ';

  @override
  String get personaReactionsCurrent => 'ТЕКУЩАЯ';

  @override
  String get personaReactionsAccount => 'Аккаунт';

  @override
  String get personaReactionsSomeoneElse => 'Реагировать как кто-то другой...';

  @override
  String get personaReactionsDone => 'Готово';

  @override
  String get personaSettingsReactionsHeader => 'Реакции';

  @override
  String get personaSettingsMultiReactions =>
      'Реагировать сразу как несколько персон';

  @override
  String get personaDuplicateButton => 'Дублировать персону';

  @override
  String personaCopyOf(String name) {
    return 'Копия персоны $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чата',
      many: '$count чатов',
      few: '$count чата',
      one: '$count чат',
    );
    return 'Твои сигналы везде · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чата',
      many: '$count чатов',
      few: '$count чата',
      one: '$count чат',
    );
    return 'Включить везде ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Включить $label везде';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Выключить все';

  @override
  String get signalsEverywhereRestore => 'Восстановить…';

  @override
  String get signalsEverywhereNone =>
      'Ни один из твоих сигналов нигде не включён.';

  @override
  String get signalsRestoreTitle => 'Восстановить твои сигналы?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Возвращает то, что было включено до включения сигнала $label везде ($time). То, что включено там сейчас, выключится.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Возвращает то, что было включено до выключения всех сигналов ($time). То, что включено там сейчас, выключится.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Возвращает то, что было включено до твоего последнего восстановления ($time). То, что включено там сейчас, выключится.';
  }

  @override
  String get signalsRestoreNow => 'Сейчас';

  @override
  String get signalsRestoreAfter => 'После';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Пропущены, так как ты больше не можешь там писать: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Восстановить';

  @override
  String get signalsRestoreUnavailable =>
      'Не удалось загрузить, что изменит «Восстановить». Попробуй ещё раз.';

  @override
  String get signalsRestoreNothing => 'Нечего восстанавливать.';

  @override
  String get signalsProfileMenu => 'Сигналы';

  @override
  String get signalsEverywhereTurnOffChat => 'Выключить сигналы';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Возвращает то, что было включено до твоего последнего изменения везде ($time). То, что включено там сейчас, выключится.';
  }

  @override
  String get personaCopyBadge => 'Новая персона';

  @override
  String get deletedPersonasTitle => 'Удалённые персоны';

  @override
  String get deletedPersonasDescription =>
      'Удалённые персоны по-прежнему видны в своих старых сообщениях, но их никто не может выбрать, и они не учитываются в вашем лимите. Восстановление возвращает ту же персону вместе с её историей.';

  @override
  String get deletedPersonasShow => 'Показать удалённые персоны';

  @override
  String get deletedPersonasLoadFailed =>
      'Не удалось загрузить удалённые персоны.';

  @override
  String get deletedPersonasEmpty => 'Удалённых персон нет.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Удалена $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Использована $count раза',
      many: 'Использована $count раз',
      few: 'Использована $count раза',
      one: 'Использована $count раз',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Восстановить';

  @override
  String personaRestored(String name) {
    return 'Персона $name восстановлена.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Вернулась без $items: теперь они у другой персоны.';
  }

  @override
  String get personaRestoreFailed => 'Не удалось восстановить персону.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Восстановить $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Стикеры сохраняют свой размер, до 2048 пикселей по каждой стороне, и должны быть меньше $maxSize. Более крупные статические изображения автоматически уменьшаются и сжимаются. Анимированные стикеры и SVG должны сразу укладываться в этот лимит.';
  }

  @override
  String get importedUserTag => 'Импортирован';

  @override
  String get importedUserTooltip =>
      'Заглушка для человека, которого нет в Tyne: эти сообщения импортированы из Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name нет в Tyne: эта переписка импортирована из Discord, и новые сообщения до него не дойдут.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Сортировка и группировка';

  @override
  String get guildEmojiSortName => 'Имя (А–Я)';

  @override
  String get guildEmojiSortRecent => 'Недавно добавленные';

  @override
  String get guildEmojiGroupSplit => 'Неанимированные и анимированные отдельно';

  @override
  String get guildEmojiGroupTogether => 'Все в одном списке';

  @override
  String guildEmojiAllSection(int count) {
    return 'Эмодзи ($count)';
  }

  @override
  String get forwardAs => 'Переслать как';

  @override
  String forwardAsName(String name) {
    return 'Переслать как $name';
  }

  @override
  String get personaGroupNew => 'Новая группа';

  @override
  String get personaGroupNameLabel => 'Название группы';

  @override
  String get personaGroupCreate => 'Создать группу';

  @override
  String get personaGroupRename => 'Переименовать группу';

  @override
  String get personaGroupDelete => 'Удалить группу';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Удалить группу «$name»? Персоны в ней сохранятся.';
  }

  @override
  String get personaGroupNone => 'Вне групп';

  @override
  String get personaGroups => 'Группы';

  @override
  String get personaGroupAddTo => 'Добавить в группу';

  @override
  String get personaGroupNewEllipsis => 'Новая группа…';

  @override
  String get personaGroupSelectMembers => 'Выбрать персоны в ней';

  @override
  String get personaGroupsDone => 'Готово';

  @override
  String personaGroupOptions(String name) {
    return 'Параметры группы $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Убрать из «$name»';
  }

  @override
  String get personaGroupFailed =>
      'Не удалось изменить группы. Попробуйте ещё раз.';

  @override
  String get personaMentionableByLabel => 'Кто может упоминать';

  @override
  String get personaMentionableByEveryone => 'Все';

  @override
  String get personaMentionableBySelf => 'Только вы';

  @override
  String get personaMentionableByNobody => 'Никто';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Найти эту персону через @ или поиск может любой.';

  @override
  String get personaMentionableBySelfDescription =>
      'Найти её через @ или поиск может только ваш аккаунт.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Не появляется в подсказках @ и фильтрах поиска, даже у вас. Персона по-прежнему может писать, а её профиль зависит от видимости.';

  @override
  String get personaMentionableByFollows =>
      'Определяется видимостью, пока вы не выберете.';

  @override
  String get personaMentionableByFollowVisibility => 'По видимости';

  @override
  String get personaBulkMentions => 'Упоминания';

  @override
  String get personaBulkMentionsEveryone => 'Разрешить упоминания всем';

  @override
  String get personaBulkMentionsSelf => 'Разрешить упоминания только вам';

  @override
  String get personaBulkMentionsNobody => 'Запретить упоминания всем';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Упоминать $count персоны теперь могут все',
      many: 'Упоминать $count персон теперь могут все',
      few: 'Упоминать $count персоны теперь могут все',
      one: 'Упоминать $count персону теперь могут все',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Упоминать $count персоны теперь можете только вы',
      many: 'Упоминать $count персон теперь можете только вы',
      few: 'Упоминать $count персоны теперь можете только вы',
      one: 'Упоминать $count персону теперь можете только вы',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Упоминать $count персоны теперь не может никто',
      many: 'Упоминать $count персон теперь не может никто',
      few: 'Упоминать $count персоны теперь не может никто',
      one: 'Упоминать $count персону теперь не может никто',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Упоминания $count персоны теперь определяются видимостью',
      many: 'Упоминания $count персон теперь определяются видимостью',
      few: 'Упоминания $count персон теперь определяются видимостью',
      one: 'Упоминания $count персоны теперь определяются видимостью',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Эта персона ни у кого не появляется в подсказках упоминаний';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Удалить это сообщение из закладок?';

  @override
  String get chatAudioViewCover => 'Показать обложку';

  @override
  String get mediaViewerShowControls => 'Показать элементы управления';

  @override
  String get mediaViewerHideControls => 'Скрыть элементы управления';

  @override
  String get personaBlockButton => 'Заблокировать';

  @override
  String get personaUnblockButton => 'Разблокировать';

  @override
  String get personaBlockConfirmTitle => 'Заблокировать персону';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Заблокировать $personaName? Её сообщения будут свёрнуты, как у заблокированного пользователя. Другие персоны $ownerName это не затронет.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Разблокировать персону';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Разблокировать $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Не удалось заблокировать персону. Попробуй ещё раз.';

  @override
  String get personaUnblockFailed =>
      'Не удалось разблокировать персону. Попробуй ещё раз.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Добавлять пробел после эмодзи';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Выключите, чтобы ставить эмодзи вплотную друг к другу, — для картинок из нескольких эмодзи.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'пробел после эмодзи';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Политика конфиденциальности приложения Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Нет подключения к сети. Tyne переподключится, когда вы снова будете в сети.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Контент 18+ отключён на iPhone и iPad. Чтобы просматривать здесь сообщества и каналы с отметкой 18+, откройте Tyne в веб-версии или на компьютере, перейдите в раздел «Конфиденциальность» в настройках и включите «Разрешить контент 18+ на iPhone и iPad».';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Чтобы выбрать здесь «Показывать», откройте Tyne в веб-версии или на компьютере, перейдите в раздел «Конфиденциальность» в настройках и включите «Разрешить контент 18+ на iPhone и iPad».';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Похоже, вы используете $processor. Если добавить поверх этого обработку звука Tyne, возможны скачки громкости или искажения. Прямой ввод передаёт ваш звук без изменений.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Доставка в фоновом режиме ограничена. Разрешите Tyne работать в фоновом режиме, чтобы уведомления приходили вовремя';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Отчёты содержат журналы сбоев, ошибки, данные о производительности, время выполнения сетевых запросов, а также экраны и нажатия, которые привели к проблеме, и привязаны к случайному ID этой установки. Они никогда не содержат текст сообщений и отправляются только в собственную систему отслеживания ошибок Tyne. Вы можете отключить это в любой момент.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Этот экземпляр устарел для этого приложения. Попросите администратора $domain обновить его.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return 'На $domain работает более новая версия сервера, чем поддерживает это приложение. Обновите приложение и попробуйте ещё раз.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain не использует защищённое соединение (https). Tyne подключается по http только к экземплярам в вашей локальной сети.';
  }

  @override
  String get assistantNeedsLoginTyne =>
      'Сначала откройте Tyne и войдите в систему.';

  @override
  String get assistantNotFoundTyne => 'Tyne не удалось найти это.';

  @override
  String get assistantFailedTyne => 'Tyne не смог выполнить это.';

  @override
  String get assistantOkOpenedTyne => 'Открываю Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne запрашивает ваш PIN-код, когда приложение пробудет в фоновом режиме выбранное вами время. Блокировка приложения действует для всех аккаунтов на этом устройстве.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne будет открываться без запроса PIN-кода.';

  @override
  String get appLockUnlockTitleTyne => 'Разблокировать Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Разблокировать Tyne';

  @override
  String get appLockRowDescriptionTyne =>
      'Запрашивать PIN-код для открытия Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Включено. Блокируется сразу, как только вы выходите из Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Запрашивать PIN-код или $method для открытия Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'К этой трибуне пока нельзя подключиться через это соединение. Перезапустите Tyne и попробуйте ещё раз.';

  @override
  String messageA11yAccount(String name) {
    return 'Аккаунт: $name';
  }

  @override
  String get personaRemoveTagPair => 'Удалить пару тегов';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne сохраняет каждый элемент избранного как файл на этом телефоне и обновляет копии, когда вы добавляете или удаляете избранное. Если исходный файл элемента больше недоступен, его можно восстановить из этой копии.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne сохраняет каждый элемент избранного как файл в выбранной вами папке и обновляет папку, когда вы добавляете или удаляете избранное. Если исходный файл элемента больше недоступен, его можно восстановить из этой копии.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Этот архив создан более новой версией Tyne. Обновите приложение и повторите попытку.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Не удаётся прочитать этот файл. Выберите архив избранного Tyne (.zip) или список ссылок (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne не удалось сохранить копии на этом телефоне. Повторите попытку.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne не может найти папку. Подключите диск снова или выберите другую папку.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'У Tyne нет прав на запись в эту папку. Выберите другую папку или измените её права доступа.';

  @override
  String get backupCodesGenerateNew => 'Создать новые коды';

  @override
  String get backupCodesGenerateNewDescription =>
      'Получите новый набор резервных кодов для восстановления аккаунта. Старые коды перестанут работать.';

  @override
  String get backupCodesRegenerateTitle =>
      'Сгенерировать резервные коды заново';

  @override
  String get backupCodesRegenerateDescription =>
      'Это сделает недействительными ваши текущие резервные коды и сгенерирует новые.';

  @override
  String get discardChangesTitle => 'Отменить несохранённые изменения?';

  @override
  String get discardChangesDescription =>
      'Ваши изменения не сохранены. После отмены вернуть их будет нельзя.';

  @override
  String get discardChangesKeepEditing => 'Продолжить редактирование';

  @override
  String get discardChangesConfirm => 'Отменить изменения';

  @override
  String personaDraftRestored(String time) {
    return 'Несохранённые изменения восстановлены ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Несохранённые изменения восстановлены ($time), без новых изображений.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Оставайтесь в нескольких аккаунтах одновременно, в Tyne и на других экземплярах, с панелью аккаунтов, их переключателем и общими входящими для всех.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne переподключается. Попробуйте ещё раз, когда вы снова будете в сети.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Соединение ненадолго прервалось. Tyne возвращает вас обратно.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne вовремя не ответил на запрос о подключении.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne не удалось связаться с голосовым сервером.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Возможно, канал заполнен или требует более новой версии Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne сейчас занят и не смог подготовить файл $filename. Попробуйте ещё раз чуть позже.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Не удалось отправить файл $filename. Tyne удаляет из фото и видео скрытые данные, например местоположение, но с этим файлом это не получилось. Попробуйте сохранить новую копию в формате PNG или JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Не удалось отправить файл $filename. Tyne удаляет из фото и видео скрытые данные, например местоположение, но с этим файлом это не получилось. Попробуйте преобразовать его в другой формат.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Хранить неиспользуемые эмодзи и аватары';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Включая значки сообществ.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 год';

  @override
  String get voiceMinimizeOwnPicture => 'Свернуть моё изображение';

  @override
  String get voiceShowOwnPicture => 'Показать моё изображение';
}
