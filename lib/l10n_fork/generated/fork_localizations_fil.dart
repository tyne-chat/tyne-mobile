// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Filipino Pilipino (`fil`).
class ForkLocalizationsFil extends ForkLocalizations {
  ForkLocalizationsFil([String locale = 'fil']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Palitan ang Persona';

  @override
  String get chatAttachmentPanelVoice => 'Boses';

  @override
  String get advancedSettingQuickSwitcherButtonLabel =>
      'Button ng Quick Switcher';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Palitan ang button ng voice message sa kahon ng mensahe ng button ng Quick Switcher para sa mabilis na paglipat';

  @override
  String get userSettingsCheckForUpdates => 'Tingnan kung may update';

  @override
  String get userSettingsCheckingForUpdates => 'Tinitingnan kung may update…';

  @override
  String get userSettingsAppUpToDate => 'Napapanahon ang Tyne';

  @override
  String get userSettingsUpdateAvailableTitle => 'May Bagong Update';

  @override
  String get userSettingsUpdateDownloadAction => 'I-download at I-install';

  @override
  String get userSettingsUpdateInstallAction => 'I-install ang Update';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Dina-download ang update ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Hindi natingnan o na-download ang update.';

  @override
  String get personaSelectTitle => 'Pumili ng Persona';

  @override
  String get personaSettingsHeader => 'Mga Setting ng Persona';

  @override
  String get personaManageAction => 'Pamahalaan';

  @override
  String get personaSearchPlaceholder => 'Maghanap ng persona, tag, panghalip…';

  @override
  String get personaModeManual => 'Mano-mano';

  @override
  String get personaModeLast => 'Huling Ginamit';

  @override
  String get personaModeManualDescription =>
      'Laging nagpapadala bilang napiling persona hangga’t hindi pinapalitan.';

  @override
  String get personaModeLastDescription =>
      'Kusang lumilipat sa personang ginamit sa huli mong mensahe.';

  @override
  String get personaRecentHeader => 'MGA KAMAKAILANG PERSONA';

  @override
  String personaAllHeader(int count) {
    return 'LAHAT NG PERSONA ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'MGA RESULTA NG PAGHAHANAP ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Pangunahing Account (Default)';

  @override
  String get personaEmptyState =>
      'Wala ka pang persona. Gumawa ng isa sa “Pamahalaan ang mga Persona”.';

  @override
  String get personaEmptySearch => 'Walang nakitang tugmang persona.';

  @override
  String get personaEditTitle => 'I-edit ang Persona';

  @override
  String get personaCreateTitle => 'Gumawa ng Persona';

  @override
  String get personaDisplayNameLabel => 'Ipinapakitang Pangalan';

  @override
  String get personaPronounsLabel => 'Mga Panghalip';

  @override
  String get personaPronounsHint => 'hal. they/them';

  @override
  String get personaAliasesLabel => 'Mga alyas';

  @override
  String get personaAliasLabel => 'Alyas';

  @override
  String get personaAliasesHelp =>
      'Iba pang pangalan para mahanap ang personang ito';

  @override
  String personaAddAlias(int count, int max) {
    return 'Magdagdag ng alyas ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Alisin ang alyas';

  @override
  String get personaBioHint => 'Ikuwento sa iba ang tungkol sa personang ito…';

  @override
  String get personaUpdatedToast => 'Na-update ang persona';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Hindi na-update ang persona: $error';
  }

  @override
  String get personaSectionTitle => 'Mga Persona';

  @override
  String get personaDisplayNameHint => 'Pangalan ng persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Nagpapadala bilang $name (tugma sa tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Nagpapadala bilang $name (huling ginamit)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Nagpapadala bilang $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Nagpo-post bilang $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Nagpapadala bilang @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Hindi naipadala: hindi pa naglo-load ang iyong mga persona.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Hindi naipadala: hindi pa naglo-load ang iyong mga persona. Ipadala na lang bilang @$username?';
  }

  @override
  String get personaSendAsAccountAction => 'Ipadala pa rin';

  @override
  String get personaMainAccount => 'Pangunahing account';

  @override
  String get personaEditPersona => 'I-edit ang persona';

  @override
  String get userSettingsNavPersonas => 'Mga Persona';

  @override
  String get personaSettingsDescription =>
      'Itakda ang mode ng aktibong persona at ang sarili mong ipinapakitang tag, at pamahalaan ang bawat persona.';

  @override
  String get personaDisplayTagSection => 'Ipinapakitang Tag';

  @override
  String get personaDisplayTagDescription =>
      'Lalabas ang ipinapakitang tag sa tabi ng pangalan ng bawat persona sa mga mensahe. Kung walang nakatakdang ipinapakitang tag, ipapakita ang larawan sa profile ng iyong account.';

  @override
  String get personaDisplayTagLabel => 'Teksto ng Ipinapakitang Tag';

  @override
  String get personaDisplayTagHint => 'hal. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Icon ng Ipinapakitang Tag';

  @override
  String get personaUploadTagIcon => 'I-upload ang Icon';

  @override
  String get personaChangeTagIcon => 'Palitan ang Icon';

  @override
  String get personaRemoveTagIcon => 'Alisin ang Icon';

  @override
  String get personaChatPreviewTitle => 'Preview ng Chat';

  @override
  String get personaChatPreviewSampleMessage =>
      'Kumusta! Ganito ang hitsura ng mga mensahe kasama ang iyong ipinapakitang tag at aktibong persona.';

  @override
  String get personaListTitle => 'Iyong Mga Persona';

  @override
  String get personaAddButton => 'Magdagdag ng Persona';

  @override
  String get personaActiveBadge => 'Aktibo';

  @override
  String get personaMakeActive => 'Gawing Aktibo';

  @override
  String get personaDeleteTitle => 'I-delete ang Persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Sigurado ka bang gusto mong i-delete ang “$name”? Maibabalik mo ang mga na-delete na persona sa ibang pagkakataon sa Mga Setting › Mga Persona, sa ilalim ng Mga na-delete na persona.';
  }

