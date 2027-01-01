// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class ForkLocalizationsJa extends ForkLocalizations {
  ForkLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get chatMessageChangePersona => 'ペルソナを変更';

  @override
  String get chatAttachmentPanelVoice => 'ボイス';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'クイックスイッチャーボタン';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'メッセージ入力欄のボイスメッセージボタンをクイックスイッチャーに置き換えて素早く移動する';

  @override
  String get userSettingsCheckForUpdates => 'アップデートを確認';

  @override
  String get userSettingsCheckingForUpdates => 'アップデートを確認中…';

  @override
  String get userSettingsAppUpToDate => 'Tyne は最新です';

  @override
  String get userSettingsUpdateAvailableTitle => 'アップデートが利用可能です';

  @override
  String get userSettingsUpdateDownloadAction => 'ダウンロードしてインストール';

  @override
  String get userSettingsUpdateInstallAction => 'アップデートをインストール';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'アップデートをダウンロード中（$percent%）…';
  }

  @override
  String get userSettingsUpdateFailed => 'アップデートの確認またはダウンロードに失敗しました。';

  @override
  String get personaSelectTitle => 'ペルソナを選択';

  @override
  String get personaSettingsHeader => 'ペルソナ設定';

  @override
  String get personaManageAction => '管理';

  @override
  String get personaSearchPlaceholder => 'ペルソナ、タグ、代名詞を検索...';

  @override
  String get personaModeManual => '手動';

  @override
  String get personaModeLast => '最終使用';

  @override
  String get personaModeManualDescription => '変更されるまで、常に選択したペルソナとして送信されます。';

  @override
  String get personaModeLastDescription => '前回のメッセージで使用したペルソナに自動的に切り替えます。';

  @override
  String get personaRecentHeader => '最近のペルソナ';

  @override
  String personaAllHeader(int count) {
    return 'すべてのペルソナ ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return '検索結果 ($count)';
  }

  @override
  String get personaRootAccountLabel => 'ルートアカウント (デフォルト)';

  @override
  String get personaEmptyState => 'ペルソナがまだ設定されていません。「ペルソナを管理」で作成してください。';

  @override
  String get personaEmptySearch => '一致するペルソナが見つかりません。';

  @override
  String get personaEditTitle => 'ペルソナを編集';

  @override
  String get personaCreateTitle => 'ペルソナを作成';

  @override
  String get personaDisplayNameLabel => '表示名';

  @override
  String get personaPronounsLabel => '代名詞';

  @override
  String get personaPronounsHint => '例: they/them';

  @override
  String get personaAliasesLabel => '別名';

  @override
  String get personaAliasLabel => '別名';

  @override
  String get personaAliasesHelp => 'このペルソナを見つけるための別の名前';

  @override
  String personaAddAlias(int count, int max) {
    return '別名を追加 ($count/$max)';
  }

  @override
  String get personaRemoveAlias => '別名を削除';

  @override
  String get personaBioHint => 'このペルソナについて紹介...';

  @override
  String get personaUpdatedToast => 'ペルソナを更新しました';

  @override
  String personaUpdateFailedToast(String error) {
    return 'ペルソナの更新に失敗しました: $error';
  }

  @override
  String get personaSectionTitle => 'ペルソナ';

  @override
  String get personaDisplayNameHint => 'ペルソナ名';

  @override
  String personaSendingAsTag(String name) {
    return '$name として送信中 (タグで一致)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return '$name として送信中 (固定)';
  }

  @override
  String personaSendingAs(String name) {
    return '$name として送信中';
  }

  @override
  String personaPostingAs(String name) {
    return '$name として投稿中';
  }

  @override
  String personaSendingAsRoot(String username) {
    return '@$username として送信中';
  }

  @override
  String get personaSendHeldNotLoaded => '送信されていません：ペルソナがまだ読み込まれていません。';

  @override
  String personaSendHeldAskAccount(String username) {
    return '送信されていません：ペルソナがまだ読み込まれていません。代わりに @$username として送信しますか？';
  }

  @override
  String get personaSendAsAccountAction => 'このまま送信';

  @override
  String get personaMainAccount => 'メインアカウント';

  @override
  String get personaEditPersona => 'ペルソナを編集';

  @override
  String get userSettingsNavPersonas => 'ペルソナ';

  @override
  String get personaSettingsDescription =>
      'アクティブペルソナモードやカスタム表示タグを設定し、個別のペルソナを管理します。';

  @override
  String get personaDisplayTagSection => '表示タグ';

  @override
  String get personaDisplayTagDescription =>
      '表示タグはメッセージ内のすべてのペルソナ名の横に表示されます。表示タグが設定されていない場合は、アカウントのプロフィール画像が表示されます。';

  @override
  String get personaDisplayTagLabel => '表示タグのテキスト';

  @override
  String get personaDisplayTagHint => '例: SYS';

  @override
  String get personaDisplayTagIconLabel => '表示タグのアイコン';

  @override
  String get personaUploadTagIcon => 'アイコンをアップロード';

  @override
  String get personaChangeTagIcon => 'アイコンを変更';

  @override
  String get personaRemoveTagIcon => 'アイコンを削除';

  @override
  String get personaChatPreviewTitle => 'チャットプレビュー';

  @override
  String get personaChatPreviewSampleMessage =>
      'こんにちは！これは表示タグとアクティブなペルソナを使用したメッセージのプレビューです。';

  @override
  String get personaListTitle => '設定済みのペルソナ';

  @override
  String get personaAddButton => 'ペルソナを追加';

  @override
  String get personaActiveBadge => '有効';

  @override
  String get personaMakeActive => 'アクティブに設定';

  @override
  String get personaDeleteTitle => 'ペルソナを削除';

  @override
  String personaDeleteMessage(String name) {
    return '「$name」を削除してもよろしいですか？削除したペルソナは、あとで「設定 › ペルソナ」の「削除したペルソナ」から復元できます。';
  }

  @override
  String get personaDeleteConfirm => '削除';

  @override
  String get personaDeletedToast => 'ペルソナを削除しました';

  @override
  String get personaCreatedToast => 'ペルソナを作成しました';

  @override
  String personaCreateFailedToast(String error) {
    return 'ペルソナの作成に失敗しました: $error';
  }

  @override
  String get personaChangeAvatar => 'アバターを変更';

  @override
  String get personaRemoveAvatar => 'アバターを削除';

  @override
  String get personaUploadAvatar => 'アバターをアップロード';

  @override
  String get personaTagsLabel => 'ペルソナタグ';

  @override
  String get personaAutoTagDisabledLabel => 'このペルソナのタグを認識しない';

  @override
  String get personaAutoTagDisabledDescription =>
      'これらのタグを入力してもこのペルソナには切り替わりません。タグは入力したとおりに送信されます。';

  @override
  String get personaTagPrefixLabel => 'プレフィックス';

  @override
  String get personaTagSuffixLabel => 'サフィックス';

  @override
  String get personaVisibilityLabel => '公開設定';

  @override
  String get personaVisibilityUnlisted => '限定公開';

  @override
  String get personaVisibilityPublic => '公開';

  @override
  String get personaVisibilityPrivate => '非公開';

  @override
  String get personaNameRequired => 'ペルソナの表示名を入力してください';

  @override
  String get personaNameTooLong => 'ペルソナの表示名は100文字以内で入力してください';

  @override
  String get personaTagPrefixTooLong => 'ペルソナタグの接頭辞は32文字以内で入力してください';

  @override
  String get personaTagSuffixTooLong => 'ペルソナタグの接尾辞は32文字以内で入力してください';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'タグ「$tag」は既に「$name」によって使用されています。';
  }

  @override
  String get chatInsertTimestamp => 'タイムスタンプを挿入';

  @override
  String get chatAttachmentSendVoiceMessage => 'ボイスメッセージを送信';

  @override
  String get timestampPickerTitle => 'タイムスタンプを挿入';

  @override
  String get timestampPickerInsert => '挿入';

  @override
  String get timestampCopied => 'タイムスタンプをコピーしました';

  @override
  String get timestampPickerTimeLabel => '時間';

  @override
  String get timestampPickerDateLabel => '日付';

  @override
  String get timestampPickerTimeSectionLabel => '時刻';

  @override
  String get timestampPickerTimezoneLabel => 'タイムゾーン';

  @override
  String get timestampPickerFormatPreviewLabel => '形式プレビュー';

  @override
  String get timestampPickerNlpPlaceholder => '例: 明日の午後3時、2時間後、今';

  @override
  String get timestampPickerSearchTimezones => 'タイムゾーンを検索...';

  @override
  String get userProfileTimezoneSettingLabel => 'タイムゾーン';

  @override
  String get userProfileTimezoneSettingDescription =>
      'プロフィールに現地時間を表示するために使用されます。';

  @override
  String get userProfileTimezoneNone => 'なし';

  @override
  String get chatReactAs => '別名でリアクション...';

  @override
  String get emojiCopy => '絵文字をコピー';

  @override
  String get emojiCopyLink => 'リンクをコピー';

  @override
  String get emojiMarkFrequentlyUsed => 'よく使うものとしてマーク';

  @override
  String get emojiUnmarkFrequentlyUsed => '「よく使うもの」のマークを解除';

  @override
  String get emojiMarkFrequentlyUsedByPersona => 'このペルソナがよく使うものとしてマーク';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona => '「このペルソナがよく使うもの」のマークを解除';

  @override
  String get personaSignatureEmojisLabel => 'シグネチャー絵文字';

  @override
  String get personaSignatureEmojisDescription =>
      'シグネチャー絵文字でリアクションすると、アクティブなペルソナに関係なく、常にこのペルソナとしてリアクションします。';

  @override
  String get personaAddSignatureEmoji => '絵文字を追加';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'この絵文字はすでにシグネチャー絵文字として追加されています';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'シグネチャー絵文字はすでにペルソナ「$name」で使用されています';
  }

  @override
  String get personaRemoveSignatureEmoji => 'シグネチャー絵文字を削除';

  @override
  String get signalBarLabel => 'シグナルバー';

  @override
  String get signalBarShow => 'シグナルバーを表示';

  @override
  String get signalBarHide => 'シグナルバーを隠す';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label：$names';
  }

  @override
  String get signalBarNobody => 'このシグナルをオンにしている人はいません';

  @override
  String get signalBarReset => '全員のシグナルをリセット';

  @override
  String signalBarTurnOff(String name) {
    return '$name をオフにする';
  }

  @override
  String get signalBarDmTurnOn => 'シグナルバーをオンにする';

  @override
  String get signalBarDmTurnOff => 'シグナルバーをオフにする';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'デフォルトのインスタンスには $domain を使用するか、別のインスタンスの正確なURLを入力してください。';
  }

  @override
  String get instanceResetToDefault => 'デフォルトのインスタンスにリセット';

  @override
  String get personaScopeTitle => 'ペルソナの適用範囲';

  @override
  String get personaScopeGlobal => 'すべての場所';

  @override
  String get personaScopeGlobalDescription => 'すべてのチャンネルで1つのペルソナ。';

  @override
  String get personaScopeChannel => 'チャンネルごと';

  @override
  String get personaScopeChannelDescription =>
      '各チャンネルがそれぞれのペルソナを保持します。新しいチャンネルはアカウントから始まります。';

  @override
  String get personaActiveForChannel => 'このチャンネルのアクティブなペルソナ';

  @override
  String get personaPickerChannelOnly => 'このチャンネルのみ';

  @override
  String get personaProfilePrivate => 'このペルソナのプロフィールは非公開です。';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return '画像ファイルが大きすぎます。$maxSize未満のファイルを選択してください。';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'KLIPYを検索';

  @override
  String get appUpdateDownloadFailed => 'アップデートをダウンロードできませんでした';

  @override
  String get appUpdateInstallFailed => 'アップデートをインストールできませんでした';

  @override
  String get personaChangeMessageFailed => 'メッセージのペルソナを変更できませんでした';

  @override
  String get personaActiveCleared => 'アクティブなペルソナを解除しました';

  @override
  String get klipyPoweredBy => 'KLIPY 提供';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'このペルソナでタグのペア「$pattern」が重複しています';
  }

  @override
  String personaAddTagPair(int count) {
    return 'タグのペアを追加 ($count/5)';
  }

  @override
  String get personaTagExampleText => 'テキスト';

  @override
  String get personaPreviewNameFallback => 'ユーザー';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne が予期せず終了しました。匿名のクラッシュデータとエラーデータを共有していただくと、問題をより早く修正できます。';

  @override
  String get crashReportingSectionDescription =>
      'クラッシュとパフォーマンスのデータを共有して、Tyne のバグ修正にご協力ください。デフォルトではオフです。';

  @override
  String get crashReportingDescription =>
      'レポートは、別のインスタンスにサインインしている場合でも、Tyne 独自のエラートラッカーに送信されます。インスタンス名、ID、メッセージの内容は含まれません。';

  @override
  String get instanceStatusSignalLink => '最新情報は Signal のチャットでお知らせします';

  @override
  String get instanceOutageBody => '再接続を試みています…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain はメンテナンス中です。復旧すると Tyne は自動的に再接続します。';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return '/$name を実行できませんでした: $detail';
  }

  @override
  String get guildCommandBroken => 'スクリプトに問題があります。';

  @override
  String guildCommandOneLine(String name) {
    return '/$name の後に入力する内容は1行に収めてください。';
  }

  @override
  String get permissionCreateCommands => 'コマンドを作成';

  @override
  String get permissionManageCommands => 'コマンドを管理';

  @override
  String get permissionUseExternalCommands => '外部のコマンドを使用';

  @override
  String get permissionCreateCommandsDescription =>
      'このコミュニティのコマンドを作成し、自分のコマンドを編集・削除できます。';

  @override
  String get permissionManageCommandsDescription =>
      'このコミュニティの誰のコマンドでも編集・削除できます。';

  @override
  String get permissionUseExternalCommandsDescription =>
      '他のコミュニティのコマンドを使用できます。';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'このチャンネルで他のコミュニティのコマンドを使用できます。';

  @override
  String get guildSettingsCategoryMessageTools => 'メッセージツール';

  @override
  String get guildSettingsCommands => 'コマンド';

  @override
  String get guildCommandsLoadFailed => 'コマンドを読み込めませんでした。';

  @override
  String get guildCommandsSubtitle => 'メンバーが /name と入力して投稿できるメッセージです。';

  @override
  String get guildCommandsSlots => 'コマンドスロット';

  @override
  String get guildCommandsNew => '新しいコマンド';

  @override
  String get guildCommandsSearch => 'コマンドを検索';

  @override
  String get guildCommandsEmptyTitle => 'コマンドがありません';

  @override
  String get guildCommandsEmptyBody => 'このコミュニティにはまだコマンドがありません。';

  @override
  String get guildCommandsSaved => 'コマンドを保存しました';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return '/$name を保存できませんでした: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return '/$name を編集';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '/$name を削除しますか？';
  }

  @override
  String get guildCommandDeleteBody =>
      'この操作は取り消せません。このコマンドで作成されたメッセージには、引き続き作成元のコマンドが表示されます。';

  @override
  String get guildCommandDelete => '削除';

  @override
  String get guildCommandDeleteCommand => 'コマンドを削除';

  @override
  String get guildCommandSectionCommand => 'コマンド';

  @override
  String get guildCommandName => '名前';

  @override
  String get guildCommandNameInvalid => '小文字、数字、-、_ を使い、32文字以内にしてください。';

  @override
  String get guildCommandNameTaken => 'この名前は、別のコマンドまたは組み込みコマンドですでに使われています。';

  @override
  String get guildCommandDescription => '説明';

  @override
  String get guildCommandSectionInput => '入力';

  @override
  String get guildCommandInputNone => 'なし';

  @override
  String get guildCommandInputOptional => '任意';

  @override
  String get guildCommandInputRequired => '必須';

  @override
  String get guildCommandHint => 'ヒント';

  @override
  String get guildCommandMessage => 'メッセージ';

  @override
  String get guildCommandInsert => '挿入:';

  @override
  String get guildCommandInsertPerson => '使った人';

  @override
  String get guildCommandInsertInput => '入力された内容';

  @override
  String get guildCommandPreview => 'プレビュー';

  @override
  String get guildCommandSampleInput => '入力例';

  @override
  String guildCommandMadeWith(String name) {
    return '/$name で作成';
  }

  @override
  String guildCommandClearBox(String name) {
    return '/$name を使うには、メッセージ欄を空にしてください';
  }

  @override
  String get guildCommandEmptyMessage => '何も投稿されないため、コマンドは失敗します。';

  @override
  String get guildCommandUseScriptEditor => 'スクリプトエディターを使う';

  @override
  String get guildCommandUseBasicEditor => '基本エディターを使う';

  @override
  String get guildCommandScript => 'スクリプト';

  @override
  String get guildCommandRunAgain => 'もう一度実行';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return '$name というタグはありません。';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return '$name というフィルターはありません。';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name が閉じられていません。';
  }

  @override
  String get guildCommandIssueTooLong => 'スクリプトが長すぎます。';

  @override
  String get guildCommandIssueTooLarge => 'スクリプトが生成するテキストが多すぎます。';

  @override
  String get guildCommandIssueTooSlow => 'スクリプトの実行に時間がかかりすぎました。';

  @override
  String get guildCommandIssueInvalid => 'この部分を読み取れません。';

  @override
  String get guildCommandIssueFailed => 'この部分はエラーで停止しました。';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return '$line 行目、$column 列目: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'スクリプトリファレンス';

  @override
  String get guildCommandReferencePerson => '使った人のメンション';

  @override
  String get guildCommandReferencePersonName => '使った人の名前';

  @override
  String get guildCommandReferenceTarget => 'メンションされた最初の人（いる場合）';

  @override
  String get guildCommandReferenceTargetName => 'その人の名前';

  @override
  String get guildCommandReferenceChannel => 'チャンネルのメンション';

  @override
  String get guildCommandReferenceCommunity => 'このコミュニティの名前';

  @override
  String get guildCommandExampleRandom => '選択肢を1つランダムに選ぶ';

  @override
  String get guildCommandExampleDepends => '入力された内容に応じてメッセージを変える';

  @override
  String get guildCommandExampleOneWord => '単語を1つランダムに選ぶ';

  @override
  String get guildCommandExampleWordForNumber => '数に合わせて単語を選ぶ';

  @override
  String get guildCommandExampleOrdinal => '数を 1st, 2nd, 3rd の形で書く';

  @override
  String get guildCommandFullGuide => 'スクリプトの完全ガイド';

  @override
  String get guildCommandCounters => 'カウンター';

  @override
  String get guildCommandCounterAdd => 'カウンターを追加';

  @override
  String get guildCommandCounterSeparately => '次ごとに別々に数える:';

  @override
  String get guildCommandCounterPersonMentioned => 'メンションされた人';

  @override
  String get guildCommandCounterChannel => 'チャンネル';

  @override
  String get guildCommandCounterPersonas => 'ペルソナを別々に数える';

  @override
  String get guildCommandCounterRemove => 'カウンターを削除';

  @override
  String get guildCommandCounterReset => 'カウントをリセット';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '$name のカウントをリセットしますか?元に戻すことはできません。';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      '小文字の英字、数字、_ を使い、英字で始めてください。スクリプトで既に使われている名前は使えません。';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'スクリプトでは $variable として使います。実行のたびに先に1増えるので、最初の実行では1になります。';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'すべてのメッセージで通知';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'オフの場合、活発な会話は一度だけ通知し、その後は既読にするか閉じるまで静かに更新されます。';

  @override
  String personaGalleryTitle(int count) {
    return 'ペルソナ（$count）';
  }

  @override
  String personaGallerySearchOther(String name) {
    return '$name のペルソナを検索';
  }

  @override
  String get personaGallerySearchOwn => '自分のペルソナを検索';

  @override
  String get personaGallerySortBy => '並べ替え';

  @override
  String get personaGallerySortName => '名前順（A–Z）';

  @override
  String get personaGallerySortMostUsed => 'よく使う順';

  @override
  String get personaGallerySortRecentlyUsed => '最近使った順';

  @override
  String get personaGalleryViewGallery => 'ギャラリー';

  @override
  String get personaGalleryViewList => 'リスト';

  @override
  String get personaGalleryViewAvatars => 'アバター';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナ',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '$total 件中 $shown 件のペルソナ';
  }

  @override
  String get personaGalleryNoMatch => '検索に一致するペルソナはありません。';

  @override
  String get personaGalleryLoadFailed => 'ペルソナを読み込めませんでした。';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の公開ペルソナ',
    );
    return 'ほかの人には $_temp0 が表示されます。';
  }

  @override
  String get personaGalleryShowHidden => '限定公開と非公開も表示';

  @override
  String get personaGalleryManage => 'ペルソナを管理';

  @override
  String get personaGalleryNonePublic =>
      '公開しているペルソナはまだありません。ペルソナの公開範囲を「公開」にすると、ほかの人にもここに表示されます。';

  @override
  String get personaGalleryNoBio => '自己紹介はまだありません。';

  @override
  String personaGalleryCreated(String date) {
    return '$date に作成';
  }

  @override
  String get personaBulkSelect => '選択';

  @override
  String get personaBulkSelectAll => 'すべて選択';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count 件選択中';
  }

  @override
  String get personaFilterAll => 'すべて';

  @override
  String get personaBulkMakePublic => '公開にする';

  @override
  String get personaBulkMakeUnlisted => '限定公開にする';

  @override
  String get personaBulkMakePrivate => '非公開にする';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナ',
    );
    return '$_temp0を公開にしますか？';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナ',
    );
    return '$_temp0を非公開にしますか？';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナ',
    );
    return '$_temp0を削除しますか？';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'ほかの人があなたのペルソナ一覧で見られるようになり、プロフィールを開けるようになります。いつでも元に戻せます。';

  @override
  String get personaBulkConfirmPrivateBody =>
      'プロフィールはほかの人から見えなくなります。名前とアバターはメッセージとリアクションに引き続き表示されます。';

  @override
  String get personaBulkConfirmDeleteBody =>
      '削除したペルソナは、あとで「設定 › ペルソナ」の「削除したペルソナ」から復元できます。';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナを公開にしました',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナを限定公開にしました',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナを非公開にしました',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナを削除しました',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => 'ペルソナを変更できませんでした。もう一度お試しください。';

  @override
  String get personaFilterEmpty => 'ここにはペルソナがありません。';

  @override
  String get personaGalleryChooseFeatured => '紹介するペルソナを選ぶ';

  @override
  String get personaUndo => '元に戻す';

  @override
  String get personaReactionsTitle => '自分のリアクション';

  @override
  String get personaReactionsEveryoneElse => 'その他';

  @override
  String get personaReactionsCurrent => '現在';

  @override
  String get personaReactionsAccount => 'アカウント';

  @override
  String get personaReactionsSomeoneElse => 'ほかの誰かとしてリアクション...';

  @override
  String get personaReactionsDone => '完了';

  @override
  String get personaSettingsReactionsHeader => 'リアクション';

  @override
  String get personaSettingsMultiReactions => '複数のペルソナで同時にリアクション';

  @override
  String get personaDuplicateButton => 'ペルソナを複製';

  @override
  String personaCopyOf(String name) {
    return '$name のコピー';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のチャット',
    );
    return 'すべての場所のシグナル · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のチャット',
    );
    return 'すべての場所で設定（$_temp0）';
  }

  @override
  String signalsEverywhereSet(String label) {
    return '$label をすべての場所で設定';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'すべてオフ';

  @override
  String get signalsEverywhereRestore => '復元…';

  @override
  String get signalsEverywhereNone => 'オンになっているシグナルはどこにもありません。';

  @override
  String get signalsRestoreTitle => 'シグナルを復元しますか？';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return '$time に $label をすべての場所で設定する前の状態に戻します。現在そこでオンになっているシグナルはオフになります。';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return '$time にすべてオフにする前の状態に戻します。現在そこでオンになっているシグナルはオフになります。';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return '$time の前回の復元より前の状態に戻します。現在そこでオンになっているシグナルはオフになります。';
  }

  @override
  String get signalsRestoreNow => '現在';

  @override
  String get signalsRestoreAfter => '復元後';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'もう投稿できないため対象外：$chats';
  }

  @override
  String get signalsRestoreConfirm => '復元';

  @override
  String get signalsRestoreUnavailable => '「復元」で変わる内容を読み込めませんでした。もう一度お試しください。';

  @override
  String get signalsRestoreNothing => '復元するものはありません。';

  @override
  String get signalsProfileMenu => 'シグナル';

  @override
  String get signalsEverywhereTurnOffChat => 'シグナルをオフにする';

  @override
  String signalsRestoreBeforeChange(String time) {
    return '$time のすべての場所での前回の変更より前の状態に戻します。現在そこでオンになっているシグナルはオフになります。';
  }

  @override
  String get personaCopyBadge => '新しいペルソナ';

  @override
  String get deletedPersonasTitle => '削除したペルソナ';

  @override
  String get deletedPersonasDescription =>
      '削除したペルソナは過去のメッセージには引き続き表示されますが、誰も選択できず、上限にも含まれません。復元すると、同じペルソナが履歴ごと戻ります。';

  @override
  String get deletedPersonasShow => '削除したペルソナを表示';

  @override
  String get deletedPersonasLoadFailed => '削除したペルソナを読み込めませんでした。';

  @override
  String get deletedPersonasEmpty => '削除したペルソナはありません。';

  @override
  String deletedPersonaDeletedAt(String date) {
    return '$date に削除';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回使用',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => '復元';

  @override
  String personaRestored(String name) {
    return '$name が戻りました。';
  }

  @override
  String personaRestoredWithout(String items) {
    return '$items なしで戻りました: 現在は別のペルソナが使用しています。';
  }

  @override
  String get personaRestoreFailed => 'ペルソナを復元できませんでした。';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return '$nameを復元';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'スタンプは元のサイズのまま保存されます（各辺最大2048ピクセル）。ファイルサイズは$maxSize未満である必要があります。これより大きい静止画像は自動的に縮小・圧縮されます。アニメーションスタンプとSVGは、あらかじめ制限内に収まっている必要があります。';
  }

  @override
  String get importedUserTag => 'インポート済み';

  @override
  String get importedUserTooltip =>
      'Tyne にいない人のためのプレースホルダー：これらのメッセージは Discord からインポートされました。';

  @override
  String importedDmBarrier(String name) {
    return '$name は Tyne にいません。この会話は Discord からインポートされたもので、新しいメッセージは届きません。';
  }

  @override
  String get guildEmojiSortAndGroup => '並び替えとグループ化';

  @override
  String get guildEmojiSortName => '名前順（A–Z）';

  @override
  String get guildEmojiSortRecent => '最近追加';

  @override
  String get guildEmojiGroupSplit => '非アニメーションとアニメーションを分ける';

  @override
  String get guildEmojiGroupTogether => 'すべてを1つのリストに';

  @override
  String guildEmojiAllSection(int count) {
    return '絵文字 ($count)';
  }

  @override
  String get forwardAs => '転送する名義';

  @override
  String forwardAsName(String name) {
    return '$nameとして転送';
  }

  @override
  String get personaGroupNew => '新しいグループ';

  @override
  String get personaGroupNameLabel => 'グループ名';

  @override
  String get personaGroupCreate => 'グループを作成';

  @override
  String get personaGroupRename => 'グループ名を変更';

  @override
  String get personaGroupDelete => 'グループを削除';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'グループ「$name」を削除しますか？中のペルソナはそのまま残ります。';
  }

  @override
  String get personaGroupNone => 'グループなし';

  @override
  String get personaGroups => 'グループ';

  @override
  String get personaGroupAddTo => 'グループに追加';

  @override
  String get personaGroupNewEllipsis => '新しいグループ…';

  @override
  String get personaGroupSelectMembers => '中のペルソナを選択';

  @override
  String get personaGroupsDone => '完了';

  @override
  String personaGroupOptions(String name) {
    return '$nameのオプション';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return '「$name」から外す';
  }

  @override
  String get personaGroupFailed => 'グループを変更できませんでした。もう一度お試しください。';

  @override
  String get personaMentionableByLabel => 'メンションを許可する相手';

  @override
  String get personaMentionableByEveryone => '全員';

  @override
  String get personaMentionableBySelf => '自分のみ';

  @override
  String get personaMentionableByNobody => 'なし';

  @override
  String get personaMentionableByEveryoneDescription =>
      '@ の入力時や検索時に、誰でもこのペルソナを見つけられます。';

  @override
  String get personaMentionableBySelfDescription =>
      '@ の入力時や検索時に見つけられるのは自分のアカウントだけです。';

  @override
  String get personaMentionableByNobodyDescription =>
      '@ の候補や検索フィルターに表示されません（自分にも）。発言はでき、プロフィールは公開範囲に従います。';

  @override
  String get personaMentionableByFollows => '選ぶまでは公開範囲に従います。';

  @override
  String get personaMentionableByFollowVisibility => '公開範囲に従う';

  @override
  String get personaBulkMentions => 'メンション';

  @override
  String get personaBulkMentionsEveryone => '全員にメンションを許可';

  @override
  String get personaBulkMentionsSelf => '自分だけにメンションを許可';

  @override
  String get personaBulkMentionsNobody => '誰にもメンションを許可しない';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナを全員がメンションできるようにしました',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナを自分だけがメンションできるようにしました',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナを誰もメンションできないようにしました',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のペルソナのメンションを公開範囲に従うようにしました',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable => 'このペルソナはメンション候補に誰にも表示されません';

  @override
  String get bookmarkRemoveConfirmDescription => 'このブックマークを削除しますか？';

  @override
  String get chatAudioViewCover => 'ジャケットを表示';

  @override
  String get mediaViewerShowControls => 'コントロールを表示';

  @override
  String get mediaViewerHideControls => 'コントロールを隠す';

  @override
  String get personaBlockButton => 'ブロック';

  @override
  String get personaUnblockButton => 'ブロックを解除';

  @override
  String get personaBlockConfirmTitle => 'ペルソナをブロック';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '$personaNameをブロックしますか？このペルソナのメッセージは、ブロックしたユーザーと同じように折りたたまれます。$ownerNameのほかのペルソナには影響しません。';
  }

  @override
  String get personaUnblockConfirmTitle => 'ペルソナのブロックを解除';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '$personaNameのブロックを解除しますか？';
  }

  @override
  String get personaBlockFailed => 'ペルソナをブロックできませんでした。もう一度お試しください。';

  @override
  String get personaUnblockFailed => 'ペルソナのブロックを解除できませんでした。もう一度お試しください。';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => '絵文字の後にスペースを入れる';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'オフにすると絵文字同士を隙間なく並べられます。複数の絵文字を組み合わせた絵に使えます。';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => '絵文字の間隔';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyneアプリのプライバシーポリシー';

  @override
  String get gatewayOfflineToastTyne => 'オフラインです。オンラインに戻ると Tyne は自動的に再接続します。';

  @override
  String get matureContentAppLockedBodyTyne =>
      'iPhoneとiPadでは18歳以上向けコンテンツがオフになっています。18歳以上向けに指定されたコミュニティやチャンネルをここで見るには、ウェブまたはデスクトップで Tyne を開き、設定の「プライバシー」で「iPhoneとiPadで18歳以上向けコンテンツを許可」をオンにしてください。';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'ここで「表示」を選ぶには、ウェブまたはデスクトップで Tyne を開き、設定の「プライバシー」で「iPhoneとiPadで18歳以上向けコンテンツを許可」をオンにしてください。';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return '$processor をお使いのようです。その上に Tyne の処理を重ねると、ポンピングや歪みが発生する可能性があります。ダイレクト入力では、オーディオはそのまま通過します。';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'バックグラウンド配信が制限されています。通知が時間どおりに届くよう、Tyne のバックグラウンド実行を許可してください';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'レポートには、クラッシュログ、エラー、パフォーマンスデータ、ネットワークリクエストの所要時間、問題が起きるまでに表示した画面とタップが含まれ、このインストール用のランダムなIDに紐づけられます。メッセージの内容が含まれることはなく、送信先は Tyne 自身のエラートラッカーだけです。この設定はいつでもオフにできます。';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'このインスタンスはこのアプリに対して古いバージョンです。$domain の運営者に更新を依頼してください。';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain は、このアプリが対応しているよりも新しいバージョンのサーバーを使用しています。アプリを更新してから、もう一度お試しください。';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domainは安全な接続（https）を使用していません。Tyne がhttpで接続するのは、ローカルネットワーク上のインスタンスだけです。';
  }

  @override
  String get assistantNeedsLoginTyne => 'まず Tyne を開いてサインインしてください。';

  @override
  String get assistantNotFoundTyne => 'Tyne でそれを見つけられませんでした。';

  @override
  String get assistantFailedTyne => 'Tyne がその操作を完了できませんでした。';

  @override
  String get assistantOkOpenedTyne => 'Tyne を開いています。';

  @override
  String get appLockSettingDescriptionTyne =>
      '選択した時間バックグラウンドにあると、Tyne は PIN の入力を求めます。アプリロックは、このデバイス上のすべてのアカウントに適用されます。';

  @override
  String get appLockTurnOffConfirmBodyTyne => 'Tyne は PIN を求めずに開くようになります。';

  @override
  String get appLockUnlockTitleTyne => 'Tyne のロックを解除';

  @override
  String get appLockBiometricReasonTyne => 'Tyne のロックを解除';

  @override
  String get appLockRowDescriptionTyne => 'Tyne を開くときに PIN を要求';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'オン。Tyne から離れるとすぐにロックされます。';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Tyne を開くときに PIN または $method を要求';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'この接続からはまだこのステージに参加できません。Tyne を再起動して、もう一度お試しください。';

  @override
  String messageA11yAccount(String name) {
    return 'アカウント: $name';
  }

  @override
  String get personaRemoveTagPair => 'タグのペアを削除';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne はすべてのお気に入りをファイルとしてこのスマートフォンに保存し、お気に入りを追加または削除するとコピーを更新します。お気に入りの元のファイルが利用できなくなった場合は、このコピーから復元できます。';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne はすべてのお気に入りをファイルとして選んだフォルダーに保存し、お気に入りを追加または削除するとフォルダーを更新します。お気に入りの元のファイルが利用できなくなった場合は、このコピーから復元できます。';

  @override
  String get favoriteItemsImportNewerTyne =>
      'このアーカイブは新しいバージョンの Tyne で作成されています。アプリを更新してもう一度お試しください。';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'このファイルを読み込めません。Tyne のお気に入りアーカイブ (.zip) またはリンクの一覧 (.txt) を選択してください。';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne はこのスマートフォンにコピーを保存できませんでした。もう一度お試しください。';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne がフォルダーを見つけられません。ドライブを接続し直すか、別のフォルダーを選択してください。';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne にはこのフォルダーへの書き込み権限がありません。別のフォルダーを選択するか、権限を変更してください。';

  @override
  String get backupCodesGenerateNew => '新しいコードを生成';

  @override
  String get backupCodesGenerateNewDescription =>
      'アカウント復旧用のバックアップコードを新しく発行します。古いコードは使えなくなります。';

  @override
  String get backupCodesRegenerateTitle => 'バックアップコードを再生成';

  @override
  String get backupCodesRegenerateDescription =>
      '既存のバックアップコードは無効になり、新しいコードが生成されます。';

  @override
  String get discardChangesTitle => '保存されていない変更を破棄しますか？';

  @override
  String get discardChangesDescription => '変更はまだ保存されていません。破棄すると元に戻せません。';

  @override
  String get discardChangesKeepEditing => '編集を続ける';

  @override
  String get discardChangesConfirm => '変更を破棄';

  @override
  String personaDraftRestored(String time) {
    return '保存されていない変更を復元しました（$time）。';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return '保存されていない変更を復元しました（$time）。新しい画像は含まれません。';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Tyneやほかのインスタンスで複数のアカウントに同時にサインインしたままにできます。アカウントバー、アカウントの切り替え、全アカウント共通の受信箱が使えます。';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne は再接続しています。オンラインに戻ってから、もう一度お試しください。';

  @override
  String get voiceDetailsReconnectingHintTyne => '接続が一瞬途切れました。Tyne が通話に戻しています。';

  @override
  String get voicePanelReasonNoReplyTyne => '参加リクエストに対する Tyne の応答が間に合いませんでした。';

  @override
  String get voicePanelReasonTransportTyne => 'Tyne はボイスサーバーに接続できませんでした。';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'チャンネルが満員か、より新しいバージョンの Tyne が必要な可能性があります。';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyneが混み合っているため、$filenameを準備できませんでした。しばらくしてからもう一度お試しください。';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filenameを送信できませんでした。Tyneは写真や動画から位置情報などの隠れた情報を取り除きますが、このファイルではできませんでした。PNGまたはJPEGで新しいコピーを保存してお試しください。';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filenameを送信できませんでした。Tyneは写真や動画から位置情報などの隠れた情報を取り除きますが、このファイルではできませんでした。別の形式に変換してお試しください。';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel => '使っていない絵文字とアバターの保存期間';

  @override
  String get advancedSettingKeepSmallImagesDescription => 'コミュニティアイコンも含みます。';

  @override
  String get advancedSettingKeepSmallImagesYear => '1年';

  @override
  String get voiceMinimizeOwnPicture => '自分の画像を最小化';

  @override
  String get voiceShowOwnPicture => '自分の画像を表示';
}
