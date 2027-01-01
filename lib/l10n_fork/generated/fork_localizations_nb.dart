// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class ForkLocalizationsNb extends ForkLocalizations {
  ForkLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Endre persona';

  @override
  String get chatAttachmentPanelVoice => 'Tale';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Knapp for hurtigbytter';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Erstatt talemeldingsknappen i meldingsfeltet med en hurtigbytter for enklere navigering';

  @override
  String get userSettingsCheckForUpdates => 'Se etter oppdateringer';

  @override
  String get userSettingsCheckingForUpdates => 'Ser etter oppdateringer…';

  @override
  String get userSettingsAppUpToDate => 'Tyne er oppdatert';

  @override
  String get userSettingsUpdateAvailableTitle => 'Oppdatering tilgjengelig';

  @override
  String get userSettingsUpdateDownloadAction => 'Last ned og installer';

  @override
  String get userSettingsUpdateInstallAction => 'Installer oppdatering';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Laster ned oppdatering ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Kunne ikke søke etter eller laste ned oppdatering.';

  @override
  String get personaSelectTitle => 'Velg persona';

  @override
  String get personaSettingsHeader => 'Personainnstillinger';

  @override
  String get personaManageAction => 'Administrer';

  @override
  String get personaSearchPlaceholder =>
      'Søk etter personaer, tagger, pronomen...';

  @override
  String get personaModeManual => 'Manuell';

  @override
  String get personaModeLast => 'Sist brukt';

  @override
  String get personaModeManualDescription =>
      'Sender alltid som valgt persona til det endres.';

  @override
  String get personaModeLastDescription =>
      'Bytter automatisk til personaen som ble brukt i den siste meldingen din.';

  @override
  String get personaRecentHeader => 'NYLIGE PERSONAER';

  @override
  String personaAllHeader(int count) {
    return 'ALLE PERSONAER ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'SØKERESULTATER ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Hovedkonto (standard)';

  @override
  String get personaEmptyState =>
      'Ingen personaer er konfigurert ennå. Opprett en via Administrer personaer.';

  @override
  String get personaEmptySearch => 'Ingen samsvarende personaer funnet.';

  @override
  String get personaEditTitle => 'Rediger persona';

  @override
  String get personaCreateTitle => 'Opprett persona';

  @override
  String get personaDisplayNameLabel => 'Visningsnavn';

  @override
  String get personaPronounsLabel => 'Pronomen';

  @override
  String get personaPronounsHint => 'f.eks. de/dem';

  @override
  String get personaAliasesLabel => 'Aliaser';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Andre navn å finne denne personaen med';

  @override
  String personaAddAlias(int count, int max) {
    return 'Legg til alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Fjern alias';

  @override
  String get personaBioHint => 'Fortell andre om denne personaen...';

  @override
  String get personaUpdatedToast => 'Persona oppdatert';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Kunne ikke oppdatere persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personaer';

  @override
  String get personaDisplayNameHint => 'Personanavn';

  @override
  String personaSendingAsTag(String name) {
    return 'Sender som $name (matchet via tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Sender som $name (låst)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Sender som $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Publiserer som $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Sender som @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Ikke sendt: personaene dine er ikke lastet inn ennå.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Ikke sendt: personaene dine er ikke lastet inn ennå. Sende som @$username i stedet?';
  }

  @override
  String get personaSendAsAccountAction => 'Send likevel';

  @override
  String get personaMainAccount => 'Hovedkonto';

  @override
  String get personaEditPersona => 'Rediger persona';

  @override
  String get userSettingsNavPersonas => 'Personaer';

  @override
  String get personaSettingsDescription =>
      'Konfigurer din aktive personamodus, tilpassede visningstag og administrer individuelle personaer.';

  @override
  String get personaDisplayTagSection => 'Visningstag';

  @override
  String get personaDisplayTagDescription =>
      'Visningstag vil vises ved siden av alle personanavn i meldinger. Hvis ingen visningstag er angitt, vises kontoprofilbildet ditt.';

  @override
  String get personaDisplayTagLabel => 'Visningstag-tekst';

  @override
  String get personaDisplayTagHint => 'f.eks. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ikon for visningstag';

  @override
  String get personaUploadTagIcon => 'Last opp ikon';

  @override
  String get personaChangeTagIcon => 'Endre ikon';

  @override
  String get personaRemoveTagIcon => 'Fjern ikon';

  @override
  String get personaChatPreviewTitle => 'Forhåndsvisning av chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hei! Dette er en forhåndsvisning av hvordan meldinger ser ut med din visningstag og aktive persona.';

  @override
  String get personaListTitle => 'Konfigurerte personaer';

  @override
  String get personaAddButton => 'Legg til persona';

  @override
  String get personaActiveBadge => 'Aktiv';

  @override
  String get personaMakeActive => 'Sett som aktiv';

  @override
  String get personaDeleteTitle => 'Slett persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Er du sikker på at du vil slette «$name»? Du kan senere gjenopprette slettede personaer under Slettede personaer i Innstillinger › Personaer.';
  }

  @override
  String get personaDeleteConfirm => 'Slett';

  @override
  String get personaDeletedToast => 'Persona slettet';

  @override
  String get personaCreatedToast => 'Persona opprettet';

  @override
  String personaCreateFailedToast(String error) {
    return 'Kunne ikke opprette persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Endre avatar';

  @override
  String get personaRemoveAvatar => 'Fjern avatar';

  @override
  String get personaUploadAvatar => 'Last opp avatar';

  @override
  String get personaTagsLabel => 'Personatagger';

  @override
  String get personaAutoTagDisabledLabel =>
      'Ikke gjenkjenn taggene til denne personaen';

  @override
  String get personaAutoTagDisabledDescription =>
      'Hvis du skriver en av disse taggene, byttes det ikke til denne personaen. Taggen sendes slik den er skrevet.';

  @override
  String get personaTagPrefixLabel => 'Prefiks';

  @override
  String get personaTagSuffixLabel => 'Suffiks';

  @override
  String get personaVisibilityLabel => 'Synlighet';

  @override
  String get personaVisibilityUnlisted => 'Uoppført';

  @override
  String get personaVisibilityPublic => 'Offentlig';

  @override
  String get personaVisibilityPrivate => 'Privat';

  @override
  String get personaNameRequired =>
      'Vennligst oppgi et visningsnavn for personaen';

  @override
  String get personaNameTooLong =>
      'Visningsnavnet for personaen kan maksimalt være 100 tegn';

  @override
  String get personaTagPrefixTooLong =>
      'Persona-taggprefikset kan maksimalt være 32 tegn';

  @override
  String get personaTagSuffixTooLong =>
      'Persona-taggsuffikset kan maksimalt være 32 tegn';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Taggen \'$tag\' er allerede i bruk av \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Sett inn tidsstempel';

  @override
  String get chatAttachmentSendVoiceMessage => 'Send talemelding';

  @override
  String get timestampPickerTitle => 'Sett inn tidsstempel';

  @override
  String get timestampPickerInsert => 'Sett inn';

  @override
  String get timestampCopied => 'Tidsstempel kopiert';

  @override
  String get timestampPickerTimeLabel => 'Tid';

  @override
  String get timestampPickerDateLabel => 'DATO';

  @override
  String get timestampPickerTimeSectionLabel => 'TID';

  @override
  String get timestampPickerTimezoneLabel => 'TIDSSONE';

  @override
  String get timestampPickerFormatPreviewLabel => 'FORHÅNDSVISNING AV FORMAT';

  @override
  String get timestampPickerNlpPlaceholder =>
      'f.eks. i morgen kl 15, om 2 timer, nå';

  @override
  String get timestampPickerSearchTimezones => 'Søk etter tidssoner...';

  @override
  String get userProfileTimezoneSettingLabel => 'Tidssone';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Brukes til å vise din lokale tid på profilen din.';

  @override
  String get userProfileTimezoneNone => 'Ingen';

  @override
  String get chatReactAs => 'Reager som...';

  @override
  String get emojiCopy => 'Kopier emoji';

  @override
  String get emojiCopyLink => 'Kopier lenke';

  @override
  String get emojiMarkFrequentlyUsed => 'Merk som ofte brukt';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Fjern merking som ofte brukt';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Merk som ofte brukt av denne personaen';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Fjern merking som ofte brukt av denne personaen';

  @override
  String get personaSignatureEmojisLabel => 'Signaturemojier';

  @override
  String get personaSignatureEmojisDescription =>
      'Reaksjon med en signaturemoji vil alltid reagere som denne personaen, uavhengig av aktiv persona.';

  @override
  String get personaAddSignatureEmoji => 'Legg til emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Denne emojien er allerede lagt til som en signaturemoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Signaturemojien brukes allerede av personaen «$name»';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Fjern signaturemoji';

  @override
  String get signalBarLabel => 'Signallinje';

  @override
  String get signalBarShow => 'Vis signallinje';

  @override
  String get signalBarHide => 'Skjul signallinje';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Ingen har dette signalet på';

  @override
  String get signalBarReset => 'Tilbakestill signalet for alle';

  @override
  String signalBarTurnOff(String name) {
    return 'Slå av $name';
  }

  @override
  String get signalBarDmTurnOn => 'Slå på signallinje';

  @override
  String get signalBarDmTurnOff => 'Slå av signallinje';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Bruk $domain for standardinstansen, eller den nøyaktige URL-en til en annen instans.';
  }

  @override
  String get instanceResetToDefault => 'Tilbakestill til standardinstansen';

  @override
  String get personaScopeTitle => 'Persona gjelder for';

  @override
  String get personaScopeGlobal => 'Overalt';

  @override
  String get personaScopeGlobalDescription => 'Én persona for alle kanaler.';

  @override
  String get personaScopeChannel => 'I hver kanal';

  @override
  String get personaScopeChannelDescription =>
      'Hver kanal beholder sin egen persona. Nye kanaler starter som kontoen din.';

  @override
  String get personaActiveForChannel => 'Aktiv persona for denne kanalen';

  @override
  String get personaPickerChannelOnly => 'Bare for denne kanalen';

  @override
  String get personaProfilePrivate => 'Profilen til denne personaen er privat.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Bildefilen er for stor. Velg en fil som er mindre enn $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Søk i KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Kunne ikke laste ned oppdateringen';

  @override
  String get appUpdateInstallFailed => 'Kunne ikke installere oppdateringen';

  @override
  String get personaChangeMessageFailed =>
      'Kunne ikke endre meldingens persona';

  @override
  String get personaActiveCleared => 'Aktiv persona fjernet';

  @override
  String get klipyPoweredBy => 'Levert av KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Duplisert tag-par \'$pattern\' på denne personaen';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Legg til tag-par ($count/5)';
  }

  @override
  String get personaTagExampleText => 'tekst';

  @override
  String get personaPreviewNameFallback => 'Bruker';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne ble lukket uventet. Deling av anonyme krasj- og feildata hjelper oss med å rette problemer raskere.';

  @override
  String get crashReportingSectionDescription =>
      'Hjelp til med å rette feil i Tyne ved å dele krasj- og ytelsesdata. Dette er av som standard.';

  @override
  String get crashReportingDescription =>
      'Rapporter sendes til Tynes egen feilsporing, også når du er logget inn på en annen instans. De inneholder ikke instansnavn, ID-er eller meldingsinnhold.';

  @override
  String get instanceStatusSignalLink =>
      'Bli med i Signal-chatten vår for oppdateringer';

  @override
  String get instanceOutageBody => 'Prøver å koble til på nytt …';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain er under vedlikehold. Tyne kobler til igjen av seg selv når den er tilbake.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Kunne ikke kjøre /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Skriptet har et problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'Det du skriver etter /$name, må få plass på én linje.';
  }

  @override
  String get permissionCreateCommands => 'Opprett kommandoer';

  @override
  String get permissionManageCommands => 'Administrer kommandoer';

  @override
  String get permissionUseExternalCommands => 'Bruk eksterne kommandoer';

  @override
  String get permissionCreateCommandsDescription =>
      'Opprett kommandoer for dette fellesskapet, og rediger eller slett dine egne.';

  @override
  String get permissionManageCommandsDescription =>
      'Rediger eller slett alles kommandoer i dette fellesskapet.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Bruk kommandoer fra andre fellesskap.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Bruk kommandoer fra andre fellesskap i denne kanalen.';

  @override
  String get guildSettingsCategoryMessageTools => 'Meldingsverktøy';

  @override
  String get guildSettingsCommands => 'Kommandoer';

  @override
  String get guildCommandsLoadFailed => 'Kunne ikke laste inn kommandoene.';

  @override
  String get guildCommandsSubtitle =>
      'Meldinger medlemmer kan sende ved å skrive /name.';

  @override
  String get guildCommandsSlots => 'Kommandoplasser';

  @override
  String get guildCommandsNew => 'Ny kommando';

  @override
  String get guildCommandsSearch => 'Søk etter kommandoer';

  @override
  String get guildCommandsEmptyTitle => 'Ingen kommandoer';

  @override
  String get guildCommandsEmptyBody =>
      'Dette fellesskapet har ingen kommandoer ennå.';

  @override
  String get guildCommandsSaved => 'Kommandoer lagret';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Kunne ikke lagre /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Rediger /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Slette /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Dette kan ikke angres. Meldinger laget med den viser fortsatt hvilken kommando som laget dem.';

  @override
  String get guildCommandDelete => 'Slett';

  @override
  String get guildCommandDeleteCommand => 'Slett kommando';

  @override
  String get guildCommandSectionCommand => 'Kommando';

  @override
  String get guildCommandName => 'Navn';

  @override
  String get guildCommandNameInvalid =>
      'Bruk små bokstaver, tall, - og _, høyst 32 tegn.';

  @override
  String get guildCommandNameTaken =>
      'En annen kommando eller en innebygd kommando har allerede dette navnet.';

  @override
  String get guildCommandDescription => 'Beskrivelse';

  @override
  String get guildCommandSectionInput => 'Inndata';

  @override
  String get guildCommandInputNone => 'Ingen';

  @override
  String get guildCommandInputOptional => 'Valgfritt';

  @override
  String get guildCommandInputRequired => 'Påkrevd';

  @override
  String get guildCommandHint => 'Tips';

  @override
  String get guildCommandMessage => 'Melding';

  @override
  String get guildCommandInsert => 'Sett inn:';

  @override
  String get guildCommandInsertPerson => 'Den som bruker den';

  @override
  String get guildCommandInsertInput => 'Det de skriver';

  @override
  String get guildCommandPreview => 'Forhåndsvisning';

  @override
  String get guildCommandSampleInput => 'Eksempeltekst';

  @override
  String guildCommandMadeWith(String name) {
    return 'Laget med /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Tøm meldingsfeltet for å bruke /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Dette ville ikke sende noe, så kommandoen ville mislykkes.';

  @override
  String get guildCommandUseScriptEditor => 'Bruk skriptredigering';

  @override
  String get guildCommandUseBasicEditor => 'Bruk enkel redigering';

  @override
  String get guildCommandScript => 'Skript';

  @override
  String get guildCommandRunAgain => 'Kjør igjen';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Det finnes ingen tagg som heter $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Det finnes ikke noe filter som heter $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name blir aldri lukket.';
  }

  @override
  String get guildCommandIssueTooLong => 'Skriptet er for langt.';

  @override
  String get guildCommandIssueTooLarge => 'Skriptet lager for mye tekst.';

  @override
  String get guildCommandIssueTooSlow =>
      'Skriptet brukte for lang tid på å kjøre.';

  @override
  String get guildCommandIssueInvalid => 'Denne delen kan ikke leses.';

  @override
  String get guildCommandIssueFailed => 'Denne delen stoppet med en feil.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Linje $line, kolonne $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Skriptreferanse';

  @override
  String get guildCommandReferencePerson => 'Den som bruker den, som omtale';

  @override
  String get guildCommandReferencePersonName => 'Navnet på den som bruker den';

  @override
  String get guildCommandReferenceTarget =>
      'Den første personen de omtaler, hvis det er noen';

  @override
  String get guildCommandReferenceTargetName => 'Navnet på den personen';

  @override
  String get guildCommandReferenceChannel => 'Kanalen som omtale';

  @override
  String get guildCommandReferenceCommunity => 'Navnet på dette fellesskapet';

  @override
  String get guildCommandExampleRandom => 'Velg et tilfeldig alternativ';

  @override
  String get guildCommandExampleDepends =>
      'Tilpass meldingen etter det de skrev';

  @override
  String get guildCommandExampleOneWord => 'Velg et tilfeldig ord';

  @override
  String get guildCommandExampleWordForNumber => 'Velg ordet etter et tall';

  @override
  String get guildCommandExampleOrdinal => 'Skriv et tall som 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Fullstendig skriptguide';

  @override
  String get guildCommandCounters => 'Tellere';

  @override
  String get guildCommandCounterAdd => 'Legg til teller';

  @override
  String get guildCommandCounterSeparately => 'Tell separat for hver:';

  @override
  String get guildCommandCounterPersonMentioned => 'Nevnt person';

  @override
  String get guildCommandCounterChannel => 'Kanal';

  @override
  String get guildCommandCounterPersonas => 'Tell personaer separat';

  @override
  String get guildCommandCounterRemove => 'Fjern teller';

  @override
  String get guildCommandCounterReset => 'Nullstill tellinger';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Vil du nullstille tellingene for $name? Dette kan ikke angres.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Bruk små bokstaver, tall og _, start med en bokstav, og ikke bruk et navn skript allerede bruker.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Bruk den i et skript som $variable. Hver kjøring legger først til én, så den første leser 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Varsle for hver melding';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Når dette er av, varsler en travel samtale én gang og oppdateres deretter stille til du leser eller lukker den.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personaer ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Søk i personaene til $name';
  }

  @override
  String get personaGallerySearchOwn => 'Søk i personaene dine';

  @override
  String get personaGallerySortBy => 'Sorter etter';

  @override
  String get personaGallerySortName => 'Navn (A–Å)';

  @override
  String get personaGallerySortMostUsed => 'Mest brukt';

  @override
  String get personaGallerySortRecentlyUsed => 'Nylig brukt';

  @override
  String get personaGalleryViewGallery => 'Galleri';

  @override
  String get personaGalleryViewList => 'Liste';

  @override
  String get personaGalleryViewAvatars => 'Avatarer';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown av $total personaer';
  }

  @override
  String get personaGalleryNoMatch =>
      'Ingen personaer samsvarer med søket ditt.';

  @override
  String get personaGalleryLoadFailed => 'Kunne ikke laste inn personaene.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offentlige personaer',
      one: '$count offentlig persona',
    );
    return 'Andre ser $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Vis uoppførte og private';

  @override
  String get personaGalleryManage => 'Administrer personaer';

  @override
  String get personaGalleryNonePublic =>
      'Ingen av personaene dine er offentlige ennå. Andre ser en persona her når du setter synligheten til Offentlig.';

  @override
  String get personaGalleryNoBio => 'Ingen bio ennå.';

  @override
  String personaGalleryCreated(String date) {
    return 'Opprettet $date';
  }

  @override
  String get personaBulkSelect => 'Velg';

  @override
  String get personaBulkSelectAll => 'Velg alle';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count valgt';
  }

  @override
  String get personaFilterAll => 'Alle';

  @override
  String get personaBulkMakePublic => 'Gjør offentlige';

  @override
  String get personaBulkMakeUnlisted => 'Gjør uoppførte';

  @override
  String get personaBulkMakePrivate => 'Gjør private';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer offentlige',
      one: '$count persona offentlig',
    );
    return 'Gjøre $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer private',
      one: '$count persona privat',
    );
    return 'Gjøre $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer',
      one: '$count persona',
    );
    return 'Slette $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Andre vil se dem i personalisten din og kan åpne profilene deres. Du kan endre det tilbake når som helst.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Profilene deres blir skjult for andre. Navnene og avatarene deres vises fortsatt ved meldingene og reaksjonene deres.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Du kan senere gjenopprette slettede personaer under Slettede personaer i Innstillinger › Personaer.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer er nå offentlige',
      one: '$count persona er nå offentlig',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer er nå uoppførte',
      one: '$count persona er nå uoppført',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer er nå private',
      one: '$count persona er nå privat',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer slettet',
      one: '$count persona slettet',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'Kunne ikke endre personaene. Prøv igjen.';

  @override
  String get personaFilterEmpty => 'Ingen personaer her.';

  @override
  String get personaGalleryChooseFeatured => 'Velg personaer å vise frem';

  @override
  String get personaUndo => 'Angre';

  @override
  String get personaReactionsTitle => 'Dine reaksjoner';

  @override
  String get personaReactionsEveryoneElse => 'ALLE ANDRE';

  @override
  String get personaReactionsCurrent => 'NÅVÆRENDE';

  @override
  String get personaReactionsAccount => 'Konto';

  @override
  String get personaReactionsSomeoneElse => 'Reager som noen andre...';

  @override
  String get personaReactionsDone => 'Ferdig';

  @override
  String get personaSettingsReactionsHeader => 'Reaksjoner';

  @override
  String get personaSettingsMultiReactions =>
      'Reager som flere personaer samtidig';

  @override
  String get personaDuplicateButton => 'Dupliser persona';

  @override
  String personaCopyOf(String name) {
    return 'Kopi av $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samtaler',
      one: '$count samtale',
    );
    return 'Signalene dine overalt · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samtaler',
      one: '$count samtale',
    );
    return 'Sett overalt ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Sett $label overalt';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Slå av alle';

  @override
  String get signalsEverywhereRestore => 'Gjenopprett…';

  @override
  String get signalsEverywhereNone => 'Ingen av signalene dine er på noe sted.';

  @override
  String get signalsRestoreTitle => 'Gjenopprette signalene dine?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Setter tilbake det du hadde på før du satte $label overalt ($time). Det du har på der nå, slås av.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Setter tilbake det du hadde på før du slo av alle ($time). Det du har på der nå, slås av.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Setter tilbake det du hadde på før den siste gjenopprettingen din ($time). Det du har på der nå, slås av.';
  }

  @override
  String get signalsRestoreNow => 'Nå';

  @override
  String get signalsRestoreAfter => 'Etter';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Utelatt fordi du ikke lenger kan skrive der: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Gjenopprett';

  @override
  String get signalsRestoreUnavailable =>
      'Kunne ikke laste inn hva «Gjenopprett» ville endre. Prøv igjen.';

  @override
  String get signalsRestoreNothing => 'Det er ingenting å gjenopprette.';

  @override
  String get signalsProfileMenu => 'Signaler';

  @override
  String get signalsEverywhereTurnOffChat => 'Slå av signaler';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Setter tilbake det du hadde på før den siste endringen din overalt ($time). Det du har på der nå, slås av.';
  }

  @override
  String get personaCopyBadge => 'Ny persona';

  @override
  String get deletedPersonasTitle => 'Slettede personaer';

  @override
  String get deletedPersonasDescription =>
      'Slettede personaer vises fortsatt på de gamle meldingene sine, men ingen kan velge dem, og de teller ikke mot grensen din. Gjenoppretter du en, kommer den samme personaen tilbake, med historikken sin.';

  @override
  String get deletedPersonasShow => 'Vis slettede personaer';

  @override
  String get deletedPersonasLoadFailed =>
      'Kunne ikke laste inn de slettede personaene.';

  @override
  String get deletedPersonasEmpty => 'Ingen slettede personaer.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Slettet $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Brukt $count ganger',
      one: 'Brukt én gang',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Gjenopprett';

  @override
  String personaRestored(String name) {
    return '$name er tilbake.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Kom tilbake uten $items: en annen persona har dem nå.';
  }

  @override
  String get personaRestoreFailed => 'Kunne ikke gjenopprette personaen.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Gjenopprett $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Klistremerker beholder sin egen størrelse, opptil 2048 piksler på hver side, og må være mindre enn $maxSize. Større statiske bilder skaleres ned og komprimeres automatisk. Animerte klistremerker og SVG-er må allerede være innenfor grensen.';
  }

  @override
  String get importedUserTag => 'Importert';

  @override
  String get importedUserTooltip =>
      'Plassholder for noen som ikke er på Tyne: disse meldingene ble importert fra Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name er ikke på Tyne: denne samtalen ble importert fra Discord, og nye meldinger når ikke fram.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sorter og grupper';

  @override
  String get guildEmojiSortName => 'Navn (A–Å)';

  @override
  String get guildEmojiSortRecent => 'Nylig lagt til';

  @override
  String get guildEmojiGroupSplit => 'Ikke-animerte og animerte hver for seg';

  @override
  String get guildEmojiGroupTogether => 'Alle i én liste';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojier ($count)';
  }

  @override
  String get forwardAs => 'Videresend som';

  @override
  String forwardAsName(String name) {
    return 'Videresend som $name';
  }

  @override
  String get personaGroupNew => 'Ny gruppe';

  @override
  String get personaGroupNameLabel => 'Gruppenavn';

  @override
  String get personaGroupCreate => 'Opprett gruppe';

  @override
  String get personaGroupRename => 'Gi nytt navn til gruppen';

  @override
  String get personaGroupDelete => 'Slett gruppe';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Vil du slette gruppen «$name»? Personaene i den beholdes.';
  }

  @override
  String get personaGroupNone => 'Ikke i en gruppe';

  @override
  String get personaGroups => 'Grupper';

  @override
  String get personaGroupAddTo => 'Legg til i gruppe';

  @override
  String get personaGroupNewEllipsis => 'Ny gruppe…';

  @override
  String get personaGroupSelectMembers => 'Velg personaene i den';

  @override
  String get personaGroupsDone => 'Ferdig';

  @override
  String personaGroupOptions(String name) {
    return 'Alternativer for $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Fjern fra «$name»';
  }

  @override
  String get personaGroupFailed => 'Kunne ikke endre gruppene. Prøv igjen.';

  @override
  String get personaMentionableByLabel => 'Tillat omtaler fra';

  @override
  String get personaMentionableByEveryone => 'Alle';

  @override
  String get personaMentionableBySelf => 'Bare deg';

  @override
  String get personaMentionableByNobody => 'Ingen';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Alle kan finne denne personaen når de skriver @ eller søker.';

  @override
  String get personaMentionableBySelfDescription =>
      'Bare kontoen din finner den når du skriver @ eller søker.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Utelatt fra @-forslag og søkefiltre, også dine. Den kan fortsatt snakke, og profilen følger Synlighet.';

  @override
  String get personaMentionableByFollows => 'Følger Synlighet til du velger.';

  @override
  String get personaMentionableByFollowVisibility => 'Følg Synlighet';

  @override
  String get personaBulkMentions => 'Omtaler';

  @override
  String get personaBulkMentionsEveryone => 'Tillat omtaler fra alle';

  @override
  String get personaBulkMentionsSelf => 'Tillat omtaler bare fra deg';

  @override
  String get personaBulkMentionsNobody => 'Tillat omtaler fra ingen';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer kan nå omtales av alle',
      one: '$count persona kan nå omtales av alle',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer kan nå bare omtales av deg',
      one: '$count persona kan nå bare omtales av deg',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer kan nå ikke omtales av noen',
      one: '$count persona kan nå ikke omtales av noen',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Omtaler av $count personaer følger nå Synlighet',
      one: 'Omtaler av $count persona følger nå Synlighet',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Ingen får denne personaen i omtaleforslag';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Fjerne denne meldingen fra lagrede meldinger?';

  @override
  String get chatAudioViewCover => 'Vis omslag';

  @override
  String get mediaViewerShowControls => 'Vis kontroller';

  @override
  String get mediaViewerHideControls => 'Skjul kontroller';

  @override
  String get personaBlockButton => 'Blokker';

  @override
  String get personaUnblockButton => 'Opphev blokkering';

  @override
  String get personaBlockConfirmTitle => 'Blokker persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Blokkere $personaName? Meldingene deres blir slått sammen, som for en blokkert bruker. De andre personaene til $ownerName blir ikke berørt.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Opphev blokkering av persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Oppheve blokkeringen av $personaName?';
  }

  @override
  String get personaBlockFailed => 'Kunne ikke blokkere personaen. Prøv igjen.';

  @override
  String get personaUnblockFailed =>
      'Kunne ikke oppheve blokkeringen av personaen. Prøv igjen.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Legg til mellomrom etter emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Slå av for å sette emojier helt inntil hverandre, for bilder laget av flere emojier.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'mellomrom etter emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Personvernregler for Tyne-appen';

  @override
  String get gatewayOfflineToastTyne =>
      'Du er frakoblet. Tyne kobler til igjen når du er på nett igjen.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+-innhold er slått av på iPhone og iPad. For å se fellesskap og kanaler merket 18+ her, åpne Tyne på nettet eller på datamaskinen, gå til «Personvern» i innstillingene og slå på «Tillat 18+-innhold på iPhone og iPad».';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'For å velge «Vis» her, åpne Tyne på nettet eller på datamaskinen, gå til «Personvern» i innstillingene og slå på «Tillat 18+-innhold på iPhone og iPad».';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Det ser ut som du bruker $processor. Å legge Tynes behandling oppå kan gi pumping eller forvrengning. Direkte inndata sender lyden din uendret gjennom.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Levering i bakgrunnen er begrenset. La Tyne kjøre i bakgrunnen så varsler kommer fram i tide';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Rapportene inneholder krasjlogger, feil, ytelsesdata, tidsbruk for nettverksforespørsler og skjermene og trykkene som førte frem til et problem, knyttet til en tilfeldig ID for denne installasjonen. De inneholder aldri meldingsinnhold, og de sendes bare til Tynes egen feilsporing. Du kan slå dette av når som helst.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Denne instansen er for gammel for denne appen. Be den som driver $domain, om å oppdatere den.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain kjører en nyere serverversjon enn denne appen støtter. Oppdater appen og prøv igjen.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain bruker ikke en sikker tilkobling (https). Tyne kobler bare til over http for instanser på ditt lokale nettverk.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Åpne Tyne og logg på først.';

  @override
  String get assistantNotFoundTyne => 'Tyne fant ikke det.';

  @override
  String get assistantFailedTyne => 'Tyne kunne ikke fullføre dette.';

  @override
  String get assistantOkOpenedTyne => 'Åpner Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne ber om PIN-koden din når appen har vært i bakgrunnen så lenge du velger. Applåsen gjelder alle kontoer på denne enheten.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne åpnes uten å be om PIN-koden din.';

  @override
  String get appLockUnlockTitleTyne => 'Lås opp Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Lås opp Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Krev en PIN-kode for å åpne Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'På. Låses så snart du forlater Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Krev en PIN-kode eller $method for å åpne Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Du kan ikke bli med på denne scenen fra denne tilkoblingen ennå. Start Tyne på nytt og prøv igjen.';

  @override
  String messageA11yAccount(String name) {
    return 'Konto: $name';
  }

  @override
  String get personaRemoveTagPair => 'Fjern tag-par';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne lagrer hver favoritt som en fil på denne telefonen, og oppdaterer kopiene når du legger til eller fjerner favoritter. Hvis originalfilen til en favoritt ikke lenger er tilgjengelig, kan du gjenopprette den fra denne kopien.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne lagrer hver favoritt som en fil i en mappe du velger, og oppdaterer mappen når du legger til eller fjerner favoritter. Hvis originalfilen til en favoritt ikke lenger er tilgjengelig, kan du gjenopprette den fra denne kopien.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Dette arkivet ble laget med en nyere versjon av Tyne. Oppdater appen og prøv igjen.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Filen kan ikke leses. Velg et favorittarkiv fra Tyne (.zip) eller en liste med lenker (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne kunne ikke lagre kopier på denne telefonen. Prøv igjen.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne finner ikke mappen. Koble til disken igjen eller velg en annen mappe.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne har ikke lov til å skrive til denne mappen. Velg en annen mappe eller endre tillatelsene.';

  @override
  String get backupCodesGenerateNew => 'Generer nye koder';

  @override
  String get backupCodesGenerateNewDescription =>
      'Få et nytt sett reservekoder for å gjenopprette kontoen. De gamle kodene slutter å virke.';

  @override
  String get backupCodesRegenerateTitle => 'Generer nye reservekoder';

  @override
  String get backupCodesRegenerateDescription =>
      'Dette vil ugyldiggjøre de eksisterende reservekodene dine og generere nye.';

  @override
  String get discardChangesTitle => 'Forkaste ulagrede endringer?';

  @override
  String get discardChangesDescription =>
      'Endringene dine er ikke lagret. Når de er forkastet, kan de ikke hentes tilbake.';

  @override
  String get discardChangesKeepEditing => 'Fortsett å redigere';

  @override
  String get discardChangesConfirm => 'Forkast endringer';

  @override
  String personaDraftRestored(String time) {
    return 'Ulagrede endringer er gjenopprettet ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Ulagrede endringer er gjenopprettet ($time), uten de nye bildene.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Vær logget inn på flere kontoer samtidig, på Tyne og på andre instanser, med en kontolinje, en kontobytter og én felles innboks for alle.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne kobler til igjen. Prøv igjen når du er på nett igjen.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Forbindelsen falt ut et øyeblikk. Tyne får deg inn igjen.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne svarte ikke i tide da du ville bli med.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne fikk ikke kontakt med taleserveren.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanalen kan være full, eller den kan kreve en nyere versjon av Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne er opptatt og fikk ikke gjort $filename klar. Prøv igjen om et øyeblikk.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename kunne ikke sendes. Tyne fjerner skjulte opplysninger, som posisjon, fra bilder og videoer, og det gikk ikke for denne filen. Prøv å lagre en ny kopi som PNG eller JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename kunne ikke sendes. Tyne fjerner skjulte opplysninger, som posisjon, fra bilder og videoer, og det gikk ikke for denne filen. Prøv å konvertere den til et annet format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Behold ubrukte emojier og avatarer i';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Omfatter også fellesskapsikoner.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 år';

  @override
  String get voiceMinimizeOwnPicture => 'Minimer mitt eget bilde';

  @override
  String get voiceShowOwnPicture => 'Vis mitt eget bilde';
}
