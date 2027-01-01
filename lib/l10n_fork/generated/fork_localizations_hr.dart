// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class ForkLocalizationsHr extends ForkLocalizations {
  ForkLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Promijeni personu';

  @override
  String get chatAttachmentPanelVoice => 'Glasovno';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Gumb brzog prebacivanja';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Zamijenite gumb glasovne poruke u polju za unos brzim prebacivanjem za lakšu navigaciju';

  @override
  String get userSettingsCheckForUpdates => 'Provjeri ažuriranja';

  @override
  String get userSettingsCheckingForUpdates => 'Provjera ažuriranja…';

  @override
  String get userSettingsAppUpToDate => 'Tyne je ažuran';

  @override
  String get userSettingsUpdateAvailableTitle => 'Dostupno ažuriranje';

  @override
  String get userSettingsUpdateDownloadAction => 'Preuzmi i instaliraj';

  @override
  String get userSettingsUpdateInstallAction => 'Instaliraj ažuriranje';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Preuzimanje ažuriranja ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Provjera ili preuzimanje ažuriranja nije uspjelo.';

  @override
  String get personaSelectTitle => 'Odaberite personu';

  @override
  String get personaSettingsHeader => 'Postavke persona';

  @override
  String get personaManageAction => 'Upravljaj';

  @override
  String get personaSearchPlaceholder =>
      'Pretraži persone, oznake, zamjenice...';

  @override
  String get personaModeManual => 'Ručno';

  @override
  String get personaModeLast => 'Zadnje korišteno';

  @override
  String get personaModeManualDescription =>
      'Uvijek šalje kao odabrana persona dok se ne promijeni.';

  @override
  String get personaModeLastDescription =>
      'Automatski se prebacuje na personu korištenu u vašoj posljednjoj poruci.';

  @override
  String get personaRecentHeader => 'NEDAVNE PERSONE';

  @override
  String personaAllHeader(int count) {
    return 'SVE PERSONE ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'REZULTATI PRETRAŽIVANJA ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Glavni račun (Zadano)';

  @override
  String get personaEmptyState =>
      'Još nema konfiguriranih persona. Stvorite jednu u „Upravljanje personama”.';

  @override
  String get personaEmptySearch => 'Nisu pronađene odgovarajuće persone.';

  @override
  String get personaEditTitle => 'Uredi personu';

  @override
  String get personaCreateTitle => 'Stvori personu';

  @override
  String get personaDisplayNameLabel => 'Ime za prikaz';

  @override
  String get personaPronounsLabel => 'Zamjenice';

  @override
  String get personaPronounsHint => 'npr. oni/njih';

  @override
  String get personaAliasesLabel => 'Aliasi';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp =>
      'Druga imena po kojima ćete pronaći ovu personu';

  @override
  String personaAddAlias(int count, int max) {
    return 'Dodaj alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Ukloni alias';

  @override
  String get personaBioHint => 'Recite drugima nešto o ovoj personi...';

  @override
  String get personaUpdatedToast => 'Persona je ažurirana';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Ažuriranje persone nije uspjelo: $error';
  }

  @override
  String get personaSectionTitle => 'Persone';

  @override
  String get personaDisplayNameHint => 'Ime persone';

  @override
  String personaSendingAsTag(String name) {
    return 'Šalje se kao $name (Upareno po oznaci)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Šalje se kao $name (Zaključano)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Šalje se kao $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Objavljuje se kao $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Šalje se kao @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Nije poslano: vaše persone još se nisu učitale.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Nije poslano: vaše persone još se nisu učitale. Poslati kao @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Svejedno pošalji';

  @override
  String get personaMainAccount => 'Glavni račun';

  @override
  String get personaEditPersona => 'Uredi personu';

  @override
  String get userSettingsNavPersonas => 'Persone';

  @override
  String get personaSettingsDescription =>
      'Konfigurirajte način aktivne persone, prilagođenu oznaku prikaza i upravljajte pojedinačnim personama.';

  @override
  String get personaDisplayTagSection => 'Oznaka prikaza';

  @override
  String get personaDisplayTagDescription =>
      'Oznaka prikaza pojavit će se pored svih imena persona u porukama. Ako oznaka prikaza nije postavljena, prikazat će se slika vašeg računa.';

  @override
  String get personaDisplayTagLabel => 'Tekst oznake prikaza';

  @override
  String get personaDisplayTagHint => 'npr. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ikona oznake prikaza';

  @override
  String get personaUploadTagIcon => 'Učitaj ikonu';

  @override
  String get personaChangeTagIcon => 'Promijeni ikonu';

  @override
  String get personaRemoveTagIcon => 'Ukloni ikonu';

  @override
  String get personaChatPreviewTitle => 'Pretpregled razgovora';

  @override
  String get personaChatPreviewSampleMessage =>
      'Pozdrav! Ovo je pretpregled kako poruke izgledaju s vašom oznakom prikaza i aktivnom personom.';

  @override
  String get personaListTitle => 'Konfigurirane persone';

  @override
  String get personaAddButton => 'Dodaj personu';

  @override
  String get personaActiveBadge => 'Aktivno';

  @override
  String get personaMakeActive => 'Postavi kao aktivno';

  @override
  String get personaDeleteTitle => 'Izbriši personu';

  @override
  String personaDeleteMessage(String name) {
    return 'Jeste li sigurni da želite izbrisati „$name”? Izbrisane persone možete kasnije vratiti u odjeljku Izbrisane persone (Postavke › Persone).';
  }

  @override
  String get personaDeleteConfirm => 'Izbriši';

  @override
  String get personaDeletedToast => 'Persona je izbrisana';

  @override
  String get personaCreatedToast => 'Persona je stvorena';

  @override
  String personaCreateFailedToast(String error) {
    return 'Stvaranje persone nije uspjelo: $error';
  }

  @override
  String get personaChangeAvatar => 'Promijeni avatar';

  @override
  String get personaRemoveAvatar => 'Ukloni avatar';

  @override
  String get personaUploadAvatar => 'Učitaj avatar';

  @override
  String get personaTagsLabel => 'Oznake persone';

  @override
  String get personaAutoTagDisabledLabel => 'Ne prepoznaj oznake ove persone';

  @override
  String get personaAutoTagDisabledDescription =>
      'Upisivanje jedne od ovih oznaka neće prebaciti na ovu personu. Oznaka se šalje onako kako je napisana.';

  @override
  String get personaTagPrefixLabel => 'Prefiks';

  @override
  String get personaTagSuffixLabel => 'Sufiks';

  @override
  String get personaVisibilityLabel => 'Vidljivost';

  @override
  String get personaVisibilityUnlisted => 'Nenavedeno';

  @override
  String get personaVisibilityPublic => 'Javno';

  @override
  String get personaVisibilityPrivate => 'Privatno';

  @override
  String get personaNameRequired => 'Unesite prikazano ime persone';

  @override
  String get personaNameTooLong =>
      'Prikazano ime persone mora imati najviše 100 znakova';

  @override
  String get personaTagPrefixTooLong =>
      'Prefiks oznake persone mora imati najviše 32 znaka';

  @override
  String get personaTagSuffixTooLong =>
      'Sufiks oznake persone mora imati najviše 32 znaka';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Oznaku \'$tag\' već koristi \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Umetni vremensku oznaku';

  @override
  String get chatAttachmentSendVoiceMessage => 'Pošalji glasovnu poruku';

  @override
  String get timestampPickerTitle => 'Umetni vremensku oznaku';

  @override
  String get timestampPickerInsert => 'Umetni';

  @override
  String get timestampCopied => 'Vremenska oznaka kopirana';

  @override
  String get timestampPickerTimeLabel => 'Vrijeme';

  @override
  String get timestampPickerDateLabel => 'DATUM';

  @override
  String get timestampPickerTimeSectionLabel => 'VRIJEME';

  @override
  String get timestampPickerTimezoneLabel => 'VREMENSKA ZONA';

  @override
  String get timestampPickerFormatPreviewLabel => 'PREGLED OBLIKA';

  @override
  String get timestampPickerNlpPlaceholder =>
      'npr. sutra u 15:00, za 2 sata, sada';

  @override
  String get timestampPickerSearchTimezones => 'Pretraži vremenske zone...';

  @override
  String get userProfileTimezoneSettingLabel => 'Vremenska zona';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Koristi se za prikaz vašeg lokalnog vremena na profilu.';

  @override
  String get userProfileTimezoneNone => 'Nijedno';

  @override
  String get chatReactAs => 'Reagiraj kao...';

  @override
  String get emojiCopy => 'Kopiraj emoji';

  @override
  String get emojiCopyLink => 'Kopiraj poveznicu';

  @override
  String get emojiMarkFrequentlyUsed => 'Označi kao često korišteno';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Ukloni oznaku „često korišteno”';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Označi kao često korišteno za ovu personu';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Ukloni oznaku „često korišteno” za ovu personu';

  @override
  String get personaSignatureEmojisLabel => 'Prepoznatljivi emojiji';

  @override
  String get personaSignatureEmojisDescription =>
      'Reagiranje s prepoznatljivim emojijem uvijek će reagirati kao ova persona, bez obzira na aktivnu personu.';

  @override
  String get personaAddSignatureEmoji => 'Dodaj emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Ovaj emoji je već dodan kao prepoznatljivi emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Prepoznatljivi emoji već koristi persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Ukloni prepoznatljivi emoji';

  @override
  String get signalBarLabel => 'Traka signala';

  @override
  String get signalBarShow => 'Prikaži traku signala';

  @override
  String get signalBarHide => 'Sakrij traku signala';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nitko nema uključen ovaj signal';

  @override
  String get signalBarReset => 'Poništi signal za sve';

  @override
  String signalBarTurnOff(String name) {
    return 'Isključi $name';
  }

  @override
  String get signalBarDmTurnOn => 'Uključi traku signala';

  @override
  String get signalBarDmTurnOff => 'Isključi traku signala';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Upotrijebite $domain za zadanu instancu ili točan URL druge instance.';
  }

  @override
  String get instanceResetToDefault => 'Vrati na zadanu instancu';

  @override
  String get personaScopeTitle => 'Persona vrijedi za';

  @override
  String get personaScopeGlobal => 'Svugdje';

  @override
  String get personaScopeGlobalDescription => 'Jedna persona za sve kanale.';

  @override
  String get personaScopeChannel => 'U svakom kanalu';

  @override
  String get personaScopeChannelDescription =>
      'Svaki kanal zadržava svoju personu. Novi kanali počinju kao vaš račun.';

  @override
  String get personaActiveForChannel => 'Aktivna persona za ovaj kanal';

  @override
  String get personaPickerChannelOnly => 'Samo za ovaj kanal';

  @override
  String get personaProfilePrivate => 'Profil ove persone je privatan.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Datoteka slike je prevelika. Odaberite datoteku manju od $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Pretraži KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Preuzimanje ažuriranja nije uspjelo';

  @override
  String get appUpdateInstallFailed => 'Instaliranje ažuriranja nije uspjelo';

  @override
  String get personaChangeMessageFailed =>
      'Promjena persone poruke nije uspjela';

  @override
  String get personaActiveCleared => 'Aktivna persona uklonjena';

  @override
  String get klipyPoweredBy => 'Pokreće KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Dvostruki par oznaka \'$pattern\' na ovoj personi';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Dodaj par oznaka ($count/5)';
  }

  @override
  String get personaTagExampleText => 'tekst';

  @override
  String get personaPreviewNameFallback => 'Korisnik';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne se neočekivano zatvorio. Dijeljenje anonimnih podataka o rušenjima i pogreškama pomaže nam brže ispraviti probleme.';

  @override
  String get crashReportingSectionDescription =>
      'Pomozite ispraviti pogreške u aplikaciji Tyne dijeljenjem podataka o rušenjima i performansama. Prema zadanim postavkama isključeno je.';

  @override
  String get crashReportingDescription =>
      'Izvješća se šalju u vlastiti sustav za praćenje pogrešaka aplikacije Tyne, čak i kada ste prijavljeni na drugu instancu. Ne sadrže nazive instanci, ID-ove ni sadržaj poruka.';

  @override
  String get instanceStatusSignalLink =>
      'Pridružite se našem Signal chatu za novosti';

  @override
  String get instanceOutageBody => 'Pokušaj ponovnog povezivanja…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain je na održavanju. Tyne će se sam ponovno povezati čim se vrati.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Nije moguće pokrenuti /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Njezina skripta ima problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'Ono što upišete nakon /$name mora stati u jedan redak.';
  }

  @override
  String get permissionCreateCommands => 'Stvaranje naredbi';

  @override
  String get permissionManageCommands => 'Upravljanje naredbama';

  @override
  String get permissionUseExternalCommands => 'Koristi vanjske naredbe';

  @override
  String get permissionCreateCommandsDescription =>
      'Stvarajte naredbe za ovu zajednicu te uređujte ili brišite vlastite.';

  @override
  String get permissionManageCommandsDescription =>
      'Uređujte ili brišite naredbe bilo koga u ovoj zajednici.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Upotrebljavaj naredbe iz drugih zajednica.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Upotrebljavaj naredbe iz drugih zajednica u ovom kanalu.';

  @override
  String get guildSettingsCategoryMessageTools => 'Alati za poruke';

  @override
  String get guildSettingsCommands => 'Naredbe';

  @override
  String get guildCommandsLoadFailed => 'Nije moguće učitati naredbe.';

  @override
  String get guildCommandsSubtitle =>
      'Poruke koje članovi mogu objaviti upisivanjem /name.';

  @override
  String get guildCommandsSlots => 'Mjesta za naredbe';

  @override
  String get guildCommandsNew => 'Nova naredba';

  @override
  String get guildCommandsSearch => 'Pretraži naredbe';

  @override
  String get guildCommandsEmptyTitle => 'Nema naredbi';

  @override
  String get guildCommandsEmptyBody => 'Ova zajednica još nema naredbi.';

  @override
  String get guildCommandsSaved => 'Naredbe su spremljene';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Nije moguće spremiti /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Uredi /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Izbrisati /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Ovo se ne može poništiti. Poruke napravljene njome i dalje pokazuju koja ih je naredba napravila.';

  @override
  String get guildCommandDelete => 'Izbriši';

  @override
  String get guildCommandDeleteCommand => 'Izbriši naredbu';

  @override
  String get guildCommandSectionCommand => 'Naredba';

  @override
  String get guildCommandName => 'Naziv';

  @override
  String get guildCommandNameInvalid =>
      'Koristite mala slova, brojeve, - i _, najviše 32 znaka.';

  @override
  String get guildCommandNameTaken =>
      'Druga naredba ili ugrađena naredba već ima ovaj naziv.';

  @override
  String get guildCommandDescription => 'Opis';

  @override
  String get guildCommandSectionInput => 'Unos';

  @override
  String get guildCommandInputNone => 'Ništa';

  @override
  String get guildCommandInputOptional => 'Neobavezno';

  @override
  String get guildCommandInputRequired => 'Obavezno';

  @override
  String get guildCommandHint => 'Savjet';

  @override
  String get guildCommandMessage => 'Poruka';

  @override
  String get guildCommandInsert => 'Umetni:';

  @override
  String get guildCommandInsertPerson => 'Osoba koja je koristi';

  @override
  String get guildCommandInsertInput => 'Ono što upišu';

  @override
  String get guildCommandPreview => 'Pretpregled';

  @override
  String get guildCommandSampleInput => 'Primjer unosa';

  @override
  String guildCommandMadeWith(String name) {
    return 'Napravljeno s /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Ispraznite okvir poruke da biste upotrijebili /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Ovo ne bi ništa objavilo, pa naredba ne bi uspjela.';

  @override
  String get guildCommandUseScriptEditor => 'Upotrijebi uređivač skripti';

  @override
  String get guildCommandUseBasicEditor => 'Upotrijebi osnovni uređivač';

  @override
  String get guildCommandScript => 'Skripta';

  @override
  String get guildCommandRunAgain => 'Pokreni ponovno';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Ne postoji oznaka pod nazivom $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Ne postoji filtar pod nazivom $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name se nikada ne zatvara.';
  }

  @override
  String get guildCommandIssueTooLong => 'Skripta je preduga.';

  @override
  String get guildCommandIssueTooLarge => 'Skripta stvara previše teksta.';

  @override
  String get guildCommandIssueTooSlow =>
      'Izvođenje skripte trajalo je predugo.';

  @override
  String get guildCommandIssueInvalid => 'Ovaj se dio ne može pročitati.';

  @override
  String get guildCommandIssueFailed => 'Ovaj se dio zaustavio zbog pogreške.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Redak $line, stupac $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Priručnik za skripte';

  @override
  String get guildCommandReferencePerson =>
      'Osoba koja je koristi, kao spominjanje';

  @override
  String get guildCommandReferencePersonName => 'Ime osobe koja je koristi';

  @override
  String get guildCommandReferenceTarget => 'Prva spomenuta osoba, ako je ima';

  @override
  String get guildCommandReferenceTargetName => 'Ime te osobe';

  @override
  String get guildCommandReferenceChannel => 'Kanal, kao spominjanje';

  @override
  String get guildCommandReferenceCommunity => 'Naziv ove zajednice';

  @override
  String get guildCommandExampleRandom => 'Odaberi nasumično jednu opciju';

  @override
  String get guildCommandExampleDepends =>
      'Promijeni poruku ovisno o tome što je upisano';

  @override
  String get guildCommandExampleOneWord => 'Odaberi nasumično jednu riječ';

  @override
  String get guildCommandExampleWordForNumber => 'Odaberi riječ prema broju';

  @override
  String get guildCommandExampleOrdinal => 'Zapiši broj kao 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Potpuni priručnik za skripte';

  @override
  String get guildCommandCounters => 'Brojači';

  @override
  String get guildCommandCounterAdd => 'Dodaj brojač';

  @override
  String get guildCommandCounterSeparately => 'Broji zasebno za svaku:';

  @override
  String get guildCommandCounterPersonMentioned => 'Spomenuta osoba';

  @override
  String get guildCommandCounterChannel => 'Kanal';

  @override
  String get guildCommandCounterPersonas => 'Broji persone zasebno';

  @override
  String get guildCommandCounterRemove => 'Ukloni brojač';

  @override
  String get guildCommandCounterReset => 'Poništi brojeve';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Poništiti brojeve za $name? Ovo se ne može poništiti.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Koristi mala slova, brojke i _, počni slovom i ne koristi naziv koji skripte već koriste.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Koristi ga u skripti kao $variable. Svako pokretanje najprije dodaje jedan, pa prvo čita 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Obavijest za svaku poruku';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Kad je isključeno, živahan razgovor obavijestit će vas samo jednom, a zatim se tiho ažurira dok ga ne pročitate ili odbacite.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persone ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Pretraži persone korisnika $name';
  }

  @override
  String get personaGallerySearchOwn => 'Pretraži svoje persone';

  @override
  String get personaGallerySortBy => 'Poredaj po';

  @override
  String get personaGallerySortName => 'Ime (A–Ž)';

  @override
  String get personaGallerySortMostUsed => 'Najkorištenije';

  @override
  String get personaGallerySortRecentlyUsed => 'Nedavno korištene';

  @override
  String get personaGalleryViewGallery => 'Galerija';

  @override
  String get personaGalleryViewList => 'Popis';

  @override
  String get personaGalleryViewAvatars => 'Avatari';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      few: '$count persone',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown od $total persona';
  }

  @override
  String get personaGalleryNoMatch =>
      'Nijedna persona ne odgovara vašem pretraživanju.';

  @override
  String get personaGalleryLoadFailed => 'Persone se nisu mogle učitati.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count javnih persona',
      few: '$count javne persone',
      one: '$count javnu personu',
    );
    return 'Drugi vide $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Prikaži nenavedene i privatne';

  @override
  String get personaGalleryManage => 'Upravljanje personama';

  @override
  String get personaGalleryNonePublic =>
      'Nijedna od vaših persona još nije javna. Drugi vide personu ovdje kada joj postavite vidljivost na „Javno”.';

  @override
  String get personaGalleryNoBio => 'Još nema opisa.';

  @override
  String personaGalleryCreated(String date) {
    return 'Stvorena $date';
  }

  @override
  String get personaBulkSelect => 'Odaberi';

  @override
  String get personaBulkSelectAll => 'Odaberi sve';

  @override
  String personaBulkSelectedCount(int count) {
    return 'Odabrano: $count';
  }

  @override
  String get personaFilterAll => 'Sve';

  @override
  String get personaBulkMakePublic => 'Postavi kao javne';

  @override
  String get personaBulkMakeUnlisted => 'Postavi kao nenavedene';

  @override
  String get personaBulkMakePrivate => 'Postavi kao privatne';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kao javne',
      few: '$count persone kao javne',
      one: '$count personu kao javnu',
    );
    return 'Postaviti $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kao privatne',
      few: '$count persone kao privatne',
      one: '$count personu kao privatnu',
    );
    return 'Postaviti $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      few: '$count persone',
      one: '$count personu',
    );
    return 'Izbrisati $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Drugi će ih vidjeti na vašem popisu persona i moći će otvoriti njihove profile. To možete vratiti u bilo kojem trenutku.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Njihovi profili bit će skriveni od drugih. Njihova imena i avatari i dalje će se prikazivati uz njihove poruke i reakcije.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Izbrisane persone možete kasnije vratiti u odjeljku Izbrisane persone (Postavke › Persone).';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona sada je javno',
      few: '$count persone sada su javne',
      one: '$count persona sada je javna',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona sada je nenavedeno',
      few: '$count persone sada su nenavedene',
      one: '$count persona sada je nenavedena',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona sada je privatno',
      few: '$count persone sada su privatne',
      one: '$count persona sada je privatna',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona izbrisano',
      few: '$count persone izbrisane',
      one: '$count persona izbrisana',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Persone se nisu mogle promijeniti. Pokušajte ponovno.';

  @override
  String get personaFilterEmpty => 'Ovdje nema persona.';

  @override
  String get personaGalleryChooseFeatured => 'Odaberite persone za isticanje';

  @override
  String get personaUndo => 'Poništi';

  @override
  String get personaReactionsTitle => 'Vaše reakcije';

  @override
  String get personaReactionsEveryoneElse => 'SVI OSTALI';

  @override
  String get personaReactionsCurrent => 'TRENUTNO';

  @override
  String get personaReactionsAccount => 'Račun';

  @override
  String get personaReactionsSomeoneElse => 'Reagiraj kao netko drugi...';

  @override
  String get personaReactionsDone => 'Gotovo';

  @override
  String get personaSettingsReactionsHeader => 'Reakcije';

  @override
  String get personaSettingsMultiReactions =>
      'Reagiraj kao više persona odjednom';

  @override
  String get personaDuplicateButton => 'Dupliciraj personu';

  @override
  String personaCopyOf(String name) {
    return 'Kopija persone $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count razgovora',
      few: '$count razgovora',
      one: '$count razgovor',
    );
    return 'Tvoji signali svugdje · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count razgovora',
      few: '$count razgovora',
      one: '$count razgovor',
    );
    return 'Postavi svugdje ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Postavi $label svugdje';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Isključi sve';

  @override
  String get signalsEverywhereRestore => 'Vrati…';

  @override
  String get signalsEverywhereNone =>
      'Nijedan tvoj signal nije nigdje uključen.';

  @override
  String get signalsRestoreTitle => 'Vratiti tvoje signale?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Vraća ono što je bilo uključeno prije postavljanja signala $label svugdje ($time). Ono što je ondje sada uključeno, isključit će se.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Vraća ono što je bilo uključeno prije isključivanja svih signala ($time). Ono što je ondje sada uključeno, isključit će se.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Vraća ono što je bilo uključeno prije tvog posljednjeg vraćanja ($time). Ono što je ondje sada uključeno, isključit će se.';
  }

  @override
  String get signalsRestoreNow => 'Sada';

  @override
  String get signalsRestoreAfter => 'Poslije';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Izostavljeno jer ondje više ne možeš pisati: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Vrati';

  @override
  String get signalsRestoreUnavailable =>
      'Nije moguće učitati što bi „Vrati“ promijenilo. Pokušaj ponovno.';

  @override
  String get signalsRestoreNothing => 'Nema ničega za vraćanje.';

  @override
  String get signalsProfileMenu => 'Signali';

  @override
  String get signalsEverywhereTurnOffChat => 'Isključi signale';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Vraća ono što je bilo uključeno prije tvoje posljednje promjene svugdje ($time). Ono što je ondje sada uključeno, isključit će se.';
  }

  @override
  String get personaCopyBadge => 'Nova persona';

  @override
  String get deletedPersonasTitle => 'Izbrisane persone';

  @override
  String get deletedPersonasDescription =>
      'Izbrisane persone i dalje se prikazuju na svojim starim porukama, ali nitko ih ne može odabrati i ne ulaze u vaše ograničenje. Vraćanjem se vraća ista persona, s cijelom svojom poviješću.';

  @override
  String get deletedPersonasShow => 'Prikaži izbrisane persone';

  @override
  String get deletedPersonasLoadFailed =>
      'Izbrisane persone nije bilo moguće učitati.';

  @override
  String get deletedPersonasEmpty => 'Nema izbrisanih persona.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Izbrisana $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Korišteno $count puta',
      few: 'Korišteno $count puta',
      one: 'Korišteno $count put',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Vrati';

  @override
  String personaRestored(String name) {
    return '$name je ponovno tu.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Vraćena bez $items: sada ih ima druga persona.';
  }

  @override
  String get personaRestoreFailed => 'Personu nije bilo moguće vratiti.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Vrati $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Naljepnice zadržavaju vlastitu veličinu, do 2048 piksela po stranici, i moraju biti manje od $maxSize. Veće statične slike automatski se smanjuju i komprimiraju. Animirane naljepnice i SVG-ovi već moraju biti unutar ograničenja.';
  }

  @override
  String get importedUserTag => 'Uvezeno';

  @override
  String get importedUserTooltip =>
      'Zamjenski račun za nekoga tko nije na Tyneu: ove su poruke uvezene s Discorda.';

  @override
  String importedDmBarrier(String name) {
    return '$name nije na Tyneu: ovaj je razgovor uvezen s Discorda i nove poruke do te osobe neće stići.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Razvrstavanje i grupiranje';

  @override
  String get guildEmojiSortName => 'Ime (A–Ž)';

  @override
  String get guildEmojiSortRecent => 'Nedavno dodani';

  @override
  String get guildEmojiGroupSplit => 'Neanimirani i animirani odvojeno';

  @override
  String get guildEmojiGroupTogether => 'Svi na jednom popisu';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojiji ($count)';
  }

  @override
  String get forwardAs => 'Proslijedi kao';

  @override
  String forwardAsName(String name) {
    return 'Proslijedi kao $name';
  }

  @override
  String get personaGroupNew => 'Nova grupa';

  @override
  String get personaGroupNameLabel => 'Naziv grupe';

  @override
  String get personaGroupCreate => 'Stvori grupu';

  @override
  String get personaGroupRename => 'Preimenuj grupu';

  @override
  String get personaGroupDelete => 'Izbriši grupu';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Izbrisati grupu „$name”? Persone u njoj ostaju.';
  }

  @override
  String get personaGroupNone => 'Izvan grupa';

  @override
  String get personaGroups => 'Grupe';

  @override
  String get personaGroupAddTo => 'Dodaj u grupu';

  @override
  String get personaGroupNewEllipsis => 'Nova grupa…';

  @override
  String get personaGroupSelectMembers => 'Odaberi persone u njoj';

  @override
  String get personaGroupsDone => 'Gotovo';

  @override
  String personaGroupOptions(String name) {
    return 'Mogućnosti za $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Ukloni iz „$name”';
  }

  @override
  String get personaGroupFailed =>
      'Grupe se nisu mogle promijeniti. Pokušajte ponovno.';

  @override
  String get personaMentionableByLabel => 'Tko može spominjati';

  @override
  String get personaMentionableByEveryone => 'Svi';

  @override
  String get personaMentionableBySelf => 'Samo vi';

  @override
  String get personaMentionableByNobody => 'Nitko';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Svatko može pronaći ovu personu pri upisivanju @ ili pretraživanju.';

  @override
  String get personaMentionableBySelfDescription =>
      'Pronalazi je samo vaš račun pri upisivanju @ ili pretraživanju.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Izostavljena iz prijedloga za @ i filtara pretraživanja, i vaših. I dalje može pisati, a njezin profil prati Vidljivost.';

  @override
  String get personaMentionableByFollows =>
      'Prati Vidljivost dok ne odaberete.';

  @override
  String get personaMentionableByFollowVisibility => 'Prati Vidljivost';

  @override
  String get personaBulkMentions => 'Spominjanja';

  @override
  String get personaBulkMentionsEveryone => 'Dopusti spominjanje svima';

  @override
  String get personaBulkMentionsSelf => 'Dopusti spominjanje samo vama';

  @override
  String get personaBulkMentionsNobody => 'Ne dopusti spominjanje nikome';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona sada mogu spominjati svi',
      few: '$count persone sada mogu spominjati svi',
      one: '$count personu sada mogu spominjati svi',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona sada možete spominjati samo vi',
      few: '$count persone sada možete spominjati samo vi',
      one: '$count personu sada možete spominjati samo vi',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona sada ne može spominjati nitko',
      few: '$count persone sada ne može spominjati nitko',
      one: '$count personu sada ne može spominjati nitko',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spominjanja $count persona sada prate Vidljivost',
      few: 'Spominjanja $count persone sada prate Vidljivost',
      one: 'Spominjanja $count persone sada prate Vidljivost',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Nitko ne dobiva ovu personu u prijedlozima za spominjanje';

  @override
  String get bookmarkRemoveConfirmDescription => 'Ukloniti ovu oznaku?';

  @override
  String get chatAudioViewCover => 'Prikaži omot';

  @override
  String get mediaViewerShowControls => 'Prikaži kontrole';

  @override
  String get mediaViewerHideControls => 'Sakrij kontrole';

  @override
  String get personaBlockButton => 'Blokiraj';

  @override
  String get personaUnblockButton => 'Deblokiraj';

  @override
  String get personaBlockConfirmTitle => 'Blokiraj personu';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Blokirati $personaName? Njezine poruke bit će sažete, kao poruke blokiranog korisnika. Ostale persone korisnika $ownerName neće biti pogođene.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Odblokiraj personu';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Odblokirati $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Personu nije bilo moguće blokirati. Pokušaj ponovno.';

  @override
  String get personaUnblockFailed =>
      'Personu nije bilo moguće odblokirati. Pokušaj ponovno.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Dodaj razmak nakon emotikona';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Isključite kako biste emotikone stavljali jedan uz drugi, za slike sastavljene od više emotikona.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'razmak nakon emotikona';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Pravila privatnosti aplikacije Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Niste povezani s internetom. Tyne će se ponovno povezati kada se vratite na mrežu.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Sadržaj 18+ isključen je na iPhoneu i iPadu. Da biste ovdje gledali zajednice i kanale označene kao 18+, otvorite Tyne na webu ili na računalu, idite na „Privatnost“ u postavkama i uključite „Dopusti sadržaj 18+ na iPhoneu i iPadu“.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Da biste ovdje odabrali „Prikaži“, otvorite Tyne na webu ili na računalu, idite na „Privatnost“ u postavkama i uključite „Dopusti sadržaj 18+ na iPhoneu i iPadu“.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Čini se da koristite $processor. Dodatna obrada aplikacije Tyne povrh toga može uzrokovati pumpanje ili izobličenje zvuka. Izravan unos propušta vaš zvuk netaknut.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Isporuka u pozadini je ograničena. Dopustite Tyneu da radi u pozadini kako bi obavijesti stizale na vrijeme';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Izvješća sadrže zapise o rušenju, pogreške, podatke o performansama, trajanje mrežnih zahtjeva te zaslone i dodire koji su doveli do problema, povezane s nasumičnim ID-om ove instalacije. Nikada ne sadrže sadržaj poruka i šalju se samo Tyneovu vlastitom sustavu za praćenje pogrešaka. Ovo možete isključiti u bilo kojem trenutku.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Ova je instanca zastarjela za ovu aplikaciju. Zamolite onoga tko vodi $domain da je ažurira.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain koristi noviju verziju poslužitelja nego što je ova aplikacija podržava. Ažurirajte aplikaciju pa pokušajte ponovno.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain ne koristi sigurnu vezu (https). Tyne se putem http povezuje samo s instancama u vašoj lokalnoj mreži.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Prvo otvorite Tyne i prijavite se.';

  @override
  String get assistantNotFoundTyne => 'Tyne to nije mogao pronaći.';

  @override
  String get assistantFailedTyne => 'Tyne to nije mogao dovršiti.';

  @override
  String get assistantOkOpenedTyne => 'Otvaram Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne traži vaš PIN nakon što je u pozadini proveo vrijeme koje ste odabrali. Zaključavanje aplikacije vrijedi za sve račune na ovom uređaju.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne će se otvarati bez traženja PIN-a.';

  @override
  String get appLockUnlockTitleTyne => 'Otključaj Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Otključaj Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Traži PIN za otvaranje Tynea';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Uključeno. Zaključava se čim napustite Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Traži PIN ili $method za otvaranje Tynea';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Ovoj se pozornici putem ove veze još ne možete pridružiti. Ponovno pokrenite Tyne i pokušajte opet.';

  @override
  String messageA11yAccount(String name) {
    return 'Račun: $name';
  }

  @override
  String get personaRemoveTagPair => 'Ukloni par oznaka';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne sprema svaki favorit kao datoteku na ovaj telefon i ažurira kopije kad dodajete ili uklanjate favorite. Ako izvorna datoteka favorita više nije dostupna, možete je vratiti iz ove kopije.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne sprema svaki favorit kao datoteku u mapu koju odaberete i ažurira mapu kad dodajete ili uklanjate favorite. Ako izvorna datoteka favorita više nije dostupna, možete je vratiti iz ove kopije.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Ovu je arhivu izradila novija verzija aplikacije Tyne. Ažurirajte aplikaciju i pokušajte ponovno.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Tu datoteku nije moguće pročitati. Odaberite arhivu favorita aplikacije Tyne (.zip) ili popis poveznica (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne nije mogao spremiti kopije na ovaj telefon. Pokušajte ponovno.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne ne može pronaći mapu. Ponovno spojite pogon ili odaberite drugu mapu.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne nema dopuštenje pisati u ovu mapu. Odaberite drugu mapu ili promijenite njezina dopuštenja.';

  @override
  String get backupCodesGenerateNew => 'Generiraj nove kodove';

  @override
  String get backupCodesGenerateNewDescription =>
      'Dobijte novi skup rezervnih kodova za oporavak računa. Stari kodovi prestat će raditi.';

  @override
  String get backupCodesRegenerateTitle => 'Ponovno generiraj rezervne kodove';

  @override
  String get backupCodesRegenerateDescription =>
      'Ovo će poništiti vaše postojeće rezervne kodove i generirati nove.';

  @override
  String get discardChangesTitle => 'Odbaciti nespremljene promjene?';

  @override
  String get discardChangesDescription =>
      'Vaše promjene nisu spremljene. Nakon odbacivanja više ih nije moguće vratiti.';

  @override
  String get discardChangesKeepEditing => 'Nastavi uređivati';

  @override
  String get discardChangesConfirm => 'Odbaci promjene';

  @override
  String personaDraftRestored(String time) {
    return 'Nespremljene promjene su vraćene ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Nespremljene promjene su vraćene ($time), bez novih slika.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Ostanite prijavljeni na više računa odjednom, na Tyneu i na drugim instancama, uz traku računa, izmjenjivač računa i jednu zajedničku pristiglu poštu za sve.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne se ponovno povezuje. Pokušajte ponovno kada se vratite na mrežu.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Veza se nakratko prekinula. Tyne vas vraća natrag.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne nije na vrijeme odgovorio na zahtjev za pridruživanje.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne se nije uspio povezati s glasovnim poslužiteljem.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanal je možda pun ili zahtijeva noviju verziju aplikacije Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne je zauzet i nije uspio pripremiti datoteku $filename. Pokušajte ponovno za koji trenutak.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Datoteku $filename nije moguće poslati. Tyne iz fotografija i videozapisa uklanja skrivene podatke, kao što je lokacija, a za ovu datoteku to nije uspjelo. Pokušajte spremiti novu kopiju kao PNG ili JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Datoteku $filename nije moguće poslati. Tyne iz fotografija i videozapisa uklanja skrivene podatke, kao što je lokacija, a za ovu datoteku to nije uspjelo. Pokušajte je pretvoriti u drugi format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Zadrži nekorištene emotikone i avatare';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Uključuje i ikone zajednica.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 godina';

  @override
  String get voiceMinimizeOwnPicture => 'Minimiziraj moju sliku';

  @override
  String get voiceShowOwnPicture => 'Prikaži moju sliku';
}
