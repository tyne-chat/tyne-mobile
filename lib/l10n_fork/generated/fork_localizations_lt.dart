// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Lithuanian (`lt`).
class ForkLocalizationsLt extends ForkLocalizations {
  ForkLocalizationsLt([String locale = 'lt']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Keisti personą';

  @override
  String get chatAttachmentPanelVoice => 'Garsas';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Greitojo perjungiklio mygtukas';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Pakeisti balso pranešimo mygtuką įvesties lauke greituoju perjungikliu patogesnei navigacijai';

  @override
  String get userSettingsCheckForUpdates => 'Tikrinti, ar yra naujinimų';

  @override
  String get userSettingsCheckingForUpdates => 'Tikrinama, ar yra naujinimų…';

  @override
  String get userSettingsAppUpToDate => '„Tyne“ yra atnaujintas';

  @override
  String get userSettingsUpdateAvailableTitle => 'Yra naujinimas';

  @override
  String get userSettingsUpdateDownloadAction => 'Atsisiųsti ir įdiegti';

  @override
  String get userSettingsUpdateInstallAction => 'Įdiegti naujinimą';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Atsisiunčiamas naujinimas ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Nepavyko patikrinti arba atsisiųsti naujinimo.';

  @override
  String get personaSelectTitle => 'Pasirinkite personą';

  @override
  String get personaSettingsHeader => 'Personų nustatymai';

  @override
  String get personaManageAction => 'Tvarkyti';

  @override
  String get personaSearchPlaceholder => 'Ieškoti personų, žymų, įvardžių...';

  @override
  String get personaModeManual => 'Rankinis';

  @override
  String get personaModeLast => 'Paskiausiai naudota';

  @override
  String get personaModeManualDescription =>
      'Visada siunčiama kaip pasirinkta persona, kol nepakeista.';

  @override
  String get personaModeLastDescription =>
      'Automatiškai persijungia į personą, naudotą paskutiniame pranešime.';

  @override
  String get personaRecentHeader => 'PASTAROSIOS PERSONOS';

  @override
  String personaAllHeader(int count) {
    return 'VISOS PERSONOS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'PAIEŠKOS REZULTATAI ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Šakninė paskyra (Numatytoji)';

  @override
  String get personaEmptyState =>
      'Dar nėra sukonfigūruotų personų. Sukurkite skiltyje „Tvarkyti personas“.';

  @override
  String get personaEmptySearch => 'Atitinkančių personų nerasta.';

  @override
  String get personaEditTitle => 'Redaguoti personą';

  @override
  String get personaCreateTitle => 'Sukurti personą';

  @override
  String get personaDisplayNameLabel => 'Rodomasis vardas';

  @override
  String get personaPronounsLabel => 'Įvardžiai';

  @override
  String get personaPronounsHint => 'pvz., jie/jų';

  @override
  String get personaAliasesLabel => 'Slapyvardžiai';

  @override
  String get personaAliasLabel => 'Slapyvardis';

  @override
  String get personaAliasesHelp =>
      'Kiti vardai, pagal kuriuos galima rasti šią personą';

  @override
  String personaAddAlias(int count, int max) {
    return 'Pridėti slapyvardį ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Pašalinti slapyvardį';

  @override
  String get personaBioHint => 'Papasakokite kitiems apie šią personą...';

  @override
  String get personaUpdatedToast => 'Persona atnaujinta';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Nepavyko atnaujinti personos: $error';
  }

  @override
  String get personaSectionTitle => 'Personos';

  @override
  String get personaDisplayNameHint => 'Personos vardas';

  @override
  String personaSendingAsTag(String name) {
    return 'Siunčiama kaip $name (Atskirta pagal žymą)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Siunčiama kaip $name (Užfiksuota)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Siunčiama kaip $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Skelbiama kaip $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Siunčiama kaip @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Neišsiųsta: jūsų personos dar neįkeltos.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Neišsiųsta: jūsų personos dar neįkeltos. Siųsti kaip @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Vis tiek siųsti';

  @override
  String get personaMainAccount => 'Pagrindinė paskyra';

  @override
  String get personaEditPersona => 'Redaguoti personą';

  @override
  String get userSettingsNavPersonas => 'Personos';

  @override
  String get personaSettingsDescription =>
      'Konfigūruokite aktyvios personos režimą, pasirinktinę rodomą žymą ir tvarkykite atskiras personas.';

  @override
  String get personaDisplayTagSection => 'Rodoma žyma';

  @override
  String get personaDisplayTagDescription =>
      'Rodoma žyma pasirodys šalia visų personų pavadinimų pranešimuose. Jei rodoma žyma nenustatyta, bus rodoma jūsų paskyros profilio nuotrauka.';

  @override
  String get personaDisplayTagLabel => 'Rodomos žymos tekstas';

  @override
  String get personaDisplayTagHint => 'pvz., SYS';

  @override
  String get personaDisplayTagIconLabel => 'Rodomos žymos piktograma';

  @override
  String get personaUploadTagIcon => 'Įkelti piktogramą';

  @override
  String get personaChangeTagIcon => 'Keisti piktogramą';

  @override
  String get personaRemoveTagIcon => 'Pašalinti piktogramą';

  @override
  String get personaChatPreviewTitle => 'Pokalbio peržiūra';

  @override
  String get personaChatPreviewSampleMessage =>
      'Sveiki! Tai peržiūra, kaip atrodo pranešimai su jūsų rodoma žyma ir aktyvia persona.';

  @override
  String get personaListTitle => 'Sukonfigūruotos personos';

  @override
  String get personaAddButton => 'Pridėti personą';

  @override
  String get personaActiveBadge => 'Aktyvus';

  @override
  String get personaMakeActive => 'Nustatyti kaip aktyvią';

  @override
  String get personaDeleteTitle => 'Ištrinti personą';

  @override
  String personaDeleteMessage(String name) {
    return 'Ar tikrai norite ištrinti „$name“? Ištrintas personas vėliau galėsite atkurti skyriuje „Ištrintos personos“ (Nustatymai › Personos).';
  }

  @override
  String get personaDeleteConfirm => 'Ištrinti';

  @override
  String get personaDeletedToast => 'Persona ištrinta';

  @override
  String get personaCreatedToast => 'Persona sukurta';

  @override
  String personaCreateFailedToast(String error) {
    return 'Nepavyko sukurti personos: $error';
  }

  @override
  String get personaChangeAvatar => 'Keisti avatarą';

  @override
  String get personaRemoveAvatar => 'Pašalinti avatarą';

  @override
  String get personaUploadAvatar => 'Įkelti avatarą';

  @override
  String get personaTagsLabel => 'Personos žymos';

  @override
  String get personaAutoTagDisabledLabel => 'Neatpažinti šios personos žymų';

  @override
  String get personaAutoTagDisabledDescription =>
      'Įvedus vieną iš šių žymų, persona nebus perjungta. Žyma išsiunčiama taip, kaip parašyta.';

  @override
  String get personaTagPrefixLabel => 'Priešdėlis';

  @override
  String get personaTagSuffixLabel => 'Priesaga';

  @override
  String get personaVisibilityLabel => 'Matomumas';

  @override
  String get personaVisibilityUnlisted => 'Neįtrauktas į sąrašą';

  @override
  String get personaVisibilityPublic => 'Viešas';

  @override
  String get personaVisibilityPrivate => 'Privatus';

  @override
  String get personaNameRequired => 'Įveskite personos rodomą vardą';

  @override
  String get personaNameTooLong =>
      'Personos rodomas vardas negali viršyti 100 simbolių';

  @override
  String get personaTagPrefixTooLong =>
      'Personos žymos priešdėlis negali viršyti 32 simbolių';

  @override
  String get personaTagSuffixTooLong =>
      'Personos žymos galūnė negali viršyti 32 simbolių';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Žymą „$tag“ jau naudoja „$name“.';
  }

  @override
  String get chatInsertTimestamp => 'Įterpti laiko žymą';

  @override
  String get chatAttachmentSendVoiceMessage => 'Siųsti balso žinutę';

  @override
  String get timestampPickerTitle => 'Įterpti laiko žymą';

  @override
  String get timestampPickerInsert => 'Įterpti';

  @override
  String get timestampCopied => 'Laiko žyma nukopijuota';

  @override
  String get timestampPickerTimeLabel => 'Laikas';

  @override
  String get timestampPickerDateLabel => 'DATA';

  @override
  String get timestampPickerTimeSectionLabel => 'LAIKAS';

  @override
  String get timestampPickerTimezoneLabel => 'LAIKO JUOSTA';

  @override
  String get timestampPickerFormatPreviewLabel => 'FORMATO PERŽIŪRA';

  @override
  String get timestampPickerNlpPlaceholder =>
      'pvz., rytoj 15:00, po 2 valandų, dabar';

  @override
  String get timestampPickerSearchTimezones => 'Ieškoti laiko juostų...';

  @override
  String get userProfileTimezoneSettingLabel => 'Laiko juosta';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Naudojama vietiniam laikui rodyti jūsų profilyje.';

  @override
  String get userProfileTimezoneNone => 'Nėra';

  @override
  String get chatReactAs => 'Reaguoti kaip...';

  @override
  String get emojiCopy => 'Kopijuoti jaustuką';

  @override
  String get emojiCopyLink => 'Kopijuoti nuorodą';

  @override
  String get emojiMarkFrequentlyUsed => 'Pažymėti kaip dažnai naudojamą';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Pašalinti žymą „dažnai naudojamas“';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Pažymėti kaip dažnai naudojamą šios personos';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Pašalinti žymą „dažnai naudojamas šios personos“';

  @override
  String get personaSignatureEmojisLabel => 'Parašo jaustukai';

  @override
  String get personaSignatureEmojisDescription =>
      'Reagavimas su parašo jaustuku visada reaguos kaip šis profilis, nepriklausomai nuo aktyvaus profilio.';

  @override
  String get personaAddSignatureEmoji => 'Pridėti jaustuką';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Šis jaustukas jau pridėtas kaip parašo jaustukas';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Parašo jaustuką jau naudoja profilis „$name“';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Pašalinti parašo jaustuką';

  @override
  String get signalBarLabel => 'Signalų juosta';

  @override
  String get signalBarShow => 'Rodyti signalų juostą';

  @override
  String get signalBarHide => 'Slėpti signalų juostą';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Niekas neįjungė šio signalo';

  @override
  String get signalBarReset => 'Atstatyti signalą visiems';

  @override
  String signalBarTurnOff(String name) {
    return 'Išjungti $name';
  }

  @override
  String get signalBarDmTurnOn => 'Įjungti signalų juostą';

  @override
  String get signalBarDmTurnOff => 'Išjungti signalų juostą';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Numatytajam egzemplioriui naudokite $domain arba įveskite tikslų kito egzemplioriaus URL.';
  }

  @override
  String get instanceResetToDefault => 'Atstatyti numatytąjį egzempliorių';

  @override
  String get personaScopeTitle => 'Persona taikoma';

  @override
  String get personaScopeGlobal => 'Visur';

  @override
  String get personaScopeGlobalDescription => 'Viena persona visiems kanalams.';

  @override
  String get personaScopeChannel => 'Kiekviename kanale';

  @override
  String get personaScopeChannelDescription =>
      'Kiekvienas kanalas išlaiko savo personą. Nauji kanalai prasideda kaip jūsų paskyra.';

  @override
  String get personaActiveForChannel => 'Aktyvi persona šiam kanalui';

  @override
  String get personaPickerChannelOnly => 'Tik šiam kanalui';

  @override
  String get personaProfilePrivate => 'Šios personos profilis yra privatus.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Vaizdo failas yra per didelis. Pasirinkite failą, mažesnį nei $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Ieškoti KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Nepavyko atsisiųsti atnaujinimo';

  @override
  String get appUpdateInstallFailed => 'Nepavyko įdiegti atnaujinimo';

  @override
  String get personaChangeMessageFailed => 'Nepavyko pakeisti žinutės personos';

  @override
  String get personaActiveCleared => 'Aktyvi persona išvalyta';

  @override
  String get klipyPoweredBy => 'Teikia KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Pasikartojanti žymų pora „$pattern“ šioje personoje';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Pridėti žymų porą ($count/5)';
  }

