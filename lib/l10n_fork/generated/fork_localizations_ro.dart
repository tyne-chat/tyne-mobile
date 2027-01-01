// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class ForkLocalizationsRo extends ForkLocalizations {
  ForkLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Schimbă persona';

  @override
  String get chatAttachmentPanelVoice => 'Vocal';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Buton comutator rapid';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Înlocuiește butonul de mesaj vocal din bara de text cu un comutator rapid pentru navigare facilă';

  @override
  String get userSettingsCheckForUpdates => 'Caută actualizări';

  @override
  String get userSettingsCheckingForUpdates => 'Se caută actualizări…';

  @override
  String get userSettingsAppUpToDate => 'Tyne este la zi';

  @override
  String get userSettingsUpdateAvailableTitle => 'Actualizare disponibilă';

  @override
  String get userSettingsUpdateDownloadAction => 'Descarcă și instalează';

  @override
  String get userSettingsUpdateInstallAction => 'Instalează actualizarea';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Se descarcă actualizarea ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Nu s-a putut verifica sau descărca actualizarea.';

  @override
  String get personaSelectTitle => 'Selectează persona';

  @override
  String get personaSettingsHeader => 'Setări personas';

  @override
  String get personaManageAction => 'Gestionează';

  @override
  String get personaSearchPlaceholder => 'Caută personas, etichete, pronume...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Utilizată recent';

  @override
  String get personaModeManualDescription =>
      'Trimite întotdeauna ca persona selectată până când este schimbată.';

  @override
  String get personaModeLastDescription =>
      'Comută automat la persona utilizată în ultimul tău mesaj.';

  @override
  String get personaRecentHeader => 'PERSONAS RECENTE';

  @override
  String personaAllHeader(int count) {
    return 'TOATE PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'REZULTATELE CĂUTĂRII ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Contul principal (Implicit)';

  @override
  String get personaEmptyState =>
      'Nicio persona configurată încă. Creează una din Gestionează personas.';

  @override
  String get personaEmptySearch => 'Nu s-au găsit personas potrivite.';

  @override
  String get personaEditTitle => 'Editează persona';

  @override
  String get personaCreateTitle => 'Creează persona';

  @override
  String get personaDisplayNameLabel => 'Nume afișat';

  @override
  String get personaPronounsLabel => 'Pronume';

  @override
  String get personaPronounsHint => 'de ex. ea/el';

  @override
  String get personaAliasesLabel => 'Aliasuri';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp =>
      'Alte nume după care să găsești această persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Adaugă alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Elimină aliasul';

  @override
  String get personaBioHint => 'Spune-le celorlalți despre această persona...';

  @override
  String get personaUpdatedToast => 'Persona actualizată';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Nu s-a putut actualiza persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Numele personei';

  @override
  String personaSendingAsTag(String name) {
    return 'Se trimite ca $name (Potrivire după etichetă)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Se trimite ca $name (Fixată)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Se trimite ca $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Se postează ca $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Se trimite ca @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Netrimis: personas tale nu s-au încărcat încă.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Netrimis: personas tale nu s-au încărcat încă. Îl trimiți ca @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Trimite oricum';

  @override
  String get personaMainAccount => 'Contul principal';

  @override
  String get personaEditPersona => 'Editează persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configurează modul activ de persona, eticheta de afișare personalizată și gestionează personas individuale.';

  @override
  String get personaDisplayTagSection => 'Etichetă de afișare';

  @override
  String get personaDisplayTagDescription =>
      'Eticheta de afișare va apărea lângă numele tuturor personas din mesaje. Dacă nu setezi nicio etichetă, se va afișa poza de profil a contului tău.';

  @override
  String get personaDisplayTagLabel => 'Textul etichetei de afișare';

  @override
  String get personaDisplayTagHint => 'de ex. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Pictograma etichetei de afișare';

  @override
  String get personaUploadTagIcon => 'Încarcă pictogramă';

  @override
  String get personaChangeTagIcon => 'Schimbă pictograma';

  @override
  String get personaRemoveTagIcon => 'Elimină pictograma';

  @override
  String get personaChatPreviewTitle => 'Previzualizare chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Bună! Aceasta este o previzualizare a modului în care arată mesajele cu eticheta ta de afișare și persona activă.';

  @override
  String get personaListTitle => 'Personas configurate';

  @override
  String get personaAddButton => 'Adaugă persona';

  @override
  String get personaActiveBadge => 'Activ';

  @override
  String get personaMakeActive => 'Setează ca activă';

  @override
  String get personaDeleteTitle => 'Șterge persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Sigur dorești să ștergi „$name”? Poți restaura ulterior personas șterse din Setări › Personas, la Personas șterse.';
  }

  @override
  String get personaDeleteConfirm => 'Șterge';

  @override
  String get personaDeletedToast => 'Persona ștearsă';

  @override
  String get personaCreatedToast => 'Persona creată';

  @override
  String personaCreateFailedToast(String error) {
    return 'Nu s-a putut crea persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Schimbă avatarul';

  @override
  String get personaRemoveAvatar => 'Elimină avatarul';

  @override
  String get personaUploadAvatar => 'Încarcă avatar';

  @override
  String get personaTagsLabel => 'Etichete persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'Nu recunoaște etichetele acestei persona';

  @override
  String get personaAutoTagDisabledDescription =>
      'Dacă scrii una dintre aceste etichete, nu se va comuta la această persona. Eticheta este trimisă așa cum a fost scrisă.';

  @override
  String get personaTagPrefixLabel => 'Prefix';

  @override
  String get personaTagSuffixLabel => 'Sufix';

  @override
  String get personaVisibilityLabel => 'Vizibilitate';

  @override
  String get personaVisibilityUnlisted => 'Nelistată';

  @override
  String get personaVisibilityPublic => 'Publică';

  @override
  String get personaVisibilityPrivate => 'Privată';

  @override
  String get personaNameRequired =>
      'Te rugăm să introduci un nume afișat pentru persona';

  @override
  String get personaNameTooLong =>
      'Numele afișat al personei trebuie să aibă maximum 100 de caractere';

  @override
  String get personaTagPrefixTooLong =>
      'Prefixul etichetei personei trebuie să aibă maximum 32 de caractere';

  @override
  String get personaTagSuffixTooLong =>
      'Sufixul etichetei personei trebuie să aibă maximum 32 de caractere';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Eticheta \'$tag\' este deja folosită de \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Inserează marcaj de timp';

  @override
  String get chatAttachmentSendVoiceMessage => 'Trimite mesaj vocal';

  @override
  String get timestampPickerTitle => 'Inserează marcaj de timp';

  @override
  String get timestampPickerInsert => 'Inserează';

  @override
  String get timestampCopied => 'Marcaj de timp copiat';

  @override
  String get timestampPickerTimeLabel => 'Oră';

  @override
  String get timestampPickerDateLabel => 'DATĂ';

  @override
  String get timestampPickerTimeSectionLabel => 'ORĂ';

  @override
  String get timestampPickerTimezoneLabel => 'FUS ORAR';

  @override
  String get timestampPickerFormatPreviewLabel => 'PREVIZUALIZARE FORMAT';

  @override
  String get timestampPickerNlpPlaceholder =>
      'de ex. mâine la 15:00, în 2 ore, acum';

  @override
  String get timestampPickerSearchTimezones => 'Caută fusuri orare...';

  @override
  String get userProfileTimezoneSettingLabel => 'Fus orar';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Folosit pentru a afișa ora locală pe profilul tău.';

  @override
  String get userProfileTimezoneNone => 'Niciunul';

  @override
  String get chatReactAs => 'Reacționează ca...';

  @override
  String get emojiCopy => 'Copiază emoji';

  @override
  String get emojiCopyLink => 'Copiază linkul';

  @override
  String get emojiMarkFrequentlyUsed => 'Marchează ca folosit frecvent';

  @override
  String get emojiUnmarkFrequentlyUsed =>
      'Anulează marcarea ca folosit frecvent';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Marchează ca folosit frecvent de această persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Anulează marcarea ca folosit frecvent de această persona';

  @override
  String get personaSignatureEmojisLabel => 'Emoji-uri semnătură';

  @override
  String get personaSignatureEmojisDescription =>
      'Reacționarea cu un emoji semnătură va reacționa întotdeauna ca această persona, indiferent de persona activă.';

  @override
  String get personaAddSignatureEmoji => 'Adăugare emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Acest emoji este deja adăugat ca emoji semnătură';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Emoji-ul semnătură este deja utilizat de persona „$name”';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Elimină emoji semnătură';

  @override
  String get signalBarLabel => 'Bara de semnale';

  @override
  String get signalBarShow => 'Afișează bara de semnale';

  @override
  String get signalBarHide => 'Ascunde bara de semnale';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nimeni nu are acest semnal activat';

  @override
  String get signalBarReset => 'Resetează semnalul pentru toți';

  @override
  String signalBarTurnOff(String name) {
    return 'Dezactivează $name';
  }

  @override
  String get signalBarDmTurnOn => 'Pornește bara de semnale';

  @override
  String get signalBarDmTurnOff => 'Oprește bara de semnale';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Folosește $domain pentru instanța implicită sau adresa URL exactă a altei instanțe.';
  }

  @override
  String get instanceResetToDefault => 'Resetează la instanța implicită';

  @override
  String get personaScopeTitle => 'Persona se aplică pentru';

  @override
  String get personaScopeGlobal => 'Peste tot';

  @override
  String get personaScopeGlobalDescription =>
      'O singură persona pentru toate canalele.';

  @override
  String get personaScopeChannel => 'În fiecare canal';

  @override
  String get personaScopeChannelDescription =>
      'Fiecare canal își păstrează propria persona. Canalele noi pornesc cu contul tău.';

  @override
  String get personaActiveForChannel => 'Persona activă pentru acest canal';

  @override
  String get personaPickerChannelOnly => 'Doar pentru acest canal';

  @override
  String get personaProfilePrivate => 'Profilul acestei persona este privat.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Fișierul imagine este prea mare. Alege un fișier mai mic de $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Caută în KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Actualizarea nu a putut fi descărcată';

  @override
  String get appUpdateInstallFailed => 'Actualizarea nu a putut fi instalată';

  @override
  String get personaChangeMessageFailed =>
      'Persona mesajului nu a putut fi schimbată';

  @override
  String get personaActiveCleared => 'Persona activă a fost eliminată';

  @override
  String get klipyPoweredBy => 'Oferit de KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Pereche de etichete \'$pattern\' duplicată la această persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Adaugă pereche de etichete ($count/5)';
  }

  @override
  String get personaTagExampleText => 'text';

  @override
  String get personaPreviewNameFallback => 'Utilizator';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne s-a închis în mod neașteptat. Partajarea datelor anonime despre blocări și erori ne ajută să rezolvăm problemele mai repede.';

  @override
  String get crashReportingSectionDescription =>
      'Ajută la remedierea erorilor din Tyne partajând date despre blocări și performanță. Este dezactivat în mod implicit.';

  @override
  String get crashReportingDescription =>
      'Rapoartele ajung în sistemul propriu de urmărire a erorilor al Tyne, chiar și atunci când ești conectat la altă instanță. Nu includ nume de instanțe, ID-uri sau conținutul mesajelor.';

  @override
  String get instanceStatusSignalLink =>
      'Intră în chatul nostru de pe Signal pentru noutăți';

  @override
  String get instanceOutageBody => 'Se încearcă reconectarea…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain este în mentenanță. Tyne se va reconecta singur când revine.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Nu s-a putut rula /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Scriptul ei are o problemă.';

  @override
  String guildCommandOneLine(String name) {
    return 'Ce scrii după /$name trebuie să încapă pe un singur rând.';
  }

  @override
  String get permissionCreateCommands => 'Creează comenzi';

  @override
  String get permissionManageCommands => 'Gestionează comenzile';

  @override
  String get permissionUseExternalCommands => 'Folosește comenzi externe';

  @override
  String get permissionCreateCommandsDescription =>
      'Creează comenzi pentru această comunitate și editează sau șterge-le pe ale tale.';

  @override
  String get permissionManageCommandsDescription =>
      'Editează sau șterge comenzile oricui din această comunitate.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Folosește comenzi din alte comunități.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Folosește comenzi din alte comunități în acest canal.';

  @override
  String get guildSettingsCategoryMessageTools => 'Instrumente pentru mesaje';

  @override
  String get guildSettingsCommands => 'Comenzi';

  @override
  String get guildCommandsLoadFailed => 'Comenzile nu au putut fi încărcate.';

  @override
  String get guildCommandsSubtitle =>
      'Mesaje pe care membrii le pot posta scriind /name.';

  @override
  String get guildCommandsSlots => 'Sloturi pentru comenzi';

  @override
  String get guildCommandsNew => 'Comandă nouă';

  @override
  String get guildCommandsSearch => 'Caută comenzi';

  @override
  String get guildCommandsEmptyTitle => 'Nicio comandă';

  @override
  String get guildCommandsEmptyBody =>
      'Această comunitate nu are încă nicio comandă.';

  @override
  String get guildCommandsSaved => 'Comenzi salvate';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Nu s-a putut salva /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Editează /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Ștergi /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Acțiunea nu poate fi anulată. Mesajele făcute cu ea arată în continuare ce comandă le-a făcut.';

  @override
  String get guildCommandDelete => 'Șterge';

  @override
  String get guildCommandDeleteCommand => 'Șterge comanda';

  @override
  String get guildCommandSectionCommand => 'Comandă';

  @override
  String get guildCommandName => 'Nume';

  @override
  String get guildCommandNameInvalid =>
      'Folosește litere mici, cifre, - și _, cel mult 32 de caractere.';

  @override
  String get guildCommandNameTaken =>
      'O altă comandă sau o comandă integrată are deja acest nume.';

  @override
  String get guildCommandDescription => 'Descriere';

  @override
  String get guildCommandSectionInput => 'Introducere';

  @override
  String get guildCommandInputNone => 'Niciunul';

  @override
  String get guildCommandInputOptional => 'Opțional';

  @override
  String get guildCommandInputRequired => 'Obligatoriu';

  @override
  String get guildCommandHint => 'Indiciu';

  @override
  String get guildCommandMessage => 'Mesaj';

  @override
  String get guildCommandInsert => 'Inserează:';

  @override
  String get guildCommandInsertPerson => 'Persoana care o folosește';

  @override
  String get guildCommandInsertInput => 'Ce scriu';

  @override
  String get guildCommandPreview => 'Previzualizare';

  @override
  String get guildCommandSampleInput => 'Text de exemplu';

  @override
  String guildCommandMadeWith(String name) {
    return 'Făcut cu /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Golește caseta de mesaj ca să folosești /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Asta nu ar posta nimic, așa că comanda ar eșua.';

  @override
  String get guildCommandUseScriptEditor => 'Folosește editorul de scripturi';

  @override
  String get guildCommandUseBasicEditor => 'Folosește editorul de bază';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Rulează din nou';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Nu există niciun tag numit $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Nu există niciun filtru numit $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name nu se închide niciodată.';
  }

  @override
  String get guildCommandIssueTooLong => 'Scriptul este prea lung.';

  @override
  String get guildCommandIssueTooLarge => 'Scriptul generează prea mult text.';

  @override
  String get guildCommandIssueTooSlow =>
      'Rularea scriptului a durat prea mult.';

  @override
  String get guildCommandIssueInvalid => 'Această parte nu poate fi citită.';

  @override
  String get guildCommandIssueFailed => 'Această parte s-a oprit cu o eroare.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Linia $line, coloana $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Ghid pentru scripturi';

  @override
  String get guildCommandReferencePerson =>
      'Persoana care o folosește, ca mențiune';

  @override
  String get guildCommandReferencePersonName =>
      'Numele persoanei care o folosește';

  @override
  String get guildCommandReferenceTarget =>
      'Prima persoană menționată, dacă există';

  @override
  String get guildCommandReferenceTargetName => 'Numele acelei persoane';

  @override
  String get guildCommandReferenceChannel => 'Canalul, ca mențiune';

  @override
  String get guildCommandReferenceCommunity => 'Numele acestei comunități';

  @override
  String get guildCommandExampleRandom => 'Alege la întâmplare o opțiune';

  @override
  String get guildCommandExampleDepends =>
      'Schimbă mesajul în funcție de ce au scris';

  @override
  String get guildCommandExampleOneWord => 'Alege la întâmplare un cuvânt';

  @override
  String get guildCommandExampleWordForNumber =>
      'Alege cuvântul potrivit pentru un număr';

  @override
  String get guildCommandExampleOrdinal => 'Scrie un număr ca 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Ghid complet pentru scripturi';

  @override
  String get guildCommandCounters => 'Contoare';

  @override
  String get guildCommandCounterAdd => 'Adaugă contor';

  @override
  String get guildCommandCounterSeparately => 'Numără separat pentru fiecare:';

  @override
  String get guildCommandCounterPersonMentioned => 'Persoana menționată';

  @override
  String get guildCommandCounterChannel => 'Canal';

  @override
  String get guildCommandCounterPersonas => 'Numără personajele separat';

  @override
  String get guildCommandCounterRemove => 'Elimină contorul';

  @override
  String get guildCommandCounterReset => 'Resetează numărătorile';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Resetezi numărătorile pentru $name? Acțiunea nu poate fi anulată.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Folosește litere mici, cifre și _, începe cu o literă și evită numele folosite deja de scripturi.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Folosește-l într-un script ca $variable. Fiecare rulare adaugă mai întâi unu, deci prima citește 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Alertă pentru fiecare mesaj';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Când este dezactivat, o conversație animată te alertează o singură dată, apoi se actualizează în liniște până când o citești sau o închizi.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Caută în personas lui $name';
  }

  @override
  String get personaGallerySearchOwn => 'Caută în personas tale';

  @override
  String get personaGallerySortBy => 'Sortează după';

  @override
  String get personaGallerySortName => 'Nume (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Cele mai folosite';

  @override
  String get personaGallerySortRecentlyUsed => 'Folosite recent';

  @override
  String get personaGalleryViewGallery => 'Galerie';

  @override
  String get personaGalleryViewList => 'Listă';

  @override
  String get personaGalleryViewAvatars => 'Avatare';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas',
      few: '$count personas',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown din $total personas';
  }

  @override
  String get personaGalleryNoMatch =>
      'Nicio persona nu corespunde căutării tale.';

  @override
  String get personaGalleryLoadFailed => 'Nu s-au putut încărca personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas publice',
      few: '$count personas publice',
      one: '$count persona publică',
    );
    return 'Ceilalți văd $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Afișează nelistatele și privatele';

  @override
  String get personaGalleryManage => 'Gestionează personas';

  @override
  String get personaGalleryNonePublic =>
      'Niciuna dintre personas tale nu este încă publică. Ceilalți văd o persona aici după ce îi setezi vizibilitatea la Publică.';

  @override
  String get personaGalleryNoBio => 'Încă nu există o descriere.';

  @override
  String personaGalleryCreated(String date) {
    return 'Creată pe $date';
  }

  @override
  String get personaBulkSelect => 'Selectează';

  @override
  String get personaBulkSelectAll => 'Selectează tot';

  @override
  String personaBulkSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selectate',
      few: '$count selectate',
      one: '$count selectată',
    );
    return '$_temp0';
  }

  @override
  String get personaFilterAll => 'Toate';

  @override
  String get personaBulkMakePublic => 'Fă-le publice';

  @override
  String get personaBulkMakeUnlisted => 'Fă-le nelistate';

  @override
  String get personaBulkMakePrivate => 'Fă-le private';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas publice',
      few: '$count personas publice',
      one: '$count persona publică',
    );
    return 'Faci $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas private',
      few: '$count personas private',
      one: '$count persona privată',
    );
    return 'Faci $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas',
      few: '$count personas',
      one: '$count persona',
    );
    return 'Ștergi $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Ceilalți le vor vedea în lista ta de personas și le vor putea deschide profilurile. Poți schimba asta oricând.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Profilurile lor vor fi ascunse de ceilalți. Numele și avatarurile lor apar în continuare la mesajele și reacțiile lor.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Poți restaura ulterior personas șterse din Setări › Personas, la Personas șterse.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas sunt acum publice',
      few: '$count personas sunt acum publice',
      one: '$count persona este acum publică',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas sunt acum nelistate',
      few: '$count personas sunt acum nelistate',
      one: '$count persona este acum nelistată',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas sunt acum private',
      few: '$count personas sunt acum private',
      one: '$count persona este acum privată',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas șterse',
      few: '$count personas șterse',
      one: '$count persona ștearsă',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Nu s-au putut modifica personas. Încearcă din nou.';

  @override
  String get personaFilterEmpty => 'Nu există personas aici.';

  @override
  String get personaGalleryChooseFeatured =>
      'Alege personas pe care să le pui în evidență';

  @override
  String get personaUndo => 'Anulează';

  @override
  String get personaReactionsTitle => 'Reacțiile tale';

  @override
  String get personaReactionsEveryoneElse => 'TOȚI CEILALȚI';

  @override
  String get personaReactionsCurrent => 'CURENT';

  @override
  String get personaReactionsAccount => 'Cont';

  @override
  String get personaReactionsSomeoneElse => 'Reacționează ca altcineva...';

  @override
  String get personaReactionsDone => 'Gata';

  @override
  String get personaSettingsReactionsHeader => 'Reacții';

  @override
  String get personaSettingsMultiReactions =>
      'Reacționează ca mai multe personas deodată';

  @override
  String get personaDuplicateButton => 'Duplică persona';

  @override
  String personaCopyOf(String name) {
    return 'Copie a personei $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de conversații',
      few: '$count conversații',
      one: '$count conversație',
    );
    return 'Semnalele tale peste tot · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de conversații',
      few: '$count conversații',
      one: '$count conversație',
    );
    return 'Setează peste tot ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Setează $label peste tot';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Dezactivează tot';

  @override
  String get signalsEverywhereRestore => 'Restaurează…';

  @override
  String get signalsEverywhereNone =>
      'Niciunul dintre semnalele tale nu este activat nicăieri.';

  @override
  String get signalsRestoreTitle => 'Îți restaurezi semnalele?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Readuce ce aveai activat înainte să setezi $label peste tot ($time). Ce ai activat acolo acum se va dezactiva.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Readuce ce aveai activat înainte să dezactivezi tot ($time). Ce ai activat acolo acum se va dezactiva.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Readuce ce aveai activat înainte de ultima ta restaurare ($time). Ce ai activat acolo acum se va dezactiva.';
  }

  @override
  String get signalsRestoreNow => 'Acum';

  @override
  String get signalsRestoreAfter => 'După';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Omise, deoarece nu mai poți scrie acolo: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restaurează';

  @override
  String get signalsRestoreUnavailable =>
      'Nu s-a putut încărca ce ar schimba „Restaurează”. Încearcă din nou.';

  @override
  String get signalsRestoreNothing => 'Nu există nimic de restaurat.';

  @override
  String get signalsProfileMenu => 'Semnale';

  @override
  String get signalsEverywhereTurnOffChat => 'Dezactivează semnalele';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Readuce ce aveai activat înainte de ultima ta modificare peste tot ($time). Ce ai activat acolo acum se va dezactiva.';
  }

  @override
  String get personaCopyBadge => 'Persona nouă';

  @override
  String get deletedPersonasTitle => 'Personas șterse';

  @override
  String get deletedPersonasDescription =>
      'Personas șterse apar în continuare la mesajele lor vechi, dar nimeni nu le poate alege și nu se socotesc în limita ta. Restaurarea uneia aduce înapoi aceeași persona, cu istoricul ei.';

  @override
  String get deletedPersonasShow => 'Arată personas șterse';

  @override
  String get deletedPersonasLoadFailed =>
      'Personas șterse nu au putut fi încărcate.';

  @override
  String get deletedPersonasEmpty => 'Nicio persona ștearsă.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Ștearsă pe $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Folosită de $count de ori',
      few: 'Folosită de $count ori',
      one: 'Folosită o dată',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restaurează';

  @override
  String personaRestored(String name) {
    return '$name a revenit.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'A revenit fără $items: acum le are altă persona.';
  }

  @override
  String get personaRestoreFailed => 'Persona nu a putut fi restaurată.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restaurează $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Stickerele își păstrează propria dimensiune, până la 2048 pixeli pe fiecare latură, și trebuie să aibă mai puțin de $maxSize. Imaginile statice mai mari sunt micșorate și comprimate automat. Stickerele animate și SVG-urile trebuie să respecte deja limita.';
  }

  @override
  String get importedUserTag => 'Importat';

  @override
  String get importedUserTooltip =>
      'Cont substituent pentru cineva care nu este pe Tyne: aceste mesaje au fost importate din Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name nu este pe Tyne: această conversație a fost importată din Discord, iar mesajele noi nu ajung la această persoană.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sortare și grupare';

  @override
  String get guildEmojiSortName => 'Nume (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Adăugate recent';

  @override
  String get guildEmojiGroupSplit => 'Neanimate și animate separat';

  @override
  String get guildEmojiGroupTogether => 'Toate într-o singură listă';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Redirecționează ca';

  @override
  String forwardAsName(String name) {
    return 'Redirecționează ca $name';
  }

  @override
  String get personaGroupNew => 'Grup nou';

  @override
  String get personaGroupNameLabel => 'Numele grupului';

  @override
  String get personaGroupCreate => 'Creează grupul';

  @override
  String get personaGroupRename => 'Redenumește grupul';

  @override
  String get personaGroupDelete => 'Șterge grupul';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Ștergi grupul „$name”? Personas din el se păstrează.';
  }

  @override
  String get personaGroupNone => 'În niciun grup';

  @override
  String get personaGroups => 'Grupuri';

  @override
  String get personaGroupAddTo => 'Adaugă în grup';

  @override
  String get personaGroupNewEllipsis => 'Grup nou…';

  @override
  String get personaGroupSelectMembers => 'Selectează personas din el';

  @override
  String get personaGroupsDone => 'Gata';

  @override
  String personaGroupOptions(String name) {
    return 'Opțiuni pentru $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Elimină din „$name”';
  }

  @override
  String get personaGroupFailed =>
      'Nu s-au putut modifica grupurile. Încearcă din nou.';

  @override
  String get personaMentionableByLabel => 'Permite mențiuni de la';

  @override
  String get personaMentionableByEveryone => 'Toată lumea';

  @override
  String get personaMentionableBySelf => 'Doar tu';

  @override
  String get personaMentionableByNobody => 'Nimeni';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Oricine găsește această persona când tastează @ sau caută.';

  @override
  String get personaMentionableBySelfDescription =>
      'Doar contul tău o găsește când tastezi @ sau cauți.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Exclusă din sugestiile @ și din filtrele de căutare, inclusiv ale tale. Poate vorbi în continuare, iar profilul ei urmează Vizibilitatea.';

  @override
  String get personaMentionableByFollows => 'Urmează Vizibilitatea până alegi.';

  @override
  String get personaMentionableByFollowVisibility => 'Urmează Vizibilitatea';

  @override
  String get personaBulkMentions => 'Mențiuni';

  @override
  String get personaBulkMentionsEveryone =>
      'Permite mențiuni de la toată lumea';

  @override
  String get personaBulkMentionsSelf => 'Permite mențiuni doar de la tine';

  @override
  String get personaBulkMentionsNobody => 'Nu permite mențiuni de la nimeni';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas pot fi menționate acum de toată lumea',
      few: '$count personas pot fi menționate acum de toată lumea',
      one: '$count persona poate fi menționată acum de toată lumea',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas pot fi menționate acum doar de tine',
      few: '$count personas pot fi menționate acum doar de tine',
      one: '$count persona poate fi menționată acum doar de tine',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de personas nu mai pot fi menționate de nimeni',
      few: '$count personas nu mai pot fi menționate de nimeni',
      one: '$count persona nu mai poate fi menționată de nimeni',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mențiunile pentru $count de personas urmează acum Vizibilitatea',
      few: 'Mențiunile pentru $count personas urmează acum Vizibilitatea',
      one: 'Mențiunile pentru $count persona urmează acum Vizibilitatea',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Această persona nu apare nimănui în sugestiile de mențiuni';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Elimini acest mesaj din mesajele salvate?';

  @override
  String get chatAudioViewCover => 'Vezi coperta';

  @override
  String get mediaViewerShowControls => 'Afișează controalele';

  @override
  String get mediaViewerHideControls => 'Ascunde controalele';

  @override
  String get personaBlockButton => 'Blochează';

  @override
  String get personaUnblockButton => 'Deblochează';

  @override
  String get personaBlockConfirmTitle => 'Blochează persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Blochezi $personaName? Mesajele ei vor fi restrânse, ca ale unui utilizator blocat. Celelalte personas ale lui $ownerName nu vor fi afectate.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Deblochează persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Deblochezi $personaName?';
  }

  @override
  String get personaBlockFailed =>
      'Persona nu a putut fi blocată. Încearcă din nou.';

  @override
  String get personaUnblockFailed =>
      'Persona nu a putut fi deblocată. Încearcă din nou.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Adaugă un spațiu după emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Dezactivează pentru a pune emoji lipite unul de altul, pentru imagini formate din mai multe emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'spațiu după emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Politica de confidențialitate a aplicației Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Ești offline. Tyne se reconectează când revii online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Conținutul 18+ este dezactivat pe iPhone și iPad. Pentru a vedea aici comunitățile și canalele marcate 18+, deschide Tyne pe web sau pe desktop, mergi la „Confidențialitate” în setări și activează „Permite conținut 18+ pe iPhone și iPad”.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Pentru a alege „Afișare” aici, deschide Tyne pe web sau pe desktop, mergi la „Confidențialitate” în setări și activează „Permite conținut 18+ pe iPhone și iPad”.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Se pare că folosești $processor. Dacă adaugi peste el și procesarea Tyne, pot apărea efect de pompare sau distorsiuni. Intrarea directă transmite sunetul tău nemodificat.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Livrarea în fundal este restricționată. Permite ca Tyne să ruleze în fundal, pentru ca notificările să ajungă la timp';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Rapoartele includ jurnale de blocare, erori, date de performanță, durata cererilor de rețea și ecranele și atingerile care au dus la o problemă, asociate cu un ID aleatoriu pentru această instalare. Nu includ niciodată conținutul mesajelor și ajung doar la sistemul propriu de urmărire a erorilor al Tyne. Poți dezactiva această opțiune oricând.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Această instanță este prea veche pentru această aplicație. Cere administratorului $domain să o actualizeze.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain rulează o versiune de server mai nouă decât cea acceptată de această aplicație. Actualizează aplicația, apoi încearcă din nou.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain nu folosește o conexiune securizată (https). Tyne se conectează prin http doar la instanțele din rețeaua ta locală.';
  }

  @override
  String get assistantNeedsLoginTyne =>
      'Deschide Tyne și conectează-te mai întâi.';

  @override
  String get assistantNotFoundTyne => 'Tyne nu a putut găsi asta.';

  @override
  String get assistantFailedTyne => 'Tyne nu a putut finaliza asta.';

  @override
  String get assistantOkOpenedTyne => 'Deschid Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne îți cere PIN-ul după ce a stat în fundal pe durata aleasă de tine. Blocarea aplicației se aplică tuturor conturilor de pe acest dispozitiv.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne se va deschide fără să-ți ceară PIN-ul.';

  @override
  String get appLockUnlockTitleTyne => 'Deblochează Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Deblochează Tyne';

  @override
  String get appLockRowDescriptionTyne =>
      'Solicită un PIN pentru a deschide Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Activat. Se blochează imediat ce ieși din Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Solicită un PIN sau $method pentru a deschide Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Încă nu te poți alătura acestei scene de pe această conexiune. Repornește Tyne și încearcă din nou.';

  @override
  String messageA11yAccount(String name) {
    return 'Cont: $name';
  }

  @override
  String get personaRemoveTagPair => 'Elimină perechea de etichete';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne salvează fiecare favorit ca fișier pe acest telefon și actualizează copiile când adaugi sau elimini favorite. Dacă fișierul original al unui favorit nu mai este disponibil, îl poți restaura din această copie.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne salvează fiecare favorit ca fișier într-un dosar ales de tine și actualizează dosarul când adaugi sau elimini favorite. Dacă fișierul original al unui favorit nu mai este disponibil, îl poți restaura din această copie.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Această arhivă a fost creată de o versiune mai nouă de Tyne. Actualizează aplicația și încearcă din nou.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Fișierul nu poate fi citit. Alege o arhivă de favorite Tyne (.zip) sau o listă de linkuri (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne nu a putut salva copiile pe acest telefon. Încearcă din nou.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne nu găsește dosarul. Reconectează unitatea sau alege alt dosar.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne nu are permisiunea de a scrie în acest dosar. Alege alt dosar sau modifică-i permisiunile.';

  @override
  String get backupCodesGenerateNew => 'Generează coduri noi';

  @override
  String get backupCodesGenerateNewDescription =>
      'Primește un set nou de coduri de rezervă pentru recuperarea contului. Codurile vechi nu vor mai funcționa.';

  @override
  String get backupCodesRegenerateTitle => 'Regenerează codurile de rezervă';

  @override
  String get backupCodesRegenerateDescription =>
      'Aceasta va invalida codurile de rezervă existente și va genera altele noi.';

  @override
  String get discardChangesTitle => 'Renunți la modificările nesalvate?';

  @override
  String get discardChangesDescription =>
      'Modificările tale nu au fost salvate. După ce renunți la ele, nu mai pot fi recuperate.';

  @override
  String get discardChangesKeepEditing => 'Continuă editarea';

  @override
  String get discardChangesConfirm => 'Renunță la modificări';

  @override
  String personaDraftRestored(String time) {
    return 'Modificările nesalvate au fost restaurate ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Modificările nesalvate au fost restaurate ($time), fără imaginile noi.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Ține mai multe conturi conectate în același timp, pe Tyne și pe alte instanțe, cu o bară de conturi, un comutator de conturi și o singură listă de mesaje primite pentru toate.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne se reconectează. Încearcă din nou când revii online.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Conexiunea s-a întrerupt pentru o clipă. Tyne te reconectează.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne nu a răspuns la timp la cererea de alăturare.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne nu a putut contacta serverul vocal.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Canalul poate fi plin sau poate necesita o versiune mai nouă de Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne este ocupat și nu a putut pregăti fișierul $filename. Încearcă din nou în câteva momente.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Fișierul $filename nu a putut fi trimis. Tyne elimină din fotografii și videoclipuri detaliile ascunse, cum ar fi locația, și nu a putut face asta pentru acest fișier. Încearcă să salvezi o copie nouă ca PNG sau JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Fișierul $filename nu a putut fi trimis. Tyne elimină din fotografii și videoclipuri detaliile ascunse, cum ar fi locația, și nu a putut face asta pentru acest fișier. Încearcă să îl convertești în alt format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Păstrează emoji și avatare nefolosite timp de';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Include și pictogramele comunităților.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 an';

  @override
  String get voiceMinimizeOwnPicture => 'Minimizează-mi propria imagine';

  @override
  String get voiceShowOwnPicture => 'Afișează-mi propria imagine';
}
