// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class ForkLocalizationsSk extends ForkLocalizations {
  ForkLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Zmeniť personu';

  @override
  String get chatAttachmentPanelVoice => 'Hlas';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Tlačidlo rýchleho prepínača';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Nahradiť tlačidlo hlasovej správy v poli správy tlačidlom rýchleho prepínača na rýchlu navigáciu';

  @override
  String get userSettingsCheckForUpdates => 'Skontrolovať aktualizácie';

  @override
  String get userSettingsCheckingForUpdates => 'Kontrolujú sa aktualizácie…';

  @override
  String get userSettingsAppUpToDate => 'Máte najnovšiu verziu Tyne';

  @override
  String get userSettingsUpdateAvailableTitle => 'K dispozícii je aktualizácia';

  @override
  String get userSettingsUpdateDownloadAction => 'Stiahnuť a nainštalovať';

  @override
  String get userSettingsUpdateInstallAction => 'Nainštalovať aktualizáciu';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Sťahuje sa aktualizácia ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Aktualizáciu sa nepodarilo skontrolovať ani stiahnuť.';

  @override
  String get personaSelectTitle => 'Vybrať personu';

  @override
  String get personaSettingsHeader => 'Nastavenia persón';

  @override
  String get personaManageAction => 'Spravovať';

  @override
  String get personaSearchPlaceholder => 'Hľadať persony, značky, zámená…';

  @override
  String get personaModeManual => 'Ručne';

  @override
  String get personaModeLast => 'Naposledy použitá';

  @override
  String get personaModeManualDescription =>
      'Vždy odosiela ako vybraná persona, kým ju nezmeníte.';

  @override
  String get personaModeLastDescription =>
      'Automaticky prepne na personu použitú vo vašej poslednej správe.';

  @override
  String get personaRecentHeader => 'NEDÁVNE PERSONY';

  @override
  String personaAllHeader(int count) {
    return 'VŠETKY PERSONY ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'VÝSLEDKY VYHĽADÁVANIA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Hlavný účet (predvolený)';

  @override
  String get personaEmptyState =>
      'Zatiaľ nemáte nastavené žiadne persony. Vytvorte si nejakú v časti Spravovať persony.';

  @override
  String get personaEmptySearch => 'Nenašli sa žiadne zodpovedajúce persony.';

  @override
  String get personaEditTitle => 'Upraviť personu';

  @override
  String get personaCreateTitle => 'Vytvoriť personu';

  @override
  String get personaDisplayNameLabel => 'Zobrazované meno';

  @override
  String get personaPronounsLabel => 'Zámená';

  @override
  String get personaPronounsHint => 'napr. oni/ich';

  @override
  String get personaAliasesLabel => 'Aliasy';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp =>
      'Ďalšie mená, podľa ktorých túto personu nájdete';

  @override
  String personaAddAlias(int count, int max) {
    return 'Pridať alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Odstrániť alias';

  @override
  String get personaBioHint => 'Povedzte ostatným niečo o tejto persone…';

  @override
  String get personaUpdatedToast => 'Persona aktualizovaná';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Personu sa nepodarilo aktualizovať: $error';
  }

  @override
  String get personaSectionTitle => 'Persony';

  @override
  String get personaDisplayNameHint => 'Meno persony';

  @override
  String personaSendingAsTag(String name) {
    return 'Odosielate ako $name (podľa značky)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Odosielate ako $name (naposledy použitá)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Odosielate ako $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Uverejňujete ako $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Odosielate ako @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Neodoslané: vaše persony sa ešte nenačítali.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Neodoslané: vaše persony sa ešte nenačítali. Odoslať správu namiesto toho ako @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Odoslať aj tak';

  @override
  String get personaMainAccount => 'Hlavný účet';

  @override
  String get personaEditPersona => 'Upraviť personu';

  @override
  String get userSettingsNavPersonas => 'Persony';

  @override
  String get personaSettingsDescription =>
      'Nastavte režim aktívnej persony a vlastnú zobrazovanú značku a spravujte jednotlivé persony.';

  @override
  String get personaDisplayTagSection => 'Zobrazovaná značka';

  @override
  String get personaDisplayTagDescription =>
      'Zobrazovaná značka sa ukáže vedľa mien všetkých persón v správach. Ak nie je nastavená, ukáže sa profilový obrázok vášho účtu.';

  @override
  String get personaDisplayTagLabel => 'Text zobrazovanej značky';

  @override
  String get personaDisplayTagHint => 'napr. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ikona zobrazovanej značky';

  @override
  String get personaUploadTagIcon => 'Nahrať ikonu';

  @override
  String get personaChangeTagIcon => 'Zmeniť ikonu';

  @override
  String get personaRemoveTagIcon => 'Odstrániť ikonu';

  @override
  String get personaChatPreviewTitle => 'Ukážka chatu';

  @override
  String get personaChatPreviewSampleMessage =>
      'Ahoj! Takto vyzerajú správy s vašou zobrazovanou značkou a aktívnou personou.';

  @override
  String get personaListTitle => 'Nastavené persony';

  @override
  String get personaAddButton => 'Pridať personu';

  @override
  String get personaActiveBadge => 'Aktívna';

  @override
  String get personaMakeActive => 'Nastaviť ako aktívnu';

  @override
  String get personaDeleteTitle => 'Odstrániť personu';

  @override
  String personaDeleteMessage(String name) {
    return 'Naozaj chcete odstrániť „$name“? Odstránené persony môžete neskôr obnoviť v časti Odstránené persony (Nastavenia › Persony).';
  }

  @override
  String get personaDeleteConfirm => 'Odstrániť';

  @override
  String get personaDeletedToast => 'Persona odstránená';

  @override
  String get personaCreatedToast => 'Persona vytvorená';

  @override
  String personaCreateFailedToast(String error) {
    return 'Personu sa nepodarilo vytvoriť: $error';
  }

  @override
  String get personaChangeAvatar => 'Zmeniť avatar';

  @override
  String get personaRemoveAvatar => 'Odstrániť avatar';

  @override
  String get personaUploadAvatar => 'Nahrať avatar';

  @override
  String get personaTagsLabel => 'Značky persony';

  @override
  String get personaAutoTagDisabledLabel =>
      'Nerozpoznávať značky tejto persony';

  @override
  String get personaAutoTagDisabledDescription =>
      'Napísanie niektorej z týchto značiek neprepne na túto personu. Značka sa odošle tak, ako je napísaná.';

  @override
  String get personaTagPrefixLabel => 'Predpona';

  @override
  String get personaTagSuffixLabel => 'Prípona';

  @override
  String get personaVisibilityLabel => 'Viditeľnosť';

  @override
  String get personaVisibilityUnlisted => 'Nezaradené';

  @override
  String get personaVisibilityPublic => 'Verejné';

  @override
  String get personaVisibilityPrivate => 'Súkromné';

  @override
  String get personaNameRequired => 'Zadajte zobrazované meno persony';

  @override
  String get personaNameTooLong =>
      'Zobrazované meno persony môže mať najviac 100 znakov';

  @override
  String get personaTagPrefixTooLong =>
      'Predpona značky persony môže mať najviac 32 znakov';

  @override
  String get personaTagSuffixTooLong =>
      'Prípona značky persony môže mať najviac 32 znakov';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Značku „$tag“ už používa „$name“.';
  }

  @override
  String get chatInsertTimestamp => 'Vložiť časovú pečiatku';

  @override
  String get chatAttachmentSendVoiceMessage => 'Poslať hlasovú správu';

  @override
  String get timestampPickerTitle => 'Vložiť časovú pečiatku';

  @override
  String get timestampPickerInsert => 'Vložiť';

  @override
  String get timestampCopied => 'Časová pečiatka skopírovaná';

  @override
  String get timestampPickerTimeLabel => 'Čas';

  @override
  String get timestampPickerDateLabel => 'DÁTUM';

  @override
  String get timestampPickerTimeSectionLabel => 'ČAS';

  @override
  String get timestampPickerTimezoneLabel => 'ČASOVÉ PÁSMO';

  @override
  String get timestampPickerFormatPreviewLabel => 'UKÁŽKA FORMÁTU';

  @override
  String get timestampPickerNlpPlaceholder =>
      'napr. tomorrow at 3pm, in 2 hours, now';

  @override
  String get timestampPickerSearchTimezones => 'Hľadať časové pásma…';

  @override
  String get userProfileTimezoneSettingLabel => 'Časové pásmo';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Slúži na zobrazenie vášho miestneho času vo vašom profile.';

  @override
  String get userProfileTimezoneNone => 'Žiadne';

  @override
  String get chatReactAs => 'Reagovať ako…';

  @override
  String get emojiCopy => 'Kopírovať emoji';

  @override
  String get emojiCopyLink => 'Kopírovať odkaz';

  @override
  String get emojiMarkFrequentlyUsed => 'Označiť ako často používané';

  @override
  String get emojiUnmarkFrequentlyUsed =>
      'Zrušiť označenie ako často používané';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Označiť ako často používané touto personou';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Zrušiť označenie ako často používané touto personou';

  @override
  String get personaSignatureEmojisLabel => 'Podpisové emoji';

  @override
  String get personaSignatureEmojisDescription =>
      'Keď reagujete podpisovým emoji, vždy reagujete ako táto persona bez ohľadu na aktívnu personu.';

  @override
  String get personaAddSignatureEmoji => 'Pridať emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Toto emoji už je pridané ako podpisové emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Toto podpisové emoji už používa persona „$name“';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Odobrať podpisové emoji';

  @override
  String get signalBarLabel => 'Lišta signálov';

  @override
  String get signalBarShow => 'Zobraziť lištu signálov';

  @override
  String get signalBarHide => 'Skryť lištu signálov';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Tento signál nemá nikto zapnutý';

  @override
  String get signalBarReset => 'Vypnúť signál pre všetkých';

  @override
  String signalBarTurnOff(String name) {
    return 'Vypnúť signál pre $name';
  }

  @override
  String get signalBarDmTurnOn => 'Zapnúť lištu signálov';

  @override
  String get signalBarDmTurnOff => 'Vypnúť lištu signálov';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Pre predvolenú inštanciu použite $domain alebo presnú adresu URL inej inštancie.';
  }

  @override
  String get instanceResetToDefault => 'Obnoviť predvolenú inštanciu';

  @override
  String get personaScopeTitle => 'Kde platí persona';

  @override
  String get personaScopeGlobal => 'Všade';

  @override
  String get personaScopeGlobalDescription =>
      'Jedna persona pre všetky kanály.';

  @override
  String get personaScopeChannel => 'V každom kanáli';

  @override
  String get personaScopeChannelDescription =>
      'Každý kanál si pamätá vlastnú personu. Nové kanály začínajú ako váš účet.';

  @override
  String get personaActiveForChannel => 'Aktívna persona pre tento kanál';

  @override
  String get personaPickerChannelOnly => 'Len pre tento kanál';

  @override
  String get personaProfilePrivate => 'Profil tejto persony je súkromný.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Obrázok je príliš veľký. Vyberte súbor menší ako $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Hľadať v KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Aktualizáciu sa nepodarilo stiahnuť';

  @override
  String get appUpdateInstallFailed =>
      'Aktualizáciu sa nepodarilo nainštalovať';

  @override
  String get personaChangeMessageFailed =>
      'Personu správy sa nepodarilo zmeniť';

  @override
  String get personaActiveCleared => 'Aktívna persona zrušená';

  @override
  String get klipyPoweredBy => 'Využíva KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Duplicitný pár značiek „$pattern“ pri tejto persone';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Pridať pár značiek ($count/5)';
  }

  @override
  String get personaTagExampleText => 'text';

  @override
  String get personaPreviewNameFallback => 'Používateľ';

  @override
  String get crashReportingConsentSubtitle =>
      'Aplikácia Tyne sa neočakávane zavrela. Zdieľaním anonymných údajov o pádoch a chybách nám pomôžete rýchlejšie opraviť problémy.';

  @override
  String get crashReportingSectionDescription =>
      'Pomôžte opravovať chyby v Tyne zdieľaním údajov o pádoch a výkone. Predvolene je to vypnuté.';

  @override
  String get crashReportingDescription =>
      'Hlásenia sa odosielajú do vlastného nástroja Tyne na sledovanie chýb, aj keď ste prihlásení k inej inštancii. Neobsahujú názvy inštancií, ID ani obsah správ.';

  @override
  String get instanceStatusSignalLink =>
      'Pridajte sa do nášho chatu na Signale a sledujte novinky';

  @override
  String get instanceOutageBody => 'Prebieha pokus o opätovné pripojenie…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return 'Na $domain prebieha údržba. Tyne sa znova pripojí sám, hneď ako bude späť.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Príkaz /$name sa nepodarilo spustiť: $detail';
  }

  @override
  String get guildCommandBroken => 'V jeho skripte je chyba.';

  @override
  String guildCommandOneLine(String name) {
    return 'To, čo napíšete za /$name, sa musí zmestiť na jeden riadok.';
  }

  @override
  String get permissionCreateCommands => 'Vytvárať príkazy';

  @override
  String get permissionManageCommands => 'Spravovať príkazy';

  @override
  String get permissionUseExternalCommands => 'Používať externé príkazy';

  @override
  String get permissionCreateCommandsDescription =>
      'Vytvárať príkazy pre túto komunitu a upravovať alebo odstraňovať vlastné.';

  @override
  String get permissionManageCommandsDescription =>
      'Upravovať alebo odstraňovať príkazy kohokoľvek v tejto komunite.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Používať príkazy z iných komunít.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Používať príkazy z iných komunít v tomto kanáli.';

  @override
  String get guildSettingsCategoryMessageTools => 'Nástroje správ';

  @override
  String get guildSettingsCommands => 'Príkazy';

  @override
  String get guildCommandsLoadFailed => 'Príkazy sa nepodarilo načítať.';

  @override
  String get guildCommandsSubtitle =>
      'Správy, ktoré môžu členovia poslať napísaním /name.';

  @override
  String get guildCommandsSlots => 'Miesta na príkazy';

  @override
  String get guildCommandsNew => 'Nový príkaz';

  @override
  String get guildCommandsSearch => 'Hľadať príkazy';

  @override
  String get guildCommandsEmptyTitle => 'Žiadne príkazy';

  @override
  String get guildCommandsEmptyBody =>
      'Táto komunita zatiaľ nemá žiadne príkazy.';

  @override
  String get guildCommandsSaved => 'Príkazy uložené';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Príkaz /$name sa nepodarilo uložiť: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Upraviť /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Odstrániť /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Túto akciu nie je možné vrátiť späť. Správy vytvorené týmto príkazom budú naďalej ukazovať, ktorý príkaz ich vytvoril.';

  @override
  String get guildCommandDelete => 'Odstrániť';

  @override
  String get guildCommandDeleteCommand => 'Odstrániť príkaz';

  @override
  String get guildCommandSectionCommand => 'Príkaz';

  @override
  String get guildCommandName => 'Názov';

  @override
  String get guildCommandNameInvalid =>
      'Použite malé písmená, číslice, - a _, najviac 32 znakov.';

  @override
  String get guildCommandNameTaken =>
      'Tento názov už má iný príkaz alebo vstavaný príkaz.';

  @override
  String get guildCommandDescription => 'Popis';

  @override
  String get guildCommandSectionInput => 'Vstup';

  @override
  String get guildCommandInputNone => 'Žiadny';

  @override
  String get guildCommandInputOptional => 'Voliteľný';

  @override
  String get guildCommandInputRequired => 'Povinný';

  @override
  String get guildCommandHint => 'Nápoveda';

  @override
  String get guildCommandMessage => 'Správa';

  @override
  String get guildCommandInsert => 'Vložiť:';

  @override
  String get guildCommandInsertPerson => 'Kto ho spúšťa';

  @override
  String get guildCommandInsertInput => 'Čo napíše';

  @override
  String get guildCommandPreview => 'Ukážka';

  @override
  String get guildCommandSampleInput => 'Ukážkový vstup';

  @override
  String guildCommandMadeWith(String name) {
    return 'Vytvorené pomocou /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Ak chcete použiť /$name, vyprázdnite pole správy';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Nič by sa neodoslalo, takže príkaz by zlyhal.';

  @override
  String get guildCommandUseScriptEditor => 'Použiť editor skriptov';

  @override
  String get guildCommandUseBasicEditor => 'Použiť základný editor';

  @override
  String get guildCommandScript => 'Skript';

  @override
  String get guildCommandRunAgain => 'Spustiť znova';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Značka s názvom $name neexistuje.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Filter s názvom $name neexistuje.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return 'Blok $name nie je nikde uzavretý.';
  }

  @override
  String get guildCommandIssueTooLong => 'Skript je príliš dlhý.';

  @override
  String get guildCommandIssueTooLarge => 'Skript vytvára príliš veľa textu.';

  @override
  String get guildCommandIssueTooSlow => 'Skript bežal príliš dlho.';

  @override
  String get guildCommandIssueInvalid => 'Túto časť nie je možné prečítať.';

  @override
  String get guildCommandIssueFailed => 'Táto časť skončila chybou.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Riadok $line, stĺpec $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Prehľad skriptovania';

  @override
  String get guildCommandReferencePerson => 'Kto ho spúšťa, ako zmienka';

  @override
  String get guildCommandReferencePersonName => 'Meno toho, kto ho spúšťa';

  @override
  String get guildCommandReferenceTarget =>
      'Prvá spomenutá osoba, ak nejaká je';

  @override
  String get guildCommandReferenceTargetName => 'Meno tejto osoby';

  @override
  String get guildCommandReferenceChannel => 'Kanál ako zmienka';

  @override
  String get guildCommandReferenceCommunity => 'Názov tejto komunity';

  @override
  String get guildCommandExampleRandom => 'Náhodne vybrať jednu možnosť';

  @override
  String get guildCommandExampleDepends =>
      'Zmeniť správu podľa toho, čo bolo napísané';

  @override
  String get guildCommandExampleOneWord => 'Náhodne vybrať jedno slovo';

  @override
  String get guildCommandExampleWordForNumber => 'Vybrať slovo podľa čísla';

  @override
  String get guildCommandExampleOrdinal => 'Napísať číslo ako 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Úplná príručka k skriptom';

  @override
  String get guildCommandCounters => 'Počítadlá';

  @override
  String get guildCommandCounterAdd => 'Pridať počítadlo';

  @override
  String get guildCommandCounterSeparately => 'Samostatne počítať podľa:';

  @override
  String get guildCommandCounterPersonMentioned => 'Spomenutá osoba';

  @override
  String get guildCommandCounterChannel => 'Kanál';

  @override
  String get guildCommandCounterPersonas => 'Počítať persony samostatne';

  @override
  String get guildCommandCounterRemove => 'Odobrať počítadlo';

  @override
  String get guildCommandCounterReset => 'Vynulovať počty';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Vynulovať počty pre $name? Túto akciu nie je možné vrátiť späť.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Použite malé písmená, číslice a _, začnite písmenom a nepoužívajte názov, ktorý už skripty používajú.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'V skripte ho použite ako $variable. Každé spustenie najprv pripočíta jednotku, takže pri prvom spustení bude mať hodnotu 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Upozorniť na každú správu';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Keď je vypnuté, rušná konverzácia upozorní iba raz a potom sa ticho aktualizuje, kým ju neprečítate alebo nezavriete.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persony ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Hľadať v personách používateľa $name';
  }

  @override
  String get personaGallerySearchOwn => 'Hľadať vo vašich personách';

  @override
  String get personaGallerySortBy => 'Zoradiť podľa';

  @override
  String get personaGallerySortName => 'Meno (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Najpoužívanejšie';

  @override
  String get personaGallerySortRecentlyUsed => 'Naposledy použité';

  @override
  String get personaGalleryViewGallery => 'Galéria';

  @override
  String get personaGalleryViewList => 'Zoznam';

  @override
  String get personaGalleryViewAvatars => 'Avatary';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón',
      many: '$count persony',
      few: '$count persony',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return 'Persony: $shown z $total';
  }

  @override
  String get personaGalleryNoMatch =>
      'Vyhľadávaniu nezodpovedá žiadna persona.';

  @override
  String get personaGalleryLoadFailed => 'Persony sa nepodarilo načítať.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verejných persón',
      many: '$count verejnej persony',
      few: '$count verejné persony',
      one: '$count verejnú personu',
    );
    return 'Ostatní vidia $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Zobraziť nezaradené a súkromné';

  @override
  String get personaGalleryManage => 'Spravovať persony';

  @override
  String get personaGalleryNonePublic =>
      'Žiadna z vašich persón zatiaľ nie je verejná. Ostatní tu personu uvidia, keď jej nastavíte viditeľnosť na „Verejné“.';

  @override
  String get personaGalleryNoBio => 'Zatiaľ bez popisu.';

  @override
  String personaGalleryCreated(String date) {
    return 'Vytvorená $date';
  }

  @override
  String get personaBulkSelect => 'Vybrať';

  @override
  String get personaBulkSelectAll => 'Vybrať všetky';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Vybrané: $count';
  }

  @override
  String get personaFilterAll => 'Všetky';

  @override
  String get personaBulkMakePublic => 'Nastaviť ako verejné';

  @override
  String get personaBulkMakeUnlisted => 'Nastaviť ako nezaradené';

  @override
  String get personaBulkMakePrivate => 'Nastaviť ako súkromné';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón ako verejné',
      many: '$count persony ako verejné',
      few: '$count persony ako verejné',
      one: '$count personu ako verejnú',
    );
    return 'Nastaviť $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón ako súkromné',
      many: '$count persony ako súkromné',
      few: '$count persony ako súkromné',
      one: '$count personu ako súkromnú',
    );
    return 'Nastaviť $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón',
      many: '$count persony',
      few: '$count persony',
      one: '$count personu',
    );
    return 'Odstrániť $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Ostatní ich uvidia vo vašom zozname persón a budú môcť otvoriť ich profily. Kedykoľvek to môžete zmeniť späť.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Ich profily budú pred ostatnými skryté. Ich mená a avatary sa budú naďalej zobrazovať pri ich správach a reakciách.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Odstránené persony môžete neskôr obnoviť v časti Odstránené persony (Nastavenia › Persony).';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón je teraz verejných',
      many: '$count persony je teraz verejných',
      few: '$count persony sú teraz verejné',
      one: '$count persona je teraz verejná',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón je teraz nezaradených',
      many: '$count persony je teraz nezaradených',
      few: '$count persony sú teraz nezaradené',
      one: '$count persona je teraz nezaradená',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón je teraz súkromných',
      many: '$count persony je teraz súkromných',
      few: '$count persony sú teraz súkromné',
      one: '$count persona je teraz súkromná',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odstránených $count persón',
      many: 'Odstránené $count persony',
      few: 'Odstránené $count persony',
      one: 'Odstránená $count persona',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Persony sa nepodarilo zmeniť. Skúste to znova.';

  @override
  String get personaFilterEmpty => 'Žiadne persony.';

  @override
  String get personaGalleryChooseFeatured =>
      'Vyberte persony, ktoré chcete ukázať';

  @override
  String get personaUndo => 'Vrátiť späť';

  @override
  String get personaReactionsTitle => 'Vaše reakcie';

  @override
  String get personaReactionsEveryoneElse => 'OSTATNÍ';

  @override
  String get personaReactionsCurrent => 'AKTUÁLNA';

  @override
  String get personaReactionsAccount => 'Účet';

  @override
  String get personaReactionsSomeoneElse => 'Reagovať ako niekto iný…';

  @override
  String get personaReactionsDone => 'Hotovo';

  @override
  String get personaSettingsReactionsHeader => 'Reakcie';

  @override
  String get personaSettingsMultiReactions =>
      'Reagovať ako viacero persón naraz';

  @override
  String get personaDuplicateButton => 'Duplikovať personu';

  @override
  String personaCopyOf(String name) {
    return 'Kópia persony $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chatov',
      many: '$count chatu',
      few: '$count chaty',
      one: '$count chat',
    );
    return 'Vaše signály všade · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chatov',
      many: '$count chatu',
      few: '$count chaty',
      one: '$count chat',
    );
    return 'Nastaviť všade ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Nastaviť $label všade';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Vypnúť všetky';

  @override
  String get signalsEverywhereRestore => 'Obnoviť…';

  @override
  String get signalsEverywhereNone => 'Nikde nemáte zapnutý žiadny signál.';

  @override
  String get signalsRestoreTitle => 'Obnoviť vaše signály?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Vráti stav pred nastavením signálu $label všade ($time). Čo tam máte zapnuté teraz, sa vypne.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Vráti stav pred vypnutím všetkých signálov ($time). Čo tam máte zapnuté teraz, sa vypne.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Vráti stav pred vaším posledným obnovením ($time). Čo tam máte zapnuté teraz, sa vypne.';
  }

  @override
  String get signalsRestoreNow => 'Teraz';

  @override
  String get signalsRestoreAfter => 'Potom';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Vynechané, pretože tam už nemôžete písať: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Obnoviť';

  @override
  String get signalsRestoreUnavailable =>
      'Nepodarilo sa načítať, čo by zmenilo „Obnoviť“. Skúste to znova.';

  @override
  String get signalsRestoreNothing => 'Nie je čo obnoviť.';

  @override
  String get signalsProfileMenu => 'Signály';

  @override
  String get signalsEverywhereTurnOffChat => 'Vypnúť signály';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Vráti stav pred vašou poslednou zmenou všade ($time). Čo tam máte zapnuté teraz, sa vypne.';
  }

  @override
  String get personaCopyBadge => 'Nová persona';

  @override
  String get deletedPersonasTitle => 'Odstránené persony';

  @override
  String get deletedPersonasDescription =>
      'Odstránené persony sa naďalej zobrazujú pri svojich starých správach, ale nikto ich nemôže vybrať a nezapočítavajú sa do vášho limitu. Obnovením sa vráti tá istá persona aj s celou svojou históriou.';

  @override
  String get deletedPersonasShow => 'Zobraziť odstránené persony';

  @override
  String get deletedPersonasLoadFailed =>
      'Odstránené persony sa nepodarilo načítať.';

  @override
  String get deletedPersonasEmpty => 'Žiadne odstránené persony.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Odstránená $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Použitá $count-krát',
      many: 'Použitá $count-krát',
      few: 'Použitá $count-krát',
      one: 'Použitá raz',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Obnoviť';

  @override
  String personaRestored(String name) {
    return '$name je späť.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Vrátila sa bez $items: teraz ich má iná persona.';
  }

  @override
  String get personaRestoreFailed => 'Personu sa nepodarilo obnoviť.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Obnoviť $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Nálepky si zachovávajú vlastnú veľkosť, až 2048 pixelov na každej strane, a musia byť menšie ako $maxSize. Väčšie statické obrázky sa automaticky zmenšia a skomprimujú. Animované nálepky a súbory SVG už musia spĺňať limit.';
  }

  @override
  String get importedUserTag => 'Importované';

  @override
  String get importedUserTooltip =>
      'Zástupný účet za niekoho, kto nie je na Tyne: tieto správy boli importované z Discordu.';

  @override
  String importedDmBarrier(String name) {
    return '$name nie je na Tyne: táto konverzácia bola importovaná z Discordu a nové správy sa k nemu nedostanú.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Zoradenie a zoskupenie';

  @override
  String get guildEmojiSortName => 'Meno (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Nedávno pridané';

  @override
  String get guildEmojiGroupSplit => 'Neanimované a animované zvlášť';

  @override
  String get guildEmojiGroupTogether => 'Všetky v jednom zozname';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Preposlať ako';

  @override
  String forwardAsName(String name) {
    return 'Preposlať ako $name';
  }

  @override
  String get personaGroupNew => 'Nová skupina';

  @override
  String get personaGroupNameLabel => 'Názov skupiny';

  @override
  String get personaGroupCreate => 'Vytvoriť skupinu';

  @override
  String get personaGroupRename => 'Premenovať skupinu';

  @override
  String get personaGroupDelete => 'Odstrániť skupinu';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Odstrániť skupinu „$name“? Persony v nej zostanú.';
  }

  @override
  String get personaGroupNone => 'Mimo skupín';

  @override
  String get personaGroups => 'Skupiny';

  @override
  String get personaGroupAddTo => 'Pridať do skupiny';

  @override
  String get personaGroupNewEllipsis => 'Nová skupina…';

  @override
  String get personaGroupSelectMembers => 'Vybrať persony v nej';

  @override
  String get personaGroupsDone => 'Hotovo';

  @override
  String personaGroupOptions(String name) {
    return 'Možnosti skupiny $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Odobrať z „$name“';
  }

  @override
  String get personaGroupFailed =>
      'Skupiny sa nepodarilo zmeniť. Skúste to znova.';

  @override
  String get personaMentionableByLabel => 'Kto môže spomenúť';

  @override
  String get personaMentionableByEveryone => 'Všetci';

  @override
  String get personaMentionableBySelf => 'Len vy';

  @override
  String get personaMentionableByNobody => 'Nikto';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Túto personu nájde ktokoľvek pri písaní @ alebo pri hľadaní.';

  @override
  String get personaMentionableBySelfDescription =>
      'Nájde ju len váš účet pri písaní @ alebo pri hľadaní.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Nezobrazuje sa v návrhoch @ ani vo filtroch hľadania, ani u vás. Stále môže písať a jej profil sa riadi viditeľnosťou.';

  @override
  String get personaMentionableByFollows =>
      'Riadi sa viditeľnosťou, kým nevyberiete.';

  @override
  String get personaMentionableByFollowVisibility => 'Podľa viditeľnosti';

  @override
  String get personaBulkMentions => 'Zmienky';

  @override
  String get personaBulkMentionsEveryone => 'Povoliť zmienky všetkým';

  @override
  String get personaBulkMentionsSelf => 'Povoliť zmienky len vám';

  @override
  String get personaBulkMentionsNobody => 'Zakázať zmienky všetkým';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón teraz môžu spomenúť všetci',
      many: '$count persony teraz môžu spomenúť všetci',
      few: '$count persony teraz môžu spomenúť všetci',
      one: '$count personu teraz môžu spomenúť všetci',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón teraz môžete spomenúť len vy',
      many: '$count persony teraz môžete spomenúť len vy',
      few: '$count persony teraz môžete spomenúť len vy',
      one: '$count personu teraz môžete spomenúť len vy',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persón teraz nemôže spomenúť nikto',
      many: '$count persony teraz nemôže spomenúť nikto',
      few: '$count persony teraz nemôže spomenúť nikto',
      one: '$count personu teraz nemôže spomenúť nikto',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zmienky $count persón sa teraz riadia viditeľnosťou',
      many: 'Zmienky $count persony sa teraz riadia viditeľnosťou',
      few: 'Zmienky $count persón sa teraz riadia viditeľnosťou',
      one: 'Zmienky $count persony sa teraz riadia viditeľnosťou',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Táto persona sa nikomu nezobrazuje v návrhoch zmienok';

  @override
  String get bookmarkRemoveConfirmDescription => 'Odstrániť túto záložku?';

  @override
  String get chatAudioViewCover => 'Zobraziť obal';

  @override
  String get mediaViewerShowControls => 'Zobraziť ovládacie prvky';

  @override
  String get mediaViewerHideControls => 'Skryť ovládacie prvky';

  @override
  String get personaBlockButton => 'Zablokovať';

  @override
  String get personaUnblockButton => 'Odblokovať';

  @override
  String get personaBlockConfirmTitle => 'Zablokovať personu';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Zablokovať $personaName? Jej správy sa zbalia ako správy zablokovaného používateľa. Ostatných person používateľa $ownerName sa to nedotkne.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Odblokovať personu';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Odblokovať $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Personu sa nepodarilo zablokovať. Skús to znova.';

  @override
  String get personaUnblockFailed =>
      'Personu sa nepodarilo odblokovať. Skús to znova.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'Pridať medzeru za emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Vypnite, ak chcete dávať emoji tesne vedľa seba, napríklad pre obrázky zložené z viacerých emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'medzery za emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Zásady ochrany osobných údajov aplikácie Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Ste offline. Tyne sa znova pripojí, keď budete opäť online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Obsah 18+ je na iPhone a iPade vypnutý. Ak tu chcete zobraziť komunity a kanály označené ako 18+, otvorte Tyne na webe alebo v počítači, v nastaveniach prejdite do sekcie „Súkromie“ a zapnite „Povoliť obsah 18+ na iPhone a iPade“.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Ak tu chcete vybrať „Zobraziť“, otvorte Tyne na webe alebo v počítači, v nastaveniach prejdite do sekcie „Súkromie“ a zapnite „Povoliť obsah 18+ na iPhone a iPade“.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Zdá sa, že používate $processor. Ak naň pridáte aj spracovanie zo strany Tyne, hlasitosť môže kolísať alebo sa zvuk môže skresľovať. Priamy vstup prepustí váš zvuk bez úprav.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Doručovanie na pozadí je obmedzené. Povoľte aplikácii Tyne bežať na pozadí, aby upozornenia prichádzali včas';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Hlásenia obsahujú záznamy o pádoch, chyby, údaje o výkone, časy sieťových požiadaviek a obrazovky a ťuknutia, ktoré viedli k problému, prepojené s náhodným ID tejto inštalácie. Nikdy neobsahujú obsah správ a odosielajú sa iba do vlastného nástroja Tyne na sledovanie chýb. Môžete to kedykoľvek vypnúť.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Táto inštancia je pre túto aplikáciu zastaraná. Požiadajte správcu $domain, aby ju aktualizoval.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return 'Inštancia $domain používa novšiu verziu servera, než akú podporuje táto aplikácia. Aktualizujte aplikáciu a skúste to znova.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain nepoužíva zabezpečené pripojenie (https). Tyne sa cez http pripája len k inštanciám vo vašej lokálnej sieti.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Najprv otvorte Tyne a prihláste sa.';

  @override
  String get assistantNotFoundTyne => 'Tyne to nenašiel.';

  @override
  String get assistantFailedTyne => 'Tyne to nedokázal dokončiť.';

  @override
  String get assistantOkOpenedTyne => 'Otvára sa Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne si vypýta váš PIN, keď bol na pozadí vami zvolený čas. Zámok aplikácie platí pre všetky účty v tomto zariadení.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne sa bude otvárať bez vyžiadania PIN-u.';

  @override
  String get appLockUnlockTitleTyne => 'Odomknúť Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Odomknúť Tyne';

  @override
  String get appLockRowDescriptionTyne =>
      'Vyžadovať PIN na otvorenie aplikácie Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Zapnuté. Uzamkne sa hneď, ako opustíte Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Vyžadovať PIN alebo $method na otvorenie aplikácie Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'K tomuto pódiu sa cez toto pripojenie zatiaľ nemôžete pridať. Reštartujte Tyne a skúste to znova.';

  @override
  String messageA11yAccount(String name) {
    return 'Účet: $name';
  }

  @override
  String get personaRemoveTagPair => 'Odobrať pár značiek';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne ukladá každú obľúbenú položku ako súbor do tohto telefónu a aktualizuje kópie, keď obľúbené pridáte alebo odstránite. Ak pôvodný súbor obľúbenej položky už nie je k dispozícii, môžete ho obnoviť z tejto kópie.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne ukladá každú obľúbenú položku ako súbor do priečinka, ktorý si vyberiete, a aktualizuje ho, keď obľúbené pridáte alebo odstránite. Ak pôvodný súbor obľúbenej položky už nie je k dispozícii, môžete ho obnoviť z tejto kópie.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Tento archív vytvorila novšia verzia aplikácie Tyne. Aktualizujte aplikáciu a skúste to znova.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Tento súbor sa nedá prečítať. Vyberte archív obľúbených z aplikácie Tyne (.zip) alebo zoznam odkazov (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne nemohol uložiť kópie do tohto telefónu. Skúste to znova.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne nemôže nájsť priečinok. Znova pripojte disk alebo vyberte iný priečinok.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne nemá povolenie zapisovať do tohto priečinka. Vyberte iný priečinok alebo zmeňte jeho povolenia.';

  @override
  String get backupCodesGenerateNew => 'Vygenerovať nové kódy';

  @override
  String get backupCodesGenerateNewDescription =>
      'Získaj novú sadu záložných kódov na obnovenie účtu. Staré kódy prestanú fungovať.';

  @override
  String get backupCodesRegenerateTitle => 'Vygenerovať nové záložné kódy';

  @override
  String get backupCodesRegenerateDescription =>
      'Tvoje existujúce záložné kódy prestanú platiť a vygenerujú sa nové.';

  @override
  String get discardChangesTitle => 'Zahodiť neuložené zmeny?';

  @override
  String get discardChangesDescription =>
      'Tvoje zmeny nie sú uložené. Po zahodení sa už nedajú vrátiť.';

  @override
  String get discardChangesKeepEditing => 'Pokračovať v úpravách';

  @override
  String get discardChangesConfirm => 'Zahodiť zmeny';

  @override
  String personaDraftRestored(String time) {
    return 'Neuložené zmeny boli obnovené ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Neuložené zmeny boli obnovené ($time), bez nových obrázkov.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Zostaňte prihlásení do viacerých účtov naraz, na Tyne aj na iných inštanciách, s lištou účtov, prepínačom účtov a jednou spoločnou schránkou pre všetky.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne sa znova pripája. Skúste to znova, keď budete opäť online.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Spojenie na chvíľu vypadlo. Tyne vás pripája späť.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne včas neodpovedal na žiadosť o pripojenie.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne sa nepodarilo spojiť s hlasovým serverom.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanál môže byť plný alebo vyžaduje novšiu verziu Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne je zaneprázdnený a nepodarilo sa mu pripraviť súbor $filename. Skús to o chvíľu znova.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Súbor $filename sa nepodarilo odoslať. Tyne z fotiek a videí odstraňuje skryté údaje, napríklad polohu, a pri tomto súbore sa to nepodarilo. Skús uložiť novú kópiu ako PNG alebo JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Súbor $filename sa nepodarilo odoslať. Tyne z fotiek a videí odstraňuje skryté údaje, napríklad polohu, a pri tomto súbore sa to nepodarilo. Skús ho previesť do iného formátu.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Uchovávať nepoužívané emoji a avatary počas';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Zahŕňa aj ikony komunít.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 rok';

  @override
  String get voiceMinimizeOwnPicture => 'Minimalizovať môj obraz';

  @override
  String get voiceShowOwnPicture => 'Zobraziť môj obraz';
}