  @override
  String get personaTagExampleText => 'tekstas';

  @override
  String get personaPreviewNameFallback => 'Naudotojas';

  @override
  String get crashReportingConsentSubtitle =>
      '„Tyne“ netikėtai užsidarė. Dalindamasis anoniminiais strigčių ir klaidų duomenimis padedi mums greičiau ištaisyti problemas.';

  @override
  String get crashReportingSectionDescription =>
      'Padėk taisyti „Tyne“ klaidas dalindamasis strigčių ir našumo duomenimis. Pagal numatytuosius nustatymus išjungta.';

  @override
  String get crashReportingDescription =>
      'Ataskaitos siunčiamos į pačios „Tyne“ klaidų sekimo sistemą, net jei prisijungta prie kito serverio. Jose nėra serverių pavadinimų, ID ar žinučių turinio.';

  @override
  String get instanceStatusSignalLink =>
      'Prisijunk prie mūsų „Signal“ pokalbio ir sužinok naujienas';

  @override
  String get instanceOutageBody => 'Bandoma prisijungti iš naujo…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return 'Serveryje $domain vyksta priežiūros darbai. „Tyne“ prisijungs iš naujo savaime, kai tik serveris vėl veiks.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Nepavyko įvykdyti /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Jos scenarijuje yra problema.';

