// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class ForkLocalizationsNl extends ForkLocalizations {
  ForkLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Persona wijzigen';

  @override
  String get chatAttachmentPanelVoice => 'Spraak';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Snelschakelaar-knop';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Vervang de spraakbericht-knop in het invoerveld door een snelschakelaar voor snelle navigatie';

  @override
  String get userSettingsCheckForUpdates => 'Controleren op updates';

  @override
  String get userSettingsCheckingForUpdates => 'Controleren op updates…';

  @override
  String get userSettingsAppUpToDate => 'Tyne is up-to-date';

  @override
  String get userSettingsUpdateAvailableTitle => 'Update beschikbaar';

  @override
  String get userSettingsUpdateDownloadAction => 'Downloaden & installeren';

  @override
  String get userSettingsUpdateInstallAction => 'Update installeren';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Update downloaden ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Kan niet controleren op of downloaden van update.';

  @override
  String get personaSelectTitle => 'Persona kiezen';

  @override
  String get personaSettingsHeader => 'Persona-instellingen';

  @override
  String get personaManageAction => 'Beheren';

  @override
  String get personaSearchPlaceholder =>
      'Zoek persona\'s, tags, voornaamwoorden...';

  @override
  String get personaModeManual => 'Handmatig';

  @override
  String get personaModeLast => 'Laatst gebruikt';

  @override
  String get personaModeManualDescription =>
      'Verzendt altijd als geselecteerde persona totdat dit wordt gewijzigd.';

  @override
  String get personaModeLastDescription =>
      'Schakelt automatisch over naar de persona die in je laatste bericht is gebruikt.';

  @override
  String get personaRecentHeader => 'RECENTE PERSONA\'S';

  @override
  String personaAllHeader(int count) {
    return 'ALLE PERSONA\'S ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'ZOEKRESULTATEN ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Hoofdaccount (Standaard)';

  @override
  String get personaEmptyState =>
      'Nog geen persona\'s geconfigureerd. Maak er een aan via Persona\'s beheren.';

  @override
  String get personaEmptySearch => 'Geen overeenkomende persona\'s gevonden.';

  @override
  String get personaEditTitle => 'Persona bewerken';

  @override
  String get personaCreateTitle => 'Persona aanmaken';

  @override
  String get personaDisplayNameLabel => 'Weergavenaam';

  @override
  String get personaPronounsLabel => 'Voornaamwoorden';

  @override
  String get personaPronounsHint => 'bijv. die/hen';

  @override
  String get personaAliasesLabel => 'Aliassen';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Andere namen om deze persona mee te vinden';

  @override
  String personaAddAlias(int count, int max) {
    return 'Alias toevoegen ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Alias verwijderen';

  @override
  String get personaBioHint => 'Vertel anderen over deze persona...';

  @override
  String get personaUpdatedToast => 'Persona bijgewerkt';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Kon persona niet bijwerken: $error';
  }

  @override
  String get personaSectionTitle => 'Persona\'s';

  @override
  String get personaDisplayNameHint => 'Personanaam';

  @override
  String personaSendingAsTag(String name) {
    return 'Verzenden als $name (Gekoppeld via tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Verzenden als $name (Vastgezet)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Verzenden als $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Plaatsen als $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Verzenden als @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Niet verzonden: je persona\'s zijn nog niet geladen.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Niet verzonden: je persona\'s zijn nog niet geladen. In plaats daarvan verzenden als @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Toch verzenden';

  @override
  String get personaMainAccount => 'Hoofdaccount';

  @override
  String get personaEditPersona => 'Persona bewerken';

  @override
  String get userSettingsNavPersonas => 'Persona\'s';

  @override
  String get personaSettingsDescription =>
      'Configureer je actieve persona-modus, aangepaste weergavetag en beheer individuele persona\'s.';

  @override
  String get personaDisplayTagSection => 'Weergavetag';

  @override
  String get personaDisplayTagDescription =>
      'De weergavetag verschijnt naast alle personanamen in berichten. Als er geen weergavetag is ingesteld, wordt de profielfoto van je account weergegeven.';

  @override
  String get personaDisplayTagLabel => 'Tekst van weergavetag';

  @override
  String get personaDisplayTagHint => 'bijv. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Pictogram van weergavetag';

  @override
  String get personaUploadTagIcon => 'Pictogram uploaden';

  @override
  String get personaChangeTagIcon => 'Pictogram wijzigen';

  @override
  String get personaRemoveTagIcon => 'Pictogram verwijderen';

  @override
  String get personaChatPreviewTitle => 'Chatvoorbeeld';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hallo! Dit is een voorbeeld van hoe berichten eruitzien met je weergavetag en actieve persona.';

  @override
  String get personaListTitle => 'Geconfigureerde persona\'s';

  @override
  String get personaAddButton => 'Persona toevoegen';

  @override
  String get personaActiveBadge => 'Actief';

  @override
  String get personaMakeActive => 'Als actief instellen';

  @override
  String get personaDeleteTitle => 'Persona verwijderen';

  @override
  String personaDeleteMessage(String name) {
    return 'Weet je zeker dat je \"$name\" wilt verwijderen? Verwijderde persona\'s kun je later herstellen via Instellingen › Persona\'s, onder Verwijderde persona\'s.';
  }

  @override
  String get personaDeleteConfirm => 'Verwijderen';

  @override
  String get personaDeletedToast => 'Persona verwijderd';

  @override
  String get personaCreatedToast => 'Persona aangemaakt';

  @override
  String personaCreateFailedToast(String error) {
    return 'Kon persona niet aanmaken: $error';
  }

  @override
  String get personaChangeAvatar => 'Avatar wijzigen';

  @override
  String get personaRemoveAvatar => 'Avatar verwijderen';

  @override
  String get personaUploadAvatar => 'Avatar uploaden';

  @override
  String get personaTagsLabel => 'Persona-tags';

  @override
  String get personaAutoTagDisabledLabel =>
      'Tags van deze persona niet herkennen';

  @override
  String get personaAutoTagDisabledDescription =>
      'Als je een van deze tags typt, wissel je niet naar deze persona. De tag wordt verzonden zoals die is geschreven.';

  @override
  String get personaTagPrefixLabel => 'Voorvoegsel';

  @override
  String get personaTagSuffixLabel => 'Achtervoegsel';

  @override
  String get personaVisibilityLabel => 'Zichtbaarheid';

  @override
  String get personaVisibilityUnlisted => 'Niet vermeld';

  @override
  String get personaVisibilityPublic => 'Openbaar';

  @override
  String get personaVisibilityPrivate => 'Privé';

  @override
  String get personaNameRequired => 'Voer een weergavenaam voor de persona in';

  @override
  String get personaNameTooLong =>
      'Weergavenaam van persona mag maximaal 100 tekens bevatten';

  @override
  String get personaTagPrefixTooLong =>
      'Persona-tagvoorvoegsel mag maximaal 32 tekens bevatten';

  @override
  String get personaTagSuffixTooLong =>
      'Persona-tagachtervoegsel mag maximaal 32 tekens bevatten';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'De tag \'$tag\' is al in gebruik door \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Tijdstempel invoegen';

  @override
  String get chatAttachmentSendVoiceMessage => 'Spraakbericht verzenden';

  @override
  String get timestampPickerTitle => 'Tijdstempel invoegen';

  @override
  String get timestampPickerInsert => 'Invoegen';

  @override
  String get timestampCopied => 'Tijdstempel gekopieerd';

  @override
  String get timestampPickerTimeLabel => 'Tijd';

  @override
  String get timestampPickerDateLabel => 'DATUM';

  @override
  String get timestampPickerTimeSectionLabel => 'TIJD';

  @override
  String get timestampPickerTimezoneLabel => 'TIJDZONE';

  @override
  String get timestampPickerFormatPreviewLabel => 'VOORBEELD VAN FORMAT';

  @override
  String get timestampPickerNlpPlaceholder =>
      'bijv. morgen om 15:00, over 2 uur, nu';

  @override
  String get timestampPickerSearchTimezones => 'Tijdzones zoeken...';

  @override
  String get userProfileTimezoneSettingLabel => 'Tijdzone';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Wordt gebruikt om uw lokale tijd op uw profiel te tonen.';

  @override
  String get userProfileTimezoneNone => 'Geen';

  @override
  String get chatReactAs => 'Reageren als...';

  @override
  String get emojiCopy => 'Emoji kopiëren';

  @override
  String get emojiCopyLink => 'Link kopiëren';

  @override
  String get emojiMarkFrequentlyUsed => 'Markeren als veelgebruikt';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Markering als veelgebruikt opheffen';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Markeren als veelgebruikt door deze persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Markering als veelgebruikt door deze persona opheffen';

  @override
  String get personaSignatureEmojisLabel => 'Handtekening-emoji\'s';

  @override
  String get personaSignatureEmojisDescription =>
      'Reageren met een handtekening-emoji reageert altijd als deze persona, ongeacht de actieve persona.';

  @override
  String get personaAddSignatureEmoji => 'Emoji toevoegen';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Deze emoji is al toegevoegd als handtekening-emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Handtekening-emoji is al in gebruik door persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Handtekening-emoji verwijderen';

  @override
  String get signalBarLabel => 'Signaalbalk';

  @override
  String get signalBarShow => 'Signaalbalk tonen';

  @override
  String get signalBarHide => 'Signaalbalk verbergen';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Niemand heeft dit signaal aan staan';

  @override
  String get signalBarReset => 'Signaal voor iedereen resetten';

  @override
  String signalBarTurnOff(String name) {
    return '$name uitzetten';
  }

  @override
  String get signalBarDmTurnOn => 'Signaalbalk aanzetten';

  @override
  String get signalBarDmTurnOff => 'Signaalbalk uitzetten';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Gebruik $domain voor de standaardinstantie, of de exacte URL van een andere instantie.';
  }

  @override
  String get instanceResetToDefault => 'Terugzetten naar standaardinstantie';

  @override
  String get personaScopeTitle => 'Persona geldt voor';

  @override
  String get personaScopeGlobal => 'Overal';

  @override
  String get personaScopeGlobalDescription => 'Eén persona voor alle kanalen.';

  @override
  String get personaScopeChannel => 'In elk kanaal';

  @override
  String get personaScopeChannelDescription =>
      'Elk kanaal houdt zijn eigen persona. Nieuwe kanalen beginnen als je account.';

  @override
  String get personaActiveForChannel => 'Actieve persona voor dit kanaal';

  @override
  String get personaPickerChannelOnly => 'Alleen voor dit kanaal';

  @override
  String get personaProfilePrivate => 'Het profiel van deze persona is privé.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Bestand te groot. Kies een bestand van minder dan $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Zoek KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Update downloaden mislukt';

  @override
  String get appUpdateInstallFailed => 'Update installeren mislukt';

  @override
  String get personaChangeMessageFailed =>
      'Persona van bericht wijzigen mislukt';

  @override
  String get personaActiveCleared => 'Actieve persona gewist';

  @override
  String get klipyPoweredBy => 'Mogelijk gemaakt door KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Dubbel tagpaar \'$pattern\' bij deze persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Tagpaar toevoegen ($count/5)';
  }

  @override
  String get personaTagExampleText => 'tekst';

  @override
  String get personaPreviewNameFallback => 'Gebruiker';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne is onverwacht afgesloten. Door anonieme crash- en foutgegevens te delen, kunnen we problemen sneller oplossen.';

  @override
  String get crashReportingSectionDescription =>
      'Help bugs in Tyne op te lossen door crash- en prestatiegegevens te delen. Dit staat standaard uit.';

  @override
  String get crashReportingDescription =>
      'Rapporten gaan naar de eigen foutentracker van Tyne, ook als je bij een andere instantie bent ingelogd. Ze bevatten geen instantienamen, ID\'s of berichtinhoud.';

  @override
  String get instanceStatusSignalLink =>
      'Doe mee met onze Signal-chat voor updates';

  @override
  String get instanceOutageBody =>
      'Er wordt geprobeerd opnieuw verbinding te maken…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain is in onderhoud. Tyne maakt vanzelf opnieuw verbinding zodra het weer bereikbaar is.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Kon /$name niet uitvoeren: $detail';
  }

  @override
  String get guildCommandBroken => 'Het script heeft een probleem.';

  @override
  String guildCommandOneLine(String name) {
    return 'Wat je na /$name typt, moet op één regel passen.';
  }

  @override
  String get permissionCreateCommands => 'Opdrachten maken';

  @override
  String get permissionManageCommands => 'Opdrachten beheren';

  @override
  String get permissionUseExternalCommands => 'Externe opdrachten gebruiken';

  @override
  String get permissionCreateCommandsDescription =>
      'Opdrachten voor deze community maken, en je eigen opdrachten bewerken of verwijderen.';

  @override
  String get permissionManageCommandsDescription =>
      'Opdrachten van iedereen in deze community bewerken of verwijderen.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Opdrachten uit andere community\'s gebruiken.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Opdrachten uit andere community\'s in dit kanaal gebruiken.';

  @override
  String get guildSettingsCategoryMessageTools => 'Berichthulpmiddelen';

  @override
  String get guildSettingsCommands => 'Opdrachten';

  @override
  String get guildCommandsLoadFailed => 'Kon de opdrachten niet laden.';

  @override
  String get guildCommandsSubtitle =>
      'Berichten die leden kunnen plaatsen door /name te typen.';

  @override
  String get guildCommandsSlots => 'Opdrachtplaatsen';

  @override
  String get guildCommandsNew => 'Nieuwe opdracht';

  @override
  String get guildCommandsSearch => 'Opdrachten zoeken';

  @override
  String get guildCommandsEmptyTitle => 'Geen opdrachten';

  @override
  String get guildCommandsEmptyBody =>
      'Deze community heeft nog geen opdrachten.';

  @override
  String get guildCommandsSaved => 'Opdrachten opgeslagen';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Kon /$name niet opslaan: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return '/$name bewerken';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '/$name verwijderen?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Dit kan niet ongedaan worden gemaakt. Berichten die ermee zijn gemaakt, laten nog steeds zien met welke opdracht ze zijn gemaakt.';

  @override
  String get guildCommandDelete => 'Verwijderen';

  @override
  String get guildCommandDeleteCommand => 'Opdracht verwijderen';

  @override
  String get guildCommandSectionCommand => 'Opdracht';

  @override
  String get guildCommandName => 'Naam';

  @override
  String get guildCommandNameInvalid =>
      'Gebruik kleine letters, cijfers, - en _, maximaal 32 tekens.';

  @override
  String get guildCommandNameTaken =>
      'Een andere opdracht of een ingebouwde opdracht heeft deze naam al.';

  @override
  String get guildCommandDescription => 'Beschrijving';

  @override
  String get guildCommandSectionInput => 'Invoer';

  @override
  String get guildCommandInputNone => 'Geen';

  @override
  String get guildCommandInputOptional => 'Optioneel';

  @override
  String get guildCommandInputRequired => 'Vereist';

  @override
  String get guildCommandHint => 'Aanwijzing';

  @override
  String get guildCommandMessage => 'Bericht';

  @override
  String get guildCommandInsert => 'Invoegen:';

  @override
  String get guildCommandInsertPerson => 'Wie hem gebruikt';

  @override
  String get guildCommandInsertInput => 'Wat ze typen';

  @override
  String get guildCommandPreview => 'Voorbeeld';

  @override
  String get guildCommandSampleInput => 'Voorbeeldinvoer';

  @override
  String guildCommandMadeWith(String name) {
    return 'Gemaakt met /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Maak het berichtvak leeg om /$name te gebruiken';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Dit zou niets plaatsen, dus de opdracht zou mislukken.';

  @override
  String get guildCommandUseScriptEditor => 'Scripteditor gebruiken';

  @override
  String get guildCommandUseBasicEditor => 'Basiseditor gebruiken';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Opnieuw uitvoeren';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Er is geen tag met de naam $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Er is geen filter met de naam $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name wordt nooit afgesloten.';
  }

  @override
  String get guildCommandIssueTooLong => 'Het script is te lang.';

  @override
  String get guildCommandIssueTooLarge => 'Het script maakt te veel tekst.';

  @override
  String get guildCommandIssueTooSlow => 'Het script deed er te lang over.';

  @override
  String get guildCommandIssueInvalid => 'Dit deel kan niet worden gelezen.';

  @override
  String get guildCommandIssueFailed => 'Dit deel is gestopt met een fout.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Regel $line, kolom $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Scriptreferentie';

  @override
  String get guildCommandReferencePerson => 'Wie hem gebruikt, als vermelding';

  @override
  String get guildCommandReferencePersonName => 'De naam van wie hem gebruikt';

  @override
  String get guildCommandReferenceTarget =>
      'De eerste persoon die wordt vermeld, als die er is';

  @override
  String get guildCommandReferenceTargetName => 'De naam van die persoon';

  @override
  String get guildCommandReferenceChannel => 'Het kanaal, als vermelding';

  @override
  String get guildCommandReferenceCommunity => 'De naam van deze community';

  @override
  String get guildCommandExampleRandom => 'Een willekeurige optie kiezen';

  @override
  String get guildCommandExampleDepends =>
      'Het bericht aanpassen aan wat er is getypt';

  @override
  String get guildCommandExampleOneWord => 'Een willekeurig woord kiezen';

  @override
  String get guildCommandExampleWordForNumber =>
      'Het woord bij een getal kiezen';

  @override
  String get guildCommandExampleOrdinal =>
      'Een getal schrijven als 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Volledige scriptgids';

  @override
  String get guildCommandCounters => 'Tellers';

  @override
  String get guildCommandCounterAdd => 'Teller toevoegen';

  @override
  String get guildCommandCounterSeparately => 'Apart tellen voor elke:';

  @override
  String get guildCommandCounterPersonMentioned => 'Genoemde persoon';

  @override
  String get guildCommandCounterChannel => 'Kanaal';

  @override
  String get guildCommandCounterPersonas => 'Persona’s apart tellen';

  @override
  String get guildCommandCounterRemove => 'Teller verwijderen';

  @override
  String get guildCommandCounterReset => 'Tellingen resetten';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Tellingen van $name resetten? Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Gebruik kleine letters, cijfers en _, begin met een letter en kies geen naam die scripts al gebruiken.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Gebruik hem in een script als $variable. Elke uitvoering telt eerst één op, dus de eerste leest 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Melding bij elk bericht';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Als dit uit staat, geeft een drukke chat één keer een melding en wordt daarna stil bijgewerkt tot je hem leest of wegveegt.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persona\'s ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Persona\'s van $name doorzoeken';
  }

  @override
  String get personaGallerySearchOwn => 'Je persona\'s doorzoeken';

  @override
  String get personaGallerySortBy => 'Sorteren op';

  @override
  String get personaGallerySortName => 'Naam (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Meest gebruikt';

  @override
  String get personaGallerySortRecentlyUsed => 'Recent gebruikt';

  @override
  String get personaGalleryViewGallery => 'Galerij';

  @override
  String get personaGalleryViewList => 'Lijst';

  @override
  String get personaGalleryViewAvatars => 'Avatars';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown van $total persona\'s';
  }

  @override
  String get personaGalleryNoMatch =>
      'Geen persona\'s gevonden voor je zoekopdracht.';

  @override
  String get personaGalleryLoadFailed =>
      'Persona\'s konden niet worden geladen.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count openbare persona\'s',
      one: '$count openbare persona',
    );
    return 'Anderen zien $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Niet vermelde en privé tonen';

  @override
  String get personaGalleryManage => 'Persona\'s beheren';

  @override
  String get personaGalleryNonePublic =>
      'Nog geen van je persona\'s is openbaar. Anderen zien een persona hier zodra je de zichtbaarheid op Openbaar zet.';

  @override
  String get personaGalleryNoBio => 'Nog geen bio.';

  @override
  String personaGalleryCreated(String date) {
    return 'Gemaakt op $date';
  }

  @override
  String get personaBulkSelect => 'Selecteren';

  @override
  String get personaBulkSelectAll => 'Alles selecteren';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count geselecteerd';
  }

  @override
  String get personaFilterAll => 'Alle';

  @override
  String get personaBulkMakePublic => 'Openbaar maken';

  @override
  String get personaBulkMakeUnlisted => 'Niet vermelden';

  @override
  String get personaBulkMakePrivate => 'Privé maken';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s',
      one: '$count persona',
    );
    return '$_temp0 openbaar maken?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s',
      one: '$count persona',
    );
    return '$_temp0 privé maken?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s',
      one: '$count persona',
    );
    return '$_temp0 verwijderen?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Anderen zien ze in je lijst met persona\'s en kunnen hun profielen openen. Je kunt dit altijd terugdraaien.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Hun profielen worden verborgen voor anderen. Hun namen en avatars blijven zichtbaar bij hun berichten en reacties.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Verwijderde persona\'s kun je later herstellen via Instellingen › Persona\'s, onder Verwijderde persona\'s.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s zijn nu openbaar',
      one: '$count persona is nu openbaar',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s zijn nu niet vermeld',
      one: '$count persona is nu niet vermeld',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s zijn nu privé',
      one: '$count persona is nu privé',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s verwijderd',
      one: '$count persona verwijderd',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'De persona\'s konden niet worden gewijzigd. Probeer het opnieuw.';

  @override
  String get personaFilterEmpty => 'Hier zijn geen persona\'s.';

  @override
  String get personaGalleryChooseFeatured => 'Persona\'s kiezen om te tonen';

  @override
  String get personaUndo => 'Ongedaan maken';

  @override
  String get personaReactionsTitle => 'Jouw reacties';

  @override
  String get personaReactionsEveryoneElse => 'ALLE ANDEREN';

  @override
  String get personaReactionsCurrent => 'HUIDIG';

  @override
  String get personaReactionsAccount => 'Account';

  @override
  String get personaReactionsSomeoneElse => 'Reageren als iemand anders...';

  @override
  String get personaReactionsDone => 'Klaar';

  @override
  String get personaSettingsReactionsHeader => 'Reacties';

  @override
  String get personaSettingsMultiReactions =>
      'Als meerdere persona\'s tegelijk reageren';

  @override
  String get personaDuplicateButton => 'Persona dupliceren';

  @override
  String personaCopyOf(String name) {
    return 'Kopie van $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Je signalen overal · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Overal instellen ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return '$label overal instellen';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Alles uitzetten';

  @override
  String get signalsEverywhereRestore => 'Herstellen…';

  @override
  String get signalsEverywhereNone => 'Je hebt nergens een signaal aan staan.';

  @override
  String get signalsRestoreTitle => 'Je signalen herstellen?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Zet terug wat je aan had staan voordat je $label overal instelde ($time). Wat je daar nu aan hebt staan, gaat uit.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Zet terug wat je aan had staan voordat je alles uitzette ($time). Wat je daar nu aan hebt staan, gaat uit.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Zet terug wat je aan had staan vóór je laatste herstel ($time). Wat je daar nu aan hebt staan, gaat uit.';
  }

  @override
  String get signalsRestoreNow => 'Nu';

  @override
  String get signalsRestoreAfter => 'Daarna';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Overgeslagen, omdat je daar niet meer kunt schrijven: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Herstellen';

  @override
  String get signalsRestoreUnavailable =>
      'Kon niet laden wat ‘Herstellen’ zou wijzigen. Probeer het opnieuw.';

  @override
  String get signalsRestoreNothing => 'Er is niets om te herstellen.';

  @override
  String get signalsProfileMenu => 'Signalen';

  @override
  String get signalsEverywhereTurnOffChat => 'Signalen uitzetten';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Zet terug wat je aan had staan vóór je laatste wijziging overal ($time). Wat je daar nu aan hebt staan, gaat uit.';
  }

  @override
  String get personaCopyBadge => 'Nieuwe persona';

  @override
  String get deletedPersonasTitle => 'Verwijderde persona\'s';

  @override
  String get deletedPersonasDescription =>
      'Verwijderde persona\'s blijven zichtbaar bij hun oude berichten, maar niemand kan ze kiezen en ze tellen niet mee voor je limiet. Als je er een herstelt, komt dezelfde persona terug, met de bijbehorende geschiedenis.';

  @override
  String get deletedPersonasShow => 'Verwijderde persona\'s tonen';

  @override
  String get deletedPersonasLoadFailed =>
      'De verwijderde persona\'s konden niet worden geladen.';

  @override
  String get deletedPersonasEmpty => 'Geen verwijderde persona\'s.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Verwijderd op $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer gebruikt',
      one: 'Eén keer gebruikt',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Herstellen';

  @override
  String personaRestored(String name) {
    return '$name is terug.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Teruggekomen zonder $items: een andere persona heeft die nu.';
  }

  @override
  String get personaRestoreFailed => 'De persona kon niet worden hersteld.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return '$name herstellen';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Stickers behouden hun eigen formaat, tot 2048 pixels per zijde, en mogen maximaal $maxSize zijn. Grotere statische afbeeldingen worden automatisch verkleind en gecomprimeerd. Geanimeerde stickers en SVG’s moeten al aan de limiet voldoen.';
  }

  @override
  String get importedUserTag => 'Geïmporteerd';

  @override
  String get importedUserTooltip =>
      'Plaatshouder voor iemand die niet op Tyne zit: deze berichten zijn geïmporteerd uit Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name zit niet op Tyne: dit gesprek is geïmporteerd uit Discord, en nieuwe berichten komen niet aan.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sorteren en groeperen';

  @override
  String get guildEmojiSortName => 'Naam (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Onlangs toegevoegd';

  @override
  String get guildEmojiGroupSplit => 'Niet-geanimeerd en geanimeerd apart';

  @override
  String get guildEmojiGroupTogether => 'Alles in één lijst';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Doorsturen als';

  @override
  String forwardAsName(String name) {
    return 'Doorsturen als $name';
  }

  @override
  String get personaGroupNew => 'Nieuwe groep';

  @override
  String get personaGroupNameLabel => 'Groepsnaam';

  @override
  String get personaGroupCreate => 'Groep maken';

  @override
  String get personaGroupRename => 'Groep hernoemen';

  @override
  String get personaGroupDelete => 'Groep verwijderen';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'De groep ‘$name’ verwijderen? De persona\'s erin blijven bewaard.';
  }

  @override
  String get personaGroupNone => 'Niet in een groep';

  @override
  String get personaGroups => 'Groepen';

  @override
  String get personaGroupAddTo => 'Toevoegen aan groep';

  @override
  String get personaGroupNewEllipsis => 'Nieuwe groep…';

  @override
  String get personaGroupSelectMembers => 'De persona\'s erin selecteren';

  @override
  String get personaGroupsDone => 'Klaar';

  @override
  String personaGroupOptions(String name) {
    return 'Opties voor $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Verwijderen uit ‘$name’';
  }

  @override
  String get personaGroupFailed =>
      'De groepen konden niet worden gewijzigd. Probeer het opnieuw.';

  @override
  String get personaMentionableByLabel => 'Vermeldingen toestaan door';

  @override
  String get personaMentionableByEveryone => 'Iedereen';

  @override
  String get personaMentionableBySelf => 'Alleen jij';

  @override
  String get personaMentionableByNobody => 'Niemand';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Iedereen kan deze persona vinden bij het typen van @ of zoeken.';

  @override
  String get personaMentionableBySelfDescription =>
      'Alleen jouw account vindt deze bij het typen van @ of zoeken.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Weggelaten uit @-suggesties en zoekfilters, ook die van jou. De persona kan nog steeds spreken en het profiel volgt Zichtbaarheid.';

  @override
  String get personaMentionableByFollows =>
      'Volgt Zichtbaarheid totdat je kiest.';

  @override
  String get personaMentionableByFollowVisibility => 'Zichtbaarheid volgen';

  @override
  String get personaBulkMentions => 'Vermeldingen';

  @override
  String get personaBulkMentionsEveryone =>
      'Vermeldingen door iedereen toestaan';

  @override
  String get personaBulkMentionsSelf => 'Vermeldingen alleen door jou toestaan';

  @override
  String get personaBulkMentionsNobody => 'Vermeldingen door niemand toestaan';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s nu door iedereen te vermelden',
      one: '$count persona nu door iedereen te vermelden',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s nu alleen door jou te vermelden',
      one: '$count persona nu alleen door jou te vermelden',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona\'s nu door niemand te vermelden',
      one: '$count persona nu door niemand te vermelden',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vermeldingen van $count persona\'s volgen nu Zichtbaarheid',
      one: 'Vermeldingen van $count persona volgen nu Zichtbaarheid',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Niemand krijgt deze persona in vermeldingssuggesties';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Dit bericht verwijderen uit opgeslagen berichten?';

  @override
  String get chatAudioViewCover => 'Hoes bekijken';

  @override
  String get mediaViewerShowControls => 'Bedieningselementen tonen';

  @override
  String get mediaViewerHideControls => 'Bedieningselementen verbergen';

  @override
  String get personaBlockButton => 'Blokkeren';

  @override
  String get personaUnblockButton => 'Deblokkeren';

  @override
  String get personaBlockConfirmTitle => 'Persona blokkeren';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '$personaName blokkeren? Hun berichten worden ingeklapt, zoals die van een geblokkeerde gebruiker. De andere persona\'s van $ownerName blijven ongemoeid.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Blokkering persona opheffen';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Blokkering van $personaName opheffen?';
  }

  @override
  String get personaBlockFailed =>
      'Kan de persona niet blokkeren. Probeer het opnieuw.';

  @override
  String get personaUnblockFailed =>
      'Kan de blokkering van de persona niet opheffen. Probeer het opnieuw.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'Spatie toevoegen na emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Zet dit uit om emoji direct naast elkaar te zetten, voor afbeeldingen die uit meerdere emoji bestaan.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'emoji-spatiëring';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Privacybeleid van de Tyne-app';

  @override
  String get gatewayOfflineToastTyne =>
      'Je bent offline. Tyne maakt opnieuw verbinding zodra je weer online bent.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+-inhoud staat uit op iPhone en iPad. Om communities en kanalen die als 18+ zijn gemarkeerd hier te bekijken, open je Tyne op het web of in de desktop-app, ga je in je instellingen naar \"Privacy\" en schakel je \"18+-inhoud toestaan op iPhone en iPad\" in.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Om hier \"Tonen\" te kiezen, open je Tyne op het web of in de desktop-app, ga je in je instellingen naar \"Privacy\" en schakel je \"18+-inhoud toestaan op iPhone en iPad\" in.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Het lijkt erop dat je $processor gebruikt. Als de verwerking van Tyne daar nog bovenop komt, kan dat pompen of vervorming veroorzaken. Directe invoer geeft je audio onbewerkt door.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Bezorging op de achtergrond beperkt. Sta Tyne toe op de achtergrond te draaien, zodat meldingen op tijd binnenkomen';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Rapporten bevatten crashlogs, fouten, prestatiegegevens, timings van netwerkverzoeken en de schermen en tikken die tot een probleem hebben geleid, gekoppeld aan een willekeurige ID voor deze installatie. Ze bevatten nooit berichtinhoud en gaan alleen naar de eigen foutentracker van Tyne. Je kunt dit op elk moment uitschakelen.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Deze instantie is te oud voor deze app. Vraag de beheerder van $domain om deze bij te werken.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain draait een nieuwere serverversie dan deze app ondersteunt. Werk de app bij en probeer het opnieuw.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain gebruikt geen beveiligde verbinding (https). Tyne maakt alleen via http verbinding met instanties op je lokale netwerk.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Open Tyne en log eerst in.';

  @override
  String get assistantNotFoundTyne => 'Tyne kan dat niet vinden.';

  @override
  String get assistantFailedTyne => 'Tyne kon dat niet voltooien.';

  @override
  String get assistantOkOpenedTyne => 'Tyne wordt geopend.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne vraagt om je pincode als het de door jou gekozen tijd op de achtergrond heeft gestaan. App-vergrendeling geldt voor alle accounts op dit apparaat.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne wordt dan geopend zonder om je pincode te vragen.';

  @override
  String get appLockUnlockTitleTyne => 'Tyne ontgrendelen';

  @override
  String get appLockBiometricReasonTyne => 'Tyne ontgrendelen';

  @override
  String get appLockRowDescriptionTyne => 'Pincode vereisen om Tyne te openen';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Aan. Vergrendelt zodra je Tyne verlaat.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Pincode of $method vereisen om Tyne te openen';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Je kunt via deze verbinding nog niet deelnemen aan dit podium. Start Tyne opnieuw en probeer het nog eens.';

  @override
  String messageA11yAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get personaRemoveTagPair => 'Tagpaar verwijderen';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne bewaart elke favoriet als bestand op deze telefoon en werkt de kopieën bij als je favorieten toevoegt of verwijdert. Als het originele bestand van een favoriet niet meer beschikbaar is, kun je het herstellen vanuit deze kopie.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne bewaart elke favoriet als bestand in een map die je kiest en werkt de map bij als je favorieten toevoegt of verwijdert. Als het originele bestand van een favoriet niet meer beschikbaar is, kun je het herstellen vanuit deze kopie.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Dit archief is gemaakt met een nieuwere versie van Tyne. Werk de app bij en probeer het opnieuw.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Dat bestand kan niet worden gelezen. Kies een Tyne-favorietenarchief (.zip) of een lijst met links (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne kon geen kopieën op deze telefoon opslaan. Probeer het opnieuw.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne kan de map niet vinden. Sluit de schijf opnieuw aan of kies een andere map.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne mag niet naar deze map schrijven. Kies een andere map of wijzig de rechten.';

  @override
  String get backupCodesGenerateNew => 'Nieuwe codes genereren';

  @override
  String get backupCodesGenerateNewDescription =>
      'Krijg een nieuwe set back-upcodes voor accountherstel. Je oude codes werken dan niet meer.';

  @override
  String get backupCodesRegenerateTitle => 'Back-upcodes opnieuw genereren';

  @override
  String get backupCodesRegenerateDescription =>
      'Hiermee worden je bestaande back-upcodes ongeldig gemaakt en nieuwe gegenereerd.';

  @override
  String get discardChangesTitle => 'Niet-opgeslagen wijzigingen verwerpen?';

  @override
  String get discardChangesDescription =>
      'Je wijzigingen zijn niet opgeslagen. Eenmaal verworpen kun je ze niet meer terughalen.';

  @override
  String get discardChangesKeepEditing => 'Verder bewerken';

  @override
  String get discardChangesConfirm => 'Wijzigingen verwerpen';

  @override
  String personaDraftRestored(String time) {
    return 'Niet-opgeslagen wijzigingen teruggezet ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Niet-opgeslagen wijzigingen teruggezet ($time), zonder de nieuwe afbeeldingen.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Blijf met meerdere accounts tegelijk ingelogd, op Tyne en op andere instanties, met een accountbalk, een accountwisselaar en één inbox voor allemaal.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne maakt opnieuw verbinding. Probeer het nog eens zodra je weer online bent.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'De verbinding viel even weg. Tyne haalt je weer terug.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne reageerde niet op tijd op je verzoek om mee te doen.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne kon de spraakserver niet bereiken.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Het kanaal is misschien vol, of er is een nieuwere versie van Tyne nodig.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne is bezet en kon $filename niet klaarmaken. Probeer het zo nog eens.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename kon niet worden verzonden. Tyne verwijdert verborgen gegevens, zoals de locatie, uit foto\'s en video\'s, en bij dit bestand lukte dat niet. Probeer een nieuwe kopie op te slaan als PNG of JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename kon niet worden verzonden. Tyne verwijdert verborgen gegevens, zoals de locatie, uit foto\'s en video\'s, en bij dit bestand lukte dat niet. Probeer het om te zetten naar een ander formaat.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Ongebruikte emoji en avatars bewaren gedurende';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Geldt ook voor communitypictogrammen.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 jaar';

  @override
  String get voiceMinimizeOwnPicture => 'Mijn beeld minimaliseren';

  @override
  String get voiceShowOwnPicture => 'Mijn beeld tonen';
}
