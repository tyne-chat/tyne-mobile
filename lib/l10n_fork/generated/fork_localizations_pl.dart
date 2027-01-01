// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class ForkLocalizationsPl extends ForkLocalizations {
  ForkLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Zmień personę';

  @override
  String get chatAttachmentPanelVoice => 'Głos';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Przycisk szybkiego przełączania';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Zastąp przycisk wiadomości głosowej w polu wprowadzania przyciskiem szybkiego przełącznika';

  @override
  String get userSettingsCheckForUpdates => 'Sprawdź aktualizacje';

  @override
  String get userSettingsCheckingForUpdates => 'Sprawdzanie aktualizacji…';

  @override
  String get userSettingsAppUpToDate => 'Tyne jest aktualny';

  @override
  String get userSettingsUpdateAvailableTitle => 'Dostępna aktualizacja';

  @override
  String get userSettingsUpdateDownloadAction => 'Pobierz i zainstaluj';

  @override
  String get userSettingsUpdateInstallAction => 'Zainstaluj aktualizację';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Pobieranie aktualizacji ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Nie udało się sprawdzić lub pobrać aktualizacji.';

  @override
  String get personaSelectTitle => 'Wybierz personę';

  @override
  String get personaSettingsHeader => 'Ustawienia person';

  @override
  String get personaManageAction => 'Zarządzaj';

  @override
  String get personaSearchPlaceholder => 'Szukaj person, tagów, zaimków...';

  @override
  String get personaModeManual => 'Ręczny';

  @override
  String get personaModeLast => 'Ostatnio używana';

  @override
  String get personaModeManualDescription =>
      'Zawsze wysyła jako wybrana persona do momentu zmiany.';

  @override
  String get personaModeLastDescription =>
      'Automatycznie przełącza na personę użytą w ostatniej wiadomości.';

  @override
  String get personaRecentHeader => 'OSTATNIE PERSONY';

  @override
  String personaAllHeader(int count) {
    return 'WSZYSTKIE PERSONY ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'WYNIKI WYSZUKIWANIA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Konto główne (domyślne)';

  @override
  String get personaEmptyState =>
      'Nie skonfigurowano jeszcze żadnych person. Utwórz jedną w menu „Zarządzaj personami”.';

  @override
  String get personaEmptySearch => 'Nie znaleziono pasujących person.';

  @override
  String get personaEditTitle => 'Edytuj personę';

  @override
  String get personaCreateTitle => 'Utwórz personę';

  @override
  String get personaDisplayNameLabel => 'Nazwa wyświetlana';

  @override
  String get personaPronounsLabel => 'Zaimki';

  @override
  String get personaPronounsHint => 'np. ono/jego';

  @override
  String get personaAliasesLabel => 'Aliasy';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp =>
      'Inne nazwy, po których znajdziesz tę personę';

  @override
  String personaAddAlias(int count, int max) {
    return 'Dodaj alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Usuń alias';

  @override
  String get personaBioHint => 'Opowiedz innym o tej personie...';

  @override
  String get personaUpdatedToast => 'Zaktualizowano personę';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Nie udało się zaktualizować persony: $error';
  }

  @override
  String get personaSectionTitle => 'Persony';

  @override
  String get personaDisplayNameHint => 'Nazwa persony';

  @override
  String personaSendingAsTag(String name) {
    return 'Wysyłanie jako $name (dopasowane przez tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Wysyłanie jako $name (zablokowane)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Wysyłanie jako $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Publikowanie jako $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Wysyłanie jako @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Nie wysłano: twoje persony jeszcze się nie wczytały.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Nie wysłano: twoje persony jeszcze się nie wczytały. Wysłać zamiast tego jako @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Wyślij mimo to';

  @override
  String get personaMainAccount => 'Konto główne';

  @override
  String get personaEditPersona => 'Edytuj personę';

  @override
  String get userSettingsNavPersonas => 'Persony';

  @override
  String get personaSettingsDescription =>
      'Skonfiguruj tryb aktywnej persony, własny widoczny tag i zarządzaj poszczególnymi personami.';

  @override
  String get personaDisplayTagSection => 'Widoczny tag';

  @override
  String get personaDisplayTagDescription =>
      'Widoczny tag pojawi się obok nazw wszystkich person w wiadomościach. Jeśli nie ustawiono tagu, zostanie pokazane zdjęcie profilowe twojego konta.';

  @override
  String get personaDisplayTagLabel => 'Tekst widocznego tagu';

  @override
  String get personaDisplayTagHint => 'np. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ikona widocznego tagu';

  @override
  String get personaUploadTagIcon => 'Prześlij ikonę';

  @override
  String get personaChangeTagIcon => 'Zmień ikonę';

  @override
  String get personaRemoveTagIcon => 'Usuń ikonę';

  @override
  String get personaChatPreviewTitle => 'Podgląd czatu';

  @override
  String get personaChatPreviewSampleMessage =>
      'Cześć! To jest podgląd tego, jak wyglądają wiadomości z twoim widocznym tagiem i aktywną personą.';

  @override
  String get personaListTitle => 'Skonfigurowane persony';

  @override
  String get personaAddButton => 'Dodaj personę';

  @override
  String get personaActiveBadge => 'Aktywna';

  @override
  String get personaMakeActive => 'Ustaw jako aktywną';

  @override
  String get personaDeleteTitle => 'Usuń personę';

  @override
  String personaDeleteMessage(String name) {
    return 'Czy na pewno chcesz usunąć „$name”? Usunięte persony możesz później przywrócić w sekcji Usunięte persony (Ustawienia › Persony).';
  }

  @override
  String get personaDeleteConfirm => 'Usuń';

  @override
  String get personaDeletedToast => 'Usunięto personę';

  @override
  String get personaCreatedToast => 'Utworzono personę';

  @override
  String personaCreateFailedToast(String error) {
    return 'Nie udało się utworzyć persony: $error';
  }

  @override
  String get personaChangeAvatar => 'Zmień awatar';

  @override
  String get personaRemoveAvatar => 'Usuń awatar';

  @override
  String get personaUploadAvatar => 'Prześlij awatar';

  @override
  String get personaTagsLabel => 'Tagi persony';

  @override
  String get personaAutoTagDisabledLabel => 'Nie rozpoznawaj tagów tej persony';

  @override
  String get personaAutoTagDisabledDescription =>
      'Wpisanie jednego z tych tagów nie przełączy na tę personę. Tag zostanie wysłany tak, jak został napisany.';

  @override
  String get personaTagPrefixLabel => 'Prefiks';

  @override
  String get personaTagSuffixLabel => 'Sufiks';

  @override
  String get personaVisibilityLabel => 'Widoczność';

  @override
  String get personaVisibilityUnlisted => 'Niepubliczna';

  @override
  String get personaVisibilityPublic => 'Publiczna';

  @override
  String get personaVisibilityPrivate => 'Prywatna';

  @override
  String get personaNameRequired => 'Wprowadź wyświetlaną nazwę persony';

  @override
  String get personaNameTooLong =>
      'Wyświetlana nazwa persony może mieć maksymalnie 100 znaków';

  @override
  String get personaTagPrefixTooLong =>
      'Prefiks tagu persony może mieć maksymalnie 32 znaki';

  @override
  String get personaTagSuffixTooLong =>
      'Sufiks tagu persony może mieć maksymalnie 32 znaki';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Tag \'$tag\' jest już używany przez \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Wstaw znacznik czasu';

  @override
  String get chatAttachmentSendVoiceMessage => 'Wyślij wiadomość głosową';

  @override
  String get timestampPickerTitle => 'Wstaw znacznik czasu';

  @override
  String get timestampPickerInsert => 'Wstaw';

  @override
  String get timestampCopied => 'Znacznik czasu skopiowany';

  @override
  String get timestampPickerTimeLabel => 'Czas';

  @override
  String get timestampPickerDateLabel => 'DATA';

  @override
  String get timestampPickerTimeSectionLabel => 'GODZINA';

  @override
  String get timestampPickerTimezoneLabel => 'STREFA CZASOWA';

  @override
  String get timestampPickerFormatPreviewLabel => 'PODGLĄD FORMATU';

  @override
  String get timestampPickerNlpPlaceholder =>
      'np. jutro o 15:00, za 2 godziny, teraz';

  @override
  String get timestampPickerSearchTimezones => 'Szukaj stref czasowych...';

  @override
  String get userProfileTimezoneSettingLabel => 'Strefa czasowa';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Służy do pokazywania Twojego czasu lokalnego na profilu.';

  @override
  String get userProfileTimezoneNone => 'Brak';

  @override
  String get chatReactAs => 'Zareaguj jako...';

  @override
  String get emojiCopy => 'Kopiuj emoji';

  @override
  String get emojiCopyLink => 'Kopiuj link';

  @override
  String get emojiMarkFrequentlyUsed => 'Oznacz jako często używane';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Usuń oznaczenie „Często używane”';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Oznacz jako często używane przez tę personę';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Usuń oznaczenie „Często używane przez tę personę”';

  @override
  String get personaSignatureEmojisLabel => 'Emoji podpisu';

  @override
  String get personaSignatureEmojisDescription =>
      'Reagowanie za pomocą emoji podpisu zawsze doda reakcję jako ta persona, niezależnie od aktywnej persony.';

  @override
  String get personaAddSignatureEmoji => 'Dodaj emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'To emoji zostało już dodane jako emoji podpisu';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Emoji podpisu jest już używane przez personę \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Usuń emoji podpisu';

  @override
  String get signalBarLabel => 'Pasek sygnałów';

  @override
  String get signalBarShow => 'Pokaż pasek sygnałów';

  @override
  String get signalBarHide => 'Ukryj pasek sygnałów';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nikt nie ma włączonego tego sygnału';

  @override
  String get signalBarReset => 'Zresetuj sygnał dla wszystkich';

  @override
  String signalBarTurnOff(String name) {
    return 'Wyłącz $name';
  }

  @override
  String get signalBarDmTurnOn => 'Włącz pasek sygnałów';

  @override
  String get signalBarDmTurnOff => 'Wyłącz pasek sygnałów';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Użyj $domain dla domyślnej instancji lub podaj dokładny adres URL innej instancji.';
  }

  @override
  String get instanceResetToDefault => 'Przywróć domyślną instancję';

  @override
  String get personaScopeTitle => 'Persona dotyczy';

  @override
  String get personaScopeGlobal => 'Wszędzie';

  @override
  String get personaScopeGlobalDescription =>
      'Jedna persona dla wszystkich kanałów.';

  @override
  String get personaScopeChannel => 'W każdym kanale';

  @override
  String get personaScopeChannelDescription =>
      'Każdy kanał zachowuje własną personę. Nowe kanały zaczynają jako twoje konto.';

  @override
  String get personaActiveForChannel => 'Aktywna persona dla tego kanału';

  @override
  String get personaPickerChannelOnly => 'Tylko dla tego kanału';

  @override
  String get personaProfilePrivate => 'Profil tej persony jest prywatny.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Plik obrazu jest za duży. Wybierz plik mniejszy niż $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Szukaj KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Nie udało się pobrać aktualizacji';

  @override
  String get appUpdateInstallFailed =>
      'Nie udało się zainstalować aktualizacji';

  @override
  String get personaChangeMessageFailed =>
      'Nie udało się zmienić persony wiadomości';

  @override
  String get personaActiveCleared => 'Wyczyszczono aktywną personę';

  @override
  String get klipyPoweredBy => 'Dostarczane przez KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Zduplikowana para tagów \'$pattern\' w tej personie';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Dodaj parę tagów ($count/5)';
  }

  @override
  String get personaTagExampleText => 'tekst';

  @override
  String get personaPreviewNameFallback => 'Użytkownik';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne nieoczekiwanie się zamknął. Udostępnianie anonimowych danych o awariach i błędach pomaga nam szybciej naprawiać problemy.';

  @override
  String get crashReportingSectionDescription =>
      'Pomóż naprawiać błędy w Tyne, udostępniając dane o awariach i wydajności. Domyślnie wyłączone.';

  @override
  String get crashReportingDescription =>
      'Raporty trafiają do własnego systemu śledzenia błędów Tyne, także po zalogowaniu się do innej instancji. Nie zawierają nazw instancji, identyfikatorów ani treści wiadomości.';

  @override
  String get instanceStatusSignalLink =>
      'Dołącz do naszego czatu na Signalu, aby być na bieżąco';

  @override
  String get instanceOutageBody => 'Próba ponownego połączenia…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return 'Na $domain trwają prace konserwacyjne. Tyne połączy się ponownie samodzielnie, gdy serwer wróci.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Nie udało się uruchomić /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Jego skrypt ma problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'To, co wpiszesz po /$name, musi zmieścić się w jednym wierszu.';
  }

  @override
  String get permissionCreateCommands => 'Tworzenie poleceń';

  @override
  String get permissionManageCommands => 'Zarządzanie poleceniami';

  @override
  String get permissionUseExternalCommands => 'Używaj zewnętrznych poleceń';

  @override
  String get permissionCreateCommandsDescription =>
      'Twórz polecenia dla tej społeczności oraz edytuj i usuwaj własne.';

  @override
  String get permissionManageCommandsDescription =>
      'Edytuj i usuwaj polecenia każdego w tej społeczności.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Używaj poleceń z innych społeczności.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Używaj poleceń z innych społeczności na tym kanale.';

  @override
  String get guildSettingsCategoryMessageTools => 'Narzędzia wiadomości';

  @override
  String get guildSettingsCommands => 'Polecenia';

  @override
  String get guildCommandsLoadFailed => 'Nie udało się wczytać poleceń.';

  @override
  String get guildCommandsSubtitle =>
      'Wiadomości, które członkowie mogą publikować, wpisując /name.';

  @override
  String get guildCommandsSlots => 'Miejsca na polecenia';

  @override
  String get guildCommandsNew => 'Nowe polecenie';

  @override
  String get guildCommandsSearch => 'Szukaj poleceń';

  @override
  String get guildCommandsEmptyTitle => 'Brak poleceń';

  @override
  String get guildCommandsEmptyBody => 'Ta społeczność nie ma jeszcze poleceń.';

  @override
  String get guildCommandsSaved => 'Polecenia zapisane';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Nie udało się zapisać /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Edytuj /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Usunąć /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Tego nie można cofnąć. Wiadomości utworzone tym poleceniem nadal pokazują, które polecenie je utworzyło.';

  @override
  String get guildCommandDelete => 'Usuń';

  @override
  String get guildCommandDeleteCommand => 'Usuń polecenie';

  @override
  String get guildCommandSectionCommand => 'Polecenie';

  @override
  String get guildCommandName => 'Nazwa';

  @override
  String get guildCommandNameInvalid =>
      'Użyj małych liter, cyfr, - i _, maksymalnie 32 znaki.';

  @override
  String get guildCommandNameTaken =>
      'Inne polecenie lub wbudowane polecenie ma już tę nazwę.';

  @override
  String get guildCommandDescription => 'Opis';

  @override
  String get guildCommandSectionInput => 'Wprowadzanie';

  @override
  String get guildCommandInputNone => 'Brak';

  @override
  String get guildCommandInputOptional => 'Opcjonalnie';

  @override
  String get guildCommandInputRequired => 'Wymagane';

  @override
  String get guildCommandHint => 'Podpowiedź';

  @override
  String get guildCommandMessage => 'Wiadomość';

  @override
  String get guildCommandInsert => 'Wstaw:';

  @override
  String get guildCommandInsertPerson => 'Osoba, która go używa';

  @override
  String get guildCommandInsertInput => 'To, co wpisują';

  @override
  String get guildCommandPreview => 'Podgląd';

  @override
  String get guildCommandSampleInput => 'Przykładowy tekst';

  @override
  String guildCommandMadeWith(String name) {
    return 'Utworzone poleceniem /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Wyczyść pole wiadomości, aby użyć /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Nic nie zostałoby opublikowane, więc polecenie by się nie powiodło.';

  @override
  String get guildCommandUseScriptEditor => 'Użyj edytora skryptów';

  @override
  String get guildCommandUseBasicEditor => 'Użyj podstawowego edytora';

  @override
  String get guildCommandScript => 'Skrypt';

  @override
  String get guildCommandRunAgain => 'Uruchom ponownie';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Nie ma tagu o nazwie $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Nie ma filtra o nazwie $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name nigdy się nie zamyka.';
  }

  @override
  String get guildCommandIssueTooLong => 'Skrypt jest za długi.';

  @override
  String get guildCommandIssueTooLarge => 'Skrypt tworzy za dużo tekstu.';

  @override
  String get guildCommandIssueTooSlow => 'Wykonywanie skryptu trwało za długo.';

  @override
  String get guildCommandIssueInvalid => 'Tej części nie można odczytać.';

  @override
  String get guildCommandIssueFailed =>
      'Ta część zatrzymała się z powodu błędu.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Wiersz $line, kolumna $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Pomoc dotycząca skryptów';

  @override
  String get guildCommandReferencePerson =>
      'Osoba, która go używa, jako wzmianka';

  @override
  String get guildCommandReferencePersonName => 'Nazwa osoby, która go używa';

  @override
  String get guildCommandReferenceTarget =>
      'Pierwsza wspomniana osoba, jeśli jest';

  @override
  String get guildCommandReferenceTargetName => 'Nazwa tej osoby';

  @override
  String get guildCommandReferenceChannel => 'Kanał jako wzmianka';

  @override
  String get guildCommandReferenceCommunity => 'Nazwa tej społeczności';

  @override
  String get guildCommandExampleRandom => 'Wybierz losowo jedną opcję';

  @override
  String get guildCommandExampleDepends =>
      'Zmień wiadomość zależnie od tego, co wpisano';

  @override
  String get guildCommandExampleOneWord => 'Wybierz losowo jedno słowo';

  @override
  String get guildCommandExampleWordForNumber =>
      'Wybierz słowo pasujące do liczby';

  @override
  String get guildCommandExampleOrdinal => 'Zapisz liczbę jako 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Pełny przewodnik po skryptach';

  @override
  String get guildCommandCounters => 'Liczniki';

  @override
  String get guildCommandCounterAdd => 'Dodaj licznik';

  @override
  String get guildCommandCounterSeparately => 'Licz osobno dla każdego:';

  @override
  String get guildCommandCounterPersonMentioned => 'Wspomniana osoba';

  @override
  String get guildCommandCounterChannel => 'Kanał';

  @override
  String get guildCommandCounterPersonas => 'Licz persony osobno';

  @override
  String get guildCommandCounterRemove => 'Usuń licznik';

  @override
  String get guildCommandCounterReset => 'Wyzeruj liczby';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Wyzerować liczby dla $name? Tej operacji nie można cofnąć.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Użyj małych liter, cyfr i _, zacznij od litery i nie wybieraj nazwy, której używają już skrypty.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Użyj go w skrypcie jako $variable. Każde uruchomienie najpierw dodaje jeden, więc pierwsze odczyta 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Powiadamiaj o każdej wiadomości';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Gdy wyłączone, aktywna rozmowa powiadamia tylko raz, a potem aktualizuje się po cichu, dopóki jej nie przeczytasz lub nie odrzucisz.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persony ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Szukaj w personach użytkownika $name';
  }

  @override
  String get personaGallerySearchOwn => 'Szukaj w swoich personach';

  @override
  String get personaGallerySortBy => 'Sortuj według';

  @override
  String get personaGallerySortName => 'Nazwa (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Najczęściej używane';

  @override
  String get personaGallerySortRecentlyUsed => 'Ostatnio używane';

  @override
  String get personaGalleryViewGallery => 'Galeria';

  @override
  String get personaGalleryViewList => 'Lista';

  @override
  String get personaGalleryViewAvatars => 'Awatary';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony',
      many: '$count person',
      few: '$count persony',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown z $total person';
  }

  @override
  String get personaGalleryNoMatch =>
      'Żadna persona nie pasuje do wyszukiwania.';

  @override
  String get personaGalleryLoadFailed => 'Nie udało się wczytać person.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count publicznej persony',
      many: '$count publicznych person',
      few: '$count publiczne persony',
      one: '$count publiczną personę',
    );
    return 'Inni widzą $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Pokaż niepubliczne i prywatne';

  @override
  String get personaGalleryManage => 'Zarządzaj personami';

  @override
  String get personaGalleryNonePublic =>
      'Żadna z twoich person nie jest jeszcze publiczna. Inni zobaczą tu personę, gdy ustawisz jej widoczność na Publiczna.';

  @override
  String get personaGalleryNoBio => 'Brak opisu.';

  @override
  String personaGalleryCreated(String date) {
    return 'Utworzono $date';
  }

  @override
  String get personaBulkSelect => 'Zaznacz';

  @override
  String get personaBulkSelectAll => 'Zaznacz wszystkie';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Wybrano: $count';
  }

  @override
  String get personaFilterAll => 'Wszystkie';

  @override
  String get personaBulkMakePublic => 'Ustaw jako publiczne';

  @override
  String get personaBulkMakeUnlisted => 'Ustaw jako niepubliczne';

  @override
  String get personaBulkMakePrivate => 'Ustaw jako prywatne';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony jako publiczne',
      many: '$count person jako publiczne',
      few: '$count persony jako publiczne',
      one: '$count personę jako publiczną',
    );
    return 'Ustawić $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony jako prywatne',
      many: '$count person jako prywatne',
      few: '$count persony jako prywatne',
      one: '$count personę jako prywatną',
    );
    return 'Ustawić $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony',
      many: '$count person',
      few: '$count persony',
      one: '$count personę',
    );
    return 'Usunąć $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Inni zobaczą je na twojej liście person i będą mogli otworzyć ich profile. W każdej chwili możesz to zmienić.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Ich profile zostaną ukryte przed innymi. Ich nazwy i awatary nadal będą widoczne przy ich wiadomościach i reakcjach.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Usunięte persony możesz później przywrócić w sekcji Usunięte persony (Ustawienia › Persony).';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony jest teraz publicznej',
      many: '$count person jest teraz publicznych',
      few: '$count persony są teraz publiczne',
      one: '$count persona jest teraz publiczna',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony jest teraz niepublicznej',
      many: '$count person jest teraz niepublicznych',
      few: '$count persony są teraz niepubliczne',
      one: '$count persona jest teraz niepubliczna',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony jest teraz prywatnej',
      many: '$count person jest teraz prywatnych',
      few: '$count persony są teraz prywatne',
      one: '$count persona jest teraz prywatna',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count persony',
      many: 'Usunięto $count person',
      few: 'Usunięto $count persony',
      one: 'Usunięto $count personę',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Nie udało się zmienić person. Spróbuj ponownie.';

  @override
  String get personaFilterEmpty => 'Brak person.';

  @override
  String get personaGalleryChooseFeatured => 'Wybierz persony do pokazania';

  @override
  String get personaUndo => 'Cofnij';

  @override
  String get personaReactionsTitle => 'Twoje reakcje';

  @override
  String get personaReactionsEveryoneElse => 'WSZYSCY POZOSTALI';

  @override
  String get personaReactionsCurrent => 'AKTUALNE';

  @override
  String get personaReactionsAccount => 'Konto';

  @override
  String get personaReactionsSomeoneElse => 'Zareaguj jako ktoś inny...';

  @override
  String get personaReactionsDone => 'Gotowe';

  @override
  String get personaSettingsReactionsHeader => 'Reakcje';

  @override
  String get personaSettingsMultiReactions => 'Reaguj jako kilka person naraz';

  @override
  String get personaDuplicateButton => 'Duplikuj personę';

  @override
  String personaCopyOf(String name) {
    return 'Kopia persony $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count czatu',
      many: '$count czatów',
      few: '$count czaty',
      one: '$count czat',
    );
    return 'Twoje sygnały wszędzie · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count czatu',
      many: '$count czatów',
      few: '$count czaty',
      one: '$count czat',
    );
    return 'Ustaw wszędzie ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Ustaw $label wszędzie';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Wyłącz wszystkie';

  @override
  String get signalsEverywhereRestore => 'Przywróć…';

  @override
  String get signalsEverywhereNone =>
      'Żaden z twoich sygnałów nie jest nigdzie włączony.';

  @override
  String get signalsRestoreTitle => 'Przywrócić twoje sygnały?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Przywraca to, co było włączone przed ustawieniem sygnału $label wszędzie ($time). To, co jest tam teraz włączone, zostanie wyłączone.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Przywraca to, co było włączone przed wyłączeniem wszystkich sygnałów ($time). To, co jest tam teraz włączone, zostanie wyłączone.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Przywraca to, co było włączone przed twoim ostatnim przywróceniem ($time). To, co jest tam teraz włączone, zostanie wyłączone.';
  }

  @override
  String get signalsRestoreNow => 'Teraz';

  @override
  String get signalsRestoreAfter => 'Po';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Pominięte, bo nie możesz już tam pisać: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Przywróć';

  @override
  String get signalsRestoreUnavailable =>
      'Nie udało się wczytać, co zmieniłoby „Przywróć”. Spróbuj ponownie.';

  @override
  String get signalsRestoreNothing => 'Nie ma czego przywracać.';

  @override
  String get signalsProfileMenu => 'Sygnały';

  @override
  String get signalsEverywhereTurnOffChat => 'Wyłącz sygnały';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Przywraca to, co było włączone przed twoją ostatnią zmianą wszędzie ($time). To, co jest tam teraz włączone, zostanie wyłączone.';
  }

  @override
  String get personaCopyBadge => 'Nowa persona';

  @override
  String get deletedPersonasTitle => 'Usunięte persony';

  @override
  String get deletedPersonasDescription =>
      'Usunięte persony nadal widać przy ich dawnych wiadomościach, ale nikt nie może ich wybrać i nie wliczają się do twojego limitu. Przywrócenie persony przywraca tę samą personę razem z jej historią.';

  @override
  String get deletedPersonasShow => 'Pokaż usunięte persony';

  @override
  String get deletedPersonasLoadFailed =>
      'Nie udało się wczytać usuniętych person.';

  @override
  String get deletedPersonasEmpty => 'Brak usuniętych person.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Usunięto $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Użyta $count razy',
      many: 'Użyta $count razy',
      few: 'Użyta $count razy',
      one: 'Użyta raz',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Przywróć';

  @override
  String personaRestored(String name) {
    return 'Persona $name wróciła.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Wróciła bez $items: ma je teraz inna persona.';
  }

  @override
  String get personaRestoreFailed => 'Nie udało się przywrócić persony.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Przywróć $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Naklejki zachowują swój rozmiar, do 2048 pikseli na każdym boku, i muszą mieć rozmiar mniejszy niż $maxSize. Większe statyczne obrazy są automatycznie zmniejszane i kompresowane. Animowane naklejki i pliki SVG muszą już spełniać ten limit.';
  }

  @override
  String get importedUserTag => 'Zaimportowane';

  @override
  String get importedUserTooltip =>
      'Konto zastępcze osoby, której nie ma na Tyne: te wiadomości zaimportowano z Discorda.';

  @override
  String importedDmBarrier(String name) {
    return '$name nie ma na Tyne: tę rozmowę zaimportowano z Discorda i nowe wiadomości do tej osoby nie dotrą.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sortowanie i grupowanie';

  @override
  String get guildEmojiSortName => 'Nazwa (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Ostatnio dodane';

  @override
  String get guildEmojiGroupSplit => 'Nieruchome i animowane osobno';

  @override
  String get guildEmojiGroupTogether => 'Wszystkie na jednej liście';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Przekaż jako';

  @override
  String forwardAsName(String name) {
    return 'Przekaż jako $name';
  }

  @override
  String get personaGroupNew => 'Nowa grupa';

  @override
  String get personaGroupNameLabel => 'Nazwa grupy';

  @override
  String get personaGroupCreate => 'Utwórz grupę';

  @override
  String get personaGroupRename => 'Zmień nazwę grupy';

  @override
  String get personaGroupDelete => 'Usuń grupę';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Usunąć grupę „$name”? Persony w niej zostaną zachowane.';
  }

  @override
  String get personaGroupNone => 'Poza grupami';

  @override
  String get personaGroups => 'Grupy';

  @override
  String get personaGroupAddTo => 'Dodaj do grupy';

  @override
  String get personaGroupNewEllipsis => 'Nowa grupa…';

  @override
  String get personaGroupSelectMembers => 'Zaznacz persony w niej';

  @override
  String get personaGroupsDone => 'Gotowe';

  @override
  String personaGroupOptions(String name) {
    return 'Opcje grupy $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Usuń z „$name”';
  }

  @override
  String get personaGroupFailed =>
      'Nie udało się zmienić grup. Spróbuj ponownie.';

  @override
  String get personaMentionableByLabel => 'Kto może wspominać';

  @override
  String get personaMentionableByEveryone => 'Wszyscy';

  @override
  String get personaMentionableBySelf => 'Tylko ty';

  @override
  String get personaMentionableByNobody => 'Nikt';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Każdy może znaleźć tę personę, wpisując @ lub wyszukując.';

  @override
  String get personaMentionableBySelfDescription =>
      'Znajduje ją tylko twoje konto, gdy wpisujesz @ lub wyszukujesz.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Pomijana w podpowiedziach @ i filtrach wyszukiwania, także twoich. Nadal może pisać, a jej profil zależy od Widoczności.';

  @override
  String get personaMentionableByFollows =>
      'Według Widoczności, dopóki nie wybierzesz.';

  @override
  String get personaMentionableByFollowVisibility => 'Według Widoczności';

  @override
  String get personaBulkMentions => 'Wzmianki';

  @override
  String get personaBulkMentionsEveryone => 'Zezwól na wzmianki wszystkim';

  @override
  String get personaBulkMentionsSelf => 'Zezwól na wzmianki tylko sobie';

  @override
  String get personaBulkMentionsNobody => 'Nie zezwalaj nikomu na wzmianki';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony mogą teraz wspominać wszyscy',
      many: '$count person mogą teraz wspominać wszyscy',
      few: '$count persony mogą teraz wspominać wszyscy',
      one: '$count personę mogą teraz wspominać wszyscy',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony możesz teraz wspominać tylko ty',
      many: '$count person możesz teraz wspominać tylko ty',
      few: '$count persony możesz teraz wspominać tylko ty',
      one: '$count personę możesz teraz wspominać tylko ty',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persony nie może teraz wspominać nikt',
      many: '$count person nie może teraz wspominać nikt',
      few: '$count person nie może teraz wspominać nikt',
      one: '$count persony nie może teraz wspominać nikt',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wzmianki $count persony zależą teraz od Widoczności',
      many: 'Wzmianki $count person zależą teraz od Widoczności',
      few: 'Wzmianki $count person zależą teraz od Widoczności',
      one: 'Wzmianki $count persony zależą teraz od Widoczności',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Nikt nie dostaje tej persony w podpowiedziach wzmianek';

  @override
  String get bookmarkRemoveConfirmDescription => 'Usunąć tę zakładkę?';

  @override
  String get chatAudioViewCover => 'Pokaż okładkę';

  @override
  String get mediaViewerShowControls => 'Pokaż kontrolki';

  @override
  String get mediaViewerHideControls => 'Ukryj kontrolki';

  @override
  String get personaBlockButton => 'Zablokuj';

  @override
  String get personaUnblockButton => 'Odblokuj';

  @override
  String get personaBlockConfirmTitle => 'Zablokuj personę';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Zablokować $personaName? Jej wiadomości będą zwinięte, jak wiadomości zablokowanego użytkownika. Nie wpłynie to na pozostałe persony użytkownika $ownerName.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Odblokuj personę';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Odblokować $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Nie udało się zablokować persony. Spróbuj ponownie.';

  @override
  String get personaUnblockFailed =>
      'Nie udało się odblokować persony. Spróbuj ponownie.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'Dodawaj spację po emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Wyłącz, aby stawiać emoji tuż obok siebie, np. w obrazkach złożonych z kilku emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'odstęp po emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Polityka prywatności aplikacji Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Jesteś offline. Tyne połączy się ponownie, gdy wrócisz do sieci.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Treści 18+ są wyłączone na iPhonie i iPadzie. Aby wyświetlać tutaj społeczności i kanały oznaczone jako 18+, otwórz Tyne w przeglądarce lub na komputerze, przejdź do sekcji „Prywatność” w ustawieniach i włącz opcję „Zezwól na treści 18+ na iPhonie i iPadzie”.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Aby wybrać tutaj opcję „Pokaż”, otwórz Tyne w przeglądarce lub na komputerze, przejdź do sekcji „Prywatność” w ustawieniach i włącz opcję „Zezwól na treści 18+ na iPhonie i iPadzie”.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Wygląda na to, że używasz $processor. Dodatkowe przetwarzanie dźwięku przez Tyne może powodować pompowanie głośności lub zniekształcenia. Tryb „Bezpośrednie wejście” przepuszcza dźwięk bez zmian.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Dostarczanie w tle jest ograniczone. Zezwól aplikacji Tyne na działanie w tle, aby powiadomienia docierały na czas';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Raporty zawierają logi awarii, błędy, dane o wydajności, czasy żądań sieciowych oraz ekrany i stuknięcia, które doprowadziły do problemu, powiązane z losowym identyfikatorem tej instalacji. Nigdy nie zawierają treści wiadomości i trafiają wyłącznie do własnego systemu śledzenia błędów Tyne. Możesz to wyłączyć w dowolnym momencie.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Ta instancja jest zbyt stara dla tej aplikacji. Poproś osobę zarządzającą $domain o jej zaktualizowanie.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain działa na nowszej wersji serwera, niż obsługuje ta aplikacja. Zaktualizuj aplikację i spróbuj ponownie.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain nie używa bezpiecznego połączenia (https). Tyne łączy się przez http tylko z instancjami w Twojej sieci lokalnej.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Najpierw otwórz Tyne i zaloguj się.';

  @override
  String get assistantNotFoundTyne => 'Tyne nie mógł tego znaleźć.';

  @override
  String get assistantFailedTyne => 'Tyne nie mógł tego ukończyć.';

  @override
  String get assistantOkOpenedTyne => 'Otwieram Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne prosi o kod PIN, gdy pozostanie w tle przez wybrany przez Ciebie czas. Blokada aplikacji obejmuje wszystkie konta na tym urządzeniu.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne będzie się otwierać bez pytania o kod PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Odblokuj Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Odblokuj Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Wymagaj kodu PIN do otwarcia Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Włączone. Blokuje się, gdy tylko opuścisz Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Wymagaj kodu PIN lub $method do otwarcia Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Do tej sceny nie można jeszcze dołączyć przez to połączenie. Uruchom ponownie Tyne i spróbuj jeszcze raz.';

  @override
  String messageA11yAccount(String name) {
    return 'Konto: $name';
  }

  @override
  String get personaRemoveTagPair => 'Usuń parę tagów';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne zapisuje każdy ulubiony element jako plik na tym telefonie i aktualizuje kopie, gdy dodajesz lub usuwasz ulubione. Jeśli oryginalny plik ulubionego elementu nie jest już dostępny, możesz go przywrócić z tej kopii.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne zapisuje każdy ulubiony element jako plik w wybranym przez Ciebie folderze i aktualizuje folder, gdy dodajesz lub usuwasz ulubione. Jeśli oryginalny plik ulubionego elementu nie jest już dostępny, możesz go przywrócić z tej kopii.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'To archiwum utworzyła nowsza wersja Tyne. Zaktualizuj aplikację i spróbuj ponownie.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Nie można odczytać tego pliku. Wybierz archiwum ulubionych Tyne (.zip) lub listę linków (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne nie mógł zapisać kopii na tym telefonie. Spróbuj ponownie.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne nie może znaleźć folderu. Podłącz ponownie dysk lub wybierz inny folder.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne nie ma uprawnień do zapisu w tym folderze. Wybierz inny folder lub zmień jego uprawnienia.';

  @override
  String get backupCodesGenerateNew => 'Wygeneruj nowe kody';

  @override
  String get backupCodesGenerateNewDescription =>
      'Otrzymaj nowy zestaw kodów zapasowych do odzyskiwania konta. Stare kody przestaną działać.';

  @override
  String get backupCodesRegenerateTitle => 'Wygeneruj ponownie kody zapasowe';

  @override
  String get backupCodesRegenerateDescription =>
      'Spowoduje to unieważnienie dotychczasowych kodów zapasowych i wygenerowanie nowych.';

  @override
  String get discardChangesTitle => 'Odrzucić niezapisane zmiany?';

  @override
  String get discardChangesDescription =>
      'Twoje zmiany nie zostały zapisane. Po odrzuceniu nie da się ich przywrócić.';

  @override
  String get discardChangesKeepEditing => 'Kontynuuj edycję';

  @override
  String get discardChangesConfirm => 'Odrzuć zmiany';

  @override
  String personaDraftRestored(String time) {
    return 'Przywrócono niezapisane zmiany ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Przywrócono niezapisane zmiany ($time), bez nowych obrazów.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Korzystaj z kilku zalogowanych kont jednocześnie, w Tyne i na innych instancjach, z paskiem kont, przełącznikiem kont i jedną skrzynką odbiorczą dla wszystkich.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne łączy się ponownie. Spróbuj jeszcze raz, gdy wrócisz do sieci.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Połączenie na chwilę się zerwało. Tyne łączy cię z powrotem.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne nie odpowiedział na czas na prośbę o dołączenie.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne nie mógł połączyć się z serwerem głosowym.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanał może być pełny albo wymagać nowszej wersji Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne jest teraz zajęty i nie udało się przygotować pliku $filename. Spróbuj ponownie za chwilę.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Nie udało się wysłać pliku $filename. Tyne usuwa ze zdjęć i filmów ukryte informacje, na przykład lokalizację, a w przypadku tego pliku było to niemożliwe. Spróbuj zapisać nową kopię jako PNG lub JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Nie udało się wysłać pliku $filename. Tyne usuwa ze zdjęć i filmów ukryte informacje, na przykład lokalizację, a w przypadku tego pliku było to niemożliwe. Spróbuj przekonwertować go na inny format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Przechowuj nieużywane emoji i awatary przez';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Obejmuje też ikony społeczności.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 rok';

  @override
  String get voiceMinimizeOwnPicture => 'Minimalizuj mój obraz';

  @override
  String get voiceShowOwnPicture => 'Pokaż mój obraz';
}