  @override
  String guildCommandOneLine(String name) {
    return 'Tai, ką įvedate po /$name, turi tilpti vienoje eilutėje.';
  }

  @override
  String get permissionCreateCommands => 'Kurti komandas';

  @override
  String get permissionManageCommands => 'Tvarkyti komandas';

  @override
  String get permissionUseExternalCommands => 'Naudoti išorines komandas';

  @override
  String get permissionCreateCommandsDescription =>
      'Kurti šios bendruomenės komandas ir redaguoti ar ištrinti savo.';

  @override
  String get permissionManageCommandsDescription =>
      'Redaguoti ar ištrinti bet kurio nario komandas šioje bendruomenėje.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Naudoti kitų bendruomenių komandas.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Naudoti kitų bendruomenių komandas šiame kanale.';

  @override
  String get guildSettingsCategoryMessageTools => 'Žinučių įrankiai';

  @override
  String get guildSettingsCommands => 'Komandos';

  @override
  String get guildCommandsLoadFailed => 'Nepavyko įkelti komandų.';

  @override
  String get guildCommandsSubtitle =>
      'Žinutės, kurias nariai gali paskelbti įvesdami /name.';

  @override
  String get guildCommandsSlots => 'Komandų vietos';

  @override
  String get guildCommandsNew => 'Nauja komanda';

  @override
  String get guildCommandsSearch => 'Ieškoti komandų';

  @override
  String get guildCommandsEmptyTitle => 'Komandų nėra';

  @override
  String get guildCommandsEmptyBody => 'Ši bendruomenė dar neturi komandų.';

  @override
  String get guildCommandsSaved => 'Komandos išsaugotos';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Nepavyko išsaugoti /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Redaguoti /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Ištrinti /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'To negalima atšaukti. Ja sukurtos žinutės vis tiek rodo, kuri komanda jas sukūrė.';

