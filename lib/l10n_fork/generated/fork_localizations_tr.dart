// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class ForkLocalizationsTr extends ForkLocalizations {
  ForkLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Personayı değiştir';

  @override
  String get chatAttachmentPanelVoice => 'Sesli';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Hızlı Geçiş düğmesi';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Daha hızlı gezinme için metin girişindeki sesli mesaj düğmesini Hızlı Geçiş ile değiştirin';

  @override
  String get userSettingsCheckForUpdates => 'Güncellemeleri kontrol et';

  @override
  String get userSettingsCheckingForUpdates =>
      'Güncellemeler kontrol ediliyor…';

  @override
  String get userSettingsAppUpToDate => 'Tyne güncel';

  @override
  String get userSettingsUpdateAvailableTitle => 'Güncelleme Mevcut';

  @override
  String get userSettingsUpdateDownloadAction => 'İndir ve Yükle';

  @override
  String get userSettingsUpdateInstallAction => 'Güncellemeyi Yükle';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Güncelleme indiriliyor (%$percent)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Güncelleme kontrol edilemedi veya indirilemedi.';

  @override
  String get personaSelectTitle => 'Persona Seç';

  @override
  String get personaSettingsHeader => 'Persona Ayarları';

  @override
  String get personaManageAction => 'Yönet';

  @override
  String get personaSearchPlaceholder =>
      'Personaları, etiketleri, zamirleri ara...';

  @override
  String get personaModeManual => 'Manuel';

  @override
  String get personaModeLast => 'Son kullanılan';

  @override
  String get personaModeManualDescription =>
      'Değiştirilene kadar her zaman seçilen persona olarak gönderir.';

  @override
  String get personaModeLastDescription =>
      'Son mesajınızda kullanılan personaya otomatik olarak geçer.';

  @override
  String get personaRecentHeader => 'SON PERSONALAR';

  @override
  String personaAllHeader(int count) {
    return 'TÜM PERSONALAR ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'ARAMA SONUÇLARI ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Kök hesap (Varsayılan)';

  @override
  String get personaEmptyState =>
      'Henüz yapılandırılmış persona yok. Personaları Yönet üzerinden bir tane oluşturun.';

  @override
  String get personaEmptySearch => 'Eşleşen persona bulunamadı.';

  @override
  String get personaEditTitle => 'Personayı Düzenle';

  @override
  String get personaCreateTitle => 'Persona Oluştur';

  @override
  String get personaDisplayNameLabel => 'Görünen Ad';

  @override
  String get personaPronounsLabel => 'Zamirler';

  @override
  String get personaPronounsHint => 'örn. o/onlar';

  @override
  String get personaAliasesLabel => 'Takma adlar';

  @override
  String get personaAliasLabel => 'Takma ad';

  @override
  String get personaAliasesHelp => 'Bu personayı bulmak için başka adlar';

  @override
  String personaAddAlias(int count, int max) {
    return 'Takma ad ekle ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Takma adı kaldır';

  @override
  String get personaBioHint => 'Diğerlerine bu personadan bahset...';

  @override
  String get personaUpdatedToast => 'Persona güncellendi';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Persona güncellenemedi: $error';
  }

  @override
  String get personaSectionTitle => 'Personalar';

  @override
  String get personaDisplayNameHint => 'Persona adı';

  @override
  String personaSendingAsTag(String name) {
    return '$name olarak gönderiliyor (Etiketle eşleşti)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return '$name olarak gönderiliyor (Kilitli)';
  }

  @override
  String personaSendingAs(String name) {
    return '$name olarak gönderiliyor';
  }

  @override
  String personaPostingAs(String name) {
    return '$name olarak gönderi paylaşılıyor';
  }

  @override
  String personaSendingAsRoot(String username) {
    return '@$username olarak gönderiliyor';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Gönderilmedi: Personaların henüz yüklenmedi.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Gönderilmedi: Personaların henüz yüklenmedi. Bunun yerine @$username olarak gönderilsin mi?';
  }

  @override
  String get personaSendAsAccountAction => 'Yine de gönder';

  @override
  String get personaMainAccount => 'Ana hesap';

  @override
  String get personaEditPersona => 'Personayı düzenle';

  @override
  String get userSettingsNavPersonas => 'Personalar';

  @override
  String get personaSettingsDescription =>
      'Aktif persona modunuzu, özel görünen etiketinizi yapılandırın ve ayrı ayrı personaları yönetin.';

  @override
  String get personaDisplayTagSection => 'Görünen Etiket';

  @override
  String get personaDisplayTagDescription =>
      'Görünen etiket, mesajlardaki tüm persona adlarının yanında görünür. Eğer görünen etiket ayarlanmazsa hesap profil resminiz gösterilir.';

  @override
  String get personaDisplayTagLabel => 'Görünen Etiket Metni';

  @override
  String get personaDisplayTagHint => 'örn. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Görünen Etiket Simgesi';

  @override
  String get personaUploadTagIcon => 'Simge yükle';

  @override
  String get personaChangeTagIcon => 'Simgeyi değiştir';

  @override
  String get personaRemoveTagIcon => 'Simgeyi kaldır';

  @override
  String get personaChatPreviewTitle => 'Sohbet Önizlemesi';

  @override
  String get personaChatPreviewSampleMessage =>
      'Merhaba! Bu, görünen etiketiniz ve aktif personanızla mesajların nasıl görüneceğinin bir önizlemesidir.';

  @override
  String get personaListTitle => 'Yapılandırılmış Personalar';

  @override
  String get personaAddButton => 'Persona ekle';

  @override
  String get personaActiveBadge => 'Aktif';

  @override
  String get personaMakeActive => 'Aktif yap';

  @override
  String get personaDeleteTitle => 'Personayı Sil';

  @override
  String personaDeleteMessage(String name) {
    return '\"$name\" adlı personayı silmek istediğinizden emin misiniz? Silinen personaları daha sonra Ayarlar › Personalar\'daki Silinen personalar bölümünden geri yükleyebilirsiniz.';
  }

  @override
  String get personaDeleteConfirm => 'Sil';

  @override
  String get personaDeletedToast => 'Persona silindi';

  @override
  String get personaCreatedToast => 'Persona oluşturuldu';

  @override
  String personaCreateFailedToast(String error) {
    return 'Persona oluşturulamadı: $error';
  }

  @override
  String get personaChangeAvatar => 'Avatarı Değiştir';

  @override
  String get personaRemoveAvatar => 'Avatarı Kaldır';

  @override
  String get personaUploadAvatar => 'Avatar Yükle';

  @override
  String get personaTagsLabel => 'Persona Etiketleri';

  @override
  String get personaAutoTagDisabledLabel =>
      'Bu personanın etiketlerini eşleştirme';

  @override
  String get personaAutoTagDisabledDescription =>
      'Bu etiketlerden birini yazmak bu personaya geçmez. Etiket yazıldığı gibi gönderilir.';

  @override
  String get personaTagPrefixLabel => 'Önek';

  @override
  String get personaTagSuffixLabel => 'Sonek';

  @override
  String get personaVisibilityLabel => 'Görünürlük';

  @override
  String get personaVisibilityUnlisted => 'Liste dışı';

  @override
  String get personaVisibilityPublic => 'Herkese açık';

  @override
  String get personaVisibilityPrivate => 'Gizli';

  @override
  String get personaNameRequired => 'Lütfen bir persona görünen adı girin';

  @override
  String get personaNameTooLong =>
      'Persona görünen adı en fazla 100 karakter olmalıdır';

  @override
  String get personaTagPrefixTooLong =>
      'Persona etiket öneki en fazla 32 karakter olmalıdır';

  @override
  String get personaTagSuffixTooLong =>
      'Persona etiket soneki en fazla 32 karakter olmalıdır';

  @override
  String personaTagCollisionError(String tag, String name) {
    return '\'$tag\' etiketi zaten \'$name\' tarafından kullanılıyor.';
  }

  @override
  String get chatInsertTimestamp => 'Zaman damgası ekle';

  @override
  String get chatAttachmentSendVoiceMessage => 'Sesli mesaj gönder';

  @override
  String get timestampPickerTitle => 'Zaman damgası ekle';

  @override
  String get timestampPickerInsert => 'Ekle';

  @override
  String get timestampCopied => 'Zaman damgası kopyalandı';

  @override
  String get timestampPickerTimeLabel => 'Saat';

  @override
  String get timestampPickerDateLabel => 'TARİH';

  @override
  String get timestampPickerTimeSectionLabel => 'SAAT';

  @override
  String get timestampPickerTimezoneLabel => 'SAAT DİLİMİ';

  @override
  String get timestampPickerFormatPreviewLabel => 'BİÇİM ÖNİZLEMESİ';

  @override
  String get timestampPickerNlpPlaceholder =>
      'örn. yarın saat 15:00\'te, 2 saat sonra, şimdi';

  @override
  String get timestampPickerSearchTimezones => 'Saat dilimlerini ara...';

  @override
  String get userProfileTimezoneSettingLabel => 'Saat dilimi';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Profilinizde yerel saatinizi göstermek için kullanılır.';

  @override
  String get userProfileTimezoneNone => 'Yok';

  @override
  String get chatReactAs => 'Farklı bir profil olarak tepki ver...';

  @override
  String get emojiCopy => 'Emoji kopyala';

  @override
  String get emojiCopyLink => 'Bağlantıyı kopyala';

  @override
  String get emojiMarkFrequentlyUsed => 'Sık kullanılan olarak işaretle';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Sık kullanılan işaretini kaldır';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Bu persona için sık kullanılan olarak işaretle';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Bu persona için sık kullanılan işaretini kaldır';

  @override
  String get personaSignatureEmojisLabel => 'İmza Emojileri';

  @override
  String get personaSignatureEmojisDescription =>
      'İmza emojisiyle tepki vermek, etkin personadan bağımsız olarak her zaman bu persona olarak tepki verir.';

  @override
  String get personaAddSignatureEmoji => 'Emoji Ekle';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Bu emoji zaten imza emojisi olarak eklenmiş';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'İmza emojisi zaten \"$name\" personası tarafından kullanılıyor';
  }

  @override
  String get personaRemoveSignatureEmoji => 'İmza emojisini kaldır';

  @override
  String get signalBarLabel => 'Sinyal Çubuğu';

  @override
  String get signalBarShow => 'Sinyal çubuğunu göster';

  @override
  String get signalBarHide => 'Sinyal çubuğunu gizle';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Bu sinyali açan kimse yok';

  @override
  String get signalBarReset => 'Sinyali herkes için sıfırla';

  @override
  String signalBarTurnOff(String name) {
    return '$name adına kapat';
  }

  @override
  String get signalBarDmTurnOn => 'Sinyal çubuğunu aç';

  @override
  String get signalBarDmTurnOff => 'Sinyal çubuğunu kapat';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Varsayılan sunucu için $domain adresini veya başka bir sunucunun tam URL’sini kullanın.';
  }

  @override
  String get instanceResetToDefault => 'Varsayılan sunucuya sıfırla';

  @override
  String get personaScopeTitle => 'Personanın geçerli olduğu yer';

  @override
  String get personaScopeGlobal => 'Her Yerde';

  @override
  String get personaScopeGlobalDescription => 'Tüm kanallar için tek persona.';

  @override
  String get personaScopeChannel => 'Her kanalda';

  @override
  String get personaScopeChannelDescription =>
      'Her kanal kendi personasını korur. Yeni kanallar hesabınla başlar.';

  @override
  String get personaActiveForChannel => 'Bu kanal için etkin persona';

  @override
  String get personaPickerChannelOnly => 'Yalnızca bu kanal için';

  @override
  String get personaProfilePrivate => 'Bu personanın profili özel.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Görüntü dosyası çok büyük. Lütfen $maxSize\'tan küçük bir dosya seçin.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'KLIPY\'de ara';

  @override
  String get appUpdateDownloadFailed => 'Güncelleme indirilemedi';

  @override
  String get appUpdateInstallFailed => 'Güncelleme yüklenemedi';

  @override
  String get personaChangeMessageFailed => 'Mesajın personası değiştirilemedi';

  @override
  String get personaActiveCleared => 'Etkin persona temizlendi';

  @override
  String get klipyPoweredBy => 'KLIPY tarafından desteklenmektedir';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Bu personada yinelenen \'$pattern\' etiket çifti';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Etiket çifti ekle ($count/5)';
  }

  @override
  String get personaTagExampleText => 'metin';

  @override
  String get personaPreviewNameFallback => 'Kullanıcı';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne beklenmedik şekilde kapandı. Anonim çökme ve hata verilerini paylaşmak, sorunları daha hızlı düzeltmemize yardımcı olur.';

  @override
  String get crashReportingSectionDescription =>
      'Çökme ve performans verilerini paylaşarak Tyne uygulamasındaki hataların düzeltilmesine yardım edin. Varsayılan olarak kapalıdır.';

  @override
  String get crashReportingDescription =>
      'Raporlar, başka bir sunucuda oturum açılmış olsa bile Tyne uygulamasının kendi hata izleyicisine gönderilir. Sunucu adları, kimlikler veya mesaj içerikleri dahil edilmez.';

  @override
  String get instanceStatusSignalLink =>
      'Güncellemeler için Signal sohbetimize katılın';

  @override
  String get instanceOutageBody => 'Yeniden bağlanmaya çalışılıyor…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain bakımda. Tekrar erişilebilir olduğunda Tyne kendiliğinden yeniden bağlanır.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return '/$name çalıştırılamadı: $detail';
  }

  @override
  String get guildCommandBroken => 'Betiğinde bir sorun var.';

  @override
  String guildCommandOneLine(String name) {
    return '/$name komutundan sonra yazdığınız metin tek satıra sığmalı.';
  }

  @override
  String get permissionCreateCommands => 'Komut oluştur';

  @override
  String get permissionManageCommands => 'Komutları yönet';

  @override
  String get permissionUseExternalCommands => 'Harici komutları kullan';

  @override
  String get permissionCreateCommandsDescription =>
      'Bu topluluk için komut oluşturun ve kendi komutlarınızı düzenleyin veya silin.';

  @override
  String get permissionManageCommandsDescription =>
      'Bu topluluktaki herkesin komutlarını düzenleyin veya silin.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Diğer toplulukların komutlarını kullanın.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Bu kanalda diğer toplulukların komutlarını kullanın.';

  @override
  String get guildSettingsCategoryMessageTools => 'Mesaj Araçları';

  @override
  String get guildSettingsCommands => 'Komutlar';

  @override
  String get guildCommandsLoadFailed => 'Komutlar yüklenemedi.';

  @override
  String get guildCommandsSubtitle =>
      'Üyelerin /name yazarak gönderebileceği mesajlar.';

  @override
  String get guildCommandsSlots => 'Komut yuvaları';

  @override
  String get guildCommandsNew => 'Yeni komut';

  @override
  String get guildCommandsSearch => 'Komutları ara';

  @override
  String get guildCommandsEmptyTitle => 'Komut yok';

  @override
  String get guildCommandsEmptyBody => 'Bu topluluğun henüz komutu yok.';

  @override
  String get guildCommandsSaved => 'Komutlar kaydedildi';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return '/$name kaydedilemedi: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return '/$name komutunu düzenle';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '/$name silinsin mi?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Bu işlem geri alınamaz. Bu komutla yapılan mesajlar, onları hangi komutun yaptığını göstermeye devam eder.';

  @override
  String get guildCommandDelete => 'Sil';

  @override
  String get guildCommandDeleteCommand => 'Komutu sil';

  @override
  String get guildCommandSectionCommand => 'Komut';

  @override
  String get guildCommandName => 'Ad';

  @override
  String get guildCommandNameInvalid =>
      'Küçük harf, rakam, - ve _ kullanın; en fazla 32 karakter.';

  @override
  String get guildCommandNameTaken =>
      'Başka bir komut veya yerleşik bir komut zaten bu ada sahip.';

  @override
  String get guildCommandDescription => 'Açıklama';

  @override
  String get guildCommandSectionInput => 'Giriş';

  @override
  String get guildCommandInputNone => 'Yok';

  @override
  String get guildCommandInputOptional => 'İsteğe bağlı';

  @override
  String get guildCommandInputRequired => 'Gerekli';

  @override
  String get guildCommandHint => 'İpucu';

  @override
  String get guildCommandMessage => 'Mesaj';

  @override
  String get guildCommandInsert => 'Ekle:';

  @override
  String get guildCommandInsertPerson => 'Kullanan kişi';

  @override
  String get guildCommandInsertInput => 'Yazdıkları';

  @override
  String get guildCommandPreview => 'Önizle';

  @override
  String get guildCommandSampleInput => 'Örnek girdi';

  @override
  String guildCommandMadeWith(String name) {
    return '/$name ile yapıldı';
  }

  @override
  String guildCommandClearBox(String name) {
    return '/$name komutunu kullanmak için mesaj kutusunu boşaltın';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Bu hiçbir şey göndermez, bu yüzden komut başarısız olur.';

  @override
  String get guildCommandUseScriptEditor => 'Betik düzenleyicisini kullan';

  @override
  String get guildCommandUseBasicEditor => 'Temel düzenleyiciyi kullan';

  @override
  String get guildCommandScript => 'Betik';

  @override
  String get guildCommandRunAgain => 'Yeniden çalıştır';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return '$name adında bir etiket yok.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return '$name adında bir filtre yok.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name hiç kapatılmıyor.';
  }

  @override
  String get guildCommandIssueTooLong => 'Betik çok uzun.';

  @override
  String get guildCommandIssueTooLarge => 'Betik çok fazla metin oluşturuyor.';

  @override
  String get guildCommandIssueTooSlow => 'Betiğin çalışması çok uzun sürdü.';

  @override
  String get guildCommandIssueInvalid => 'Bu bölüm okunamıyor.';

  @override
  String get guildCommandIssueFailed => 'Bu bölüm bir hatayla durdu.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Satır $line, sütun $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Betik kılavuzu';

  @override
  String get guildCommandReferencePerson => 'Bahsetme olarak kullanan kişi';

  @override
  String get guildCommandReferencePersonName => 'Kullanan kişinin adı';

  @override
  String get guildCommandReferenceTarget => 'Bahsettikleri ilk kişi, varsa';

  @override
  String get guildCommandReferenceTargetName => 'O kişinin adı';

  @override
  String get guildCommandReferenceChannel => 'Bahsetme olarak kanal';

  @override
  String get guildCommandReferenceCommunity => 'Bu topluluğun adı';

  @override
  String get guildCommandExampleRandom => 'Rastgele bir seçenek seç';

  @override
  String get guildCommandExampleDepends => 'Mesajı yazdıklarına göre değiştir';

  @override
  String get guildCommandExampleOneWord => 'Rastgele bir kelime seç';

  @override
  String get guildCommandExampleWordForNumber => 'Sayıya uygun kelimeyi seç';

  @override
  String get guildCommandExampleOrdinal => 'Sayıyı 1st, 2nd, 3rd şeklinde yaz';

  @override
  String get guildCommandFullGuide => 'Tam betik kılavuzu';

  @override
  String get guildCommandCounters => 'Sayaçlar';

  @override
  String get guildCommandCounterAdd => 'Sayaç ekle';

  @override
  String get guildCommandCounterSeparately => 'Her biri için ayrı say:';

  @override
  String get guildCommandCounterPersonMentioned => 'Bahsedilen kişi';

  @override
  String get guildCommandCounterChannel => 'Kanal';

  @override
  String get guildCommandCounterPersonas => 'Personaları ayrı say';

  @override
  String get guildCommandCounterRemove => 'Sayacı kaldır';

  @override
  String get guildCommandCounterReset => 'Sayıları sıfırla';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '$name sayıları sıfırlansın mı? Bu işlem geri alınamaz.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Küçük harf, rakam ve _ kullan, harfle başla ve betiklerin zaten kullandığı bir ad seçme.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Betikte $variable olarak kullan. Her çalıştırma önce bir ekler, yani ilk çalıştırma 1 okur.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Her mesajda uyar';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Kapalıyken, hareketli bir sohbet yalnızca bir kez uyarır, ardından siz okuyana veya kapatana kadar sessizce güncellenir.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personalar ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return '$name adlı kişinin personalarında ara';
  }

  @override
  String get personaGallerySearchOwn => 'Personalarında ara';

  @override
  String get personaGallerySortBy => 'Sıralama ölçütü';

  @override
  String get personaGallerySortName => 'Ad (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'En çok kullanılanlar';

  @override
  String get personaGallerySortRecentlyUsed => 'Son kullanılanlar';

  @override
  String get personaGalleryViewGallery => 'Galeri';

  @override
  String get personaGalleryViewList => 'Liste';

  @override
  String get personaGalleryViewAvatars => 'Avatarlar';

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
    return '$shown/$total persona';
  }

  @override
  String get personaGalleryNoMatch => 'Aramanla eşleşen persona yok.';

  @override
  String get personaGalleryLoadFailed => 'Personalar yüklenemedi.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herkese açık persona',
      one: '$count herkese açık persona',
    );
    return 'Diğerleri $_temp0 görüyor.';
  }

  @override
  String get personaGalleryShowHidden => 'Liste dışı ve gizli olanları göster';

  @override
  String get personaGalleryManage => 'Personaları yönet';

  @override
  String get personaGalleryNonePublic =>
      'Personalarından hiçbiri henüz herkese açık değil. Bir personanın görünürlüğünü Herkese açık yaptığında diğerleri onu burada görür.';

  @override
  String get personaGalleryNoBio => 'Henüz biyografi yok.';

  @override
  String personaGalleryCreated(String date) {
    return '$date tarihinde oluşturuldu';
  }

  @override
  String get personaBulkSelect => 'Seç';

  @override
  String get personaBulkSelectAll => 'Tümünü seç';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count seçildi';
  }

  @override
  String get personaFilterAll => 'Tümü';

  @override
  String get personaBulkMakePublic => 'Herkese açık yap';

  @override
  String get personaBulkMakeUnlisted => 'Liste dışı yap';

  @override
  String get personaBulkMakePrivate => 'Gizli yap';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return '$_temp0 herkese açık yapılsın mı?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return '$_temp0 gizli yapılsın mı?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
      one: '$count persona',
    );
    return '$_temp0 silinsin mi?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Diğerleri onları Personalar listende görecek ve profillerini açabilecek. Bunu istediğin zaman geri değiştirebilirsin.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Profilleri diğerlerinden gizlenir. Adları ve avatarları mesajlarında ve tepkilerinde görünmeye devam eder.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Silinen personaları daha sonra Ayarlar › Personalar\'daki Silinen personalar bölümünden geri yükleyebilirsiniz.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona artık herkese açık',
      one: '$count persona artık herkese açık',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona artık liste dışı',
      one: '$count persona artık liste dışı',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona artık gizli',
      one: '$count persona artık gizli',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona silindi',
      one: '$count persona silindi',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'Personalar değiştirilemedi. Tekrar dene.';

  @override
  String get personaFilterEmpty => 'Burada persona yok.';

  @override
  String get personaGalleryChooseFeatured => 'Öne çıkarılacak personaları seç';

  @override
  String get personaUndo => 'Geri al';

  @override
  String get personaReactionsTitle => 'Tepkileriniz';

  @override
  String get personaReactionsEveryoneElse => 'DİĞER HERKES';

  @override
  String get personaReactionsCurrent => 'MEVCUT';

  @override
  String get personaReactionsAccount => 'Hesap';

  @override
  String get personaReactionsSomeoneElse => 'Başka biri olarak tepki ver...';

  @override
  String get personaReactionsDone => 'Bitti';

  @override
  String get personaSettingsReactionsHeader => 'Tepkiler';

  @override
  String get personaSettingsMultiReactions =>
      'Aynı anda birden çok persona olarak tepki ver';

  @override
  String get personaDuplicateButton => 'Personayı Çoğalt';

  @override
  String personaCopyOf(String name) {
    return '$name personasının kopyası';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sohbet',
      one: '$count sohbet',
    );
    return 'Her yerdeki sinyallerin · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sohbet',
      one: '$count sohbet',
    );
    return 'Her yerde ayarla ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return '$label sinyalini her yerde ayarla';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Tümünü kapat';

  @override
  String get signalsEverywhereRestore => 'Geri yükle…';

  @override
  String get signalsEverywhereNone =>
      'Sinyallerinden hiçbiri hiçbir yerde açık değil.';

  @override
  String get signalsRestoreTitle => 'Sinyallerin geri yüklensin mi?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return '$label sinyalini her yerde ayarlamadan önce ($time) açık olan sinyallerini geri getirir. Şu anda orada açık olanlar kapanır.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Hepsini kapatmadan önce ($time) açık olan sinyallerini geri getirir. Şu anda orada açık olanlar kapanır.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Son geri yüklemenden önce ($time) açık olan sinyallerini geri getirir. Şu anda orada açık olanlar kapanır.';
  }

  @override
  String get signalsRestoreNow => 'Şimdi';

  @override
  String get signalsRestoreAfter => 'Sonra';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Artık oraya yazamadığın için atlandı: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Geri yükle';

  @override
  String get signalsRestoreUnavailable =>
      '“Geri yükle” işleminin neyi değiştireceği yüklenemedi. Tekrar dene.';

  @override
  String get signalsRestoreNothing => 'Geri yüklenecek bir şey yok.';

  @override
  String get signalsProfileMenu => 'Sinyaller';

  @override
  String get signalsEverywhereTurnOffChat => 'Sinyalleri kapat';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Her yerde yaptığın son değişiklikten önce ($time) açık olan sinyallerini geri getirir. Şu anda orada açık olanlar kapanır.';
  }

  @override
  String get personaCopyBadge => 'Yeni Persona';

  @override
  String get deletedPersonasTitle => 'Silinen personalar';

  @override
  String get deletedPersonasDescription =>
      'Silinen personalar eski mesajlarında görünmeye devam eder, ancak kimse onları seçemez ve sınırına dahil edilmezler. Birini geri yüklemek aynı personayı geçmişiyle birlikte geri getirir.';

  @override
  String get deletedPersonasShow => 'Silinen personaları göster';

  @override
  String get deletedPersonasLoadFailed => 'Silinen personalar yüklenemedi.';

  @override
  String get deletedPersonasEmpty => 'Silinmiş persona yok.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return '$date tarihinde silindi';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kez kullanıldı',
      one: 'Bir kez kullanıldı',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Geri yükle';

  @override
  String personaRestored(String name) {
    return '$name geri döndü.';
  }

  @override
  String personaRestoredWithout(String items) {
    return '$items olmadan geri döndü: bunlar artık başka bir personada.';
  }

  @override
  String get personaRestoreFailed => 'Persona geri yüklenemedi.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return '$name adlı personayı geri yükle';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Çıkartmalar kendi boyutlarını korur, her kenarda en fazla 2048 piksel olabilir ve $maxSize boyutundan küçük olmalıdır. Daha büyük statik görseller otomatik olarak küçültülür ve sıkıştırılır. Animasyonlu çıkartmaların ve SVG’lerin zaten bu sınıra uyması gerekir.';
  }

  @override
  String get importedUserTag => 'İçe aktarıldı';

  @override
  String get importedUserTooltip =>
      'Tyne\'da olmayan biri için yer tutucu: bu mesajlar Discord\'dan içe aktarıldı.';

  @override
  String importedDmBarrier(String name) {
    return '$name Tyne\'da değil: bu sohbet Discord\'dan içe aktarıldı ve yeni mesajlar ona ulaşamaz.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sırala ve grupla';

  @override
  String get guildEmojiSortName => 'Ad (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Son eklenenler';

  @override
  String get guildEmojiGroupSplit => 'Hareketsiz ve hareketli ayrı';

  @override
  String get guildEmojiGroupTogether => 'Tümü tek listede';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emojiler ($count)';
  }

  @override
  String get forwardAs => 'Şu olarak ilet';

  @override
  String forwardAsName(String name) {
    return '$name olarak ilet';
  }

  @override
  String get personaGroupNew => 'Yeni grup';

  @override
  String get personaGroupNameLabel => 'Grup adı';

  @override
  String get personaGroupCreate => 'Grup oluştur';

  @override
  String get personaGroupRename => 'Grubu yeniden adlandır';

  @override
  String get personaGroupDelete => 'Grubu sil';

  @override
  String personaGroupDeleteConfirm(String name) {
    return '\"$name\" grubu silinsin mi? İçindeki personalar korunur.';
  }

  @override
  String get personaGroupNone => 'Grupta değil';

  @override
  String get personaGroups => 'Gruplar';

  @override
  String get personaGroupAddTo => 'Gruba ekle';

  @override
  String get personaGroupNewEllipsis => 'Yeni grup…';

  @override
  String get personaGroupSelectMembers => 'İçindeki personaları seç';

  @override
  String get personaGroupsDone => 'Bitti';

  @override
  String personaGroupOptions(String name) {
    return '$name seçenekleri';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return '“$name” grubundan çıkar';
  }

  @override
  String get personaGroupFailed => 'Gruplar değiştirilemedi. Tekrar dene.';

  @override
  String get personaMentionableByLabel => 'Kimler bahsedebilir';

  @override
  String get personaMentionableByEveryone => 'Herkes';

  @override
  String get personaMentionableBySelf => 'Yalnızca sen';

  @override
  String get personaMentionableByNobody => 'Kimse';

  @override
  String get personaMentionableByEveryoneDescription =>
      '@ yazan veya arama yapan herkes bu personayı bulabilir.';

  @override
  String get personaMentionableBySelfDescription =>
      '@ yazarken veya ararken onu yalnızca senin hesabın bulur.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Seninkiler dahil @ önerilerinde ve arama filtrelerinde yer almaz. Yine de konuşabilir ve profili Görünürlüğe uyar.';

  @override
  String get personaMentionableByFollows =>
      'Sen seçene kadar Görünürlüğe uyar.';

  @override
  String get personaMentionableByFollowVisibility => 'Görünürlüğe uy';

  @override
  String get personaBulkMentions => 'Bahsetmeler';

  @override
  String get personaBulkMentionsEveryone => 'Herkesin bahsetmesine izin ver';

  @override
  String get personaBulkMentionsSelf => 'Yalnızca senin bahsetmene izin ver';

  @override
  String get personaBulkMentionsNobody => 'Kimsenin bahsetmesine izin verme';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Artık herkes $count personadan bahsedebilir',
      one: 'Artık herkes $count personadan bahsedebilir',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Artık $count personadan yalnızca sen bahsedebilirsin',
      one: 'Artık $count personadan yalnızca sen bahsedebilirsin',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Artık kimse $count personadan bahsedemez',
      one: 'Artık kimse $count personadan bahsedemez',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personanın bahsetme ayarı artık Görünürlüğe uyuyor',
      one: '$count personanın bahsetme ayarı artık Görünürlüğe uyuyor',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Bu persona bahsetme önerilerinde kimseye görünmez';

  @override
  String get bookmarkRemoveConfirmDescription =>
      'Bu yer işareti kaldırılsın mı?';

  @override
  String get chatAudioViewCover => 'Kapağı görüntüle';

  @override
  String get mediaViewerShowControls => 'Kontrolleri göster';

  @override
  String get mediaViewerHideControls => 'Kontrolleri gizle';

  @override
  String get personaBlockButton => 'Engelle';

  @override
  String get personaUnblockButton => 'Engeli kaldır';

  @override
  String get personaBlockConfirmTitle => 'Personayı engelle';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '$personaName engellensin mi? Mesajları, engellenen bir kullanıcınınki gibi daraltılır. $ownerName adlı kullanıcının diğer personaları etkilenmez.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Personanın engelini kaldır';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '$personaName adlı personanın engeli kaldırılsın mı?';
  }

  @override
  String get personaBlockFailed => 'Persona engellenemedi. Tekrar dene.';

  @override
  String get personaUnblockFailed =>
      'Personanın engeli kaldırılamadı. Tekrar dene.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Emojiden sonra boşluk ekle';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Birden fazla emojiden oluşan resimler için emojileri bitişik koymak istiyorsanız kapatın.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'emoji boşluğu';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Tyne uygulaması gizlilik politikası';

  @override
  String get gatewayOfflineToastTyne =>
      'Çevrimdışısınız. Tyne, tekrar çevrimiçi olduğunuzda yeniden bağlanır.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'iPhone ve iPad\'de 18+ içerik kapalı. 18+ olarak işaretlenmiş toplulukları ve kanalları burada görüntülemek için Tyne\'ı web\'de veya masaüstünde açın, ayarlarınızda “Gizlilik” bölümüne gidin ve “iPhone ve iPad\'de 18+ içeriğe izin ver” seçeneğini açın.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Burada “Göster” seçeneğini seçmek için Tyne\'ı web\'de veya masaüstünde açın, ayarlarınızda “Gizlilik” bölümüne gidin ve “iPhone ve iPad\'de 18+ içeriğe izin ver” seçeneğini açın.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Görünüşe göre $processor kullanıyorsunuz. Üzerine Tyne\'ın ses işlemesini de eklemek sesin dalgalanmasına veya bozulmasına neden olabilir. Doğrudan giriş, sesini hiç değiştirmeden aktarır.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Arka plan teslimatı kısıtlandı. Bildirimlerin zamanında gelmesi için Tyne uygulamasının arka planda çalışmasına izin ver';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Raporlar; çökme günlüklerini, hataları, performans verilerini, ağ isteği sürelerini ve bir soruna yol açan ekranlarla dokunuşları içerir ve bu kurulum için rastgele bir kimliğe bağlanır. Raporlar hiçbir zaman mesaj içeriği içermez ve yalnızca Tyne\'ın kendi hata izleyicisine gider. Bunu istediğiniz zaman kapatabilirsiniz.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Bu kurulum, bu uygulama için güncel değil. $domain yöneticisinden kurulumu güncellemesini isteyin.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain, bu uygulamanın desteklediğinden daha yeni bir sunucu sürümü çalıştırıyor. Uygulamayı güncelleyip tekrar deneyin.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain güvenli bağlantı (https) kullanmıyor. Tyne, yalnızca yerel ağınızdaki kurulumlara http üzerinden bağlanır.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Önce Tyne\'ı açın ve oturum açın.';

  @override
  String get assistantNotFoundTyne => 'Tyne bunu bulamadı.';

  @override
  String get assistantFailedTyne => 'Tyne bunu tamamlayamadı.';

  @override
  String get assistantOkOpenedTyne => 'Tyne açılıyor.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne, seçtiğiniz süre boyunca arka planda kaldıktan sonra PIN kodunuzu sorar. Uygulama kilidi, bu cihazdaki her hesap için geçerlidir.';

  @override
  String get appLockTurnOffConfirmBodyTyne => 'Tyne PIN sormadan açılacak.';

  @override
  String get appLockUnlockTitleTyne => 'Tyne\'ın kilidini aç';

  @override
  String get appLockBiometricReasonTyne => 'Tyne\'ın kilidini aç';

  @override
  String get appLockRowDescriptionTyne => 'Tyne\'ı açmak için PIN iste';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Açık. Tyne\'dan çıkar çıkmaz kilitlenir.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Tyne\'ı açmak için PIN veya $method iste';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Bu sahneye bu bağlantı üzerinden henüz katılınamıyor. Tyne\'ı yeniden başlatıp tekrar deneyin.';

  @override
  String messageA11yAccount(String name) {
    return 'Hesap: $name';
  }

  @override
  String get personaRemoveTagPair => 'Etiket çiftini kaldır';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne her favoriyi bu telefona dosya olarak kaydeder ve favori ekleyip kaldırdığında kopyaları günceller. Bir favorinin orijinal dosyası artık kullanılamıyorsa onu bu kopyadan geri yükleyebilirsin.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne her favoriyi seçtiğin bir klasöre dosya olarak kaydeder ve favori ekleyip kaldırdığında klasörü günceller. Bir favorinin orijinal dosyası artık kullanılamıyorsa onu bu kopyadan geri yükleyebilirsin.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Bu arşiv Tyne\'ın daha yeni bir sürümüyle oluşturuldu. Uygulamayı güncelleyip tekrar dene.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'Bu dosya okunamıyor. Bir Tyne favori arşivi (.zip) veya bağlantı listesi (.txt) seç.';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne kopyaları bu telefona kaydedemedi. Tekrar dene.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne klasörü bulamıyor. Sürücüyü yeniden bağla veya başka bir klasör seç.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne\'ın bu klasöre yazma izni yok. Başka bir klasör seç veya izinlerini değiştir.';

  @override
  String get backupCodesGenerateNew => 'Yeni kodlar oluştur';

  @override
  String get backupCodesGenerateNewDescription =>
      'Hesap kurtarma için yeni bir yedek kod seti al. Eski kodların artık çalışmaz.';

  @override
  String get backupCodesRegenerateTitle => 'Yedek kodları yeniden oluştur';

  @override
  String get backupCodesRegenerateDescription =>
      'Bu işlem mevcut yedek kodlarını geçersiz kılar ve yenilerini oluşturur.';

  @override
  String get discardChangesTitle => 'Kaydedilmemiş değişiklikler atılsın mı?';

  @override
  String get discardChangesDescription =>
      'Değişikliklerin kaydedilmedi. Atıldıktan sonra geri getirilemezler.';

  @override
  String get discardChangesKeepEditing => 'Düzenlemeye devam et';

  @override
  String get discardChangesConfirm => 'Değişiklikleri at';

  @override
  String personaDraftRestored(String time) {
    return 'Kaydedilmemiş değişiklikler geri yüklendi ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Kaydedilmemiş değişiklikler geri yüklendi ($time), yeni resimler hariç.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Tyne\'da ve diğer kurulumlarda aynı anda birden fazla hesapta oturumunuz açık kalsın; hesap çubuğu, hesap değiştirici ve hepsi için tek bir gelen kutusuyla.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne yeniden bağlanıyor. Tekrar çevrimiçi olduğunuzda yeniden deneyin.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Bağlantı bir anlığına kesildi. Tyne sizi yeniden bağlıyor.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne katılma isteğine zamanında yanıt vermedi.';

  @override
  String get voicePanelReasonTransportTyne => 'Tyne ses sunucusuna ulaşamadı.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Kanal dolu olabilir veya Tyne\'ın daha yeni bir sürümünü gerektirebilir.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne şu anda meşgul ve $filename dosyasını hazırlayamadı. Birazdan tekrar dene.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename gönderilemedi. Tyne, fotoğraf ve videolardan konum gibi gizli bilgileri kaldırır, ancak bu dosyada bunu yapamadı. PNG veya JPEG olarak yeni bir kopya kaydetmeyi dene.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename gönderilemedi. Tyne, fotoğraf ve videolardan konum gibi gizli bilgileri kaldırır, ancak bu dosyada bunu yapamadı. Başka bir biçime dönüştürmeyi dene.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Kullanılmayan emojileri ve avatarları saklama süresi';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Topluluk simgelerini de kapsar.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 yıl';

  @override
  String get voiceMinimizeOwnPicture => 'Kendi görüntümü küçült';

  @override
  String get voiceShowOwnPicture => 'Kendi görüntümü göster';
}
