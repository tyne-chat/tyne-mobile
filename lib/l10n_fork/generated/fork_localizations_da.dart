// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class ForkLocalizationsDa extends ForkLocalizations {
  ForkLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Skift persona';

  @override
  String get chatAttachmentPanelVoice => 'Stemme';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Knap til hurtigskifter';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Erstat knappen til stemmemeddelelser i beskedfeltet med en hurtigskifter for nemmere navigation';

  @override
  String get userSettingsCheckForUpdates => 'Søg efter opdateringer';

  @override
  String get userSettingsCheckingForUpdates => 'Søger efter opdateringer…';

  @override
  String get userSettingsAppUpToDate => 'Tyne er opdateret';

  @override
  String get userSettingsUpdateAvailableTitle => 'Opdatering tilgængelig';

  @override
  String get userSettingsUpdateDownloadAction => 'Download og installer';

  @override
  String get userSettingsUpdateInstallAction => 'Installer opdatering';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Downloader opdatering ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Kunne ikke søge efter eller downloade opdatering.';

  @override
  String get personaSelectTitle => 'Vælg persona';

  @override
  String get personaSettingsHeader => 'Personaindstillinger';

  @override
  String get personaManageAction => 'Administrer';

  @override
  String get personaSearchPlaceholder =>
      'Søg efter personaer, tags, pronominer...';

  @override
  String get personaModeManual => 'Manuel';

  @override
  String get personaModeLast => 'Senest brugt';

  @override
  String get personaModeManualDescription =>
      'Sender altid som den valgte persona, indtil det ændres.';

  @override
  String get personaModeLastDescription =>
      'Skifter automatisk til den persona, der blev brugt i din sidste besked.';

  @override
  String get personaRecentHeader => 'SENASTE PERSONAER';

  @override
  String personaAllHeader(int count) {
    return 'ALLE PERSONAER ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'SØGERESULTATER ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Hovedkonto (standard)';

  @override
  String get personaEmptyState =>
      'Ingen personaer konfigureret endnu. Opret en via Administrer personaer.';

  @override
  String get personaEmptySearch => 'Fandt ingen matchende personaer.';

  @override
  String get personaEditTitle => 'Rediger persona';

  @override
  String get personaCreateTitle => 'Opret persona';

  @override
  String get personaDisplayNameLabel => 'Visningsnavn';

  @override
  String get personaPronounsLabel => 'Pronominer';

  @override
  String get personaPronounsHint => 'f.eks. de/dem';

  @override
  String get personaAliasesLabel => 'Aliasser';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Andre navne at finde denne persona under';

  @override
  String personaAddAlias(int count, int max) {
    return 'Tilføj alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Fjern alias';

  @override
  String get personaBioHint => 'Fortæl andre om denne persona...';

  @override
  String get personaUpdatedToast => 'Persona opdateret';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Kunne ikke opdatere persona: $error';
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
    return 'Slår op som $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Sender som @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Ikke sendt: dine personaer er ikke indlæst endnu.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Ikke sendt: dine personaer er ikke indlæst endnu. Send den som @$username i stedet?';
  }

  @override
  String get personaSendAsAccountAction => 'Send alligevel';

  @override
  String get personaMainAccount => 'Hovedkonto';

  @override
  String get personaEditPersona => 'Rediger persona';

  @override
  String get userSettingsNavPersonas => 'Personaer';

  @override
  String get personaSettingsDescription =>
      'Konfigurer din aktive persona-tilstand, dit brugerdefinerede visningstag, og administrer individuelle personaer.';

  @override
  String get personaDisplayTagSection => 'Visningstag';

  @override
  String get personaDisplayTagDescription =>
      'Visningstagget vises ved siden af alle personanavne i beskeder. Hvis der ikke er angivet et visningstag, vises din kontos profilbillede.';

  @override
  String get personaDisplayTagLabel => 'Visningstag-tekst';

  @override
  String get personaDisplayTagHint => 'f.eks. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ikon for visningstag';

  @override
  String get personaUploadTagIcon => 'Upload ikon';

  @override
  String get personaChangeTagIcon => 'Skift ikon';

  @override
  String get personaRemoveTagIcon => 'Fjern ikon';

  @override
  String get personaChatPreviewTitle => 'Forhåndsvisning af chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hej! Dette er en forhåndsvisning af, hvordan beskeder ser ud med dit visningstag og din aktive persona.';

  @override
  String get personaListTitle => 'Konfigurerede personaer';

  @override
  String get personaAddButton => 'Tilføj persona';

  @override
  String get personaActiveBadge => 'Aktiv';

  @override
  String get personaMakeActive => 'Gør aktiv';

  @override
  String get personaDeleteTitle => 'Slet persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Er du sikker på, at du vil slette \"$name\"? Du kan senere gendanne slettede personaer under Slettede personaer i Indstillinger › Personaer.';
  }

  @override
  String get personaDeleteConfirm => 'Slet';

  @override
  String get personaDeletedToast => 'Persona slettet';

  @override
  String get personaCreatedToast => 'Persona oprettet';

  @override
  String personaCreateFailedToast(String error) {
    return 'Kunne ikke oprette persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Skift avatar';

  @override
  String get personaRemoveAvatar => 'Fjern avatar';

  @override
  String get personaUploadAvatar => 'Upload avatar';

  @override
  String get personaTagsLabel => 'Persona-tags';

  @override
  String get personaAutoTagDisabledLabel => 'Genkend ikke denne personas tags';

  @override
  String get personaAutoTagDisabledDescription =>
      'Hvis du skriver et af disse tags, skifter du ikke til denne persona. Tagget sendes, som det er skrevet.';

  @override
  String get personaTagPrefixLabel => 'Præfiks';

  @override
  String get personaTagSuffixLabel => 'Suffiks';

  @override
  String get personaVisibilityLabel => 'Synlighed';

  @override
  String get personaVisibilityUnlisted => 'Skjult';

  @override
  String get personaVisibilityPublic => 'Offentlig';

  @override
  String get personaVisibilityPrivate => 'Privat';

  @override
  String get personaNameRequired =>
      'Indtast venligst et visningsnavn for personaen';

  @override
  String get personaNameTooLong =>
      'Personaens visningsnavn må højst være på 100 tegn';

  @override
  String get personaTagPrefixTooLong =>
      'Persona-tagpræfiks må højst være på 32 tegn';

  @override
  String get personaTagSuffixTooLong =>
      'Persona-tagsuffiks må højst være på 32 tegn';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Tagget \'$tag\' er allerede i brug af \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Indsæt tidsstempel';

  @override
  String get chatAttachmentSendVoiceMessage => 'Send talebesked';

  @override
  String get timestampPickerTitle => 'Indsæt tidsstempel';

  @override
  String get timestampPickerInsert => 'Indsæt';

  @override
  String get timestampCopied => 'Tidsstempel kopieret';

  @override
  String get timestampPickerTimeLabel => 'Tid';

  @override
  String get timestampPickerDateLabel => 'DATO';

  @override
  String get timestampPickerTimeSectionLabel => 'TIDSPUNKT';

  @override
  String get timestampPickerTimezoneLabel => 'TIDSZONE';

  @override
  String get timestampPickerFormatPreviewLabel => 'FORMATFORHÅNDSVISNING';

  @override
  String get timestampPickerNlpPlaceholder =>
      'f.eks. i morgen kl. 15, om 2 timer, nu';

  @override
  String get timestampPickerSearchTimezones => 'Søg efter tidszoner...';

  @override
  String get userProfileTimezoneSettingLabel => 'Tidszone';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Bruges til at vise din lokale tid på din profil.';

  @override
  String get userProfileTimezoneNone => 'Ingen';

  @override
  String get chatReactAs => 'Reager som...';

  @override
  String get emojiCopy => 'Kopiér emoji';

  @override
  String get emojiCopyLink => 'Kopiér link';

  @override
  String get emojiMarkFrequentlyUsed => 'Markér som ofte brugt';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Fjern markering som ofte brugt';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Markér som ofte brugt af denne persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Fjern markering som ofte brugt af denne persona';

  @override
  String get personaSignatureEmojisLabel => 'Signatur-emojis';

  @override
  String get personaSignatureEmojisDescription =>
      'Reaktion med en signatur-emoji vil altid reagere som denne persona, uanset aktiv persona.';

  @override
  String get personaAddSignatureEmoji => 'Tilføj emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Denne emoji er allerede tilføjet som en signatur-emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Signatur-emoji bruges allerede af personaen \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Fjern signatur-emoji';

  @override
  String get signalBarLabel => 'Signalbjælke';

  @override
  String get signalBarShow => 'Vis signalbjælke';

  @override
  String get signalBarHide => 'Skjul signalbjælke';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Ingen har dette signal slået til';

  @override
  String get signalBarReset => 'Nulstil signal for alle';

  @override
  String signalBarTurnOff(String name) {
    return 'Slå $name fra';
  }

  @override
  String get signalBarDmTurnOn => 'Slå signalbjælke til';

  @override
  String get signalBarDmTurnOff => 'Slå signalbjælke fra';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Brug $domain til standardinstansen, eller den nøjagtige URL til en anden instans.';
  }

  @override
  String get instanceResetToDefault => 'Nulstil til standardinstansen';

  @override
  String get personaScopeTitle => 'Persona gælder for';

  @override
  String get personaScopeGlobal => 'Overalt';

  @override
  String get personaScopeGlobalDescription => 'Én persona for alle kanaler.';

  @override
  String get personaScopeChannel => 'I hver kanal';

  @override
  String get personaScopeChannelDescription =>
      'Hver kanal beholder sin egen persona. Nye kanaler starter som din konto.';

  @override
  String get personaActiveForChannel => 'Aktiv persona for denne kanal';

  @override
  String get personaPickerChannelOnly => 'Kun for denne kanal';

  @override
  String get personaProfilePrivate => 'Denne personas profil er privat.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Billedfilen er for stor. Vælg venligst en fil, der er mindre end $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Søg i KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Opdateringen kunne ikke downloades';

  @override
  String get appUpdateInstallFailed => 'Opdateringen kunne ikke installeres';

  @override
  String get personaChangeMessageFailed =>
      'Beskedens persona kunne ikke ændres';

  @override
  String get personaActiveCleared => 'Aktiv persona ryddet';

  @override
  String get klipyPoweredBy => 'Leveret af KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Tagparret \'$pattern\' findes allerede på denne persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Tilføj tagpar ($count/5)';
  }

  @override
  String get personaTagExampleText => 'tekst';

  @override
  String get personaPreviewNameFallback => 'Bruger';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne lukkede uventet. Deling af anonyme nedbruds- og fejldata hjælper os med at rette problemer hurtigere.';

  @override
  String get crashReportingSectionDescription =>
      'Hjælp med at rette fejl i Tyne ved at dele nedbruds- og ydeevnedata. Dette er slået fra som standard.';

  @override
  String get crashReportingDescription =>
      'Rapporter sendes til Tynes egen fejlsporing, også når du er logget ind på en anden instans. De indeholder ikke instansnavne, id\'er eller beskedindhold.';

  @override
  String get instanceStatusSignalLink =>
      'Deltag i vores Signal-chat for at få opdateringer';

  @override
  String get instanceOutageBody => 'Forsøger at genoprette forbindelsen …';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain er under vedligeholdelse. Tyne genopretter selv forbindelsen, når den er tilbage.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Kunne ikke køre /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Scriptet har et problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'Det, du skriver efter /$name, skal kunne være på én linje.';
  }

  @override
  String get permissionCreateCommands => 'Opret kommandoer';

  @override
  String get permissionManageCommands => 'Administrer kommandoer';

  @override
  String get permissionUseExternalCommands => 'Brug eksterne kommandoer';

  @override
  String get permissionCreateCommandsDescription =>
      'Opret kommandoer til dette fællesskab, og rediger eller slet dine egne.';

  @override
  String get permissionManageCommandsDescription =>
      'Rediger eller slet alles kommandoer i dette fællesskab.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Brug kommandoer fra andre fællesskaber.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Brug kommandoer fra andre fællesskaber i denne kanal.';

  @override
  String get guildSettingsCategoryMessageTools => 'Beskedværktøjer';

  @override
  String get guildSettingsCommands => 'Kommandoer';

  @override
  String get guildCommandsLoadFailed => 'Kunne ikke indlæse kommandoerne.';

  @override
  String get guildCommandsSubtitle =>
      'Beskeder, som medlemmer kan sende ved at skrive /name.';

  @override
  String get guildCommandsSlots => 'Kommandopladser';

  @override
  String get guildCommandsNew => 'Ny kommando';

  @override
  String get guildCommandsSearch => 'Søg efter kommandoer';

  @override
  String get guildCommandsEmptyTitle => 'Ingen kommandoer';

  @override
  String get guildCommandsEmptyBody =>
      'Dette fællesskab har ingen kommandoer endnu.';

  @override
  String get guildCommandsSaved => 'Kommandoer gemt';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Kunne ikke gemme /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Rediger /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Slet /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Det kan ikke fortrydes. Beskeder lavet med den viser stadig, hvilken kommando der lavede dem.';

  @override
  String get guildCommandDelete => 'Slet';

  @override
  String get guildCommandDeleteCommand => 'Slet kommando';

  @override
  String get guildCommandSectionCommand => 'Kommando';

  @override
  String get guildCommandName => 'Navn';

  @override
  String get guildCommandNameInvalid =>
      'Brug små bogstaver, tal, - og _, højst 32 tegn.';

  @override
  String get guildCommandNameTaken =>
      'En anden kommando eller en indbygget kommando har allerede dette navn.';

  @override
  String get guildCommandDescription => 'Beskrivelse';

  @override
  String get guildCommandSectionInput => 'Indtastning';

  @override
  String get guildCommandInputNone => 'Ingen';

  @override
  String get guildCommandInputOptional => 'Valgfri';

  @override
  String get guildCommandInputRequired => 'Påkrævet';

  @override
  String get guildCommandHint => 'Tip';

  @override
  String get guildCommandMessage => 'Besked';

  @override
  String get guildCommandInsert => 'Indsæt:';

  @override
  String get guildCommandInsertPerson => 'Den, der bruger den';

  @override
  String get guildCommandInsertInput => 'Det, de skriver';

  @override
  String get guildCommandPreview => 'Forhåndsvisning';

  @override
  String get guildCommandSampleInput => 'Eksempeltekst';

  @override
  String guildCommandMadeWith(String name) {
    return 'Lavet med /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Tøm beskedfeltet for at bruge /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Dette ville ikke sende noget, så kommandoen ville mislykkes.';

  @override
  String get guildCommandUseScriptEditor => 'Brug scripteditoren';

  @override
  String get guildCommandUseBasicEditor => 'Brug den enkle editor';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Kør igen';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Der findes intet tag med navnet $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Der findes intet filter med navnet $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name bliver aldrig lukket.';
  }

  @override
  String get guildCommandIssueTooLong => 'Scriptet er for langt.';

  @override
  String get guildCommandIssueTooLarge => 'Scriptet laver for meget tekst.';

  @override
  String get guildCommandIssueTooSlow => 'Scriptet var for længe om at køre.';

  @override
  String get guildCommandIssueInvalid => 'Denne del kan ikke læses.';

  @override
  String get guildCommandIssueFailed => 'Denne del stoppede med en fejl.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Linje $line, kolonne $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Scriptreference';

  @override
  String get guildCommandReferencePerson => 'Den, der bruger den, som omtale';

  @override
  String get guildCommandReferencePersonName => 'Navnet på den, der bruger den';

  @override
  String get guildCommandReferenceTarget =>
      'Den første person, de omtaler, hvis der er en';

  @override
  String get guildCommandReferenceTargetName => 'Navnet på den person';

  @override
  String get guildCommandReferenceChannel => 'Kanalen som omtale';

  @override
  String get guildCommandReferenceCommunity => 'Navnet på dette fællesskab';

  @override
  String get guildCommandExampleRandom => 'Vælg en tilfældig mulighed';

  @override
  String get guildCommandExampleDepends =>
      'Tilpas beskeden efter det, de skrev';

  @override
  String get guildCommandExampleOneWord => 'Vælg et tilfældigt ord';

  @override
  String get guildCommandExampleWordForNumber => 'Vælg ordet efter et tal';

  @override
  String get guildCommandExampleOrdinal => 'Skriv et tal som 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Komplet scriptguide';

  @override
  String get guildCommandCounters => 'Tællere';

  @override
  String get guildCommandCounterAdd => 'Tilføj tæller';

  @override
  String get guildCommandCounterSeparately => 'Tæl separat for hver:';

  @override
  String get guildCommandCounterPersonMentioned => 'Nævnt person';

  @override
  String get guildCommandCounterChannel => 'Kanal';

  @override
  String get guildCommandCounterPersonas => 'Tæl personaer separat';

  @override
  String get guildCommandCounterRemove => 'Fjern tæller';

  @override
  String get guildCommandCounterReset => 'Nulstil optællinger';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Vil du nulstille optællingerne for $name? Dette kan ikke fortrydes.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Brug små bogstaver, tal og _, start med et bogstav, og brug ikke et navn, scripts allerede bruger.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Brug den i et script som $variable. Hver kørsel lægger først én til, så den første kørsel læser 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Underret ved hver besked';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Når det er slået fra, underretter en travl samtale dig én gang og opdateres derefter lydløst, indtil du læser eller lukker den.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personaer ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Søg i ${name}s personaer';
  }

  @override
  String get personaGallerySearchOwn => 'Søg i dine personaer';

  @override
  String get personaGallerySortBy => 'Sortér efter';

  @override
  String get personaGallerySortName => 'Navn (A–Å)';

  @override
  String get personaGallerySortMostUsed => 'Mest brugt';

  @override
  String get personaGallerySortRecentlyUsed => 'Senest brugt';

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
    return '$shown af $total personaer';
  }

  @override
  String get personaGalleryNoMatch => 'Ingen personaer matcher din søgning.';

  @override
  String get personaGalleryLoadFailed => 'Personaerne kunne ikke indlæses.';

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
  String get personaGalleryShowHidden => 'Vis skjulte og private';

  @override
  String get personaGalleryManage => 'Administrer personaer';

  @override
  String get personaGalleryNonePublic =>
      'Ingen af dine personaer er offentlige endnu. Andre ser en persona her, når du sætter dens synlighed til Offentlig.';

  @override
  String get personaGalleryNoBio => 'Ingen bio endnu.';

  @override
  String personaGalleryCreated(String date) {
    return 'Oprettet $date';
  }

  @override
  String get personaBulkSelect => 'Vælg';

  @override
  String get personaBulkSelectAll => 'Vælg alle';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count valgt';
  }

  @override
  String get personaFilterAll => 'Alle';

  @override
  String get personaBulkMakePublic => 'Gør offentlige';

  @override
  String get personaBulkMakeUnlisted => 'Gør skjulte';

  @override
  String get personaBulkMakePrivate => 'Gør private';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer offentlige',
      one: '$count persona offentlig',
    );
    return 'Gør $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer private',
      one: '$count persona privat',
    );
    return 'Gør $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer',
      one: '$count persona',
    );
    return 'Slet $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Andre vil se dem på din personaliste og kan åbne deres profiler. Du kan altid ændre det tilbage.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Deres profiler bliver skjult for andre. Deres navne og avatarer vises stadig ved deres beskeder og reaktioner.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Du kan senere gendanne slettede personaer under Slettede personaer i Indstillinger › Personaer.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer er nu offentlige',
      one: '$count persona er nu offentlig',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer er nu skjulte',
      one: '$count persona er nu skjult',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer er nu private',
      one: '$count persona er nu privat',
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
  String get personaBulkFailed => 'Personaerne kunne ikke ændres. Prøv igen.';

  @override
  String get personaFilterEmpty => 'Ingen personaer her.';

  @override
  String get personaGalleryChooseFeatured => 'Vælg personaer, du vil vise frem';

  @override
  String get personaUndo => 'Fortryd';

  @override
  String get personaReactionsTitle => 'Dine reaktioner';

  @override
  String get personaReactionsEveryoneElse => 'ALLE ANDRE';

  @override
  String get personaReactionsCurrent => 'NUVÆRENDE';

  @override
  String get personaReactionsAccount => 'Konto';

  @override
  String get personaReactionsSomeoneElse => 'Reager som en anden...';

  @override
  String get personaReactionsDone => 'Færdig';

  @override
  String get personaSettingsReactionsHeader => 'Reaktioner';

  @override
  String get personaSettingsMultiReactions =>
      'Reager som flere personaer på én gang';

  @override
  String get personaDuplicateButton => 'Duplikér persona';

  @override
  String personaCopyOf(String name) {
    return 'Kopi af $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samtaler',
      one: '$count samtale',
    );
    return 'Dine signaler overalt · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samtaler',
      one: '$count samtale',
    );
    return 'Slå til overalt ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Slå $label til overalt';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Slå alle fra';

  @override
  String get signalsEverywhereRestore => 'Gendan…';

  @override
  String get signalsEverywhereNone =>
      'Ingen af dine signaler er slået til nogen steder.';

  @override
  String get signalsRestoreTitle => 'Gendan dine signaler?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Sætter det tilbage, du havde slået til, før du slog $label til overalt ($time). Det, du har slået til der nu, bliver slået fra.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Sætter det tilbage, du havde slået til, før du slog alle fra ($time). Det, du har slået til der nu, bliver slået fra.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Sætter det tilbage, du havde slået til før din seneste gendannelse ($time). Det, du har slået til der nu, bliver slået fra.';
  }

  @override
  String get signalsRestoreNow => 'Nu';

  @override
  String get signalsRestoreAfter => 'Efter';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Udeladt, da du ikke længere kan skrive der: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Gendan';

  @override
  String get signalsRestoreUnavailable =>
      'Kunne ikke indlæse, hvad »Gendan« ville ændre. Prøv igen.';

  @override
  String get signalsRestoreNothing => 'Der er intet at gendanne.';

  @override
  String get signalsProfileMenu => 'Signaler';

  @override
  String get signalsEverywhereTurnOffChat => 'Slå signaler fra';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Sætter det tilbage, du havde slået til før din seneste ændring overalt ($time). Det, du har slået til der nu, bliver slået fra.';
  }

  @override
  String get personaCopyBadge => 'Ny persona';

  @override
  String get deletedPersonasTitle => 'Slettede personaer';

  @override
  String get deletedPersonasDescription =>
      'Slettede personaer vises stadig på deres gamle beskeder, men ingen kan vælge dem, og de tæller ikke med i din grænse. Når du gendanner en, kommer den samme persona tilbage med sin historik.';

  @override
  String get deletedPersonasShow => 'Vis slettede personaer';

  @override
  String get deletedPersonasLoadFailed =>
      'De slettede personaer kunne ikke indlæses.';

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
      other: 'Brugt $count gange',
      one: 'Brugt én gang',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Gendan';

  @override
  String personaRestored(String name) {
    return '$name er tilbage.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Kom tilbage uden $items: en anden persona har dem nu.';
  }

  @override
  String get personaRestoreFailed => 'Personaen kunne ikke gendannes.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Gendan $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Klistermærker beholder deres egen størrelse, op til 2048 pixels på hver side, og skal være under $maxSize. Større statiske billeder skaleres ned og komprimeres automatisk. Animerede klistermærker og SVG’er skal allerede overholde grænsen.';
  }

  @override
  String get importedUserTag => 'Importeret';

  @override
  String get importedUserTooltip =>
      'Pladsholder for en, der ikke er på Tyne: disse beskeder er importeret fra Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name er ikke på Tyne: denne samtale er importeret fra Discord, og nye beskeder kan ikke nå frem.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sortér og gruppér';

  @override
  String get guildEmojiSortName => 'Navn (A–Å)';

  @override
  String get guildEmojiSortRecent => 'Senest tilføjet';

  @override
  String get guildEmojiGroupSplit => 'Ikke-animerede og animerede hver for sig';

  @override
  String get guildEmojiGroupTogether => 'Alle på én liste';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojis ($count)';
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
  String get personaGroupCreate => 'Opret gruppe';

  @override
  String get personaGroupRename => 'Omdøb gruppe';

  @override
  String get personaGroupDelete => 'Slet gruppe';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Vil du slette gruppen »$name«? Personaerne i den bevares.';
  }

  @override
  String get personaGroupNone => 'Ikke i en gruppe';

  @override
  String get personaGroups => 'Grupper';

  @override
  String get personaGroupAddTo => 'Føj til gruppe';

  @override
  String get personaGroupNewEllipsis => 'Ny gruppe…';

  @override
  String get personaGroupSelectMembers => 'Vælg personaerne i den';

  @override
  String get personaGroupsDone => 'Færdig';

  @override
  String personaGroupOptions(String name) {
    return 'Indstillinger for $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Fjern fra “$name”';
  }

  @override
  String get personaGroupFailed => 'Grupperne kunne ikke ændres. Prøv igen.';

  @override
  String get personaMentionableByLabel => 'Kan omtales af';

  @override
  String get personaMentionableByEveryone => 'Alle';

  @override
  String get personaMentionableBySelf => 'Kun dig';

  @override
  String get personaMentionableByNobody => 'Ingen';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Alle kan finde denne persona, når de skriver @ eller søger.';

  @override
  String get personaMentionableBySelfDescription =>
      'Kun din konto finder den, når du skriver @ eller søger.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Udeladt af @-forslag og søgefiltre, også dine. Den kan stadig skrive, og dens profil følger synligheden.';

  @override
  String get personaMentionableByFollows =>
      'Følger synligheden, indtil du vælger.';

  @override
  String get personaMentionableByFollowVisibility => 'Følg synlighed';

  @override
  String get personaBulkMentions => 'Omtaler';

  @override
  String get personaBulkMentionsEveryone => 'Tillad omtale fra alle';

  @override
  String get personaBulkMentionsSelf => 'Tillad kun omtale fra dig';

  @override
  String get personaBulkMentionsNobody => 'Tillad ikke omtale fra nogen';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer',
      one: '$count persona',
    );
    return '$_temp0 kan nu omtales af alle';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer',
      one: '$count persona',
    );
    return '$_temp0 kan nu kun omtales af dig';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer',
      one: '$count persona',
    );
    return '$_temp0 kan nu ikke omtales af nogen';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personaer',
      one: '$count persona',
    );
    return 'Omtale af $_temp0 følger nu synligheden';
  }

  @override
  String get personaNotMentionable => 'Ingen får denne persona i omtaleforslag';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Fjern denne besked fra gemte beskeder?';

  @override
  String get chatAudioViewCover => 'Vis cover';

  @override
  String get mediaViewerShowControls => 'Vis kontroller';

  @override
  String get mediaViewerHideControls => 'Skjul kontroller';

  @override
  String get personaBlockButton => 'Bloker';

  @override
  String get personaUnblockButton => 'Fjern blokering';

  @override
  String get personaBlockConfirmTitle => 'Bloker persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Bloker $personaName? Deres beskeder bliver foldet sammen, som en blokeret brugers. ${ownerName}s andre personaer påvirkes ikke.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Fjern blokering af persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Fjern blokering af $personaName?';
  }

  @override
  String get personaBlockFailed => 'Personaen kunne ikke blokeres. Prøv igen.';

  @override
  String get personaUnblockFailed =>
      'Personaens blokering kunne ikke fjernes. Prøv igen.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Tilføj et mellemrum efter emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Slå fra for at sætte emojis lige op ad hinanden, til billeder lavet af flere emojis.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'mellemrum efter emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Fortrolighedspolitik for Tyne-appen';

  @override
  String get gatewayOfflineToastTyne =>
      'Du er offline. Tyne opretter forbindelse igen, når du er online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+-indhold er slået fra på iPhone og iPad. Hvis du vil se fællesskaber og kanaler markeret 18+ her, så åbn Tyne på nettet eller på computeren, gå til \"Privatliv\" i dine indstillinger, og slå \"Tillad 18+-indhold på iPhone og iPad\" til.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Hvis du vil vælge \"Vis\" her, så åbn Tyne på nettet eller på computeren, gå til \"Privatliv\" i dine indstillinger, og slå \"Tillad 18+-indhold på iPhone og iPad\" til.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Det ser ud til, at du bruger $processor. Hvis Tynes behandling lægges oven på, kan det give pumpeeffekt eller forvrængning. Direkte input sender din lyd uændret igennem.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Levering i baggrunden er begrænset. Tillad Tyne at køre i baggrunden, så notifikationer kommer frem til tiden';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Rapporter indeholder nedbrudslogfiler, fejl, ydeevnedata, tidsmålinger af netværksanmodninger og de skærme og tryk, der førte til et problem, knyttet til et tilfældigt ID for denne installation. De indeholder aldrig beskedindhold, og de sendes kun til Tynes egen fejlsporing. Du kan slå det fra når som helst.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Denne instans er for gammel til denne app. Bed den, der driver $domain, om at opdatere den.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain kører en nyere serverversion, end denne app understøtter. Opdater appen, og prøv igen.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain bruger ikke en sikker forbindelse (https). Tyne forbinder kun via http til instanser på dit lokale netværk.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Åbn Tyne, og log ind først.';

  @override
  String get assistantNotFoundTyne => 'Tyne kunne ikke finde det.';

  @override
  String get assistantFailedTyne => 'Tyne kunne ikke udføre det.';

  @override
  String get assistantOkOpenedTyne => 'Åbner Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne beder om din pinkode, når appen har været i baggrunden i den tid, du vælger. Applåsen gælder for alle konti på denne enhed.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne åbner uden at bede om din pinkode.';

  @override
  String get appLockUnlockTitleTyne => 'Lås Tyne op';

  @override
  String get appLockBiometricReasonTyne => 'Lås Tyne op';

  @override
  String get appLockRowDescriptionTyne => 'Kræv en pinkode for at åbne Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Til. Låser, så snart du forlader Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Kræv en pinkode eller $method for at åbne Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Du kan endnu ikke deltage i denne scene fra denne forbindelse. Genstart Tyne, og prøv igen.';

  @override
  String messageA11yAccount(String name) {
    return 'Konto: $name';
  }

  @override
  String get personaRemoveTagPair => 'Fjern tagpar';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne gemmer hver favorit som en fil på denne telefon og opdaterer kopierne, når du tilføjer eller fjerner favoritter. Hvis den oprindelige fil for en favorit ikke længere er tilgængelig, kan du gendanne den fra denne kopi.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne gemmer hver favorit som en fil i en mappe, du vælger, og opdaterer mappen, når du tilføjer eller fjerner favoritter. Hvis den oprindelige fil for en favorit ikke længere er tilgængelig, kan du gendanne den fra denne kopi.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Dette arkiv er lavet med en nyere version af Tyne. Opdater appen, og prøv igen.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Filen kan ikke læses. Vælg et favoritarkiv fra Tyne (.zip) eller en liste med links (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne kunne ikke gemme kopier på denne telefon. Prøv igen.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne kan ikke finde mappen. Tilslut drevet igen, eller vælg en anden mappe.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne har ikke lov til at skrive i denne mappe. Vælg en anden mappe, eller ret dens tilladelser.';

  @override
  String get backupCodesGenerateNew => 'Generer nye koder';

  @override
  String get backupCodesGenerateNewDescription =>
      'Få et nyt sæt backupkoder til gendannelse af kontoen. Dine gamle koder holder op med at virke.';

  @override
  String get backupCodesRegenerateTitle => 'Generer nye backupkoder';

  @override
  String get backupCodesRegenerateDescription =>
      'Dette vil gøre dine eksisterende backupkoder ugyldige og generere nye.';

  @override
  String get discardChangesTitle => 'Kassér ændringer, der ikke er gemt?';

  @override
  String get discardChangesDescription =>
      'Dine ændringer er ikke gemt. Når de er kasseret, kan de ikke hentes tilbage.';

  @override
  String get discardChangesKeepEditing => 'Fortsæt redigeringen';

  @override
  String get discardChangesConfirm => 'Kassér ændringer';

  @override
  String personaDraftRestored(String time) {
    return 'Ændringer, der ikke var gemt, er gendannet ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Ændringer, der ikke var gemt, er gendannet ($time), uden de nye billeder.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Vær logget ind på flere konti på én gang, på Tyne og på andre instanser, med en kontolinje, en kontoskifter og én fælles indbakke til dem alle.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne opretter forbindelse igen. Prøv igen, når du er online.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Forbindelsen røg et øjeblik. Tyne får dig med igen.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne svarede ikke i tide, da du ville deltage.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne kunne ikke få forbindelse til taleserveren.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanalen er måske fuld, eller den kræver en nyere version af Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne har travlt og kunne ikke gøre $filename klar. Prøv igen om et øjeblik.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename kunne ikke sendes. Tyne fjerner skjulte oplysninger som f.eks. placering fra billeder og videoer, men kunne ikke gøre det for denne fil. Prøv at gemme en ny kopi som PNG eller JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename kunne ikke sendes. Tyne fjerner skjulte oplysninger som f.eks. placering fra billeder og videoer, men kunne ikke gøre det for denne fil. Prøv at konvertere den til et andet format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Behold ubrugte emojis og profilbilleder i';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Omfatter også fællesskabsikoner.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 år';

  @override
  String get voiceMinimizeOwnPicture => 'Minimer mit eget billede';

  @override
  String get voiceShowOwnPicture => 'Vis mit eget billede';
}