  @override
  String get guildCommandDelete => 'Ištrinti';

  @override
  String get guildCommandDeleteCommand => 'Ištrinti komandą';

  @override
  String get guildCommandSectionCommand => 'Komanda';

  @override
  String get guildCommandName => 'Pavadinimas';

  @override
  String get guildCommandNameInvalid =>
      'Naudokite mažąsias raides, skaičius, - ir _, ne daugiau kaip 32 simbolius.';

  @override
  String get guildCommandNameTaken =>
      'Kita komanda arba integruota komanda jau turi šį pavadinimą.';

  @override
  String get guildCommandDescription => 'Aprašymas';

  @override
  String get guildCommandSectionInput => 'Įvestis';

  @override
  String get guildCommandInputNone => 'Nėra';

  @override
  String get guildCommandInputOptional => 'Neprivaloma';

  @override
  String get guildCommandInputRequired => 'Būtina';

  @override
  String get guildCommandHint => 'Užuomina';

  @override
  String get guildCommandMessage => 'Žinutė';

  @override
  String get guildCommandInsert => 'Įterpti:';

  @override
  String get guildCommandInsertPerson => 'Ją naudojantis asmuo';

  @override
  String get guildCommandInsertInput => 'Ką jie įveda';

  @override
  String get guildCommandPreview => 'Peržiūra';

  @override
  String get guildCommandSampleInput => 'Pavyzdinė įvestis';

  @override
  String guildCommandMadeWith(String name) {
    return 'Sukurta su /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Išvalykite žinutės laukelį, kad galėtumėte naudoti /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Nieko nebūtų paskelbta, todėl komandos nepavyktų įvykdyti.';

  @override
  String get guildCommandUseScriptEditor => 'Naudoti scenarijų redaktorių';

  @override
  String get guildCommandUseBasicEditor => 'Naudoti paprastą redaktorių';

  @override
  String get guildCommandScript => 'Scenarijus';

  @override
  String get guildCommandRunAgain => 'Vykdyti dar kartą';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Žymos $name nėra.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Filtro $name nėra.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name niekada neužsidaro.';
  }

  @override
  String get guildCommandIssueTooLong => 'Scenarijus per ilgas.';

  @override
  String get guildCommandIssueTooLarge => 'Scenarijus sukuria per daug teksto.';

  @override
  String get guildCommandIssueTooSlow =>
      'Scenarijaus vykdymas užtruko per ilgai.';

  @override
  String get guildCommandIssueInvalid => 'Šios dalies nepavyksta perskaityti.';

  @override
  String get guildCommandIssueFailed => 'Ši dalis sustojo dėl klaidos.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Eilutė $line, stulpelis $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Scenarijų žinynas';

  @override
  String get guildCommandReferencePerson =>
      'Ją naudojantis asmuo kaip paminėjimas';

  @override
  String get guildCommandReferencePersonName => 'Ją naudojančio asmens vardas';

  @override
  String get guildCommandReferenceTarget =>
      'Pirmas paminėtas asmuo, jei toks yra';

  @override
  String get guildCommandReferenceTargetName => 'To asmens vardas';

  @override
  String get guildCommandReferenceChannel => 'Kanalas kaip paminėjimas';

  @override
  String get guildCommandReferenceCommunity => 'Šios bendruomenės pavadinimas';

  @override
  String get guildCommandExampleRandom =>
      'Atsitiktinai pasirinkti vieną parinktį';

  @override
  String get guildCommandExampleDepends =>
      'Keisti žinutę pagal tai, kas įvesta';

  @override
  String get guildCommandExampleOneWord => 'Atsitiktinai pasirinkti vieną žodį';

  @override
  String get guildCommandExampleWordForNumber =>
      'Pasirinkti žodį pagal skaičių';

  @override
  String get guildCommandExampleOrdinal => 'Rašyti skaičių kaip 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Išsamus scenarijų vadovas';

  @override
  String get guildCommandCounters => 'Skaitikliai';

  @override
  String get guildCommandCounterAdd => 'Pridėti skaitiklį';

  @override
  String get guildCommandCounterSeparately => 'Skaičiuoti atskirai kiekvienam:';

  @override
  String get guildCommandCounterPersonMentioned => 'Paminėtas asmuo';

  @override
  String get guildCommandCounterChannel => 'Kanalas';

  @override
  String get guildCommandCounterPersonas => 'Skaičiuoti personas atskirai';

  @override
  String get guildCommandCounterRemove => 'Pašalinti skaitiklį';

