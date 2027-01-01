// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class ForkLocalizationsFi extends ForkLocalizations {
  ForkLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Vaihda persoonaa';

  @override
  String get chatAttachmentPanelVoice => 'Ääni';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Pikavaihdin-painike';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Korvaa viestikentän ääniviestipainike pikavaihtimella nopeaa siirtymistä varten';

  @override
  String get userSettingsCheckForUpdates => 'Tarkista päivitykset';

  @override
  String get userSettingsCheckingForUpdates => 'Tarkistetaan päivityksiä…';

  @override
  String get userSettingsAppUpToDate => 'Tyne on ajan tasalla';

  @override
  String get userSettingsUpdateAvailableTitle => 'Päivitys saatavilla';

  @override
  String get userSettingsUpdateDownloadAction => 'Lataa ja asenna';

  @override
  String get userSettingsUpdateInstallAction => 'Asenna päivitys';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Ladataan päivitystä ($percent %)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Päivityksen tarkistaminen tai lataaminen epäonnistui.';

  @override
  String get personaSelectTitle => 'Valitse persoona';

  @override
  String get personaSettingsHeader => 'Persoona-asetukset';

  @override
  String get personaManageAction => 'Hallitse';

  @override
  String get personaSearchPlaceholder =>
      'Hae persoonia, tunnisteita, pronomineja...';

  @override
  String get personaModeManual => 'Manuaalinen';

  @override
  String get personaModeLast => 'Viimeksi käytetty';

  @override
  String get personaModeManualDescription =>
      'Lähettää aina valittuna persoonana, kunnes muutetaan.';

  @override
  String get personaModeLastDescription =>
      'Vaihtaa automaattisesti viimeisimmässä viestissäsi käytettyyn persoonaan.';

  @override
  String get personaRecentHeader => 'VIIMEAIKAISET PERSOONAT';

  @override
  String personaAllHeader(int count) {
    return 'KAIKKI PERSOONAT ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'HAKUTULOKSET ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Päätili (Oletus)';

  @override
  String get personaEmptyState =>
      'Persoonia ei ole vielä määritetty. Luo sellainen kohdasta Hallitse persoonia.';

  @override
  String get personaEmptySearch => 'Vastaavia persoonia ei löytynyt.';

  @override
  String get personaEditTitle => 'Muokkaa persoonaa';

  @override
  String get personaCreateTitle => 'Luo persoona';

  @override
  String get personaDisplayNameLabel => 'Näyttönimi';

  @override
  String get personaPronounsLabel => 'Pronominit';

  @override
  String get personaPronounsHint => 'esim. hän/hänelle';

  @override
  String get personaAliasesLabel => 'Aliakset';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Muita nimiä, joilla tämän persoonan löytää';

  @override
  String personaAddAlias(int count, int max) {
    return 'Lisää alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Poista alias';

  @override
  String get personaBioHint => 'Kerro muille tästä persoonasta...';

  @override
  String get personaUpdatedToast => 'Persoona päivitetty';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Persoonan päivittäminen epäonnistui: $error';
  }

  @override
  String get personaSectionTitle => 'Persoonat';

  @override
  String get personaDisplayNameHint => 'Persoonan nimi';

  @override
  String personaSendingAsTag(String name) {
    return 'Lähetetään nimellä $name (yhdistetty tunnisteella)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Lähetetään nimellä $name (lukittu)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Lähetetään nimellä $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Julkaistaan nimellä $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Lähetetään tunnuksella @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Ei lähetetty: persoonasi eivät ole vielä latautuneet.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Ei lähetetty: persoonasi eivät ole vielä latautuneet. Lähetetäänkö käyttäjänä @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Lähetä silti';

  @override
  String get personaMainAccount => 'Päätili';

  @override
  String get personaEditPersona => 'Muokkaa persoonaa';

  @override
  String get userSettingsNavPersonas => 'Persoonat';

  @override
  String get personaSettingsDescription =>
      'Määritä aktiivisen persoonan tila, mukautettu näyttötunniste ja hallitse yksittäisiä persoonia.';

  @override
  String get personaDisplayTagSection => 'Näyttötunniste';

  @override
  String get personaDisplayTagDescription =>
      'Näyttötunniste näkyy kaikkien persoonien nimien vieressä viesteissä. Jos näyttötunnistetta ei ole asetettu, näytetään tilisi profiilikuva.';

  @override
  String get personaDisplayTagLabel => 'Näyttötunnisteen teksti';

  @override
  String get personaDisplayTagHint => 'esim. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Näyttötunnisteen kuvake';

  @override
  String get personaUploadTagIcon => 'Lataa kuvake';

  @override
  String get personaChangeTagIcon => 'Vaihda kuvake';

  @override
  String get personaRemoveTagIcon => 'Poista kuvake';

  @override
  String get personaChatPreviewTitle => 'Keskustelun esikatselu';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hei! Tämä on esikatselu siitä, miltä viestit näyttävät näyttötunnisteellasi ja aktiivisella persoonallasi.';

  @override
  String get personaListTitle => 'Määritetyt persoonat';

  @override
  String get personaAddButton => 'Lisää persoona';

  @override
  String get personaActiveBadge => 'Aktiivinen';

  @override
  String get personaMakeActive => 'Aseta aktiiviseksi';

  @override
  String get personaDeleteTitle => 'Poista persoona';

  @override
  String personaDeleteMessage(String name) {
    return 'Haluatko varmasti poistaa kohteen \"$name\"? Voit palauttaa poistetut persoonat myöhemmin kohdassa Asetukset › Persoonat, osiossa Poistetut persoonat.';
  }

  @override
  String get personaDeleteConfirm => 'Poista';

  @override
  String get personaDeletedToast => 'Persoona poistettu';

  @override
  String get personaCreatedToast => 'Persoona luotu';

  @override
  String personaCreateFailedToast(String error) {
    return 'Persoonan luominen epäonnistui: $error';
  }

  @override
  String get personaChangeAvatar => 'Vaihda avatar';

  @override
  String get personaRemoveAvatar => 'Poista avatar';

  @override
  String get personaUploadAvatar => 'Lataa avatar';

  @override
  String get personaTagsLabel => 'Persoonatunnisteet';

  @override
  String get personaAutoTagDisabledLabel =>
      'Älä tunnista tämän persoonan tunnisteita';

  @override
  String get personaAutoTagDisabledDescription =>
      'Näiden tunnisteiden kirjoittaminen ei vaihda tähän persoonaan. Tunniste lähetetään sellaisena kuin se on kirjoitettu.';

  @override
  String get personaTagPrefixLabel => 'Etuliite';

  @override
  String get personaTagSuffixLabel => 'Jälkiliite';

  @override
  String get personaVisibilityLabel => 'Näkyvyys';

  @override
  String get personaVisibilityUnlisted => 'Piilotettu';

  @override
  String get personaVisibilityPublic => 'Julkinen';

  @override
  String get personaVisibilityPrivate => 'Yksityinen';

  @override
  String get personaNameRequired => 'Anna persoonan näyttönimi';

  @override
  String get personaNameTooLong =>
      'Persoonan näyttönimi saa olla enintään 100 merkkiä';

  @override
  String get personaTagPrefixTooLong =>
      'Persoonatunnisteen etuliite saa olla enintään 32 merkkiä';

  @override
  String get personaTagSuffixTooLong =>
      'Persoonatunnisteen jälkiliite saa olla enintään 32 merkkiä';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Tunniste \'$tag\' on jo käytössä persoonalla \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Lisää aikaleima';

  @override
  String get chatAttachmentSendVoiceMessage => 'Lähetä ääniviesti';

  @override
  String get timestampPickerTitle => 'Lisää aikaleima';

  @override
  String get timestampPickerInsert => 'Lisää';

  @override
  String get timestampCopied => 'Aikaleima kopioitu';

  @override
  String get timestampPickerTimeLabel => 'Aika';

  @override
  String get timestampPickerDateLabel => 'PÄIVÄMÄÄRÄ';

  @override
  String get timestampPickerTimeSectionLabel => 'AIKA';

  @override
  String get timestampPickerTimezoneLabel => 'AIKAVYÖHYKE';

  @override
  String get timestampPickerFormatPreviewLabel => 'MUODON ESIKATSELU';

  @override
  String get timestampPickerNlpPlaceholder =>
      'esim. huomenna klo 15, 2 tunnin kuluttua, nyt';

  @override
  String get timestampPickerSearchTimezones => 'Hae aikavyöhykkeitä...';

  @override
  String get userProfileTimezoneSettingLabel => 'Aikavyöhyke';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Käytetään paikallisen aikasi näyttämiseen profiilissasi.';

  @override
  String get userProfileTimezoneNone => 'Ei mitään';

  @override
  String get chatReactAs => 'Reagoi käyttäjänä...';

  @override
  String get emojiCopy => 'Kopioi emoji';

  @override
  String get emojiCopyLink => 'Kopioi linkki';

  @override
  String get emojiMarkFrequentlyUsed => 'Merkitse usein käytetyksi';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Poista usein käytetty -merkintä';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Merkitse tämän persoonan usein käyttämäksi';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Poista tämän persoonan usein käytetty -merkintä';

  @override
  String get personaSignatureEmojisLabel => 'Nimikkoemojit';

  @override
  String get personaSignatureEmojisDescription =>
      'Nimikkoemojilla reagoiminen reagoi aina tällä persoonalla aktiivisesta persoonasta riippumatta.';

  @override
  String get personaAddSignatureEmoji => 'Lisää emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Tämä emoji on jo lisätty nimikkoemojiksi';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Nimikkoemoji on jo käytössä persoonalla \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Poista nimikkoemoji';

  @override
  String get signalBarLabel => 'Signaalipalkki';

  @override
  String get signalBarShow => 'Näytä signaalipalkki';

  @override
  String get signalBarHide => 'Piilota signaalipalkki';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Kenelläkään ei ole tätä signaalia päällä';

  @override
  String get signalBarReset => 'Nollaa signaali kaikilta';

  @override
  String signalBarTurnOff(String name) {
    return 'Kytke $name pois';
  }

  @override
  String get signalBarDmTurnOn => 'Ota signaalipalkki käyttöön';

  @override
  String get signalBarDmTurnOff => 'Poista signaalipalkki käytöstä';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Käytä oletusinstanssille osoitetta $domain tai anna toisen instanssin tarkka URL-osoite.';
  }

  @override
  String get instanceResetToDefault => 'Palauta oletusinstanssi';

  @override
  String get personaScopeTitle => 'Persoona koskee';

  @override
  String get personaScopeGlobal => 'Kaikkialla';

  @override
  String get personaScopeGlobalDescription =>
      'Yksi persoona kaikille kanaville.';

  @override
  String get personaScopeChannel => 'Kullakin kanavalla';

  @override
  String get personaScopeChannelDescription =>
      'Jokainen kanava säilyttää oman persoonansa. Uudet kanavat alkavat tilinäsi.';

  @override
  String get personaActiveForChannel => 'Tämän kanavan aktiivinen persoona';

  @override
  String get personaPickerChannelOnly => 'Vain tälle kanavalle';

  @override
  String get personaProfilePrivate => 'Tämän persoonan profiili on yksityinen.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Kuvatiedosto on liian suuri. Valitse tiedosto, joka on pienempi kuin $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Hae KLIPYstä';

  @override
  String get appUpdateDownloadFailed => 'Päivityksen lataaminen epäonnistui';

  @override
  String get appUpdateInstallFailed => 'Päivityksen asentaminen epäonnistui';

  @override
  String get personaChangeMessageFailed =>
      'Viestin persoonan vaihtaminen epäonnistui';

  @override
  String get personaActiveCleared => 'Aktiivinen persoona poistettu';

  @override
  String get klipyPoweredBy => 'Palvelun tarjoaa KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Tunnistepari \'$pattern\' on jo tällä persoonalla';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Lisää tunnistepari ($count/5)';
  }

  @override
  String get personaTagExampleText => 'teksti';

  @override
  String get personaPreviewNameFallback => 'Käyttäjä';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne sulkeutui odottamatta. Nimettömien kaatumis- ja virhetietojen jakaminen auttaa meitä korjaamaan ongelmat nopeammin.';

  @override
  String get crashReportingSectionDescription =>
      'Auta korjaamaan Tyne-sovelluksen virheitä jakamalla kaatumis- ja suorituskykytietoja. Tämä on oletuksena pois päältä.';

  @override
  String get crashReportingDescription =>
      'Raportit lähetetään Tyne-sovelluksen omaan virheenseurantaan, vaikka olisit kirjautuneena toiseen instanssiin. Ne eivät sisällä instanssien nimiä, tunnisteita tai viestien sisältöä.';

  @override
  String get instanceStatusSignalLink =>
      'Liity Signal-keskusteluumme saadaksesi tietoa';

  @override
  String get instanceOutageBody => 'Yritetään yhdistää uudelleen…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain on huoltotilassa. Tyne muodostaa yhteyden itsestään uudelleen, kun palvelin palaa.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Komentoa /$name ei voitu suorittaa: $detail';
  }

  @override
  String get guildCommandBroken => 'Sen skriptissä on ongelma.';

  @override
  String guildCommandOneLine(String name) {
    return 'Komennon /$name jälkeen kirjoittamasi tekstin on mahduttava yhdelle riville.';
  }

  @override
  String get permissionCreateCommands => 'Luo komentoja';

  @override
  String get permissionManageCommands => 'Hallitse komentoja';

  @override
  String get permissionUseExternalCommands => 'Käytä ulkoisia komentoja';

  @override
  String get permissionCreateCommandsDescription =>
      'Luo komentoja tälle yhteisölle ja muokkaa tai poista omiasi.';

  @override
  String get permissionManageCommandsDescription =>
      'Muokkaa tai poista kenen tahansa komentoja tässä yhteisössä.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Käytä muiden yhteisöjen komentoja.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Käytä muiden yhteisöjen komentoja tällä kanavalla.';

  @override
  String get guildSettingsCategoryMessageTools => 'Viestityökalut';

  @override
  String get guildSettingsCommands => 'Komennot';

  @override
  String get guildCommandsLoadFailed => 'Komentoja ei voitu ladata.';

  @override
  String get guildCommandsSubtitle =>
      'Viestejä, joita jäsenet voivat lähettää kirjoittamalla /name.';

  @override
  String get guildCommandsSlots => 'Komentopaikat';

  @override
  String get guildCommandsNew => 'Uusi komento';

  @override
  String get guildCommandsSearch => 'Hae komentoja';

  @override
  String get guildCommandsEmptyTitle => 'Ei komentoja';

  @override
  String get guildCommandsEmptyBody =>
      'Tällä yhteisöllä ei ole vielä komentoja.';

  @override
  String get guildCommandsSaved => 'Komennot tallennettu';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Komentoa /$name ei voitu tallentaa: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Muokkaa komentoa /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Poistetaanko /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Tätä ei voi kumota. Sillä tehdyt viestit näyttävät edelleen, mikä komento ne teki.';

  @override
  String get guildCommandDelete => 'Poista';

  @override
  String get guildCommandDeleteCommand => 'Poista komento';

  @override
  String get guildCommandSectionCommand => 'Komento';

  @override
  String get guildCommandName => 'Nimi';

  @override
  String get guildCommandNameInvalid =>
      'Käytä pieniä kirjaimia, numeroita, - ja _, enintään 32 merkkiä.';

  @override
  String get guildCommandNameTaken =>
      'Toisella komennolla tai sisäänrakennetulla komennolla on jo tämä nimi.';

  @override
  String get guildCommandDescription => 'Kuvaus';

  @override
  String get guildCommandSectionInput => 'Syöttö';

  @override
  String get guildCommandInputNone => 'Ei mitään';

  @override
  String get guildCommandInputOptional => 'Valinnainen';

  @override
  String get guildCommandInputRequired => 'Pakollinen';

  @override
  String get guildCommandHint => 'Vihje';

  @override
  String get guildCommandMessage => 'Viesti';

  @override
  String get guildCommandInsert => 'Lisää:';

  @override
  String get guildCommandInsertPerson => 'Käyttäjä';

  @override
  String get guildCommandInsertInput => 'Mitä kirjoitetaan';

  @override
  String get guildCommandPreview => 'Esikatselu';

  @override
  String get guildCommandSampleInput => 'Esimerkkisyöte';

  @override
  String guildCommandMadeWith(String name) {
    return 'Tehty komennolla /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Tyhjennä viestikenttä käyttääksesi komentoa /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Tämä ei lähettäisi mitään, joten komento epäonnistuisi.';

  @override
  String get guildCommandUseScriptEditor => 'Käytä skriptimuokkainta';

  @override
  String get guildCommandUseBasicEditor => 'Käytä perusmuokkainta';

  @override
  String get guildCommandScript => 'Skripti';

  @override
  String get guildCommandRunAgain => 'Suorita uudelleen';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Tunnistetta $name ei ole.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Suodatinta $name ei ole.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name jää sulkematta.';
  }

  @override
  String get guildCommandIssueTooLong => 'Skripti on liian pitkä.';

  @override
  String get guildCommandIssueTooLarge => 'Skripti tuottaa liikaa tekstiä.';

  @override
  String get guildCommandIssueTooSlow => 'Skriptin suoritus kesti liian kauan.';

  @override
  String get guildCommandIssueInvalid => 'Tätä kohtaa ei voi lukea.';

  @override
  String get guildCommandIssueFailed => 'Tämä kohta pysähtyi virheeseen.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Rivi $line, sarake $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Skriptiopas';

  @override
  String get guildCommandReferencePerson => 'Käyttäjä mainintana';

  @override
  String get guildCommandReferencePersonName => 'Käyttäjän nimi';

  @override
  String get guildCommandReferenceTarget =>
      'Ensimmäinen mainittu henkilö, jos sellainen on';

  @override
  String get guildCommandReferenceTargetName => 'Tämän henkilön nimi';

  @override
  String get guildCommandReferenceChannel => 'Kanava mainintana';

  @override
  String get guildCommandReferenceCommunity => 'Tämän yhteisön nimi';

  @override
  String get guildCommandExampleRandom =>
      'Valitse yksi vaihtoehto satunnaisesti';

  @override
  String get guildCommandExampleDepends =>
      'Muuta viestiä sen mukaan, mitä kirjoitettiin';

  @override
  String get guildCommandExampleOneWord => 'Valitse yksi sana satunnaisesti';

  @override
  String get guildCommandExampleWordForNumber => 'Valitse sana luvun mukaan';

  @override
  String get guildCommandExampleOrdinal =>
      'Kirjoita luku muodossa 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Täydellinen skriptiopas';

  @override
  String get guildCommandCounters => 'Laskurit';

  @override
  String get guildCommandCounterAdd => 'Lisää laskuri';

  @override
  String get guildCommandCounterSeparately => 'Laske erikseen jokaiselle:';

  @override
  String get guildCommandCounterPersonMentioned => 'Mainittu henkilö';

  @override
  String get guildCommandCounterChannel => 'Kanava';

  @override
  String get guildCommandCounterPersonas => 'Laske persoonat erikseen';

  @override
  String get guildCommandCounterRemove => 'Poista laskuri';

  @override
  String get guildCommandCounterReset => 'Nollaa laskennat';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Nollataanko laskurin $name laskennat? Tätä ei voi perua.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Käytä pieniä kirjaimia, numeroita ja _-merkkiä, aloita kirjaimella äläkä käytä nimeä, jota skriptit jo käyttävät.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Käytä sitä skriptissä muodossa $variable. Jokainen suoritus lisää ensin yhden, joten ensimmäinen lukee 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Ilmoita jokaisesta viestistä';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Kun tämä on pois päältä, vilkas keskustelu ilmoittaa kerran ja päivittyy sen jälkeen hiljaa, kunnes luet tai hylkäät sen.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persoonat ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Hae käyttäjän $name persoonista';
  }

  @override
  String get personaGallerySearchOwn => 'Hae persoonistasi';

  @override
  String get personaGallerySortBy => 'Lajitteluperuste';

  @override
  String get personaGallerySortName => 'Nimi (A–Ö)';

  @override
  String get personaGallerySortMostUsed => 'Eniten käytetyt';

  @override
  String get personaGallerySortRecentlyUsed => 'Viimeksi käytetyt';

  @override
  String get personaGalleryViewGallery => 'Galleria';

  @override
  String get personaGalleryViewList => 'Luettelo';

  @override
  String get personaGalleryViewAvatars => 'Profiilikuvat';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa',
      one: '$count persoona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown/$total persoonaa';
  }

  @override
  String get personaGalleryNoMatch => 'Hakuasi vastaavia persoonia ei ole.';

  @override
  String get personaGalleryLoadFailed => 'Persoonia ei voitu ladata.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count julkista persoonaa',
      one: '$count julkisen persoonan',
    );
    return 'Muut näkevät $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Näytä piilotetut ja yksityiset';

  @override
  String get personaGalleryManage => 'Hallitse persoonia';

  @override
  String get personaGalleryNonePublic =>
      'Mikään persoonistasi ei ole vielä julkinen. Muut näkevät persoonan täällä, kun asetat sen näkyvyydeksi Julkinen.';

  @override
  String get personaGalleryNoBio => 'Ei vielä kuvausta.';

  @override
  String personaGalleryCreated(String date) {
    return 'Luotu $date';
  }

  @override
  String get personaBulkSelect => 'Valitse';

  @override
  String get personaBulkSelectAll => 'Valitse kaikki';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count valittu';
  }

  @override
  String get personaFilterAll => 'Kaikki';

  @override
  String get personaBulkMakePublic => 'Tee julkisiksi';

  @override
  String get personaBulkMakeUnlisted => 'Piilota';

  @override
  String get personaBulkMakePrivate => 'Tee yksityisiksi';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonasta julkisia',
      one: '$count persoonasta julkinen',
    );
    return 'Tehdäänkö $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonasta yksityisiä',
      one: '$count persoonasta yksityinen',
    );
    return 'Tehdäänkö $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa',
      one: '$count persoona',
    );
    return 'Poistetaanko $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Muut näkevät ne persoonaluettelossasi ja voivat avata niiden profiilit. Voit muuttaa tämän takaisin milloin tahansa.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Niiden profiilit piilotetaan muilta. Niiden nimet ja avatarit näkyvät edelleen niiden viesteissä ja reaktioissa.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Voit palauttaa poistetut persoonat myöhemmin kohdassa Asetukset › Persoonat, osiossa Poistetut persoonat.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa on nyt julkisia',
      one: '$count persoona on nyt julkinen',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa on nyt piilotettuja',
      one: '$count persoona on nyt piilotettu',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa on nyt yksityisiä',
      one: '$count persoona on nyt yksityinen',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa poistettu',
      one: '$count persoona poistettu',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed =>
      'Persoonia ei voitu muuttaa. Yritä uudelleen.';

  @override
  String get personaFilterEmpty => 'Täällä ei ole persoonia.';

  @override
  String get personaGalleryChooseFeatured => 'Valitse esiteltävät persoonat';

  @override
  String get personaUndo => 'Kumoa';

  @override
  String get personaReactionsTitle => 'Omat reaktiosi';

  @override
  String get personaReactionsEveryoneElse => 'KAIKKI MUUT';

  @override
  String get personaReactionsCurrent => 'NYKYINEN';

  @override
  String get personaReactionsAccount => 'Tili';

  @override
  String get personaReactionsSomeoneElse => 'Reagoi jonakuna muuna...';

  @override
  String get personaReactionsDone => 'Valmis';

  @override
  String get personaSettingsReactionsHeader => 'Reaktiot';

  @override
  String get personaSettingsMultiReactions =>
      'Reagoi useana persoonana kerralla';

  @override
  String get personaDuplicateButton => 'Monista persoona';

  @override
  String personaCopyOf(String name) {
    return 'Kopio persoonasta $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keskustelua',
      one: '$count keskustelu',
    );
    return 'Signaalisi kaikkialla · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keskustelua',
      one: '$count keskustelu',
    );
    return 'Aseta kaikkialle ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Aseta signaali $label kaikkialle';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Kytke kaikki pois';

  @override
  String get signalsEverywhereRestore => 'Palauta…';

  @override
  String get signalsEverywhereNone =>
      'Mikään signaaleistasi ei ole päällä missään.';

  @override
  String get signalsRestoreTitle => 'Palautetaanko signaalisi?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Palauttaa sen, mitä sinulla oli päällä ennen kuin asetit signaalin $label kaikkialle ($time). Se, mitä sinulla on siellä nyt päällä, kytkeytyy pois.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Palauttaa sen, mitä sinulla oli päällä ennen kuin kytkit kaikki pois ($time). Se, mitä sinulla on siellä nyt päällä, kytkeytyy pois.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Palauttaa sen, mitä sinulla oli päällä ennen viimeisintä palautustasi ($time). Se, mitä sinulla on siellä nyt päällä, kytkeytyy pois.';
  }

  @override
  String get signalsRestoreNow => 'Nyt';

  @override
  String get signalsRestoreAfter => 'Jälkeen';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Jätetty pois, koska et voi enää kirjoittaa niihin: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Palauta';

  @override
  String get signalsRestoreUnavailable =>
      'Palauta-toiminnon muutoksia ei voitu ladata. Yritä uudelleen.';

  @override
  String get signalsRestoreNothing => 'Palautettavaa ei ole.';

  @override
  String get signalsProfileMenu => 'Signaalit';

  @override
  String get signalsEverywhereTurnOffChat => 'Kytke signaalit pois';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Palauttaa sen, mitä sinulla oli päällä ennen viimeisintä kaikkialle tekemääsi muutosta ($time). Se, mitä sinulla on siellä nyt päällä, kytkeytyy pois.';
  }

  @override
  String get personaCopyBadge => 'Uusi persoona';

  @override
  String get deletedPersonasTitle => 'Poistetut persoonat';

  @override
  String get deletedPersonasDescription =>
      'Poistetut persoonat näkyvät yhä vanhoissa viesteissään, mutta kukaan ei voi valita niitä, eivätkä ne kuluta rajaasi. Palauttaminen tuo saman persoonan takaisin historioineen.';

  @override
  String get deletedPersonasShow => 'Näytä poistetut persoonat';

  @override
  String get deletedPersonasLoadFailed =>
      'Poistettuja persoonia ei voitu ladata.';

  @override
  String get deletedPersonasEmpty => 'Ei poistettuja persoonia.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Poistettu $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Käytetty $count kertaa',
      one: 'Käytetty kerran',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Palauta';

  @override
  String personaRestored(String name) {
    return '$name on palannut.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Palasi ilman $items: ne ovat nyt toisen persoonan käytössä.';
  }

  @override
  String get personaRestoreFailed => 'Persoonaa ei voitu palauttaa.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Palauta $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Tarrat säilyttävät oman kokonsa, enintään 2048 pikseliä kummallakin sivulla, ja niiden koon on oltava alle $maxSize. Suuremmat staattiset kuvat pienennetään ja pakataan automaattisesti. Animoitujen tarrojen ja SVG-kuvien on mahduttava kokorajaan sellaisenaan.';
  }

  @override
  String get importedUserTag => 'Tuotu';

  @override
  String get importedUserTooltip =>
      'Paikkamerkki henkilölle, joka ei ole Tynessä: nämä viestit tuotiin Discordista.';

  @override
  String importedDmBarrier(String name) {
    return '$name ei ole Tynessä: tämä keskustelu tuotiin Discordista, eivätkä uudet viestit tavoita häntä.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Järjestys ja ryhmittely';

  @override
  String get guildEmojiSortName => 'Nimi (A–Ö)';

  @override
  String get guildEmojiSortRecent => 'Viimeksi lisätyt';

  @override
  String get guildEmojiGroupSplit => 'Ei-animoidut ja animoidut erikseen';

  @override
  String get guildEmojiGroupTogether => 'Kaikki yhdessä luettelossa';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojit ($count)';
  }

  @override
  String get forwardAs => 'Välitä nimellä';

  @override
  String forwardAsName(String name) {
    return 'Välitä nimellä $name';
  }

  @override
  String get personaGroupNew => 'Uusi ryhmä';

  @override
  String get personaGroupNameLabel => 'Ryhmän nimi';

  @override
  String get personaGroupCreate => 'Luo ryhmä';

  @override
  String get personaGroupRename => 'Nimeä ryhmä uudelleen';

  @override
  String get personaGroupDelete => 'Poista ryhmä';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Poistetaanko ryhmä ”$name”? Sen persoonat säilyvät.';
  }

  @override
  String get personaGroupNone => 'Ei missään ryhmässä';

  @override
  String get personaGroups => 'Ryhmät';

  @override
  String get personaGroupAddTo => 'Lisää ryhmään';

  @override
  String get personaGroupNewEllipsis => 'Uusi ryhmä…';

  @override
  String get personaGroupSelectMembers => 'Valitse sen persoonat';

  @override
  String get personaGroupsDone => 'Valmis';

  @override
  String personaGroupOptions(String name) {
    return 'Ryhmän $name asetukset';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Poista ryhmästä ”$name”';
  }

  @override
  String get personaGroupFailed => 'Ryhmiä ei voitu muuttaa. Yritä uudelleen.';

  @override
  String get personaMentionableByLabel => 'Kuka voi mainita';

  @override
  String get personaMentionableByEveryone => 'Kaikki';

  @override
  String get personaMentionableBySelf => 'Vain sinä';

  @override
  String get personaMentionableByNobody => 'Ei kukaan';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Kuka tahansa löytää tämän persoonan kirjoittamalla @ tai hakemalla.';

  @override
  String get personaMentionableBySelfDescription =>
      'Vain tilisi löytää sen kirjoittamalla @ tai hakemalla.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Ei näy @-ehdotuksissa eikä hakusuodattimissa, ei sinunkaan. Se voi yhä kirjoittaa, ja sen profiili seuraa näkyvyyttä.';

  @override
  String get personaMentionableByFollows =>
      'Seuraa näkyvyyttä, kunnes valitset.';

  @override
  String get personaMentionableByFollowVisibility => 'Seuraa näkyvyyttä';

  @override
  String get personaBulkMentions => 'Maininnat';

  @override
  String get personaBulkMentionsEveryone => 'Salli maininnat kaikilta';

  @override
  String get personaBulkMentionsSelf => 'Salli maininnat vain sinulta';

  @override
  String get personaBulkMentionsNobody => 'Älä salli mainintoja keneltäkään';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa',
      one: '$count persoonan',
    );
    return 'Kuka tahansa voi nyt mainita $_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa',
      one: '$count persoonan',
    );
    return 'Vain sinä voit nyt mainita $_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonaa',
      one: '$count persoonaa',
    );
    return 'Kukaan ei voi nyt mainita $_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persoonan',
      one: '$count persoonan',
    );
    return '$_temp0 maininnat seuraavat nyt näkyvyyttä';
  }

  @override
  String get personaNotMentionable =>
      'Tämä persoona ei näy kenenkään mainintaehdotuksissa';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Poistetaanko tämä kirjanmerkki?';

  @override
  String get chatAudioViewCover => 'Näytä kansikuva';

  @override
  String get mediaViewerShowControls => 'Näytä ohjaimet';

  @override
  String get mediaViewerHideControls => 'Piilota ohjaimet';

  @override
  String get personaBlockButton => 'Estä';

  @override
  String get personaUnblockButton => 'Poista esto';

  @override
  String get personaBlockConfirmTitle => 'Estä persoona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Estetäänkö $personaName? Sen viestit kutistetaan kuten estetyn käyttäjän viestit. Tämä ei vaikuta käyttäjän $ownerName muihin persooniin.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Poista persoonan esto';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Poistetaanko persoonan $personaName esto?';
  }

  @override
  String get personaBlockFailed =>
      'Persoonan estäminen epäonnistui. Yritä uudelleen.';

  @override
  String get personaUnblockFailed =>
      'Persoonan eston poistaminen epäonnistui. Yritä uudelleen.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Lisää välilyönti emojin jälkeen';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Poista käytöstä, jos haluat laittaa emojit kiinni toisiinsa, esimerkiksi useasta emojista koottuja kuvia varten.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword =>
      'välilyönti emojin jälkeen';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Tyne-sovelluksen tietosuojakäytäntö';

  @override
  String get gatewayOfflineToastTyne =>
      'Olet offline-tilassa. Tyne yhdistää uudelleen, kun olet taas verkossa.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+-sisältö on pois päältä iPhonessa ja iPadissa. Jos haluat nähdä 18+-merkittyjä yhteisöjä ja kanavia täällä, avaa Tyne verkossa tai työpöytäsovelluksessa, siirry asetuksissa kohtaan ”Tietosuoja” ja ota käyttöön ”Salli 18+-sisältö iPhonessa ja iPadissa”.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Jos haluat valita täällä ”Näytä”, avaa Tyne verkossa tai työpöytäsovelluksessa, siirry asetuksissa kohtaan ”Tietosuoja” ja ota käyttöön ”Salli 18+-sisältö iPhonessa ja iPadissa”.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Näyttää siltä, että käytät ohjelmaa $processor. Jos lisäät Tyne-sovelluksen äänenkäsittelyn sen päälle, ääni voi pumpata tai vääristyä. Suora syöte välittää äänesi muokkaamattomana.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Taustatoimitus on rajoitettu. Salli Tyne-sovelluksen toimia taustalla, jotta ilmoitukset saapuvat ajallaan';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Raportit sisältävät kaatumislokeja, virheitä, suorituskykytietoja, verkkopyyntöjen ajoituksia sekä näkymät ja napautukset, jotka johtivat ongelmaan, ja ne yhdistetään tämän asennuksen satunnaiseen tunnukseen. Ne eivät koskaan sisällä viestien sisältöä, ja ne menevät vain Tyne-sovelluksen omaan virheenseurantaan. Voit poistaa tämän käytöstä milloin tahansa.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Tämä instanssi on liian vanha tälle sovellukselle. Pyydä instanssin $domain ylläpitäjää päivittämään se.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain käyttää uudempaa palvelinversiota kuin tämä sovellus tukee. Päivitä sovellus ja yritä sitten uudelleen.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain ei käytä suojattua yhteyttä (https). Tyne muodostaa http-yhteyden vain lähiverkkosi instansseihin.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Avaa Tyne ja kirjaudu ensin sisään.';

  @override
  String get assistantNotFoundTyne => 'Tyne ei löytänyt sitä.';

  @override
  String get assistantFailedTyne => 'Tyne ei voinut suorittaa sitä.';

  @override
  String get assistantOkOpenedTyne => 'Avataan Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne kysyy PIN-koodiasi, kun se on ollut taustalla valitsemasi ajan. Sovelluslukitus koskee kaikkia tämän laitteen tilejä.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne avautuu kysymättä PIN-koodiasi.';

  @override
  String get appLockUnlockTitleTyne => 'Avaa Tyne-sovelluksen lukitus';

  @override
  String get appLockBiometricReasonTyne => 'Avaa Tyne-sovelluksen lukitus';

  @override
  String get appLockRowDescriptionTyne =>
      'Vaadi PIN-koodi Tyne-sovelluksen avaamiseen';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Päällä. Lukittuu heti, kun poistut Tynestä.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Vaadi PIN-koodi tai $method Tyne-sovelluksen avaamiseen';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Tälle lavalle ei voi vielä liittyä tämän yhteyden kautta. Käynnistä Tyne uudelleen ja yritä sitten uudestaan.';

  @override
  String messageA11yAccount(String name) {
    return 'Tili: $name';
  }

  @override
  String get personaRemoveTagPair => 'Poista tunnistepari';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne tallentaa jokaisen suosikin tiedostona tähän puhelimeen ja päivittää kopiot, kun lisäät tai poistat suosikkeja. Jos suosikin alkuperäinen tiedosto ei ole enää saatavilla, voit palauttaa sen tästä kopiosta.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne tallentaa jokaisen suosikin tiedostona valitsemaasi kansioon ja päivittää kansion, kun lisäät tai poistat suosikkeja. Jos suosikin alkuperäinen tiedosto ei ole enää saatavilla, voit palauttaa sen tästä kopiosta.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Tämä arkisto on tehty Tyne-sovelluksen uudemmalla versiolla. Päivitä sovellus ja yritä uudelleen.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Tiedostoa ei voi lukea. Valitse Tyne-sovelluksen suosikkiarkisto (.zip) tai linkkiluettelo (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne ei voinut tallentaa kopioita tähän puhelimeen. Yritä uudelleen.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne ei löydä kansiota. Kytke asema uudelleen tai valitse toinen kansio.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne-sovelluksella ei ole lupaa kirjoittaa tähän kansioon. Valitse toinen kansio tai muuta sen oikeuksia.';

  @override
  String get backupCodesGenerateNew => 'Luo uudet koodit';

  @override
  String get backupCodesGenerateNewDescription =>
      'Hanki uudet varakoodit tilin palauttamista varten. Vanhat koodisi lakkaavat toimimasta.';

  @override
  String get backupCodesRegenerateTitle => 'Luo uudet varakoodit';

  @override
  String get backupCodesRegenerateDescription =>
      'Tämä mitätöi nykyiset varakoodisi ja luo uudet.';

  @override
  String get discardChangesTitle => 'Hylätäänkö tallentamattomat muutokset?';

  @override
  String get discardChangesDescription =>
      'Muutoksiasi ei ole tallennettu. Hylättyjä muutoksia ei voi palauttaa.';

  @override
  String get discardChangesKeepEditing => 'Jatka muokkaamista';

  @override
  String get discardChangesConfirm => 'Hylkää muutokset';

  @override
  String personaDraftRestored(String time) {
    return 'Tallentamattomat muutokset palautettiin ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Tallentamattomat muutokset palautettiin ($time), ilman uusia kuvia.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Pysy kirjautuneena useille tileille samanaikaisesti, Tynessä ja muissa instansseissa. Käytössäsi on tilipalkki, tilin vaihto ja yhteinen Saapuneet-näkymä kaikille tileille.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne yhdistää uudelleen. Yritä uudelleen, kun olet taas verkossa.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Yhteys katkesi hetkeksi. Tyne yhdistää sinut takaisin.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne ei vastannut liittymispyyntöön ajoissa.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne ei saanut yhteyttä äänipalvelimeen.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanava voi olla täynnä, tai se voi vaatia uudemman Tyne-version.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne on ruuhkautunut, eikä tiedostoa $filename saatu valmiiksi. Yritä hetken päästä uudelleen.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Tiedostoa $filename ei voitu lähettää. Tyne poistaa kuvista ja videoista piilotiedot, kuten sijainnin, eikä se onnistunut tälle tiedostolle. Kokeile tallentaa uusi kopio PNG- tai JPEG-muodossa.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Tiedostoa $filename ei voitu lähettää. Tyne poistaa kuvista ja videoista piilotiedot, kuten sijainnin, eikä se onnistunut tälle tiedostolle. Kokeile muuntaa se toiseen muotoon.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Säilytä käyttämättömät emojit ja profiilikuvat';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Koskee myös yhteisöjen kuvakkeita.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 vuosi';

  @override
  String get voiceMinimizeOwnPicture => 'Pienennä oma kuvani';

  @override
  String get voiceShowOwnPicture => 'Näytä oma kuvani';
}