  @override
  String get personaDeleteConfirm => 'I-delete';

  @override
  String get personaDeletedToast => 'Na-delete ang persona';

  @override
  String get personaCreatedToast => 'Nagawa ang persona';

  @override
  String personaCreateFailedToast(String error) {
    return 'Hindi nagawa ang persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Palitan ang Avatar';

  @override
  String get personaRemoveAvatar => 'Alisin ang Avatar';

  @override
  String get personaUploadAvatar => 'I-upload ang Avatar';

  @override
  String get personaTagsLabel => 'Mga Tag ng Persona';

  @override
  String get personaAutoTagDisabledLabel =>
      'Huwag itugma ang mga tag ng personang ito';

  @override
  String get personaAutoTagDisabledDescription =>
      'Hindi lilipat sa personang ito kapag nag-type ka ng isa sa mga tag na ito. Ipapadala ang tag gaya ng pagkakasulat.';

  @override
  String get personaTagPrefixLabel => 'Unlapi';

  @override
  String get personaTagSuffixLabel => 'Hulapi';

  @override
  String get personaVisibilityLabel => 'Visibility ng Persona';

  @override
  String get personaVisibilityUnlisted => 'Hindi Nakalista';

  @override
  String get personaVisibilityPublic => 'Pampubliko';

  @override
  String get personaVisibilityPrivate => 'Pribado';

  @override
  String get personaNameRequired =>
      'Maglagay ng ipinapakitang pangalan ng persona';

  @override
  String get personaNameTooLong =>
      'Dapat 100 karakter o mas maikli ang ipinapakitang pangalan ng persona';

  @override
  String get personaTagPrefixTooLong =>
      'Dapat 32 karakter o mas maikli ang unlapi ng tag ng persona';

  @override
  String get personaTagSuffixTooLong =>
      'Dapat 32 karakter o mas maikli ang hulapi ng tag ng persona';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Ginagamit na ni “$name” ang tag na “$tag”.';
  }

  @override
  String get chatInsertTimestamp => 'Maglagay ng timestamp';

  @override
  String get chatAttachmentSendVoiceMessage => 'Magpadala ng voice message';

  @override
  String get timestampPickerTitle => 'Maglagay ng Timestamp';

  @override
  String get timestampPickerInsert => 'Ilagay';

  @override
  String get timestampCopied => 'Nakopya ang timestamp';

  @override
  String get timestampPickerTimeLabel => 'Oras';

  @override
  String get timestampPickerDateLabel => 'PETSA';

  @override
  String get timestampPickerTimeSectionLabel => 'ORAS';

  @override
  String get timestampPickerTimezoneLabel => 'TIME ZONE';

  @override
  String get timestampPickerFormatPreviewLabel => 'PREVIEW NG FORMAT';

  @override
  String get timestampPickerNlpPlaceholder =>
      'hal. tomorrow at 3pm, in 2 hours, now';

  @override
  String get timestampPickerSearchTimezones => 'Maghanap ng time zone…';

  @override
  String get userProfileTimezoneSettingLabel => 'Time zone';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Ginagamit para ipakita ang lokal mong oras sa iyong profile.';

  @override
  String get userProfileTimezoneNone => 'Wala';

  @override
  String get chatReactAs => 'Mag-react bilang…';

  @override
  String get emojiCopy => 'Kopyahin ang emoji';

  @override
  String get emojiCopyLink => 'Kopyahin ang link';

  @override
  String get emojiMarkFrequentlyUsed => 'Markahan bilang madalas gamitin';

  @override
  String get emojiUnmarkFrequentlyUsed =>
      'Alisin ang marka bilang madalas gamitin';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Markahan bilang madalas gamitin ng personang ito';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Alisin ang marka bilang madalas gamitin ng personang ito';

  @override
  String get personaSignatureEmojisLabel => 'Mga Natatanging Emoji';

  @override
  String get personaSignatureEmojisDescription =>
      'Kapag nag-react gamit ang natatanging emoji, laging bilang personang ito ang reaksyon, anuman ang aktibong persona.';

