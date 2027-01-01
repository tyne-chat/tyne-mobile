// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class ForkLocalizationsSv extends ForkLocalizations {
  ForkLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Byt persona';

  @override
  String get chatAttachmentPanelVoice => 'Röst';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Snabbväxlarknapp';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Ersätt knappen för röstmeddelande i inmatningsfältet med en snabbväxlare för smidig navigering';

  @override
  String get userSettingsCheckForUpdates => 'Sök efter uppdateringar';

  @override
  String get userSettingsCheckingForUpdates => 'Söker efter uppdateringar…';

  @override
  String get userSettingsAppUpToDate => 'Tyne är uppdaterad';

  @override
  String get userSettingsUpdateAvailableTitle => 'Uppdatering tillgänglig';

  @override
  String get userSettingsUpdateDownloadAction => 'Ladda ner och installera';

  @override
  String get userSettingsUpdateInstallAction => 'Installera uppdatering';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Laddar ner uppdatering ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Kunde inte söka efter eller ladda ner uppdatering.';

  @override
  String get personaSelectTitle => 'Välj persona';

  @override
  String get personaSettingsHeader => 'Personainställningar';

  @override
  String get personaManageAction => 'Hantera';

  @override
  String get personaSearchPlaceholder => 'Sök personas, taggar, pronomen...';

  @override
  String get personaModeManual => 'Manuellt';

  @override
  String get personaModeLast => 'Senast använd';

  @override
  String get personaModeManualDescription =>
      'Skickar alltid som vald persona tills det ändras.';

  @override
  String get personaModeLastDescription =>
      'Växlar automatiskt till den persona som användes i ditt senaste meddelande.';

  @override
  String get personaRecentHeader => 'SENASTE PERSONAS';

  @override
  String personaAllHeader(int count) {
    return 'ALLA PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'SÖKRESULTAT ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Huvudkonto (standard)';

  @override
  String get personaEmptyState =>
      'Inga personas har konfigurerats än. Skapa en via Hantera personas.';

  @override
  String get personaEmptySearch => 'Hittade inga matchande personas.';

  @override
  String get personaEditTitle => 'Redigera persona';

  @override
  String get personaCreateTitle => 'Skapa persona';

  @override
  String get personaDisplayNameLabel => 'Visningsnamn';

  @override
  String get personaPronounsLabel => 'Pronomen';

  @override
  String get personaPronounsHint => 't.ex. hen/henom';

  @override
  String get personaAliasesLabel => 'Alias';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Andra namn att hitta den här personan med';

  @override
  String personaAddAlias(int count, int max) {
    return 'Lägg till alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Ta bort alias';

  @override
  String get personaBioHint => 'Berätta för andra om denna persona...';

  @override
  String get personaUpdatedToast => 'Persona uppdaterad';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Kunde inte uppdatera persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Personanamn';

  @override
  String personaSendingAsTag(String name) {
    return 'Skickar som $name (matchad av tagg)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Skickar som $name (låst)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Skickar som $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Publicerar som $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Skickar som @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Inte skickat: dina personas har inte laddats än.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Inte skickat: dina personas har inte laddats än. Skicka som @$username i stället?';
  }

  @override
  String get personaSendAsAccountAction => 'Skicka ändå';

  @override
  String get personaMainAccount => 'Huvudkonto';

  @override
  String get personaEditPersona => 'Redigera persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Konfigurera ditt aktiva persona-läge, anpassade visningstagg och hantera enskilda personas.';

  @override
  String get personaDisplayTagSection => 'Visningstagg';

  @override
  String get personaDisplayTagDescription =>
      'Visningstaggen visas bredvid alla personanamn i meddelanden. Om ingen visningstagg anges, visas din kontoprofilbild.';

  @override
  String get personaDisplayTagLabel => 'Visningstaggtext';

  @override
  String get personaDisplayTagHint => 't.ex. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ikon för visningstagg';

  @override
  String get personaUploadTagIcon => 'Ladda upp ikon';

  @override
  String get personaChangeTagIcon => 'Ändra ikon';

  @override
  String get personaRemoveTagIcon => 'Ta bort ikon';

  @override
  String get personaChatPreviewTitle => 'Förhandsvisning av chatt';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hej! Detta är en förhandsvisning av hur meddelanden ser ut med din visningstagg och aktiva persona.';

  @override
  String get personaListTitle => 'Konfigurerade personas';

  @override
  String get personaAddButton => 'Lägg till persona';

  @override
  String get personaActiveBadge => 'Aktiv';

  @override
  String get personaMakeActive => 'Sätt som aktiv';

  @override
  String get personaDeleteTitle => 'Ta bort persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Är du säker på att du vill ta bort \"$name\"? Du kan återställa borttagna personas senare under Borttagna personas i Inställningar › Personas.';
  }

  @override
  String get personaDeleteConfirm => 'Ta bort';

  @override
  String get personaDeletedToast => 'Persona borttagen';

  @override
  String get personaCreatedToast => 'Persona skapad';

  @override
  String personaCreateFailedToast(String error) {
    return 'Kunde inte skapa persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Ändra avatar';

  @override
  String get personaRemoveAvatar => 'Ta bort avatar';

  @override
  String get personaUploadAvatar => 'Ladda upp avatar';

  @override
  String get personaTagsLabel => 'Personataggar';

  @override
  String get personaAutoTagDisabledLabel =>
      'Känn inte igen den här personans taggar';

  @override
  String get personaAutoTagDisabledDescription =>
      'Om du skriver en av de här taggarna byter du inte till den här personan. Taggen skickas som den är skriven.';

  @override
  String get personaTagPrefixLabel => 'Prefix';

  @override
  String get personaTagSuffixLabel => 'Suffix';

  @override
  String get personaVisibilityLabel => 'Synlighet';

  @override
  String get personaVisibilityUnlisted => 'Olistad';

  @override
  String get personaVisibilityPublic => 'Offentlig';

  @override
  String get personaVisibilityPrivate => 'Privat';

  @override
  String get personaNameRequired => 'Ange ett visningsnamn för personan';

  @override
  String get personaNameTooLong =>
      'Personans visningsnamn får vara högst 100 tecken';

  @override
  String get personaTagPrefixTooLong =>
      'Personataggens prefix får vara högst 32 tecken';

  @override
  String get personaTagSuffixTooLong =>
      'Personataggens suffix får vara högst 32 tecken';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Taggen \'$tag\' används redan av \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Infoga tidsstämpel';

  @override
  String get chatAttachmentSendVoiceMessage => 'Skicka röstmeddelande';

  @override
  String get timestampPickerTitle => 'Infoga tidsstämpel';

  @override
  String get timestampPickerInsert => 'Infoga';

  @override
  String get timestampCopied => 'Tidsstämpel kopierad';

  @override
  String get timestampPickerTimeLabel => 'Tid';

  @override
  String get timestampPickerDateLabel => 'DATUM';

  @override
  String get timestampPickerTimeSectionLabel => 'TID';

  @override
  String get timestampPickerTimezoneLabel => 'TIDSZON';

  @override
  String get timestampPickerFormatPreviewLabel => 'FÖRHANDSVISNING AV FORMAT';

  @override
  String get timestampPickerNlpPlaceholder =>
      't.ex. imorgon kl 15, om 2 timmar, nu';

  @override
  String get timestampPickerSearchTimezones => 'Sök tidszoner...';

  @override
  String get userProfileTimezoneSettingLabel => 'Tidszon';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Används för att visa din lokala tid på din profil.';

  @override
  String get userProfileTimezoneNone => 'Ingen';

  @override
  String get chatReactAs => 'Reagera som...';

  @override
  String get emojiCopy => 'Kopiera emoji';

  @override
  String get emojiCopyLink => 'Kopiera länk';

  @override
  String get emojiMarkFrequentlyUsed => 'Markera som ofta använd';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Ta bort markeringen som ofta använd';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Markera som ofta använd av denna persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Ta bort markeringen som ofta använd av denna persona';

  @override
  String get personaSignatureEmojisLabel => 'Signaturemojier';

  @override
  String get personaSignatureEmojisDescription =>
      'Att reagera med en signaturemoji reagerar alltid som den här personan, oavsett aktiv persona.';

  @override
  String get personaAddSignatureEmoji => 'Lägg till emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Den här emojin har redan lagts till som en signaturemoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Signaturemojin används redan av personan \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Ta bort signaturemoji';

  @override
  String get signalBarLabel => 'Signalfält';

  @override
  String get signalBarShow => 'Visa signalfältet';

  @override
  String get signalBarHide => 'Dölj signalfältet';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Ingen har den här signalen på';

  @override
  String get signalBarReset => 'Återställ signalen för alla';

  @override
  String signalBarTurnOff(String name) {
    return 'Stäng av $name';
  }

  @override
  String get signalBarDmTurnOn => 'Slå på signalfältet';

  @override
  String get signalBarDmTurnOff => 'Stäng av signalfältet';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Använd $domain för standardinstansen, eller den exakta URL:en till en annan instans.';
  }

  @override
  String get instanceResetToDefault => 'Återställ till standardinstansen';

  @override
  String get personaScopeTitle => 'Persona gäller för';

  @override
  String get personaScopeGlobal => 'Överallt';

  @override
  String get personaScopeGlobalDescription => 'En persona för alla kanaler.';

  @override
  String get personaScopeChannel => 'I varje kanal';

  @override
  String get personaScopeChannelDescription =>
      'Varje kanal behåller sin egen persona. Nya kanaler börjar som ditt konto.';

  @override
  String get personaActiveForChannel => 'Aktiv persona för den här kanalen';

  @override
  String get personaPickerChannelOnly => 'Endast för den här kanalen';

  @override
  String get personaProfilePrivate => 'Den här personans profil är privat.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Bildfilen är för stor. Välj en fil som är mindre än $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Sök KLIPY';

  @override
  String get appUpdateDownloadFailed =>
      'Det gick inte att ladda ned uppdateringen';

  @override
  String get appUpdateInstallFailed =>
      'Det gick inte att installera uppdateringen';

  @override
  String get personaChangeMessageFailed =>
      'Det gick inte att ändra meddelandets persona';

  @override
  String get personaActiveCleared => 'Aktiv persona rensad';

  @override
  String get klipyPoweredBy => 'Drivs av KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Dubblett av taggparet \'$pattern\' på denna persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Lägg till taggpar ($count/5)';
  }

  @override
  String get personaTagExampleText => 'text';

  @override
  String get personaPreviewNameFallback => 'Användare';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne stängdes oväntat. Genom att dela anonym krasch- och feldata hjälper du oss att åtgärda problem snabbare.';

  @override
  String get crashReportingSectionDescription =>
      'Hjälp till att åtgärda buggar i Tyne genom att dela krasch- och prestandadata. Detta är avstängt som standard.';

  @override
  String get crashReportingDescription =>
      'Rapporter skickas till Tynes egen felspårning, även när du är inloggad på en annan instans. De innehåller inga instansnamn, ID:n eller meddelandeinnehåll.';

  @override
  String get instanceStatusSignalLink =>
      'Gå med i vår Signal-chatt för uppdateringar';

  @override
  String get instanceOutageBody => 'Försöker återansluta…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain genomgår underhåll. Tyne återansluter av sig självt när den är tillbaka.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Kunde inte köra /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Skriptet har ett problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'Det du skriver efter /$name måste få plats på en rad.';
  }

  @override
  String get permissionCreateCommands => 'Skapa kommandon';

  @override
  String get permissionManageCommands => 'Hantera kommandon';

  @override
  String get permissionUseExternalCommands => 'Använd externa kommandon';

  @override
  String get permissionCreateCommandsDescription =>
      'Skapa kommandon för den här communityn och redigera eller ta bort dina egna.';

  @override
  String get permissionManageCommandsDescription =>
      'Redigera eller ta bort vems kommandon som helst i den här communityn.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Använd kommandon från andra communities.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Använd kommandon från andra communities i den här kanalen.';

  @override
  String get guildSettingsCategoryMessageTools => 'Meddelandeverktyg';

  @override
  String get guildSettingsCommands => 'Kommandon';

  @override
  String get guildCommandsLoadFailed => 'Kunde inte läsa in kommandona.';

  @override
  String get guildCommandsSubtitle =>
      'Meddelanden som medlemmar kan skicka genom att skriva /name.';

  @override
  String get guildCommandsSlots => 'Kommandoplatser';

  @override
  String get guildCommandsNew => 'Nytt kommando';

  @override
  String get guildCommandsSearch => 'Sök bland kommandon';

  @override
  String get guildCommandsEmptyTitle => 'Inga kommandon';

  @override
  String get guildCommandsEmptyBody =>
      'Den här communityn har inga kommandon än.';

  @override
  String get guildCommandsSaved => 'Kommandon sparade';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Kunde inte spara /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Redigera /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Ta bort /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Det här kan inte ångras. Meddelanden som gjorts med det visar fortfarande vilket kommando som gjorde dem.';

  @override
  String get guildCommandDelete => 'Ta bort';

  @override
  String get guildCommandDeleteCommand => 'Ta bort kommando';

  @override
  String get guildCommandSectionCommand => 'Kommando';

  @override
  String get guildCommandName => 'Namn';

  @override
  String get guildCommandNameInvalid =>
      'Använd gemener, siffror, - och _, högst 32 tecken.';

  @override
  String get guildCommandNameTaken =>
      'Ett annat kommando eller ett inbyggt kommando har redan det här namnet.';

  @override
  String get guildCommandDescription => 'Beskrivning';

  @override
  String get guildCommandSectionInput => 'Inmatning';

  @override
  String get guildCommandInputNone => 'Ingen';

  @override
  String get guildCommandInputOptional => 'Valfri';

  @override
  String get guildCommandInputRequired => 'Obligatoriskt';

  @override
  String get guildCommandHint => 'Tips';

  @override
  String get guildCommandMessage => 'Meddelande';

  @override
  String get guildCommandInsert => 'Infoga:';

  @override
  String get guildCommandInsertPerson => 'Den som använder det';

  @override
  String get guildCommandInsertInput => 'Det de skriver';

  @override
  String get guildCommandPreview => 'Förhandsgranska';

  @override
  String get guildCommandSampleInput => 'Exempeltext';

  @override
  String guildCommandMadeWith(String name) {
    return 'Gjort med /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Töm meddelanderutan för att använda /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Det här skulle inte skicka något, så kommandot skulle misslyckas.';

  @override
  String get guildCommandUseScriptEditor => 'Använd skriptredigeraren';

  @override
  String get guildCommandUseBasicEditor => 'Använd den enkla redigeraren';

  @override
  String get guildCommandScript => 'Skript';

  @override
  String get guildCommandRunAgain => 'Kör igen';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Det finns ingen tagg som heter $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Det finns inget filter som heter $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name stängs aldrig.';
  }

  @override
  String get guildCommandIssueTooLong => 'Skriptet är för långt.';

  @override
  String get guildCommandIssueTooLarge => 'Skriptet skapar för mycket text.';

  @override
  String get guildCommandIssueTooSlow => 'Skriptet tog för lång tid att köra.';

  @override
  String get guildCommandIssueInvalid => 'Den här delen går inte att läsa.';

  @override
  String get guildCommandIssueFailed => 'Den här delen stoppades av ett fel.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Rad $line, kolumn $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Skriptreferens';

  @override
  String get guildCommandReferencePerson =>
      'Den som använder det, som omnämnande';

  @override
  String get guildCommandReferencePersonName =>
      'Namnet på den som använder det';

  @override
  String get guildCommandReferenceTarget =>
      'Den första personen de nämner, om det finns någon';

  @override
  String get guildCommandReferenceTargetName => 'Namnet på den personen';

  @override
  String get guildCommandReferenceChannel => 'Kanalen, som omnämnande';

  @override
  String get guildCommandReferenceCommunity => 'Namnet på den här communityn';

  @override
  String get guildCommandExampleRandom => 'Välj ett slumpmässigt alternativ';

  @override
  String get guildCommandExampleDepends =>
      'Anpassa meddelandet efter vad de skrev';

  @override
  String get guildCommandExampleOneWord => 'Välj ett slumpmässigt ord';

  @override
  String get guildCommandExampleWordForNumber => 'Välj ordet efter ett tal';

  @override
  String get guildCommandExampleOrdinal => 'Skriv ett tal som 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Fullständig skriptguide';

  @override
  String get guildCommandCounters => 'Räknare';

  @override
  String get guildCommandCounterAdd => 'Lägg till räknare';

  @override
  String get guildCommandCounterSeparately => 'Räkna separat för varje:';

  @override
  String get guildCommandCounterPersonMentioned => 'Nämnd person';

  @override
  String get guildCommandCounterChannel => 'Kanal';

  @override
  String get guildCommandCounterPersonas => 'Räkna personor separat';

  @override
  String get guildCommandCounterRemove => 'Ta bort räknare';

  @override
  String get guildCommandCounterReset => 'Återställ antal';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Vill du återställa antalen för $name? Det går inte att ångra.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Använd små bokstäver, siffror och _, börja med en bokstav och välj inget namn som skript redan använder.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Använd den i ett skript som $variable. Varje körning lägger först till ett, så den första läser 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Avisera för varje meddelande';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'När det är av aviserar en livlig konversation en gång och uppdateras sedan tyst tills du läser eller stänger den.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Sök bland ${name}s personas';
  }

  @override
  String get personaGallerySearchOwn => 'Sök bland dina personas';

  @override
  String get personaGallerySortBy => 'Sortera efter';

  @override
  String get personaGallerySortName => 'Namn (A–Ö)';

  @override
  String get personaGallerySortMostUsed => 'Mest använda';

  @override
  String get personaGallerySortRecentlyUsed => 'Senast använda';

  @override
  String get personaGalleryViewGallery => 'Galleri';

  @override
  String get personaGalleryViewList => 'Lista';

  @override
  String get personaGalleryViewAvatars => 'Avatarer';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown av $total personas';
  }

  @override
  String get personaGalleryNoMatch => 'Inga personas matchar din sökning.';

  @override
  String get personaGalleryLoadFailed => 'Det gick inte att läsa in personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count offentliga personas',
      one: '$count offentlig persona',
    );
    return 'Andra ser $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Visa olistade och privata';

  @override
  String get personaGalleryManage => 'Hantera personas';

  @override
  String get personaGalleryNonePublic =>
      'Ingen av dina personas är offentlig än. Andra ser en persona här när du ställer in dess synlighet på Offentlig.';

  @override
  String get personaGalleryNoBio => 'Ingen bio än.';

  @override
  String personaGalleryCreated(String date) {
    return 'Skapad $date';
  }

  @override
  String get personaBulkSelect => 'Välj';

  @override
  String get personaBulkSelectAll => 'Välj alla';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count valda';
  }

  @override
  String get personaFilterAll => 'Alla';

  @override
  String get personaBulkMakePublic => 'Gör offentliga';

  @override
  String get personaBulkMakeUnlisted => 'Gör olistade';

  @override
  String get personaBulkMakePrivate => 'Gör privata';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas offentliga',
      one: '$count persona offentlig',
    );
    return 'Göra $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas privata',
      one: '$count persona privat',
    );
    return 'Göra $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Ta bort $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Andra ser dem i din lista över personas och kan öppna deras profiler. Du kan ändra tillbaka när som helst.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Deras profiler döljs för andra. Deras namn och avatarer visas fortfarande vid deras meddelanden och reaktioner.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Du kan återställa borttagna personas senare under Borttagna personas i Inställningar › Personas.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas är nu offentliga',
      one: '$count persona är nu offentlig',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas är nu olistade',
      one: '$count persona är nu olistad',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas är nu privata',
      one: '$count persona är nu privat',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas borttagna',
      one: '$count persona borttagen',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Det gick inte att ändra personas. Försök igen.';

  @override
  String get personaFilterEmpty => 'Inga personas här.';

  @override
  String get personaGalleryChooseFeatured => 'Välj personas att visa upp';

  @override
  String get personaUndo => 'Ångra';

  @override
  String get personaReactionsTitle => 'Dina reaktioner';

  @override
  String get personaReactionsEveryoneElse => 'ALLA ANDRA';

  @override
  String get personaReactionsCurrent => 'NUVARANDE';

  @override
  String get personaReactionsAccount => 'Konto';

  @override
  String get personaReactionsSomeoneElse => 'Reagera som någon annan...';

  @override
  String get personaReactionsDone => 'Klar';

  @override
  String get personaSettingsReactionsHeader => 'Reaktioner';

  @override
  String get personaSettingsMultiReactions =>
      'Reagera som flera personas samtidigt';

  @override
  String get personaDuplicateButton => 'Duplicera persona';

  @override
  String personaCopyOf(String name) {
    return 'Kopia av $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chattar',
      one: '$count chatt',
    );
    return 'Dina signaler överallt · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chattar',
      one: '$count chatt',
    );
    return 'Sätt överallt ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Sätt $label överallt';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Stäng av alla';

  @override
  String get signalsEverywhereRestore => 'Återställ…';

  @override
  String get signalsEverywhereNone =>
      'Ingen av dina signaler är på någonstans.';

  @override
  String get signalsRestoreTitle => 'Återställa dina signaler?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Återställer det du hade på innan du satte $label överallt ($time). Det du har på där nu stängs av.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Återställer det du hade på innan du stängde av alla ($time). Det du har på där nu stängs av.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Återställer det du hade på före din senaste återställning ($time). Det du har på där nu stängs av.';
  }

  @override
  String get signalsRestoreNow => 'Nu';

  @override
  String get signalsRestoreAfter => 'Efter';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Utelämnade eftersom du inte längre kan skriva där: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Återställ';

  @override
  String get signalsRestoreUnavailable =>
      'Det gick inte att läsa in vad ”Återställ” skulle ändra. Försök igen.';

  @override
  String get signalsRestoreNothing => 'Det finns inget att återställa.';

  @override
  String get signalsProfileMenu => 'Signaler';

  @override
  String get signalsEverywhereTurnOffChat => 'Stäng av signaler';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Återställer det du hade på före din senaste ändring överallt ($time). Det du har på där nu stängs av.';
  }

  @override
  String get personaCopyBadge => 'Ny persona';

  @override
  String get deletedPersonasTitle => 'Borttagna personas';

  @override
  String get deletedPersonasDescription =>
      'Borttagna personas visas fortfarande på sina gamla meddelanden, men ingen kan välja dem och de räknas inte mot din gräns. Att återställa en tar tillbaka samma persona, med dess historik.';

  @override
  String get deletedPersonasShow => 'Visa borttagna personas';

  @override
  String get deletedPersonasLoadFailed =>
      'Det gick inte att läsa in de borttagna personas.';

  @override
  String get deletedPersonasEmpty => 'Inga borttagna personas.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Borttagen $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Använd $count gånger',
      one: 'Använd en gång',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Återställ';

  @override
  String personaRestored(String name) {
    return '$name är tillbaka.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Kom tillbaka utan $items: en annan persona har dem nu.';
  }

  @override
  String get personaRestoreFailed => 'Det gick inte att återställa personan.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Återställ $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Klistermärken behåller sin egen storlek, upp till 2048 pixlar per sida, och måste vara mindre än $maxSize. Större statiska bilder skalas ned och komprimeras automatiskt. Animerade klistermärken och SVG-filer måste redan vara inom gränsen.';
  }

  @override
  String get importedUserTag => 'Importerad';

  @override
  String get importedUserTooltip =>
      'Platshållare för någon som inte är på Tyne: de här meddelandena importerades från Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name finns inte på Tyne: den här konversationen importerades från Discord, och nya meddelanden når inte fram.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sortera och gruppera';

  @override
  String get guildEmojiSortName => 'Namn (A–Ö)';

  @override
  String get guildEmojiSortRecent => 'Nyligen tillagda';

  @override
  String get guildEmojiGroupSplit => 'Icke-animerade och animerade var för sig';

  @override
  String get guildEmojiGroupTogether => 'Alla i en lista';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojier ($count)';
  }

  @override
  String get forwardAs => 'Vidarebefordra som';

  @override
  String forwardAsName(String name) {
    return 'Vidarebefordra som $name';
  }

  @override
  String get personaGroupNew => 'Ny grupp';

  @override
  String get personaGroupNameLabel => 'Gruppnamn';

  @override
  String get personaGroupCreate => 'Skapa grupp';

  @override
  String get personaGroupRename => 'Byt namn på grupp';

  @override
  String get personaGroupDelete => 'Ta bort grupp';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Vill du ta bort gruppen ”$name”? Personas i den behålls.';
  }

  @override
  String get personaGroupNone => 'Inte i någon grupp';

  @override
  String get personaGroups => 'Grupper';

  @override
  String get personaGroupAddTo => 'Lägg till i grupp';

  @override
  String get personaGroupNewEllipsis => 'Ny grupp…';

  @override
  String get personaGroupSelectMembers => 'Välj personas i den';

  @override
  String get personaGroupsDone => 'Klar';

  @override
  String personaGroupOptions(String name) {
    return 'Alternativ för $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Ta bort från ”$name”';
  }

  @override
  String get personaGroupFailed =>
      'Det gick inte att ändra grupperna. Försök igen.';

  @override
  String get personaMentionableByLabel => 'Tillåt omnämnanden av';

  @override
  String get personaMentionableByEveryone => 'Alla';

  @override
  String get personaMentionableBySelf => 'Bara du';

  @override
  String get personaMentionableByNobody => 'Ingen';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Vem som helst hittar den här personan när de skriver @ eller söker.';

  @override
  String get personaMentionableBySelfDescription =>
      'Bara ditt konto hittar den när du skriver @ eller söker.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Utelämnas från @-förslag och sökfilter, även dina. Den kan fortfarande skriva, och profilen följer Synlighet.';

  @override
  String get personaMentionableByFollows => 'Följer Synlighet tills du väljer.';

  @override
  String get personaMentionableByFollowVisibility => 'Följ Synlighet';

  @override
  String get personaBulkMentions => 'Omnämnanden';

  @override
  String get personaBulkMentionsEveryone => 'Tillåt omnämnanden av alla';

  @override
  String get personaBulkMentionsSelf => 'Tillåt omnämnanden bara av dig';

  @override
  String get personaBulkMentionsNobody => 'Tillåt inga omnämnanden';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas kan nu omnämnas av alla',
      one: '$count persona kan nu omnämnas av alla',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas kan nu bara omnämnas av dig',
      one: '$count persona kan nu bara omnämnas av dig',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas kan nu inte omnämnas av någon',
      one: '$count persona kan nu inte omnämnas av någon',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Omnämnanden av $count personas följer nu Synlighet',
      one: 'Omnämnanden av $count persona följer nu Synlighet',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Ingen får den här personan i förslag för omnämnanden';

  @override
  String get bookmarkRemoveConfirmDescription => 'Ta bort det här bokmärket?';

  @override
  String get chatAudioViewCover => 'Visa omslag';

  @override
  String get mediaViewerShowControls => 'Visa kontroller';

  @override
  String get mediaViewerHideControls => 'Dölj kontroller';

  @override
  String get personaBlockButton => 'Blockera';

  @override
  String get personaUnblockButton => 'Avblockera';

  @override
  String get personaBlockConfirmTitle => 'Blockera persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Blockera $personaName? Deras meddelanden fälls ihop, som för en blockerad användare. ${ownerName}s andra personas påverkas inte.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Avblockera persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Avblockera $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Det gick inte att blockera personan. Försök igen.';

  @override
  String get personaUnblockFailed =>
      'Det gick inte att avblockera personan. Försök igen.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Lägg till ett mellanslag efter emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Stäng av för att sätta emojier tätt intill varandra, för bilder som består av flera emojier.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'mellanslag efter emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Tyne-appens integritetspolicy';

  @override
  String get gatewayOfflineToastTyne =>
      'Du är offline. Tyne återansluter när du är online igen.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+-innehåll är avstängt på iPhone och iPad. Om du vill se communities och kanaler markerade 18+ här, öppna Tyne på webben eller på datorn, gå till ”Integritet” i dina inställningar och aktivera ”Tillåt 18+-innehåll på iPhone och iPad”.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Om du vill välja ”Visa” här, öppna Tyne på webben eller på datorn, gå till ”Integritet” i dina inställningar och aktivera ”Tillåt 18+-innehåll på iPhone och iPad”.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Det verkar som att du använder $processor. Om Tynes bearbetning läggs ovanpå kan det ge pumpande ljud eller distorsion. Direktinmatning skickar ditt ljud vidare oförändrat.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Leverans i bakgrunden är begränsad. Låt Tyne köras i bakgrunden så att aviseringar kommer fram i tid';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Rapporterna innehåller kraschloggar, fel, prestandadata, tider för nätverksanrop samt de skärmar och tryck som ledde fram till ett problem, kopplade till ett slumpmässigt ID för den här installationen. De innehåller aldrig meddelandeinnehåll och skickas bara till Tynes egen felspårning. Du kan stänga av det här när som helst.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Den här instansen är för gammal för den här appen. Be den som driver $domain att uppdatera den.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain kör en nyare serverversion än den här appen stöder. Uppdatera appen och försök igen.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain använder inte en säker anslutning (https). Tyne ansluter bara via http till instanser i ditt lokala nätverk.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Öppna Tyne och logga in först.';

  @override
  String get assistantNotFoundTyne => 'Tyne kunde inte hitta det.';

  @override
  String get assistantFailedTyne => 'Tyne kunde inte slutföra det.';

  @override
  String get assistantOkOpenedTyne => 'Öppnar Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne ber om din PIN-kod när appen har legat i bakgrunden under den tid du väljer. Applåset gäller alla konton på den här enheten.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne öppnas utan att fråga efter din PIN-kod.';

  @override
  String get appLockUnlockTitleTyne => 'Lås upp Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Lås upp Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Kräv en PIN-kod för att öppna Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'På. Låses så fort du lämnar Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Kräv en PIN-kod eller $method för att öppna Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Det går inte att gå med i den här scenen från den här anslutningen än. Starta om Tyne och försök igen.';

  @override
  String messageA11yAccount(String name) {
    return 'Konto: $name';
  }

  @override
  String get personaRemoveTagPair => 'Ta bort taggpar';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne sparar varje favorit som en fil på den här telefonen och uppdaterar kopiorna när du lägger till eller tar bort favoriter. Om originalfilen till en favorit inte längre är tillgänglig kan du återställa den från den här kopian.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne sparar varje favorit som en fil i en mapp du väljer och uppdaterar mappen när du lägger till eller tar bort favoriter. Om originalfilen till en favorit inte längre är tillgänglig kan du återställa den från den här kopian.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Det här arkivet skapades av en nyare version av Tyne. Uppdatera appen och försök igen.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Filen kan inte läsas. Välj ett favoritarkiv från Tyne (.zip) eller en lista med länkar (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne kunde inte spara kopior på den här telefonen. Försök igen.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne hittar inte mappen. Anslut enheten igen eller välj en annan mapp.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne får inte skriva till den här mappen. Välj en annan mapp eller ändra behörigheterna.';

  @override
  String get backupCodesGenerateNew => 'Generera nya koder';

  @override
  String get backupCodesGenerateNewDescription =>
      'Få en ny uppsättning reservkoder för kontoåterställning. Dina gamla koder slutar fungera.';

  @override
  String get backupCodesRegenerateTitle => 'Generera nya reservkoder';

  @override
  String get backupCodesRegenerateDescription =>
      'Dina befintliga reservkoder slutar gälla och nya skapas.';

  @override
  String get discardChangesTitle => 'Kassera osparade ändringar?';

  @override
  String get discardChangesDescription =>
      'Dina ändringar har inte sparats. När de har kasserats går de inte att få tillbaka.';

  @override
  String get discardChangesKeepEditing => 'Fortsätt redigera';

  @override
  String get discardChangesConfirm => 'Kassera ändringar';

  @override
  String personaDraftRestored(String time) {
    return 'Osparade ändringar har återställts ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Osparade ändringar har återställts ($time), utan de nya bilderna.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Var inloggad på flera konton samtidigt, på Tyne och på andra instanser, med ett kontofält, en kontoväxlare och en gemensam inkorg för alla.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne återansluter. Försök igen när du är online igen.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Anslutningen bröts ett ögonblick. Tyne ansluter dig igen.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne svarade inte i tid när du skulle gå med.';

  @override
  String get voicePanelReasonTransportTyne => 'Tyne kunde inte nå röstservern.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanalen kan vara full eller kräva en nyare version av Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne är upptaget och kunde inte göra $filename redo. Försök igen om en stund.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename kunde inte skickas. Tyne tar bort dolda uppgifter, till exempel plats, från bilder och videor, och det gick inte för den här filen. Försök spara en ny kopia som PNG eller JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename kunde inte skickas. Tyne tar bort dolda uppgifter, till exempel plats, från bilder och videor, och det gick inte för den här filen. Försök konvertera den till ett annat format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Behåll oanvända emojier och avatarer i';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Gäller även communityikoner.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 år';

  @override
  String get voiceMinimizeOwnPicture => 'Minimera min egen bild';

  @override
  String get voiceShowOwnPicture => 'Visa min egen bild';
}