  @override
  String get guildCommandCounterReset => 'Nustatyti skaičius iš naujo';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Nustatyti $name skaičius iš naujo? To atšaukti negalima.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Naudok mažąsias raides, skaičius ir _, pradėk raide ir nerink vardo, kurį jau naudoja scenarijai.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Scenarijuje naudok kaip $variable. Kiekvienas paleidimas pirmiausia prideda vienetą, todėl pirmas nuskaito 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Pranešti apie kiekvieną žinutę';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Išjungus, aktyvus pokalbis praneša vieną kartą, o paskui tyliai atsinaujina, kol jį perskaitysite arba atmesite.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personos ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Ieškoti $name personų';
  }

  @override
  String get personaGallerySearchOwn => 'Ieškoti jūsų personų';

  @override
  String get personaGallerySortBy => 'Rūšiuoti pagal';

  @override
  String get personaGallerySortName => 'Vardas (A–Ž)';

  @override
  String get personaGallerySortMostUsed => 'Dažniausiai naudojamos';

  @override
  String get personaGallerySortRecentlyUsed => 'Neseniai naudotos';

  @override
  String get personaGalleryViewGallery => 'Galerija';

  @override
  String get personaGalleryViewList => 'Sąrašas';

  @override
  String get personaGalleryViewAvatars => 'Avatarai';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų',
      many: '$count personos',
      few: '$count personos',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown iš $total personų';
  }

  @override
  String get personaGalleryNoMatch => 'Paieškos neatitinka nė viena persona.';

  @override
  String get personaGalleryLoadFailed => 'Nepavyko įkelti personų.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count viešų personų',
      many: '$count viešos personos',
      few: '$count viešas personas',
      one: '$count viešą personą',
    );
    return 'Kiti mato $_temp0.';
  }

  @override
  String get personaGalleryShowHidden =>
      'Rodyti neįtrauktas į sąrašą ir privačias';

  @override
  String get personaGalleryManage => 'Tvarkyti personas';

  @override
  String get personaGalleryNonePublic =>
      'Nė viena jūsų persona dar nėra vieša. Kiti mato personą čia, kai nustatote jos matomumą į „Viešas“.';

  @override
  String get personaGalleryNoBio => 'Aprašymo dar nėra.';

  @override
  String personaGalleryCreated(String date) {
    return 'Sukurta $date';
  }

  @override
  String get personaBulkSelect => 'Pasirinkti';

  @override
  String get personaBulkSelectAll => 'Pasirinkti visas';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Pasirinkta: $count';
  }

  @override
  String get personaFilterAll => 'Visos';

  @override
  String get personaBulkMakePublic => 'Padaryti viešas';

  @override
  String get personaBulkMakeUnlisted => 'Pašalinti iš sąrašo';

  @override
  String get personaBulkMakePrivate => 'Padaryti privačias';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų viešomis',
      many: '$count personos viešomis',
      few: '$count personas viešomis',
      one: '$count personą vieša',
    );
    return 'Padaryti $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų privačiomis',
      many: '$count personos privačiomis',
      few: '$count personas privačiomis',
      one: '$count personą privačia',
    );
    return 'Padaryti $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų',
      many: '$count personos',
      few: '$count personas',
      one: '$count personą',
    );
    return 'Ištrinti $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Kiti jas matys jūsų personų sąraše ir galės atidaryti jų profilius. Bet kada galite tai pakeisti atgal.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Jų profiliai bus paslėpti nuo kitų. Jų vardai ir avatarai ir toliau bus rodomi prie jų žinučių ir reakcijų.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Ištrintas personas vėliau galėsite atkurti skyriuje „Ištrintos personos“ (Nustatymai › Personos).';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų dabar viešos',
      many: '$count personos dabar viešos',
      few: '$count personos dabar viešos',
      one: '$count persona dabar vieša',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų dabar neįtrauktos į sąrašą',
      many: '$count personos dabar neįtrauktos į sąrašą',
      few: '$count personos dabar neįtrauktos į sąrašą',
      one: '$count persona dabar neįtraukta į sąrašą',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų dabar privačios',
      many: '$count personos dabar privačios',
      few: '$count personos dabar privačios',
      one: '$count persona dabar privati',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ištrinta $count personų',
      many: 'Ištrinta $count personos',
      few: 'Ištrintos $count personos',
      one: 'Ištrinta $count persona',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Nepavyko pakeisti personų. Bandykite dar kartą.';

  @override
  String get personaFilterEmpty => 'Čia personų nėra.';

  @override
  String get personaGalleryChooseFeatured => 'Pasirinkite rodomas personas';

  @override
  String get personaUndo => 'Anuliuoti';

  @override
  String get personaReactionsTitle => 'Jūsų reakcijos';

  @override
  String get personaReactionsEveryoneElse => 'VISI KITI';

  @override
  String get personaReactionsCurrent => 'DABARTINIS';

  @override
  String get personaReactionsAccount => 'Paskyra';

  @override
  String get personaReactionsSomeoneElse => 'Reaguoti kaip kažkas kitas...';

  @override
  String get personaReactionsDone => 'Atlikta';

  @override
  String get personaSettingsReactionsHeader => 'Reakcijos';

  @override
  String get personaSettingsMultiReactions =>
      'Reaguoti kaip kelios personos vienu metu';

  @override
  String get personaDuplicateButton => 'Dubliuoti personą';

  @override
  String personaCopyOf(String name) {
    return 'Personos $name kopija';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pokalbių',
      many: '$count pokalbio',
      few: '$count pokalbiai',
      one: '$count pokalbis',
    );
    return 'Tavo signalai visur · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pokalbių',
      many: '$count pokalbio',
      few: '$count pokalbiai',
      one: '$count pokalbis',
    );
    return 'Nustatyti visur ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Nustatyti $label visur';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Išjungti visus';

  @override
  String get signalsEverywhereRestore => 'Atkurti…';

  @override
  String get signalsEverywhereNone =>
      'Nė vienas tavo signalas niekur neįjungtas.';

  @override
  String get signalsRestoreTitle => 'Atkurti tavo signalus?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Grąžina tai, kas buvo įjungta prieš nustatant $label visur ($time). Tai, kas ten įjungta dabar, bus išjungta.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Grąžina tai, kas buvo įjungta prieš išjungiant visus signalus ($time). Tai, kas ten įjungta dabar, bus išjungta.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Grąžina tai, kas buvo įjungta prieš paskutinį tavo atkūrimą ($time). Tai, kas ten įjungta dabar, bus išjungta.';
  }

  @override
  String get signalsRestoreNow => 'Dabar';

  @override
  String get signalsRestoreAfter => 'Po';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Praleista, nes ten nebegali rašyti: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Atkurti';

  @override
  String get signalsRestoreUnavailable =>
      'Nepavyko įkelti, ką pakeistų „Atkurti“. Bandyk dar kartą.';

  @override
  String get signalsRestoreNothing => 'Nėra ką atkurti.';

  @override
  String get signalsProfileMenu => 'Signalai';

  @override
  String get signalsEverywhereTurnOffChat => 'Išjungti signalus';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Grąžina tai, kas buvo įjungta prieš paskutinį tavo pakeitimą visur ($time). Tai, kas ten įjungta dabar, bus išjungta.';
  }

  @override
  String get personaCopyBadge => 'Nauja persona';

  @override
  String get deletedPersonasTitle => 'Ištrintos personos';

  @override
  String get deletedPersonasDescription =>
      'Ištrintos personos vis dar rodomos prie savo senų žinučių, bet niekas negali jų pasirinkti ir jos neįskaičiuojamos į jūsų limitą. Atkūrus vieną, grįžta ta pati persona su savo istorija.';

  @override
  String get deletedPersonasShow => 'Rodyti ištrintas personas';

  @override
  String get deletedPersonasLoadFailed => 'Nepavyko įkelti ištrintų personų.';

  @override
  String get deletedPersonasEmpty => 'Ištrintų personų nėra.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Ištrinta $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Naudota $count kartų',
      many: 'Naudota $count karto',
      few: 'Naudota $count kartus',
      one: 'Naudota $count kartą',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Atkurti';

  @override
  String personaRestored(String name) {
    return '$name vėl čia.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Grąžinta be $items: juos dabar turi kita persona.';
  }

  @override
  String get personaRestoreFailed => 'Nepavyko atkurti personos.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Atkurti $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Lipdukai išlaiko savo dydį, iki 2048 pikselių kiekvienoje kraštinėje, ir turi būti ne didesni nei $maxSize. Didesni statiniai vaizdai automatiškai sumažinami ir suspaudžiami. Animuoti lipdukai ir SVG jau turi atitikti nurodytą dydį.';
  }

  @override
  String get importedUserTag => 'Importuota';

  @override
  String get importedUserTooltip =>
      'Vietos rezervavimo paskyra žmogui, kurio nėra Tyne: šios žinutės importuotos iš Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name nėra Tyne: šis pokalbis importuotas iš Discord, ir naujos žinutės jo nepasieks.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Rikiavimas ir grupavimas';

  @override
  String get guildEmojiSortName => 'Vardas (A–Ž)';

  @override
  String get guildEmojiSortRecent => 'Neseniai pridėti';

  @override
  String get guildEmojiGroupSplit => 'Neanimuoti ir animuoti atskirai';

  @override
  String get guildEmojiGroupTogether => 'Visi viename sąraše';

  @override
  String guildEmojiAllSection(int count) {
    return 'Jaustukai ($count)';
  }

  @override
  String get forwardAs => 'Persiųsti kaip';

  @override
  String forwardAsName(String name) {
    return 'Persiųsti kaip $name';
  }

  @override
  String get personaGroupNew => 'Nauja grupė';

  @override
  String get personaGroupNameLabel => 'Grupės pavadinimas';

  @override
  String get personaGroupCreate => 'Sukurti grupę';

  @override
  String get personaGroupRename => 'Pervadinti grupę';

  @override
  String get personaGroupDelete => 'Ištrinti grupę';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Ištrinti grupę „$name“? Joje esančios personos išliks.';
  }

  @override
  String get personaGroupNone => 'Ne grupėje';

  @override
  String get personaGroups => 'Grupės';

  @override
  String get personaGroupAddTo => 'Pridėti į grupę';

  @override
  String get personaGroupNewEllipsis => 'Nauja grupė…';

  @override
  String get personaGroupSelectMembers => 'Pasirinkti joje esančias personas';

  @override
  String get personaGroupsDone => 'Atlikta';

  @override
  String personaGroupOptions(String name) {
    return '$name parinktys';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Pašalinti iš „$name“';
  }

  @override
  String get personaGroupFailed =>
      'Nepavyko pakeisti grupių. Bandykite dar kartą.';

  @override
  String get personaMentionableByLabel => 'Kas gali paminėti';

  @override
  String get personaMentionableByEveryone => 'Visi';

  @override
  String get personaMentionableBySelf => 'Tik jūs';

  @override
  String get personaMentionableByNobody => 'Niekas';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Bet kas gali rasti šią personą rašant @ arba ieškant.';

  @override
  String get personaMentionableBySelfDescription =>
      'Ją randa tik jūsų paskyra, rašant @ arba ieškant.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Neįtraukta į @ pasiūlymus ir paieškos filtrus, net jūsų. Ji vis tiek gali kalbėti, o jos profilis priklauso nuo matomumo.';

  @override
  String get personaMentionableByFollows =>
      'Pagal matomumą, kol nepasirinksite.';

  @override
  String get personaMentionableByFollowVisibility => 'Pagal matomumą';

  @override
  String get personaBulkMentions => 'Paminėjimai';

  @override
  String get personaBulkMentionsEveryone => 'Leisti paminėti visiems';

  @override
  String get personaBulkMentionsSelf => 'Leisti paminėti tik jums';

  @override
  String get personaBulkMentionsNobody => 'Neleisti paminėti niekam';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų dabar gali paminėti visi',
      many: '$count personos dabar gali paminėti visi',
      few: '$count personas dabar gali paminėti visi',
      one: '$count personą dabar gali paminėti visi',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų dabar galite paminėti tik jūs',
      many: '$count personos dabar galite paminėti tik jūs',
      few: '$count personas dabar galite paminėti tik jūs',
      one: '$count personą dabar galite paminėti tik jūs',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų dabar niekas negali paminėti',
      many: '$count personos dabar niekas negali paminėti',
      few: '$count personų dabar niekas negali paminėti',
      one: '$count personos dabar niekas negali paminėti',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personų paminėjimai dabar priklauso nuo matomumo',
      many: '$count personos paminėjimai dabar priklauso nuo matomumo',
      few: '$count personų paminėjimai dabar priklauso nuo matomumo',
      one: '$count personos paminėjimai dabar priklauso nuo matomumo',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Niekas negauna šios personos paminėjimų pasiūlymuose';

  @override
  String get bookmarkRemoveConfirmDescription => 'Pašalinti šią žymę?';

  @override
  String get chatAudioViewCover => 'Rodyti viršelį';

  @override
  String get mediaViewerShowControls => 'Rodyti valdiklius';

  @override
  String get mediaViewerHideControls => 'Slėpti valdiklius';

  @override
  String get personaBlockButton => 'Blokuoti';

  @override
  String get personaUnblockButton => 'Atblokuoti';

  @override
  String get personaBlockConfirmTitle => 'Blokuoti personą';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Blokuoti $personaName? Jos žinutės bus suskleistos, kaip užblokuoto naudotojo. Kitų $ownerName personų tai nepalies.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Atblokuoti personą';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Atblokuoti $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Nepavyko užblokuoti personos. Bandyk dar kartą.';

  @override
  String get personaUnblockFailed =>
      'Nepavyko atblokuoti personos. Bandyk dar kartą.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'Pridėti tarpą po jaustuko';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Išjunkite, kad jaustukus galėtumėte dėti vieną šalia kito, pavyzdžiui, paveikslėliams iš kelių jaustukų.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'tarpas po jaustuko';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Tyne programėlės privatumo politika';

  @override
  String get gatewayOfflineToastTyne =>
      'Esate neprisijungę prie interneto. Tyne vėl prisijungs, kai ryšys atsiras.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+ turinys iPhone ir iPad įrenginiuose išjungtas. Norėdami čia peržiūrėti 18+ pažymėtas bendruomenes ir kanalus, atidarykite Tyne žiniatinklyje arba kompiuteryje, nustatymuose eikite į „Privatumas“ ir įjunkite „Leisti 18+ turinį iPhone ir iPad įrenginiuose“.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Norėdami čia pasirinkti „Rodyti“, atidarykite Tyne žiniatinklyje arba kompiuteryje, nustatymuose eikite į „Privatumas“ ir įjunkite „Leisti 18+ turinį iPhone ir iPad įrenginiuose“.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Panašu, kad naudojate $processor. Papildomas „Tyne“ apdorojimas gali sukelti garso pulsavimą arba iškraipymus. Tiesioginė įvestis perduoda jūsų garsą nepakeistą.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Pristatymas fone apribotas. Leiskite „Tyne“ veikti fone, kad pranešimai ateitų laiku';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Ataskaitose yra gedimų žurnalai, klaidos, našumo duomenys, tinklo užklausų trukmės ir ekranai bei bakstelėjimai, po kurių kilo problema. Jie susiejami su atsitiktiniu šio įdiegimo ID. Ataskaitose niekada nebūna žinučių turinio, ir jos siunčiamos tik į paties Tyne klaidų sekimo sistemą. Tai galite bet kada išjungti.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Šis egzempliorius per senas šiai programėlei. Paprašykite $domain administratoriaus jį atnaujinti.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain naudoja naujesnę serverio versiją, nei palaiko ši programėlė. Atnaujinkite programėlę ir bandykite dar kartą.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain nenaudoja saugaus ryšio (https). Tyne per http jungiasi tik prie instancijų jūsų vietiniame tinkle.';
  }

  @override
  String get assistantNeedsLoginTyne =>
      'Pirmiausia atidarykite Tyne ir prisijunkite.';

  @override
  String get assistantNotFoundTyne => 'Tyne to nerado.';

  @override
  String get assistantFailedTyne => 'Tyne negalėjo to atlikti.';

  @override
  String get assistantOkOpenedTyne => 'Atidaromas Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      '„Tyne“ paprašo jūsų PIN kodo, kai programėlė fone išbūna jūsų pasirinktą laiką. Programėlės užraktas taikomas visoms šio įrenginio paskyroms.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Atidarant „Tyne“, PIN kodo nebus prašoma.';

  @override
  String get appLockUnlockTitleTyne => 'Atrakinti „Tyne“';

  @override
  String get appLockBiometricReasonTyne => 'Atrakinti „Tyne“';

  @override
  String get appLockRowDescriptionTyne =>
      'Reikalauti PIN kodo atidarant „Tyne“';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Įjungta. Užrakinama vos išėjus iš „Tyne“.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Reikalauti PIN kodo arba $method atidarant „Tyne“';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Prie šios scenos per šį ryšį kol kas prisijungti negalima. Paleiskite „Tyne“ iš naujo ir bandykite dar kartą.';

  @override
  String messageA11yAccount(String name) {
    return 'Paskyra: $name';
  }

  @override
  String get personaRemoveTagPair => 'Pašalinti žymų porą';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne kiekvieną mėgstamą elementą įrašo kaip failą šiame telefone ir atnaujina kopijas, kai pridedate ar pašalinate mėgstamiausius. Jei mėgstamo elemento originalus failas nebepasiekiamas, galite jį atkurti iš šios kopijos.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne kiekvieną mėgstamą elementą įrašo kaip failą jūsų pasirinktame aplanke ir atnaujina aplanką, kai pridedate ar pašalinate mėgstamiausius. Jei mėgstamo elemento originalus failas nebepasiekiamas, galite jį atkurti iš šios kopijos.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Šis archyvas sukurtas naujesne „Tyne“ versija. Atnaujinkite programą ir bandykite dar kartą.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Šio failo nepavyksta perskaityti. Pasirinkite „Tyne“ mėgstamiausių archyvą (.zip) arba nuorodų sąrašą (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      '„Tyne“ nepavyko įrašyti kopijų šiame telefone. Bandykite dar kartą.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      '„Tyne“ neranda aplanko. Vėl prijunkite diską arba pasirinkite kitą aplanką.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      '„Tyne“ neleidžiama rašyti į šį aplanką. Pasirinkite kitą aplanką arba pakeiskite jo leidimus.';

  @override
  String get backupCodesGenerateNew => 'Generuoti naujus kodus';

  @override
  String get backupCodesGenerateNewDescription =>
      'Gaukite naują atsarginių kodų rinkinį paskyrai atkurti. Senieji kodai nustos veikti.';

  @override
  String get backupCodesRegenerateTitle =>
      'Sugeneruoti atsarginius kodus iš naujo';

  @override
  String get backupCodesRegenerateDescription =>
      'Tai panaikins esamus atsarginius kodus ir sugeneruos naujus.';

  @override
  String get discardChangesTitle => 'Atmesti neišsaugotus pakeitimus?';

  @override
  String get discardChangesDescription =>
      'Jūsų pakeitimai neišsaugoti. Atmetus jų nebebus galima susigrąžinti.';

  @override
  String get discardChangesKeepEditing => 'Toliau redaguoti';

  @override
  String get discardChangesConfirm => 'Atmesti pakeitimus';

  @override
  String personaDraftRestored(String time) {
    return 'Neišsaugoti pakeitimai atkurti ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Neišsaugoti pakeitimai atkurti ($time), be naujų paveikslėlių.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Būkite prisijungę prie kelių paskyrų vienu metu, Tyne ir kituose egzemplioriuose, su paskyrų juosta, paskyrų perjungikliu ir vienu bendru gautų pranešimų sąrašu.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne vėl jungiasi. Bandykite dar kartą, kai ryšys atsiras.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Ryšys trumpam nutrūko. Tyne vėl jus prijungia.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne laiku neatsakė į prisijungimo užklausą.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne nepavyko pasiekti balso serverio.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanalas gali būti pilnas arba jam reikia naujesnės Tyne versijos.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne šiuo metu labai užimta, todėl failo $filename paruošti nepavyko. Po akimirkos bandykite dar kartą.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Failo $filename išsiųsti nepavyko. Tyne iš nuotraukų ir vaizdo įrašų pašalina paslėptus duomenis, pvz., vietą, o šiam failui to padaryti nepavyko. Pabandykite išsaugoti naują kopiją PNG arba JPEG formatu.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Failo $filename išsiųsti nepavyko. Tyne iš nuotraukų ir vaizdo įrašų pašalina paslėptus duomenis, pvz., vietą, o šiam failui to padaryti nepavyko. Pabandykite jį konvertuoti į kitą formatą.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Nenaudojamus jaustukus ir avatarus laikyti';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Apima ir bendruomenių piktogramas.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 metus';

  @override
  String get voiceMinimizeOwnPicture => 'Sumažinti mano vaizdą';

  @override
  String get voiceShowOwnPicture => 'Rodyti mano vaizdą';
}