  @override
  String get personaAddSignatureEmoji => 'Magdagdag ng Emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Naidagdag na ang emoji na ito bilang natatanging emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Ginagamit na ng personang “$name” ang natatanging emoji na ito';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Alisin ang natatanging emoji';

  @override
  String get signalBarLabel => 'Hanay ng signal';

  @override
  String get signalBarShow => 'Ipakita ang hanay ng signal';

  @override
  String get signalBarHide => 'Itago ang hanay ng signal';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Walang naka-on ng signal na ito';

  @override
  String get signalBarReset => 'I-reset ang signal para sa lahat';

  @override
  String signalBarTurnOff(String name) {
    return 'I-off para kay $name';
  }

  @override
  String get signalBarDmTurnOn => 'I-on ang hanay ng signal';

  @override
  String get signalBarDmTurnOff => 'I-off ang hanay ng signal';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Gamitin ang $domain para sa default na instance, o ang eksaktong URL ng ibang instance.';
  }

  @override
  String get instanceResetToDefault => 'Bumalik sa default na instance';

  @override
  String get personaScopeTitle => 'Saklaw ng Persona';

  @override
  String get personaScopeGlobal => 'Kahit saan';

  @override
  String get personaScopeGlobalDescription =>
      'Iisang persona para sa lahat ng channel.';

  @override
  String get personaScopeChannel => 'Sa bawat channel';

  @override
  String get personaScopeChannelDescription =>
      'May sariling persona ang bawat channel. Nagsisimula ang mga bagong channel bilang iyong account.';

  @override
  String get personaActiveForChannel =>
      'Aktibong persona para sa channel na ito';

  @override
  String get personaPickerChannelOnly => 'Para sa channel na ito lang';

  @override
  String get personaProfilePrivate => 'Pribado ang profile ng personang ito.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Masyadong malaki ang file ng larawan. Pumili ng file na mas maliit sa $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Maghanap sa KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Hindi na-download ang update';

  @override
  String get appUpdateInstallFailed => 'Hindi na-install ang update';

  @override
  String get personaChangeMessageFailed =>
      'Hindi napalitan ang persona ng mensahe';

  @override
  String get personaActiveCleared => 'Inalis ang aktibong persona';

  @override
  String get klipyPoweredBy => 'Pinapagana ng KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Dobleng pares ng tag na “$pattern” sa personang ito';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Magdagdag ng Pares ng Tag ($count/5)';
  }

  @override
  String get personaTagExampleText => 'teksto';

  @override
  String get personaPreviewNameFallback => 'Gumagamit';

  @override
  String get crashReportingConsentSubtitle =>
      'Biglang nagsara ang Tyne. Matutulungan mo kaming ayusin nang mas mabilis ang mga problema kung ibabahagi mo ang anonymous na data tungkol sa mga crash at error.';

  @override
  String get crashReportingSectionDescription =>
      'Tumulong sa pag-ayos ng mga bug sa Tyne sa pamamagitan ng pagbabahagi ng data tungkol sa mga crash at performance. Naka-off ito bilang default.';

  @override
  String get crashReportingDescription =>
      'Napupunta ang mga ulat sa sariling error tracker ng Tyne, kahit naka-sign in ka sa ibang instance. Hindi kasama rito ang mga pangalan ng instance, mga ID, o ang nilalaman ng mga mensahe.';

  @override
  String get instanceStatusSignalLink =>
      'Sumali sa aming Signal chat para sa mga update';

  @override
  String get instanceOutageBody => 'Sinusubukang kumonekta muli…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return 'Kasalukuyang nasa maintenance ang $domain. Kusang kokonekta muli ang Tyne kapag bumalik na ito.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Hindi napatakbo ang /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'May problema ang script nito.';

  @override
  String guildCommandOneLine(String name) {
    return 'Dapat magkasya sa isang linya ang tina-type mo pagkatapos ng /$name.';
  }

  @override
  String get permissionCreateCommands => 'Gumawa ng mga command';

  @override
  String get permissionManageCommands => 'Pamahalaan ang mga command';

  @override
  String get permissionUseExternalCommands =>
      'Gumamit ng mga panlabas na command';

  @override
  String get permissionCreateCommandsDescription =>
      'Gumawa ng mga command para sa komunidad na ito, at i-edit o i-delete ang sarili mong mga command.';

  @override
  String get permissionManageCommandsDescription =>
      'I-edit o i-delete ang mga command ng sinuman sa komunidad na ito.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Gumamit ng mga command mula sa ibang komunidad.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Gumamit ng mga command mula sa ibang komunidad sa channel na ito.';

  @override
  String get guildSettingsCategoryMessageTools => 'Mga Tool sa Mensahe';

  @override
  String get guildSettingsCommands => 'Mga Command';

  @override
  String get guildCommandsLoadFailed => 'Hindi ma-load ang mga command.';

  @override
  String get guildCommandsSubtitle =>
      'Mga mensaheng maipo-post ng mga miyembro sa pag-type ng /name.';

  @override
  String get guildCommandsSlots => 'Mga slot ng command';

  @override
  String get guildCommandsNew => 'Bagong command';

  @override
  String get guildCommandsSearch => 'Maghanap ng command';

  @override
  String get guildCommandsEmptyTitle => 'Walang command';

  @override
  String get guildCommandsEmptyBody =>
      'Wala pang command ang komunidad na ito.';

  @override
  String get guildCommandsSaved => 'Na-save ang mga command';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Hindi na-save ang /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'I-edit ang /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'I-delete ang /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Hindi na ito mababawi. Makikita pa rin sa mga mensaheng ginawa nito kung aling command ang gumawa sa kanila.';

  @override
  String get guildCommandDelete => 'I-delete';

  @override
  String get guildCommandDeleteCommand => 'I-delete ang command';

  @override
  String get guildCommandSectionCommand => 'Command';

  @override
  String get guildCommandName => 'Pangalan';

  @override
  String get guildCommandNameInvalid =>
      'Gumamit ng maliliit na titik, numero, - at _, hanggang 32 karakter.';

  @override
  String get guildCommandNameTaken =>
      'Ginagamit na ng ibang command o ng isang built-in na command ang pangalang ito.';

  @override
  String get guildCommandDescription => 'Paglalarawan';

  @override
  String get guildCommandSectionInput => 'Input';

  @override
  String get guildCommandInputNone => 'Wala';

  @override
  String get guildCommandInputOptional => 'Opsyonal';

  @override
  String get guildCommandInputRequired => 'Kailangan';

  @override
  String get guildCommandHint => 'Pahiwatig';

  @override
  String get guildCommandMessage => 'Mensahe';

  @override
  String get guildCommandInsert => 'Ilagay:';

  @override
  String get guildCommandInsertPerson => 'Taong nagpapatakbo nito';

  @override
  String get guildCommandInsertInput => 'Ang tina-type nila';

  @override
  String get guildCommandPreview => 'Preview';

  @override
  String get guildCommandSampleInput => 'Halimbawang input';

  @override
  String guildCommandMadeWith(String name) {
    return 'Ginawa gamit ang /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Burahin ang laman ng kahon ng mensahe para magamit ang /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Walang maipo-post dito, kaya mabibigo ang command.';

  @override
  String get guildCommandUseScriptEditor => 'Gamitin ang script editor';

  @override
  String get guildCommandUseBasicEditor => 'Gamitin ang simpleng editor';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Patakbuhin ulit';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Walang tag na tinatawag na $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Walang filter na tinatawag na $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return 'Hindi isinara ang $name.';
  }

  @override
  String get guildCommandIssueTooLong => 'Masyadong mahaba ang script.';

  @override
  String get guildCommandIssueTooLarge =>
      'Masyadong maraming teksto ang binubuo ng script.';

  @override
  String get guildCommandIssueTooSlow =>
      'Masyadong natagalan ang pagtakbo ng script.';

  @override
  String get guildCommandIssueInvalid => 'Hindi mabasa ang bahaging ito.';

  @override
  String get guildCommandIssueFailed =>
      'Huminto nang may error ang bahaging ito.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Linya $line, kolum $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Sanggunian sa script';

  @override
  String get guildCommandReferencePerson =>
      'Ang taong nagpapatakbo nito, bilang mention';

  @override
  String get guildCommandReferencePersonName => 'Ang pangalan nila';

  @override
  String get guildCommandReferenceTarget =>
      'Ang unang taong binanggit nila, kung mayroon';

  @override
  String get guildCommandReferenceTargetName => 'Ang pangalan ng taong iyon';

  @override
  String get guildCommandReferenceChannel => 'Ang channel, bilang mention';

  @override
  String get guildCommandReferenceCommunity =>
      'Ang pangalan ng komunidad na ito';

  @override
  String get guildCommandExampleRandom => 'Pumili ng isang opsyon nang random';

  @override
  String get guildCommandExampleDepends =>
      'Baguhin ang mensahe depende sa na-type nila';

  @override
  String get guildCommandExampleOneWord => 'Pumili ng isang salita nang random';

  @override
  String get guildCommandExampleWordForNumber =>
      'Piliin ang salita para sa isang numero';

  @override
  String get guildCommandExampleOrdinal =>
      'Isulat ang numero bilang 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Buong gabay sa script';

  @override
  String get guildCommandCounters => 'Mga counter';

  @override
  String get guildCommandCounterAdd => 'Magdagdag ng counter';

  @override
  String get guildCommandCounterSeparately =>
      'Hiwalay na bilang para sa bawat:';

  @override
  String get guildCommandCounterPersonMentioned => 'Taong binanggit';

  @override
  String get guildCommandCounterChannel => 'Channel';

  @override
  String get guildCommandCounterPersonas =>
      'Bilangin nang hiwalay ang mga persona';

  @override
  String get guildCommandCounterRemove => 'Alisin ang counter';

  @override
  String get guildCommandCounterReset => 'I-reset ang mga bilang';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'I-reset ang mga bilang ng $name? Hindi na ito mababawi.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Gumamit ng maliliit na titik, numero at _, nagsisimula sa titik, at hindi pangalang ginagamit na ng mga script.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Gamitin ito sa script bilang $variable. Nagdadagdag muna ng isa ang bawat pagtakbo, kaya 1 ang mababasa sa unang pagtakbo.';
  }

  @override
  String get notificationsAlertEveryMessageLabel =>
      'Mag-alerto sa bawat mensahe';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Kapag naka-off, isang beses lang mag-aalerto ang abalang usapan, saka tahimik na mag-a-update hanggang basahin mo ito o isara.';

  @override
  String personaGalleryTitle(int count) {
    return 'Mga Persona ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Hanapin sa mga persona ni $name';
  }

  @override
  String get personaGallerySearchOwn => 'Hanapin sa iyong mga persona';

  @override
  String get personaGallerySortBy => 'Ayusin ayon sa';

  @override
  String get personaGallerySortName => 'Pangalan (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Pinakaginagamit';

  @override
  String get personaGallerySortRecentlyUsed => 'Kamakailang ginamit';

  @override
  String get personaGalleryViewGallery => 'Galeriya';

  @override
  String get personaGalleryViewList => 'Listahan';

  @override
  String get personaGalleryViewAvatars => 'Mga avatar';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown sa $total persona';
  }

  @override
  String get personaGalleryNoMatch =>
      'Walang personang tumutugma sa paghahanap mo.';

  @override
  String get personaGalleryLoadFailed => 'Hindi ma-load ang mga persona.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pampublikong persona',
      one: '$count pampublikong persona',
    );
    return 'Nakikita ng iba ang $_temp0.';
  }

  @override
  String get personaGalleryShowHidden =>
      'Ipakita ang hindi nakalista at pribado';

  @override
  String get personaGalleryManage => 'Pamahalaan ang mga persona';

  @override
  String get personaGalleryNonePublic =>
      'Wala pa sa iyong mga persona ang pampubliko. Makikita ng iba ang isang persona dito kapag itinakda mo ang visibility nito sa Pampubliko.';

  @override
  String get personaGalleryNoBio => 'Wala pang bio.';

  @override
  String personaGalleryCreated(String date) {
    return 'Ginawa noong $date';
  }

  @override
  String get personaBulkSelect => 'Pumili';

  @override
  String get personaBulkSelectAll => 'Piliin lahat';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count ang napili';
  }

  @override
  String get personaFilterAll => 'Lahat';

  @override
  String get personaBulkMakePublic => 'Gawing pampubliko';

  @override
  String get personaBulkMakeUnlisted => 'Gawing hindi nakalista';

  @override
  String get personaBulkMakePrivate => 'Gawing pribado';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Gawing pampubliko ang $_temp0?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Gawing pribado ang $_temp0?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'I-delete ang $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Makikita sila ng iba sa iyong listahan ng mga persona at mabubuksan nila ang kanilang mga profile. Puwede mo itong ibalik anumang oras.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Itatago sa iba ang kanilang mga profile. Makikita pa rin ang kanilang pangalan at avatar sa kanilang mga mensahe at reaksyon.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Maibabalik mo ang mga na-delete na persona sa ibang pagkakataon sa Mga Setting › Mga Persona, sa ilalim ng Mga na-delete na persona.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Pampubliko na ang $_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Hindi na nakalista ang $_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Pribado na ang $_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Na-delete ang $_temp0';
  }

  @override
  String get personaBulkFailed => 'Hindi mabago ang mga persona. Subukan ulit.';

  @override
  String get personaFilterEmpty => 'Walang persona dito.';

  @override
  String get personaGalleryChooseFeatured =>
      'Pumili ng mga personang itatampok';

  @override
  String get personaUndo => 'I-undo';

  @override
  String get personaReactionsTitle => 'Ang iyong mga reaksyon';

  @override
  String get personaReactionsEveryoneElse => 'ANG IBA PA';

  @override
  String get personaReactionsCurrent => 'KASALUKUYAN';

  @override
  String get personaReactionsAccount => 'Account';

  @override
  String get personaReactionsSomeoneElse => 'Mag-react bilang ibang tao…';

  @override
  String get personaReactionsDone => 'Tapos na';

  @override
  String get personaSettingsReactionsHeader => 'Mga reaksyon';

  @override
  String get personaSettingsMultiReactions =>
      'Mag-react bilang ilang persona nang sabay-sabay';

  @override
  String get personaDuplicateButton => 'I-duplicate ang Persona';

  @override
  String personaCopyOf(String name) {
    return 'Kopya ng $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chat',
      one: '$count chat',
    );
    return 'Ang mga signal mo kahit saan · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chat',
      one: '$count chat',
    );
    return 'I-set kahit saan ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'I-set ang $label kahit saan';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'I-off lahat';

  @override
  String get signalsEverywhereRestore => 'Ibalik…';

  @override
  String get signalsEverywhereNone =>
      'Wala sa mga signal mo ang naka-on kahit saan.';

  @override
  String get signalsRestoreTitle => 'Ibalik ang mga signal mo?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Ibinabalik ang mga naka-on mo bago mo i-set ang $label kahit saan noong $time. Mag-o-off ang mga naka-on mo roon ngayon.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Ibinabalik ang mga naka-on mo bago mo in-off ang lahat noong $time. Mag-o-off ang mga naka-on mo roon ngayon.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Ibinabalik ang mga naka-on mo bago ang huli mong pagbabalik noong $time. Mag-o-off ang mga naka-on mo roon ngayon.';
  }

  @override
  String get signalsRestoreNow => 'Ngayon';

  @override
  String get signalsRestoreAfter => 'Pagkatapos';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Hindi isinama dahil hindi ka na makakapag-post doon: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Ibalik';

  @override
  String get signalsRestoreUnavailable =>
      'Hindi ma-load kung ano ang babaguhin ng Ibalik. Subukan ulit.';

  @override
  String get signalsRestoreNothing => 'Walang maibabalik.';

  @override
  String get signalsProfileMenu => 'Mga signal';

  @override
  String get signalsEverywhereTurnOffChat => 'I-off ang mga signal';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Ibinabalik ang mga naka-on mo bago ang huli mong pagbabago kahit saan noong $time. Mag-o-off ang mga naka-on mo roon ngayon.';
  }

  @override
  String get personaCopyBadge => 'Bagong Persona';

  @override
  String get deletedPersonasTitle => 'Mga na-delete na persona';

  @override
  String get deletedPersonasDescription =>
      'Makikita pa rin ang mga na-delete na persona sa kanilang mga lumang mensahe, pero walang makakapili sa kanila at hindi sila binibilang sa iyong limitasyon. Kapag ibinalik mo ang isa, babalik ang parehong persona, kasama ang kasaysayan nito.';

  @override
  String get deletedPersonasShow => 'Ipakita ang mga na-delete na persona';

  @override
  String get deletedPersonasLoadFailed =>
      'Hindi ma-load ang mga na-delete na persona.';

  @override
  String get deletedPersonasEmpty => 'Walang na-delete na persona.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Na-delete noong $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nagamit nang $count beses',
      one: 'Nagamit nang $count beses',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Ibalik';

  @override
  String personaRestored(String name) {
    return 'Bumalik na si $name.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Bumalik nang wala ang $items: nasa ibang persona na ang mga ito.';
  }

  @override
  String get personaRestoreFailed => 'Hindi naibalik ang persona.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Ibalik si $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Pinapanatili ng mga sticker ang sarili nilang laki, hanggang 2048 pixel sa bawat gilid, at dapat ay mas maliit sa $maxSize. Awtomatikong pinapaliit at kino-compress ang mas malalaking static na larawan. Dapat ay pasok na sa limitasyon ang mga animated na sticker at SVG.';
  }

  @override
  String get importedUserTag => 'Inangkat';

  @override
  String get importedUserTooltip =>
      'Pansamantalang account para sa taong wala sa Tyne: in-import ang mga mensaheng ito mula sa Discord.';

  @override
  String importedDmBarrier(String name) {
    return 'Wala si $name sa Tyne: in-import ang usapang ito mula sa Discord, at hindi na maaabot ng mga bagong mensahe.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Ayusin at ipangkat';

  @override
  String get guildEmojiSortName => 'Pangalan (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Kamakailang idinagdag';

  @override
  String get guildEmojiGroupSplit => 'Hiwalay ang hindi animated at animated';

  @override
  String get guildEmojiGroupTogether => 'Lahat sa iisang listahan';

  @override
  String guildEmojiAllSection(int count) {
    return 'Mga emoji ($count)';
  }

  @override
  String get forwardAs => 'I-forward bilang';

  @override
  String forwardAsName(String name) {
    return 'I-forward bilang $name';
  }

  @override
  String get personaGroupNew => 'Bagong grupo';

  @override
  String get personaGroupNameLabel => 'Pangalan ng grupo';

  @override
  String get personaGroupCreate => 'Gumawa ng grupo';

  @override
  String get personaGroupRename => 'Palitan ang pangalan ng grupo';

  @override
  String get personaGroupDelete => 'I-delete ang grupo';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'I-delete ang grupong \"$name\"? Mananatili ang mga persona rito.';
  }

  @override
  String get personaGroupNone => 'Wala sa grupo';

  @override
  String get personaGroups => 'Mga grupo';

  @override
  String get personaGroupAddTo => 'Idagdag sa grupo';

  @override
  String get personaGroupNewEllipsis => 'Bagong grupo…';

  @override
  String get personaGroupSelectMembers => 'Piliin ang mga persona rito';

  @override
  String get personaGroupsDone => 'Tapos na';

  @override
  String personaGroupOptions(String name) {
    return 'Mga opsyon para sa $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Alisin sa “$name”';
  }

  @override
  String get personaGroupFailed => 'Hindi mabago ang mga grupo. Subukan ulit.';

  @override
  String get personaMentionableByLabel => 'Sino ang puwedeng mag-mention';

  @override
  String get personaMentionableByEveryone => 'Lahat';

  @override
  String get personaMentionableBySelf => 'Ikaw lang';

  @override
  String get personaMentionableByNobody => 'Walang sinuman';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Mahahanap ng sinuman ang personang ito kapag nag-type ng @ o naghanap.';

  @override
  String get personaMentionableBySelfDescription =>
      'Ang account mo lang ang nakakahanap nito kapag nag-type ng @ o naghanap.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Wala sa mga mungkahi ng @ at sa mga filter ng paghahanap, pati sa iyo. Puwede pa rin itong magsalita, at sinusunod ng profile nito ang visibility.';

  @override
  String get personaMentionableByFollows =>
      'Sinusunod ang visibility hangga\'t wala kang pinipili.';

  @override
  String get personaMentionableByFollowVisibility => 'Sundin ang visibility';

  @override
  String get personaBulkMentions => 'Mga mention';

  @override
  String get personaBulkMentionsEveryone => 'Payagan ang mention ng lahat';

  @override
  String get personaBulkMentionsSelf => 'Payagan ang mention mo lang';

  @override
  String get personaBulkMentionsNobody =>
      'Huwag payagan ang mention ng sinuman';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Puwede nang i-mention ng lahat ang $_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Ikaw na lang ang puwedeng mag-mention sa $_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Hindi na puwedeng i-mention ng sinuman ang $_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return 'Sinusunod na ng mga mention ng $_temp0 ang visibility';
  }

  @override
  String get personaNotMentionable =>
      'Walang nakakakita sa personang ito sa mga mungkahi ng mention';

  @override
  String get bookmarkRemoveConfirmDescription => 'Alisin ang bookmark na ito?';

  @override
  String get chatAudioViewCover => 'Tingnan ang cover';

  @override
  String get mediaViewerShowControls => 'Ipakita ang mga kontrol';

  @override
  String get mediaViewerHideControls => 'Itago ang mga kontrol';

  @override
  String get personaBlockButton => 'I-block';

  @override
  String get personaUnblockButton => 'I-unblock';

  @override
  String get personaBlockConfirmTitle => 'I-block ang persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'I-block si $personaName? Itatago ang mga mensahe nila, gaya ng sa naka-block na user. Hindi maaapektuhan ang ibang persona ni $ownerName.';
  }

  @override
  String get personaUnblockConfirmTitle => 'I-unblock ang persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'I-unblock si $personaName?';
  }

  @override
  String get personaBlockFailed => 'Hindi ma-block ang persona. Subukan ulit.';

  @override
  String get personaUnblockFailed =>
      'Hindi ma-unblock ang persona. Subukan ulit.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Magdagdag ng espasyo pagkatapos ng emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'I-off para magkadikit ang mga emoji, para sa mga larawang binubuo ng ilang emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword =>
      'espasyo pagkatapos ng emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Patakaran sa privacy ng Tyne app';

  @override
  String get gatewayOfflineToastTyne =>
      'Offline ka. Kusang kokonekta muli ang Tyne kapag online ka na ulit.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Naka-off ang 18+ na nilalaman sa iPhone at iPad. Para makita rito ang mga komunidad at channel na may markang 18+, buksan ang Tyne sa web o sa desktop, pumunta sa \"Privacy\" sa mga setting mo at i-on ang \"Payagan ang 18+ na nilalaman sa iPhone at iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Para mapili ang \"Show\" dito, buksan ang Tyne sa web o sa desktop, pumunta sa \"Privacy\" sa mga setting mo at i-on ang \"Payagan ang 18+ na nilalaman sa iPhone at iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Mukhang gumagamit ka ng $processor. Kapag pinatungan pa ng processing ng Tyne, puwedeng magkaroon ng pumping o distortion. Ipinapasa ng Direct input ang audio mo nang walang binabago.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Limitado ang paghahatid sa background. Payagan ang Tyne na tumakbo sa background para dumating sa oras ang mga notification';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Kasama sa mga ulat ang mga crash log, error, data ng performance, tagal ng mga network request, at ang mga screen at tap na humantong sa problema, na naka-link sa isang random na ID para sa install na ito. Hindi kailanman kasama rito ang nilalaman ng mga mensahe, at sa sariling error tracker lang ng Tyne napupunta ang mga ito. Puwede mo itong i-off anumang oras.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Luma na ang instance na ito para sa app na ito. Hilingin sa nagpapatakbo ng $domain na i-update ito.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return 'Mas bagong bersyon ng server ang gamit ng $domain kaysa sa kayang suportahan ng app na ito. I-update ang app, tapos subukan ulit.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return 'Hindi gumagamit ng secure na koneksyon (https) ang $domain. Sa mga instance lang na nasa local network mo kumokonekta ang Tyne gamit ang http.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Buksan muna ang Tyne at mag-sign in.';

  @override
  String get assistantNotFoundTyne => 'Hindi iyon mahanap ng Tyne.';

  @override
  String get assistantFailedTyne => 'Hindi iyon matapos ng Tyne.';

  @override
  String get assistantOkOpenedTyne => 'Binubuksan ang Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Hihingin ng Tyne ang PIN mo kapag nasa background na ito nang kasintagal ng oras na pinili mo. Nalalapat ang app lock sa bawat account sa device na ito.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Magbubukas ang Tyne nang hindi hinihingi ang PIN mo.';

  @override
  String get appLockUnlockTitleTyne => 'I-unlock ang Tyne';

  @override
  String get appLockBiometricReasonTyne => 'I-unlock ang Tyne';

  @override
  String get appLockRowDescriptionTyne =>
      'Mangailangan ng PIN para mabuksan ang Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Naka-on. Agad na nagla-lock kapag umalis ka sa Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Mangailangan ng PIN o $method para mabuksan ang Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Hindi pa puwedeng sumali sa stage na ito mula sa koneksyong ito. I-restart ang Tyne at subukan ulit.';

  @override
  String messageA11yAccount(String name) {
    return 'Pangunahing account: $name';
  }

  @override
  String get personaRemoveTagPair => 'Alisin ang pares ng tag';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Sine-save ng Tyne ang bawat favorite bilang file sa phone na ito at ina-update ang mga kopya kapag nagdagdag o nag-alis ka ng favorite. Kung hindi na available ang orihinal na file ng isang favorite, maaari mo itong i-restore mula sa kopyang ito.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Sine-save ng Tyne ang bawat favorite bilang file sa folder na pipiliin mo at ina-update ang folder kapag nagdagdag o nag-alis ka ng favorite. Kung hindi na available ang orihinal na file ng isang favorite, maaari mo itong i-restore mula sa kopyang ito.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Ginawa ang archive na ito ng mas bagong bersyon ng Tyne. I-update ang app at subukan ulit.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Hindi mabasa ang file na iyan. Pumili ng archive ng mga favorite ng Tyne (.zip) o listahan ng mga link (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Hindi ma-save ng Tyne ang mga kopya sa phone na ito. Subukan ulit.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Hindi mahanap ng Tyne ang folder. Ikonekta ulit ang drive o pumili ng ibang folder.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Walang pahintulot ang Tyne na magsulat sa folder na ito. Pumili ng ibang folder o baguhin ang mga pahintulot nito.';

  @override
  String get backupCodesGenerateNew => 'Gumawa ng mga bagong code';

  @override
  String get backupCodesGenerateNewDescription =>
      'Kumuha ng bagong set ng mga backup code para sa pag-recover ng account. Hindi na gagana ang mga luma mong code.';

  @override
  String get backupCodesRegenerateTitle => 'Gumawa ulit ng mga backup code';

  @override
  String get backupCodesRegenerateDescription =>
      'Hindi na gagana ang kasalukuyan mong mga backup code at gagawa ng mga bago.';

  @override
  String get discardChangesTitle =>
      'I-discard ang mga hindi na-save na pagbabago?';

  @override
  String get discardChangesDescription =>
      'Hindi pa na-save ang mga pagbabago mo. Kapag na-discard, hindi na ito maibabalik.';

  @override
  String get discardChangesKeepEditing => 'Ituloy ang pag-edit';

  @override
  String get discardChangesConfirm => 'I-discard ang mga pagbabago';

  @override
  String personaDraftRestored(String time) {
    return 'Naibalik ang mga hindi na-save na pagbabago ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Naibalik ang mga hindi na-save na pagbabago ($time), maliban sa mga bagong larawan.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Manatiling naka-sign in sa maraming account nang sabay, sa Tyne at sa ibang mga instance, na may account bar, pampalit ng account, at iisang inbox para sa lahat ng ito.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Kumokonekta muli ang Tyne. Subukan ulit kapag online ka na.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Saglit na naputol ang koneksyon. Ibinabalik ka na ng Tyne.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Hindi agad sumagot ang Tyne sa pagsali mo.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Hindi maabot ng Tyne ang voice server.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Baka puno na ang channel, o kailangan nito ng mas bagong bersyon ng Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Abala ang Tyne at hindi naihanda ang $filename. Subukan ulit maya-maya.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return 'Hindi naipadala ang $filename. Inaalis ng Tyne ang mga nakatagong detalye gaya ng lokasyon sa mga larawan at video, at hindi ito nagawa para sa file na ito. Subukang mag-save ng bagong kopya bilang PNG o JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return 'Hindi naipadala ang $filename. Inaalis ng Tyne ang mga nakatagong detalye gaya ng lokasyon sa mga larawan at video, at hindi ito nagawa para sa file na ito. Subukan itong i-convert sa ibang format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Panatilihin ang mga hindi nagamit na emoji at avatar nang';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Kasama ang mga icon ng komunidad.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 taon';

  @override
  String get voiceMinimizeOwnPicture => 'I-minimize ang sarili kong larawan';

  @override
  String get voiceShowOwnPicture => 'Ipakita ang sarili kong larawan';
}
