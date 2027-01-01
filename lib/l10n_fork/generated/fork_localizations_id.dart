// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class ForkLocalizationsId extends ForkLocalizations {
  ForkLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Ganti persona';

  @override
  String get chatAttachmentPanelVoice => 'Suara';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Tombol Pengalih Cepat';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Ganti tombol pesan suara di kolom input dengan tombol Pengalih Cepat untuk navigasi cepat';

  @override
  String get userSettingsCheckForUpdates => 'Cek pembaruan';

  @override
  String get userSettingsCheckingForUpdates => 'Memeriksa pembaruan…';

  @override
  String get userSettingsAppUpToDate => 'Tyne sudah yang terbaru';

  @override
  String get userSettingsUpdateAvailableTitle => 'Pembaruan Tersedia';

  @override
  String get userSettingsUpdateDownloadAction => 'Unduh & Pasang';

  @override
  String get userSettingsUpdateInstallAction => 'Pasang Pembaruan';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Mengunduh pembaruan ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed =>
      'Gagal memeriksa atau mengunduh pembaruan.';

  @override
  String get personaSelectTitle => 'Pilih Persona';

  @override
  String get personaSettingsHeader => 'Pengaturan Persona';

  @override
  String get personaManageAction => 'Kelola';

  @override
  String get personaSearchPlaceholder => 'Cari persona, tag, kata ganti...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Terakhir Digunakan';

  @override
  String get personaModeManualDescription =>
      'Selalu mengirim sebagai persona yang dipilih sampai diubah.';

  @override
  String get personaModeLastDescription =>
      'Beralih otomatis ke persona yang digunakan dalam pesan terakhir Anda.';

  @override
  String get personaRecentHeader => 'PERSONA TERBARU';

  @override
  String personaAllHeader(int count) {
    return 'SEMUA PERSONA ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'HASIL PENCARIAN ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Akun Utama (Default)';

  @override
  String get personaEmptyState =>
      'Belum ada persona yang dikonfigurasi. Buat melalui Kelola Persona.';

  @override
  String get personaEmptySearch => 'Tidak ditemukan persona yang cocok.';

  @override
  String get personaEditTitle => 'Edit Persona';

  @override
  String get personaCreateTitle => 'Buat Persona';

  @override
  String get personaDisplayNameLabel => 'Nama Tampilan';

  @override
  String get personaPronounsLabel => 'Kata ganti';

  @override
  String get personaPronounsHint => 'mis. they/them';

  @override
  String get personaAliasesLabel => 'Alias';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Nama lain untuk menemukan persona ini';

  @override
  String personaAddAlias(int count, int max) {
    return 'Tambah alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Hapus alias';

  @override
  String get personaBioHint =>
      'Ceritakan tentang persona ini kepada yang lain...';

  @override
  String get personaUpdatedToast => 'Persona diperbarui';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Gagal memperbarui persona: $error';
  }

  @override
  String get personaSectionTitle => 'Persona';

  @override
  String get personaDisplayNameHint => 'Nama persona';

  @override
  String personaSendingAsTag(String name) {
    return 'Mengirim sebagai $name (Cocok dengan tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Mengirim sebagai $name (Terkunci)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Mengirim sebagai $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Memposting sebagai $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Mengirim sebagai @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Belum terkirim: personamu belum selesai dimuat.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Belum terkirim: personamu belum selesai dimuat. Kirim sebagai @$username saja?';
  }

  @override
  String get personaSendAsAccountAction => 'Tetap kirim';

  @override
  String get personaMainAccount => 'Akun utama';

  @override
  String get personaEditPersona => 'Edit persona';

  @override
  String get userSettingsNavPersonas => 'Persona';

  @override
  String get personaSettingsDescription =>
      'Konfigurasikan mode persona aktif, tag tampilan kustom, dan kelola persona masing-masing.';

  @override
  String get personaDisplayTagSection => 'Tag Tampilan';

  @override
  String get personaDisplayTagDescription =>
      'Tag tampilan akan muncul di sebelah semua nama persona dalam pesan. Jika tag tampilan tidak diatur, foto profil akun Anda akan ditampilkan.';

  @override
  String get personaDisplayTagLabel => 'Teks Tag Tampilan';

  @override
  String get personaDisplayTagHint => 'mis. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Ikon Tag Tampilan';

  @override
  String get personaUploadTagIcon => 'Unggah ikon';

  @override
  String get personaChangeTagIcon => 'Ubah ikon';

  @override
  String get personaRemoveTagIcon => 'Hapus ikon';

  @override
  String get personaChatPreviewTitle => 'Pratinjau Obrolan';

  @override
  String get personaChatPreviewSampleMessage =>
      'Halo! Ini adalah pratinjau tampilan pesan dengan tag tampilan dan persona aktif Anda.';

  @override
  String get personaListTitle => 'Persona Terkonfigurasi';

  @override
  String get personaAddButton => 'Tambah Persona';

  @override
  String get personaActiveBadge => 'Aktif';

  @override
  String get personaMakeActive => 'Jadikan Aktif';

  @override
  String get personaDeleteTitle => 'Hapus Persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Apakah Anda yakin ingin menghapus \"$name\"? Persona yang dihapus dapat Anda pulihkan nanti di Pengaturan › Persona, pada bagian Persona yang dihapus.';
  }

  @override
  String get personaDeleteConfirm => 'Hapus';

  @override
  String get personaDeletedToast => 'Persona dihapus';

  @override
  String get personaCreatedToast => 'Persona dibuat';

  @override
  String personaCreateFailedToast(String error) {
    return 'Gagal membuat persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Ganti avatar';

  @override
  String get personaRemoveAvatar => 'Hapus avatar';

  @override
  String get personaUploadAvatar => 'Unggah avatar';

  @override
  String get personaTagsLabel => 'Tag Persona';

  @override
  String get personaAutoTagDisabledLabel => 'Jangan cocokkan tag persona ini';

  @override
  String get personaAutoTagDisabledDescription =>
      'Mengetik salah satu tag ini tidak akan beralih ke persona ini. Tag dikirim sesuai yang ditulis.';

  @override
  String get personaTagPrefixLabel => 'Awalan';

  @override
  String get personaTagSuffixLabel => 'Akhiran';

  @override
  String get personaVisibilityLabel => 'Visibilitas';

  @override
  String get personaVisibilityUnlisted => 'Tidak terdaftar';

  @override
  String get personaVisibilityPublic => 'Publik';

  @override
  String get personaVisibilityPrivate => 'Privat';

  @override
  String get personaNameRequired => 'Silakan masukkan nama tampilan persona';

  @override
  String get personaNameTooLong =>
      'Nama tampilan persona harus 100 karakter atau kurang';

  @override
  String get personaTagPrefixTooLong =>
      'Awalan tag persona harus 32 karakter atau kurang';

  @override
  String get personaTagSuffixTooLong =>
      'Akhiran tag persona harus 32 karakter atau kurang';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'Tag \'$tag\' sudah digunakan oleh \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Sisipkan stempel waktu';

  @override
  String get chatAttachmentSendVoiceMessage => 'Kirim pesan suara';

  @override
  String get timestampPickerTitle => 'Sisipkan stempel waktu';

  @override
  String get timestampPickerInsert => 'Sisipkan';

  @override
  String get timestampCopied => 'Stempel waktu disalin';

  @override
  String get timestampPickerTimeLabel => 'Waktu';

  @override
  String get timestampPickerDateLabel => 'TANGGAL';

  @override
  String get timestampPickerTimeSectionLabel => 'WAKTU';

  @override
  String get timestampPickerTimezoneLabel => 'ZONA WAKTU';

  @override
  String get timestampPickerFormatPreviewLabel => 'PRATINJAU FORMAT';

  @override
  String get timestampPickerNlpPlaceholder =>
      'mis. besok jam 3 sore, dalam 2 jam, sekarang';

  @override
  String get timestampPickerSearchTimezones => 'Cari zona waktu...';

  @override
  String get userProfileTimezoneSettingLabel => 'Zona waktu';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Digunakan untuk menampilkan waktu lokal di profil Anda.';

  @override
  String get userProfileTimezoneNone => 'Tidak ada';

  @override
  String get chatReactAs => 'Bereaksi sebagai...';

  @override
  String get emojiCopy => 'Salin emoji';

  @override
  String get emojiCopyLink => 'Salin tautan';

  @override
  String get emojiMarkFrequentlyUsed => 'Tandai sering digunakan';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Hapus tanda sering digunakan';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Tandai sering digunakan oleh persona ini';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Hapus tanda sering digunakan oleh persona ini';

  @override
  String get personaSignatureEmojisLabel => 'Emoji Tanda Tangan';

  @override
  String get personaSignatureEmojisDescription =>
      'Bereaksi dengan emoji tanda tangan akan selalu bereaksi sebagai persona ini, terlepas dari persona yang aktif.';

  @override
  String get personaAddSignatureEmoji => 'Tambah Emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'Emoji ini sudah ditambahkan sebagai emoji tanda tangan';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Emoji tanda tangan sudah digunakan oleh persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Hapus emoji tanda tangan';

  @override
  String get signalBarLabel => 'Bilah Sinyal';

  @override
  String get signalBarShow => 'Tampilkan bilah sinyal';

  @override
  String get signalBarHide => 'Sembunyikan bilah sinyal';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Belum ada yang menyalakan sinyal ini';

  @override
  String get signalBarReset => 'Reset sinyal untuk semua orang';

  @override
  String signalBarTurnOff(String name) {
    return 'Matikan $name';
  }

  @override
  String get signalBarDmTurnOn => 'Nyalakan bilah sinyal';

  @override
  String get signalBarDmTurnOff => 'Matikan bilah sinyal';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Gunakan $domain untuk instans default, atau URL persis dari instans lain.';
  }

  @override
  String get instanceResetToDefault => 'Atur ulang ke instans default';

  @override
  String get personaScopeTitle => 'Persona berlaku untuk';

  @override
  String get personaScopeGlobal => 'Di Mana Saja';

  @override
  String get personaScopeGlobalDescription =>
      'Satu persona untuk semua saluran.';

  @override
  String get personaScopeChannel => 'Di setiap saluran';

  @override
  String get personaScopeChannelDescription =>
      'Setiap saluran menyimpan personanya sendiri. Saluran baru dimulai sebagai akunmu.';

  @override
  String get personaActiveForChannel => 'Persona aktif untuk saluran ini';

  @override
  String get personaPickerChannelOnly => 'Hanya untuk saluran ini';

  @override
  String get personaProfilePrivate => 'Profil persona ini bersifat pribadi.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'File gambar terlalu besar. Pilih file yang ukurannya kurang dari $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Cari KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Gagal mengunduh pembaruan';

  @override
  String get appUpdateInstallFailed => 'Gagal memasang pembaruan';

  @override
  String get personaChangeMessageFailed => 'Gagal mengubah persona pesan';

  @override
  String get personaActiveCleared => 'Persona aktif dihapus';

  @override
  String get klipyPoweredBy => 'Didukung oleh KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Pasangan tag \'$pattern\' duplikat pada persona ini';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Tambah Pasangan Tag ($count/5)';
  }

  @override
  String get personaTagExampleText => 'teks';

  @override
  String get personaPreviewNameFallback => 'Pengguna';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne tertutup secara tidak terduga. Membagikan data kerusakan dan kesalahan secara anonim membantu kami memperbaiki masalah lebih cepat.';

  @override
  String get crashReportingSectionDescription =>
      'Bantu perbaiki bug di Tyne dengan membagikan data kerusakan dan performa. Fitur ini nonaktif secara default.';

  @override
  String get crashReportingDescription =>
      'Laporan dikirim ke pelacak kesalahan milik Tyne sendiri, bahkan saat Anda masuk ke instance lain. Laporan tidak mencakup nama instance, ID, atau isi pesan.';

  @override
  String get instanceStatusSignalLink =>
      'Gabung ke obrolan Signal kami untuk info terbaru';

  @override
  String get instanceOutageBody => 'Mencoba menyambung kembali…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain sedang dalam pemeliharaan. Tyne akan tersambung kembali dengan sendirinya setelah server kembali.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Tidak dapat menjalankan /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Skripnya bermasalah.';

  @override
  String guildCommandOneLine(String name) {
    return 'Yang Anda ketik setelah /$name harus muat dalam satu baris.';
  }

  @override
  String get permissionCreateCommands => 'Buat perintah';

  @override
  String get permissionManageCommands => 'Kelola perintah';

  @override
  String get permissionUseExternalCommands => 'Gunakan perintah eksternal';

  @override
  String get permissionCreateCommandsDescription =>
      'Buat perintah untuk komunitas ini, dan ubah atau hapus perintah Anda sendiri.';

  @override
  String get permissionManageCommandsDescription =>
      'Ubah atau hapus perintah siapa pun di komunitas ini.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Gunakan perintah dari komunitas lain.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Gunakan perintah dari komunitas lain di saluran ini.';

  @override
  String get guildSettingsCategoryMessageTools => 'Alat Pesan';

  @override
  String get guildSettingsCommands => 'Perintah';

  @override
  String get guildCommandsLoadFailed => 'Tidak dapat memuat perintah.';

  @override
  String get guildCommandsSubtitle =>
      'Pesan yang dapat dikirim anggota dengan mengetik /name.';

  @override
  String get guildCommandsSlots => 'Slot perintah';

  @override
  String get guildCommandsNew => 'Perintah baru';

  @override
  String get guildCommandsSearch => 'Cari perintah';

  @override
  String get guildCommandsEmptyTitle => 'Tidak ada perintah';

  @override
  String get guildCommandsEmptyBody => 'Komunitas ini belum punya perintah.';

  @override
  String get guildCommandsSaved => 'Perintah disimpan';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Tidak dapat menyimpan /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Ubah /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Hapus /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'Ini tidak dapat dibatalkan. Pesan yang dibuat dengannya tetap menunjukkan perintah yang membuatnya.';

  @override
  String get guildCommandDelete => 'Hapus';

  @override
  String get guildCommandDeleteCommand => 'Hapus perintah';

  @override
  String get guildCommandSectionCommand => 'Perintah';

  @override
  String get guildCommandName => 'Nama';

  @override
  String get guildCommandNameInvalid =>
      'Gunakan huruf kecil, angka, - dan _, maksimal 32 karakter.';

  @override
  String get guildCommandNameTaken =>
      'Perintah lain atau perintah bawaan sudah memakai nama ini.';

  @override
  String get guildCommandDescription => 'Deskripsi';

  @override
  String get guildCommandSectionInput => 'Masukan';

  @override
  String get guildCommandInputNone => 'Tidak ada';

  @override
  String get guildCommandInputOptional => 'Opsional';

  @override
  String get guildCommandInputRequired => 'Wajib';

  @override
  String get guildCommandHint => 'Petunjuk';

  @override
  String get guildCommandMessage => 'Pesan';

  @override
  String get guildCommandInsert => 'Sisipkan:';

  @override
  String get guildCommandInsertPerson => 'Orang yang menjalankannya';

  @override
  String get guildCommandInsertInput => 'Yang mereka ketik';

  @override
  String get guildCommandPreview => 'Pratinjau';

  @override
  String get guildCommandSampleInput => 'Contoh masukan';

  @override
  String guildCommandMadeWith(String name) {
    return 'Dibuat dengan /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Kosongkan kotak pesan untuk menggunakan /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'Ini tidak akan memposting apa pun, jadi perintah akan gagal.';

  @override
  String get guildCommandUseScriptEditor => 'Gunakan editor skrip';

  @override
  String get guildCommandUseBasicEditor => 'Gunakan editor dasar';

  @override
  String get guildCommandScript => 'Skrip';

  @override
  String get guildCommandRunAgain => 'Jalankan lagi';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'Tidak ada tag bernama $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'Tidak ada filter bernama $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name tidak pernah ditutup.';
  }

  @override
  String get guildCommandIssueTooLong => 'Skrip terlalu panjang.';

  @override
  String get guildCommandIssueTooLarge =>
      'Skrip menghasilkan terlalu banyak teks.';

  @override
  String get guildCommandIssueTooSlow => 'Skrip terlalu lama dijalankan.';

  @override
  String get guildCommandIssueInvalid => 'Bagian ini tidak dapat dibaca.';

  @override
  String get guildCommandIssueFailed => 'Bagian ini berhenti karena kesalahan.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Baris $line, kolom $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Referensi skrip';

  @override
  String get guildCommandReferencePerson =>
      'Orang yang menjalankannya, sebagai sebutan';

  @override
  String get guildCommandReferencePersonName =>
      'Nama orang yang menjalankannya';

  @override
  String get guildCommandReferenceTarget =>
      'Orang pertama yang mereka sebut, jika ada';

  @override
  String get guildCommandReferenceTargetName => 'Nama orang tersebut';

  @override
  String get guildCommandReferenceChannel => 'Saluran, sebagai sebutan';

  @override
  String get guildCommandReferenceCommunity => 'Nama komunitas ini';

  @override
  String get guildCommandExampleRandom => 'Pilih satu opsi secara acak';

  @override
  String get guildCommandExampleDepends =>
      'Ubah pesan sesuai yang mereka ketik';

  @override
  String get guildCommandExampleOneWord => 'Pilih satu kata secara acak';

  @override
  String get guildCommandExampleWordForNumber => 'Pilih kata sesuai angka';

  @override
  String get guildCommandExampleOrdinal => 'Tulis angka sebagai 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Panduan lengkap skrip';

  @override
  String get guildCommandCounters => 'Penghitung';

  @override
  String get guildCommandCounterAdd => 'Tambah penghitung';

  @override
  String get guildCommandCounterSeparately => 'Hitung terpisah untuk setiap:';

  @override
  String get guildCommandCounterPersonMentioned => 'Orang yang disebut';

  @override
  String get guildCommandCounterChannel => 'Saluran';

  @override
  String get guildCommandCounterPersonas => 'Hitung persona secara terpisah';

  @override
  String get guildCommandCounterRemove => 'Hapus penghitung';

  @override
  String get guildCommandCounterReset => 'Atur ulang hitungan';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Atur ulang hitungan $name? Ini tidak dapat dibatalkan.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Gunakan huruf kecil, angka, dan _, mulai dengan huruf, dan jangan gunakan nama yang sudah dipakai skrip.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Gunakan dalam skrip sebagai $variable. Setiap jalannya menambah satu lebih dulu, jadi yang pertama membaca 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Beri tahu setiap pesan';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'Jika nonaktif, percakapan yang ramai memberi tahu sekali, lalu diperbarui diam-diam sampai Anda membacanya atau menutupnya.';

  @override
  String personaGalleryTitle(int count) {
    return 'Persona ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Cari persona $name';
  }

  @override
  String get personaGallerySearchOwn => 'Cari personamu';

  @override
  String get personaGallerySortBy => 'Urutkan menurut';

  @override
  String get personaGallerySortName => 'Nama (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Paling sering dipakai';

  @override
  String get personaGallerySortRecentlyUsed => 'Baru-baru ini dipakai';

  @override
  String get personaGalleryViewGallery => 'Galeri';

  @override
  String get personaGalleryViewList => 'Daftar';

  @override
  String get personaGalleryViewAvatars => 'Avatar';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$shown dari $total persona';
  }

  @override
  String get personaGalleryNoMatch =>
      'Tidak ada persona yang cocok dengan pencarianmu.';

  @override
  String get personaGalleryLoadFailed => 'Tidak dapat memuat persona.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona publik',
    );
    return 'Orang lain melihat $_temp0.';
  }

  @override
  String get personaGalleryShowHidden =>
      'Tampilkan yang tidak terdaftar dan privat';

  @override
  String get personaGalleryManage => 'Kelola persona';

  @override
  String get personaGalleryNonePublic =>
      'Belum ada personamu yang publik. Orang lain melihat persona di sini setelah kamu mengatur visibilitasnya ke Publik.';

  @override
  String get personaGalleryNoBio => 'Belum ada bio.';

  @override
  String personaGalleryCreated(String date) {
    return 'Dibuat $date';
  }

  @override
  String get personaBulkSelect => 'Pilih';

  @override
  String get personaBulkSelectAll => 'Pilih semua';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count dipilih';
  }

  @override
  String get personaFilterAll => 'Semua';

  @override
  String get personaBulkMakePublic => 'Jadikan publik';

  @override
  String get personaBulkMakeUnlisted => 'Jadikan tidak terdaftar';

  @override
  String get personaBulkMakePrivate => 'Jadikan privat';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return 'Jadikan $_temp0 publik?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return 'Jadikan $_temp0 privat?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona',
    );
    return 'Hapus $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Orang lain akan melihatnya di daftar Persona-mu dan bisa membuka profilnya. Kamu bisa mengubahnya kembali kapan saja.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Profilnya akan disembunyikan dari orang lain. Nama dan avatarnya tetap tampil di pesan dan reaksinya.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'Persona yang dihapus dapat Anda pulihkan nanti di Pengaturan › Persona, pada bagian Persona yang dihapus.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kini publik',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kini tidak terdaftar',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kini privat',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona dihapus',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'Tidak dapat mengubah persona. Coba lagi.';

  @override
  String get personaFilterEmpty => 'Tidak ada persona di sini.';

  @override
  String get personaGalleryChooseFeatured => 'Pilih persona untuk ditampilkan';

  @override
  String get personaUndo => 'Urungkan';

  @override
  String get personaReactionsTitle => 'Reaksi Anda';

  @override
  String get personaReactionsEveryoneElse => 'SEMUA YANG LAIN';

  @override
  String get personaReactionsCurrent => 'SAAT INI';

  @override
  String get personaReactionsAccount => 'Akun';

  @override
  String get personaReactionsSomeoneElse => 'Bereaksi sebagai orang lain...';

  @override
  String get personaReactionsDone => 'Selesai';

  @override
  String get personaSettingsReactionsHeader => 'Reaksi';

  @override
  String get personaSettingsMultiReactions =>
      'Bereaksi sebagai beberapa persona sekaligus';

  @override
  String get personaDuplicateButton => 'Duplikat Persona';

  @override
  String personaCopyOf(String name) {
    return 'Salinan $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obrolan',
    );
    return 'Sinyalmu di mana saja · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obrolan',
    );
    return 'Atur di mana saja ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Atur $label di mana saja';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Matikan semua';

  @override
  String get signalsEverywhereRestore => 'Pulihkan…';

  @override
  String get signalsEverywhereNone =>
      'Tidak ada sinyalmu yang menyala di mana pun.';

  @override
  String get signalsRestoreTitle => 'Pulihkan sinyalmu?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Mengembalikan yang menyala sebelum kamu mengatur $label di mana saja pada $time. Yang menyala di sana sekarang akan dimatikan.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Mengembalikan yang menyala sebelum kamu mematikan semuanya pada $time. Yang menyala di sana sekarang akan dimatikan.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Mengembalikan yang menyala sebelum pemulihan terakhirmu pada $time. Yang menyala di sana sekarang akan dimatikan.';
  }

  @override
  String get signalsRestoreNow => 'Sekarang';

  @override
  String get signalsRestoreAfter => 'Sesudah';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Dilewati karena kamu tidak bisa lagi mengirim pesan di sana: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Pulihkan';

  @override
  String get signalsRestoreUnavailable =>
      'Tidak dapat memuat apa yang akan diubah oleh Pulihkan. Coba lagi.';

  @override
  String get signalsRestoreNothing => 'Tidak ada yang bisa dipulihkan.';

  @override
  String get signalsProfileMenu => 'Sinyal';

  @override
  String get signalsEverywhereTurnOffChat => 'Matikan sinyal';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Mengembalikan yang menyala sebelum perubahan terakhirmu di mana saja pada $time. Yang menyala di sana sekarang akan dimatikan.';
  }

  @override
  String get personaCopyBadge => 'Persona Baru';

  @override
  String get deletedPersonasTitle => 'Persona yang dihapus';

  @override
  String get deletedPersonasDescription =>
      'Persona yang dihapus tetap tampil di pesan-pesan lamanya, tetapi tidak ada yang bisa memilihnya dan tidak dihitung dalam batasmu. Memulihkan salah satunya akan mengembalikan persona yang sama, beserta riwayatnya.';

  @override
  String get deletedPersonasShow => 'Tampilkan persona yang dihapus';

  @override
  String get deletedPersonasLoadFailed =>
      'Persona yang dihapus tidak dapat dimuat.';

  @override
  String get deletedPersonasEmpty => 'Tidak ada persona yang dihapus.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Dihapus $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dipakai $count kali',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Pulihkan';

  @override
  String personaRestored(String name) {
    return '$name sudah kembali.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Kembali tanpa $items: sekarang dimiliki persona lain.';
  }

  @override
  String get personaRestoreFailed => 'Persona tidak dapat dipulihkan.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Pulihkan $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Stiker mempertahankan ukuran aslinya, hingga 2048 piksel di setiap sisi, dan harus berukuran kurang dari $maxSize. Gambar statis yang lebih besar akan diperkecil dan dikompresi secara otomatis. Stiker animasi dan SVG harus sudah sesuai dengan batas ukuran.';
  }

  @override
  String get importedUserTag => 'Diimpor';

  @override
  String get importedUserTooltip =>
      'Akun pengganti untuk seseorang yang tidak ada di Tyne: pesan-pesan ini diimpor dari Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name tidak ada di Tyne: percakapan ini diimpor dari Discord, dan pesan baru tidak akan sampai kepadanya.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Urutkan dan kelompokkan';

  @override
  String get guildEmojiSortName => 'Nama (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Baru ditambahkan';

  @override
  String get guildEmojiGroupSplit => 'Non-animasi dan animasi terpisah';

  @override
  String get guildEmojiGroupTogether => 'Semua dalam satu daftar';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Teruskan sebagai';

  @override
  String forwardAsName(String name) {
    return 'Teruskan sebagai $name';
  }

  @override
  String get personaGroupNew => 'Grup baru';

  @override
  String get personaGroupNameLabel => 'Nama grup';

  @override
  String get personaGroupCreate => 'Buat grup';

  @override
  String get personaGroupRename => 'Ganti nama grup';

  @override
  String get personaGroupDelete => 'Hapus grup';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Hapus grup \"$name\"? Persona di dalamnya tetap disimpan.';
  }

  @override
  String get personaGroupNone => 'Tidak dalam grup';

  @override
  String get personaGroups => 'Grup';

  @override
  String get personaGroupAddTo => 'Tambahkan ke grup';

  @override
  String get personaGroupNewEllipsis => 'Grup baru…';

  @override
  String get personaGroupSelectMembers => 'Pilih persona di dalamnya';

  @override
  String get personaGroupsDone => 'Selesai';

  @override
  String personaGroupOptions(String name) {
    return 'Opsi untuk $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Keluarkan dari “$name”';
  }

  @override
  String get personaGroupFailed => 'Tidak dapat mengubah grup. Coba lagi.';

  @override
  String get personaMentionableByLabel => 'Siapa yang bisa menyebut';

  @override
  String get personaMentionableByEveryone => 'Semua orang';

  @override
  String get personaMentionableBySelf => 'Hanya kamu';

  @override
  String get personaMentionableByNobody => 'Tidak ada';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Siapa pun bisa menemukan persona ini saat mengetik @ atau mencari.';

  @override
  String get personaMentionableBySelfDescription =>
      'Hanya akunmu yang menemukannya saat mengetik @ atau mencari.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Tidak muncul di saran @ dan filter pencarian, termasuk milikmu. Persona ini tetap bisa berbicara, dan profilnya mengikuti Visibilitas.';

  @override
  String get personaMentionableByFollows =>
      'Mengikuti Visibilitas sampai kamu memilih.';

  @override
  String get personaMentionableByFollowVisibility => 'Ikuti Visibilitas';

  @override
  String get personaBulkMentions => 'Sebutan';

  @override
  String get personaBulkMentionsEveryone => 'Izinkan semua orang menyebut';

  @override
  String get personaBulkMentionsSelf => 'Izinkan hanya kamu menyebut';

  @override
  String get personaBulkMentionsNobody => 'Jangan izinkan siapa pun menyebut';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kini bisa disebut oleh semua orang',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kini hanya bisa disebut olehmu',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persona kini tidak bisa disebut oleh siapa pun',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sebutan $count persona kini mengikuti Visibilitas',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable =>
      'Tidak ada yang mendapat persona ini di saran sebutan';

  @override
  String get bookmarkRemoveConfirmDescription => 'Hapus bookmark ini?';

  @override
  String get chatAudioViewCover => 'Lihat sampul';

  @override
  String get mediaViewerShowControls => 'Tampilkan kontrol';

  @override
  String get mediaViewerHideControls => 'Sembunyikan kontrol';

  @override
  String get personaBlockButton => 'Blokir';

  @override
  String get personaUnblockButton => 'Buka blokir';

  @override
  String get personaBlockConfirmTitle => 'Blokir persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Blokir $personaName? Pesannya akan diciutkan, seperti pesan pengguna yang diblokir. Persona lain milik $ownerName tidak terpengaruh.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Buka blokir persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Buka blokir $personaName?';
  }

  @override
  String get personaBlockFailed => 'Tidak dapat memblokir persona. Coba lagi.';

  @override
  String get personaUnblockFailed =>
      'Tidak dapat membuka blokir persona. Coba lagi.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel =>
      'Tambahkan spasi setelah emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Matikan untuk menempatkan emoji saling berdempetan, untuk gambar yang tersusun dari beberapa emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'spasi setelah emoji';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy =>
      'Kebijakan privasi aplikasi Tyne';

  @override
  String get gatewayOfflineToastTyne =>
      'Kamu sedang offline. Tyne akan terhubung kembali saat kamu online lagi.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'Konten 18+ nonaktif di iPhone dan iPad. Untuk melihat komunitas dan saluran bertanda 18+ di sini, buka Tyne di web atau desktop, buka \"Privasi\" di pengaturanmu, lalu aktifkan \"Izinkan konten 18+ di iPhone dan iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'Untuk memilih \"Tampilkan\" di sini, buka Tyne di web atau desktop, buka \"Privasi\" di pengaturanmu, lalu aktifkan \"Izinkan konten 18+ di iPhone dan iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Sepertinya kamu menggunakan $processor. Menumpuk pemrosesan Tyne di atasnya dapat menyebabkan pumping atau distorsi. Input langsung meneruskan audiomu tanpa perubahan.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Pengiriman di latar belakang dibatasi. Izinkan Tyne berjalan di latar belakang agar notifikasi tiba tepat waktu';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Laporan mencakup log crash, error, data performa, waktu permintaan jaringan, serta layar dan ketukan yang menyebabkan masalah, yang ditautkan ke ID acak untuk instalasi ini. Laporan tidak pernah menyertakan isi pesan, dan hanya dikirim ke pelacak error milik Tyne sendiri. Kamu bisa menonaktifkan ini kapan saja.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'Versi instance ini sudah terlalu lama untuk aplikasi ini. Minta pengelola $domain untuk memperbaruinya.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain menjalankan versi server yang lebih baru daripada yang didukung aplikasi ini. Perbarui aplikasi, lalu coba lagi.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain tidak menggunakan koneksi aman (https). Tyne hanya terhubung melalui http ke instance di jaringan lokalmu.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Buka Tyne dan masuk terlebih dahulu.';

  @override
  String get assistantNotFoundTyne => 'Tyne tidak dapat menemukan itu.';

  @override
  String get assistantFailedTyne => 'Tyne tidak dapat menyelesaikan itu.';

  @override
  String get assistantOkOpenedTyne => 'Membuka Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne meminta PIN-mu setelah berada di latar belakang selama waktu yang kamu pilih. Kunci aplikasi berlaku untuk semua akun di perangkat ini.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne akan terbuka tanpa meminta PIN-mu.';

  @override
  String get appLockUnlockTitleTyne => 'Buka kunci Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Buka kunci Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Wajibkan PIN untuk membuka Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'Aktif. Terkunci segera setelah kamu keluar dari Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Wajibkan PIN atau $method untuk membuka Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'Belum bisa bergabung ke panggung ini dari koneksi ini. Mulai ulang Tyne dan coba lagi.';

  @override
  String messageA11yAccount(String name) {
    return 'Akun: $name';
  }

  @override
  String get personaRemoveTagPair => 'Hapus pasangan tag';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne menyimpan setiap favorit sebagai file di ponsel ini dan memperbarui salinannya saat kamu menambahkan atau menghapus favorit. Jika file asli sebuah favorit sudah tidak tersedia, kamu dapat memulihkannya dari salinan ini.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne menyimpan setiap favorit sebagai file di folder pilihanmu dan memperbarui folder itu saat kamu menambahkan atau menghapus favorit. Jika file asli sebuah favorit sudah tidak tersedia, kamu dapat memulihkannya dari salinan ini.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'Arsip ini dibuat oleh versi Tyne yang lebih baru. Perbarui aplikasi dan coba lagi.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'File itu tidak dapat dibaca. Pilih arsip favorit Tyne (.zip) atau daftar tautan (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne tidak dapat menyimpan salinan di ponsel ini. Coba lagi.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne tidak dapat menemukan folder. Sambungkan kembali drive atau pilih folder lain.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne tidak diizinkan menulis ke folder ini. Pilih folder lain atau ubah izinnya.';

  @override
  String get backupCodesGenerateNew => 'Buat kode baru';

  @override
  String get backupCodesGenerateNewDescription =>
      'Dapatkan set kode cadangan baru untuk pemulihan akun. Kode lamamu tidak akan berfungsi lagi.';

  @override
  String get backupCodesRegenerateTitle => 'Buat ulang kode cadangan';

  @override
  String get backupCodesRegenerateDescription =>
      'Ini akan membatalkan kode cadanganmu yang ada dan membuat kode baru.';

  @override
  String get discardChangesTitle => 'Buang perubahan yang belum disimpan?';

  @override
  String get discardChangesDescription =>
      'Perubahanmu belum disimpan. Setelah dibuang, perubahan tidak bisa dikembalikan.';

  @override
  String get discardChangesKeepEditing => 'Lanjutkan mengedit';

  @override
  String get discardChangesConfirm => 'Buang perubahan';

  @override
  String personaDraftRestored(String time) {
    return 'Perubahan yang belum disimpan dipulihkan ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Perubahan yang belum disimpan dipulihkan ($time), tanpa gambar baru.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Tetap masuk ke beberapa akun sekaligus, di Tyne dan di instance lain, dengan bilah akun, pengalih akun, dan satu kotak masuk untuk semuanya.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne sedang terhubung kembali. Coba lagi saat kamu sudah online.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'Koneksi sempat terputus sesaat. Tyne sedang menghubungkanmu kembali.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne tidak membalas permintaan bergabung tepat waktu.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne tidak dapat menjangkau server suara.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'Saluran mungkin penuh, atau mungkin memerlukan versi Tyne yang lebih baru.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne sedang sibuk dan tidak dapat menyiapkan $filename. Coba lagi sebentar lagi.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename tidak dapat dikirim. Tyne menghapus detail tersembunyi seperti lokasi dari foto dan video, dan tidak dapat melakukannya untuk file ini. Coba simpan salinan baru sebagai PNG atau JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename tidak dapat dikirim. Tyne menghapus detail tersembunyi seperti lokasi dari foto dan video, dan tidak dapat melakukannya untuk file ini. Coba konversikan ke format lain.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Simpan emoji dan avatar yang tidak dipakai selama';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Termasuk ikon komunitas.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 tahun';

  @override
  String get voiceMinimizeOwnPicture => 'Minimalkan gambar saya';

  @override
  String get voiceShowOwnPicture => 'Tampilkan gambar saya';
}
