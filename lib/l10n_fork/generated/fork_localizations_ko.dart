// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class ForkLocalizationsKo extends ForkLocalizations {
  ForkLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get chatMessageChangePersona => '페르소나 변경';

  @override
  String get chatAttachmentPanelVoice => '음성';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => '빠른 전환 버튼';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      '입력창의 음성 메시지 버튼을 빠른 전환 버튼으로 교체하여 편리하게 이동';

  @override
  String get userSettingsCheckForUpdates => '업데이트 확인';

  @override
  String get userSettingsCheckingForUpdates => '업데이트 확인 중…';

  @override
  String get userSettingsAppUpToDate => 'Tyne가 최신 상태입니다';

  @override
  String get userSettingsUpdateAvailableTitle => '업데이트 사용 가능';

  @override
  String get userSettingsUpdateDownloadAction => '다운로드 및 설치';

  @override
  String get userSettingsUpdateInstallAction => '업데이트 설치';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return '업데이트 다운로드 중($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed => '업데이트 확인 또는 다운로드에 실패했습니다.';

  @override
  String get personaSelectTitle => '페르소나 선택';

  @override
  String get personaSettingsHeader => '페르소나 설정';

  @override
  String get personaManageAction => '관리';

  @override
  String get personaSearchPlaceholder => '페르소나, 태그, 대명사 검색...';

  @override
  String get personaModeManual => '수동';

  @override
  String get personaModeLast => '최근 사용됨';

  @override
  String get personaModeManualDescription => '변경할 때까지 항상 선택한 페르소나로 전송됩니다.';

  @override
  String get personaModeLastDescription => '마지막 메시지에서 사용한 페르소나로 자동 전환됩니다.';

  @override
  String get personaRecentHeader => '최근 페르소나';

  @override
  String personaAllHeader(int count) {
    return '모든 페르소나 ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return '검색 결과 ($count)';
  }

  @override
  String get personaRootAccountLabel => '기본 계정 (기본값)';

  @override
  String get personaEmptyState => '아직 구성된 페르소나가 없습니다. 페르소나 관리에서 생성하세요.';

  @override
  String get personaEmptySearch => '일치하는 페르소나를 찾을 수 없습니다.';

  @override
  String get personaEditTitle => '페르소나 편집';

  @override
  String get personaCreateTitle => '페르소나 생성';

  @override
  String get personaDisplayNameLabel => '표시 이름';

  @override
  String get personaPronounsLabel => '대명사';

  @override
  String get personaPronounsHint => '예: they/them';

  @override
  String get personaAliasesLabel => '별칭';

  @override
  String get personaAliasLabel => '별칭';

  @override
  String get personaAliasesHelp => '이 페르소나를 찾기 위한 다른 이름';

  @override
  String personaAddAlias(int count, int max) {
    return '별칭 추가 ($count/$max)';
  }

  @override
  String get personaRemoveAlias => '별칭 삭제';

  @override
  String get personaBioHint => '이 페르소나에 대해 알려주세요...';

  @override
  String get personaUpdatedToast => '페르소나 업데이트됨';

  @override
  String personaUpdateFailedToast(String error) {
    return '페르소나 업데이트 실패: $error';
  }

  @override
  String get personaSectionTitle => '페르소나';

  @override
  String get personaDisplayNameHint => '페르소나 이름';

  @override
  String personaSendingAsTag(String name) {
    return '$name 님으로 보내는 중 (태그로 일치)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return '$name 님으로 보내는 중 (고정됨)';
  }

  @override
  String personaSendingAs(String name) {
    return '$name 님으로 보내는 중';
  }

  @override
  String personaPostingAs(String name) {
    return '$name 님으로 게시하는 중';
  }

  @override
  String personaSendingAsRoot(String username) {
    return '@$username 님으로 보내는 중';
  }

  @override
  String get personaSendHeldNotLoaded => '전송되지 않음: 페르소나를 아직 불러오지 못했습니다.';

  @override
  String personaSendHeldAskAccount(String username) {
    return '전송되지 않음: 페르소나를 아직 불러오지 못했습니다. 대신 @$username(으)로 보낼까요?';
  }

  @override
  String get personaSendAsAccountAction => '그래도 보내기';

  @override
  String get personaMainAccount => '기본 계정';

  @override
  String get personaEditPersona => '페르소나 편집';

  @override
  String get userSettingsNavPersonas => '페르소나';

  @override
  String get personaSettingsDescription =>
      '활성 페르소나 모드와 사용자 지정 표시 태그를 구성하고 개별 페르소나를 관리하세요.';

  @override
  String get personaDisplayTagSection => '표시 태그';

  @override
  String get personaDisplayTagDescription =>
      '메시지의 모든 페르소나 이름 옆에 표시 태그가 나타납니다. 표시 태그를 설정하지 않으면 계정 프로필 사진이 표시됩니다.';

  @override
  String get personaDisplayTagLabel => '표시 태그 텍스트';

  @override
  String get personaDisplayTagHint => '예: SYS';

  @override
  String get personaDisplayTagIconLabel => '표시 태그 아이콘';

  @override
  String get personaUploadTagIcon => '아이콘 업로드';

  @override
  String get personaChangeTagIcon => '아이콘 변경';

  @override
  String get personaRemoveTagIcon => '아이콘 삭제';

  @override
  String get personaChatPreviewTitle => '채팅 미리보기';

  @override
  String get personaChatPreviewSampleMessage =>
      '안녕하세요! 표시 태그와 활성 페르소나가 적용된 메시지가 어떻게 표시되는지 보여주는 미리보기입니다.';

  @override
  String get personaListTitle => '구성된 페르소나';

  @override
  String get personaAddButton => '페르소나 추가';

  @override
  String get personaActiveBadge => '활성';

  @override
  String get personaMakeActive => '활성 상태로 설정';

  @override
  String get personaDeleteTitle => '페르소나 삭제';

  @override
  String personaDeleteMessage(String name) {
    return '\"$name\"을(를) 삭제하시겠어요? 삭제된 페르소나는 나중에 설정 › 페르소나의 삭제된 페르소나에서 복원할 수 있습니다.';
  }

  @override
  String get personaDeleteConfirm => '삭제';

  @override
  String get personaDeletedToast => '페르소나 삭제됨';

  @override
  String get personaCreatedToast => '페르소나 생성됨';

  @override
  String personaCreateFailedToast(String error) {
    return '페르소나 생성 실패: $error';
  }

  @override
  String get personaChangeAvatar => '아바타 변경';

  @override
  String get personaRemoveAvatar => '아바타 삭제';

  @override
  String get personaUploadAvatar => '아바타 업로드';

  @override
  String get personaTagsLabel => '페르소나 태그';

  @override
  String get personaAutoTagDisabledLabel => '이 페르소나의 태그를 인식하지 않기';

  @override
  String get personaAutoTagDisabledDescription =>
      '이 태그를 입력해도 이 페르소나로 전환되지 않습니다. 태그는 입력한 그대로 전송됩니다.';

  @override
  String get personaTagPrefixLabel => '접두사';

  @override
  String get personaTagSuffixLabel => '접미사';

  @override
  String get personaVisibilityLabel => '공개 범위';

  @override
  String get personaVisibilityUnlisted => '일부 공개';

  @override
  String get personaVisibilityPublic => '공개';

  @override
  String get personaVisibilityPrivate => '비공개';

  @override
  String get personaNameRequired => '페르소나 표시 이름을 입력해 주세요';

  @override
  String get personaNameTooLong => '페르소나 표시 이름은 100자 이하여야 합니다';

  @override
  String get personaTagPrefixTooLong => '페르소나 태그 접두사는 32자 이하여야 합니다';

  @override
  String get personaTagSuffixTooLong => '페르소나 태그 접미사는 32자 이하여야 합니다';

  @override
  String personaTagCollisionError(String tag, String name) {
    return '\'$tag\' 태그는 이미 \'$name\'에서 사용 중입니다.';
  }

  @override
  String get chatInsertTimestamp => '타임스탬프 삽입';

  @override
  String get chatAttachmentSendVoiceMessage => '음성 메시지 보내기';

  @override
  String get timestampPickerTitle => '타임스탬프 삽입';

  @override
  String get timestampPickerInsert => '삽입';

  @override
  String get timestampCopied => '타임스탬프가 복사되었습니다';

  @override
  String get timestampPickerTimeLabel => '시간';

  @override
  String get timestampPickerDateLabel => '날짜';

  @override
  String get timestampPickerTimeSectionLabel => '시간';

  @override
  String get timestampPickerTimezoneLabel => '시간대';

  @override
  String get timestampPickerFormatPreviewLabel => '형식 미리보기';

  @override
  String get timestampPickerNlpPlaceholder => '예: 내일 오후 3시, 2시간 후, 지금';

  @override
  String get timestampPickerSearchTimezones => '시간대 검색...';

  @override
  String get userProfileTimezoneSettingLabel => '시간대';

  @override
  String get userProfileTimezoneSettingDescription =>
      '프로필에 현지 시간을 표시하는 데 사용됩니다.';

  @override
  String get userProfileTimezoneNone => '없음';

  @override
  String get chatReactAs => '다른 프로필로 반응하기...';

  @override
  String get emojiCopy => '이모티콘 복사';

  @override
  String get emojiCopyLink => '링크 복사';

  @override
  String get emojiMarkFrequentlyUsed => '자주 사용함으로 표시';

  @override
  String get emojiUnmarkFrequentlyUsed => '자주 사용함 표시 해제';

  @override
  String get emojiMarkFrequentlyUsedByPersona => '이 페르소나가 자주 사용함으로 표시';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona => '이 페르소나의 자주 사용함 표시 해제';

  @override
  String get personaSignatureEmojisLabel => '시그니처 이모지';

  @override
  String get personaSignatureEmojisDescription =>
      '시그니처 이모지로 반응하면 활성 페르소나와 관계없이 항상 이 페르소나로 반응합니다.';

  @override
  String get personaAddSignatureEmoji => '이모지 추가';

  @override
  String get personaSignatureEmojiAlreadyAdded => '이 이모지는 이미 시그니처 이모지로 추가되었습니다';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return '시그니처 이모지가 이미 \"$name\" 페르소나에서 사용 중입니다';
  }

  @override
  String get personaRemoveSignatureEmoji => '시그니처 이모지 삭제';

  @override
  String get signalBarLabel => '시그널 바';

  @override
  String get signalBarShow => '시그널 바 표시';

  @override
  String get signalBarHide => '시그널 바 숨기기';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => '이 시그널을 켠 사람이 없어요';

  @override
  String get signalBarReset => '모두의 시그널 초기화';

  @override
  String signalBarTurnOff(String name) {
    return '$name 끄기';
  }

  @override
  String get signalBarDmTurnOn => '시그널 바 켜기';

  @override
  String get signalBarDmTurnOff => '시그널 바 끄기';

  @override
  String instanceUrlHelperDefault(String domain) {
    return '기본 인스턴스에는 $domain 주소를 사용하고, 다른 인스턴스는 정확한 URL을 입력하세요.';
  }

  @override
  String get instanceResetToDefault => '기본 인스턴스로 재설정';

  @override
  String get personaScopeTitle => '페르소나 적용 범위';

  @override
  String get personaScopeGlobal => '모든 곳';

  @override
  String get personaScopeGlobalDescription => '모든 채널에 하나의 페르소나.';

  @override
  String get personaScopeChannel => '채널마다';

  @override
  String get personaScopeChannelDescription =>
      '각 채널이 자신의 페르소나를 유지합니다. 새 채널은 내 계정으로 시작합니다.';

  @override
  String get personaActiveForChannel => '이 채널의 활성 페르소나';

  @override
  String get personaPickerChannelOnly => '이 채널에서만';

  @override
  String get personaProfilePrivate => '이 페르소나의 프로필은 비공개입니다.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return '이미지 파일이 너무 큽니다. $maxSize 미만의 파일을 선택하세요.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'KLIPY 검색';

  @override
  String get appUpdateDownloadFailed => '업데이트를 다운로드하지 못했어요';

  @override
  String get appUpdateInstallFailed => '업데이트를 설치하지 못했어요';

  @override
  String get personaChangeMessageFailed => '메시지의 페르소나를 변경하지 못했어요';

  @override
  String get personaActiveCleared => '활성 페르소나가 해제됐어요';

  @override
  String get klipyPoweredBy => 'KLIPY 제공';

  @override
  String personaTagPairDuplicate(String pattern) {
    return '이 페르소나에 태그 쌍 \'$pattern\'이(가) 중복돼요';
  }

  @override
  String personaAddTagPair(int count) {
    return '태그 쌍 추가 ($count/5)';
  }

  @override
  String get personaTagExampleText => '텍스트';

  @override
  String get personaPreviewNameFallback => '사용자';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne가 예기치 않게 종료되었습니다. 익명의 충돌 및 오류 데이터를 공유하면 문제를 더 빠르게 해결하는 데 도움이 됩니다.';

  @override
  String get crashReportingSectionDescription =>
      '충돌 및 성능 데이터를 공유하여 Tyne의 버그 수정을 도와주세요. 기본적으로 꺼져 있습니다.';

  @override
  String get crashReportingDescription =>
      '다른 인스턴스에 로그인한 경우에도 보고서는 Tyne 자체 오류 추적기로 전송됩니다. 인스턴스 이름, ID 또는 메시지 내용은 포함되지 않습니다.';

  @override
  String get instanceStatusSignalLink => 'Signal 채팅방에서 소식을 확인하세요';

  @override
  String get instanceOutageBody => '다시 연결을 시도하는 중…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain이(가) 점검 중입니다. 복구되면 Tyne이 자동으로 다시 연결됩니다.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return '/$name을(를) 실행할 수 없습니다: $detail';
  }

  @override
  String get guildCommandBroken => '스크립트에 문제가 있습니다.';

  @override
  String guildCommandOneLine(String name) {
    return '/$name 뒤에 입력하는 내용은 한 줄이어야 합니다.';
  }

  @override
  String get permissionCreateCommands => '명령 만들기';

  @override
  String get permissionManageCommands => '명령 관리';

  @override
  String get permissionUseExternalCommands => '외부 명령 사용';

  @override
  String get permissionCreateCommandsDescription =>
      '이 커뮤니티의 명령을 만들고 내 명령을 수정하거나 삭제합니다.';

  @override
  String get permissionManageCommandsDescription =>
      '이 커뮤니티에서 누구의 명령이든 수정하거나 삭제합니다.';

  @override
  String get permissionUseExternalCommandsDescription => '다른 커뮤니티의 명령을 사용합니다.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      '이 채널에서 다른 커뮤니티의 명령을 사용합니다.';

  @override
  String get guildSettingsCategoryMessageTools => '메시지 도구';

  @override
  String get guildSettingsCommands => '명령';

  @override
  String get guildCommandsLoadFailed => '명령을 불러올 수 없습니다.';

  @override
  String get guildCommandsSubtitle => '멤버가 /name을 입력해 게시할 수 있는 메시지입니다.';

  @override
  String get guildCommandsSlots => '명령 슬롯';

  @override
  String get guildCommandsNew => '새 명령';

  @override
  String get guildCommandsSearch => '명령 검색';

  @override
  String get guildCommandsEmptyTitle => '명령 없음';

  @override
  String get guildCommandsEmptyBody => '이 커뮤니티에는 아직 명령이 없습니다.';

  @override
  String get guildCommandsSaved => '명령이 저장되었습니다';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return '/$name을(를) 저장할 수 없습니다: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return '/$name 수정';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return '/$name을(를) 삭제할까요?';
  }

  @override
  String get guildCommandDeleteBody =>
      '이 작업은 되돌릴 수 없습니다. 이 명령으로 만든 메시지에는 어떤 명령으로 만들었는지 계속 표시됩니다.';

  @override
  String get guildCommandDelete => '삭제';

  @override
  String get guildCommandDeleteCommand => '명령 삭제';

  @override
  String get guildCommandSectionCommand => '명령';

  @override
  String get guildCommandName => '이름';

  @override
  String get guildCommandNameInvalid => '소문자, 숫자, -, _만 사용해 32자 이내로 입력하세요.';

  @override
  String get guildCommandNameTaken => '다른 명령 또는 기본 제공 명령이 이미 이 이름을 사용하고 있습니다.';

  @override
  String get guildCommandDescription => '설명';

  @override
  String get guildCommandSectionInput => '입력';

  @override
  String get guildCommandInputNone => '없음';

  @override
  String get guildCommandInputOptional => '선택';

  @override
  String get guildCommandInputRequired => '필수';

  @override
  String get guildCommandHint => '힌트';

  @override
  String get guildCommandMessage => '메시지';

  @override
  String get guildCommandInsert => '삽입:';

  @override
  String get guildCommandInsertPerson => '실행한 사람';

  @override
  String get guildCommandInsertInput => '입력한 내용';

  @override
  String get guildCommandPreview => '미리보기';

  @override
  String get guildCommandSampleInput => '입력 예시';

  @override
  String guildCommandMadeWith(String name) {
    return '/$name(으)로 만든 메시지';
  }

  @override
  String guildCommandClearBox(String name) {
    return '/$name을(를) 사용하려면 메시지 입력란을 비우세요';
  }

  @override
  String get guildCommandEmptyMessage => '아무것도 게시되지 않으므로 명령이 실패합니다.';

  @override
  String get guildCommandUseScriptEditor => '스크립트 편집기 사용';

  @override
  String get guildCommandUseBasicEditor => '기본 편집기 사용';

  @override
  String get guildCommandScript => '스크립트';

  @override
  String get guildCommandRunAgain => '다시 실행';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return '$name(이)라는 태그가 없습니다.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return '$name(이)라는 필터가 없습니다.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name이(가) 닫히지 않았습니다.';
  }

  @override
  String get guildCommandIssueTooLong => '스크립트가 너무 깁니다.';

  @override
  String get guildCommandIssueTooLarge => '스크립트가 만드는 텍스트가 너무 많습니다.';

  @override
  String get guildCommandIssueTooSlow => '스크립트를 실행하는 데 시간이 너무 오래 걸렸습니다.';

  @override
  String get guildCommandIssueInvalid => '이 부분을 읽을 수 없습니다.';

  @override
  String get guildCommandIssueFailed => '이 부분에서 오류가 발생해 중단되었습니다.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return '$line행 $column열: $problem';
  }

  @override
  String get guildCommandReferenceTitle => '스크립트 참조';

  @override
  String get guildCommandReferencePerson => '실행한 사람 멘션';

  @override
  String get guildCommandReferencePersonName => '실행한 사람의 이름';

  @override
  String get guildCommandReferenceTarget => '멘션된 첫 번째 사람(있는 경우)';

  @override
  String get guildCommandReferenceTargetName => '그 사람의 이름';

  @override
  String get guildCommandReferenceChannel => '채널 멘션';

  @override
  String get guildCommandReferenceCommunity => '이 커뮤니티의 이름';

  @override
  String get guildCommandExampleRandom => '선택지 하나를 무작위로 고르기';

  @override
  String get guildCommandExampleDepends => '입력한 내용에 따라 메시지 바꾸기';

  @override
  String get guildCommandExampleOneWord => '단어 하나를 무작위로 고르기';

  @override
  String get guildCommandExampleWordForNumber => '숫자에 맞는 단어 고르기';

  @override
  String get guildCommandExampleOrdinal => '숫자를 1st, 2nd, 3rd처럼 쓰기';

  @override
  String get guildCommandFullGuide => '스크립트 전체 가이드';

  @override
  String get guildCommandCounters => '카운터';

  @override
  String get guildCommandCounterAdd => '카운터 추가';

  @override
  String get guildCommandCounterSeparately => '다음마다 따로 세기:';

  @override
  String get guildCommandCounterPersonMentioned => '멘션된 사람';

  @override
  String get guildCommandCounterChannel => '채널';

  @override
  String get guildCommandCounterPersonas => '페르소나를 따로 세기';

  @override
  String get guildCommandCounterRemove => '카운터 제거';

  @override
  String get guildCommandCounterReset => '횟수 초기화';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return '$name의 횟수를 초기화할까요? 되돌릴 수 없습니다.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      '영문 소문자, 숫자, _를 사용하고 문자로 시작하며, 스크립트가 이미 쓰는 이름은 피하세요.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return '스크립트에서 $variable(으)로 사용하세요. 실행할 때마다 먼저 1을 더하므로 첫 실행은 1을 읽습니다.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => '모든 메시지마다 알림';

  @override
  String get notificationsAlertEveryMessageDescription =>
      '끄면 활발한 대화는 한 번만 알리고, 읽거나 닫을 때까지 조용히 업데이트됩니다.';

  @override
  String personaGalleryTitle(int count) {
    return '페르소나 ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return '$name님의 페르소나 검색';
  }

  @override
  String get personaGallerySearchOwn => '내 페르소나 검색';

  @override
  String get personaGallerySortBy => '정렬 기준';

  @override
  String get personaGallerySortName => '이름순 (A–Z)';

  @override
  String get personaGallerySortMostUsed => '많이 사용한 순';

  @override
  String get personaGallerySortRecentlyUsed => '최근 사용한 순';

  @override
  String get personaGalleryViewGallery => '갤러리';

  @override
  String get personaGalleryViewList => '목록';

  @override
  String get personaGalleryViewAvatars => '아바타';

  @override
  String personaGalleryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개',
    );
    return '$_temp0';
  }

  @override
  String personaGalleryCountFiltered(int shown, int total) {
    return '페르소나 $total개 중 $shown개';
  }

  @override
  String get personaGalleryNoMatch => '검색과 일치하는 페르소나가 없습니다.';

  @override
  String get personaGalleryLoadFailed => '페르소나를 불러오지 못했습니다.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '공개 페르소나 $count개',
    );
    return '다른 사람에게는 $_temp0가 보입니다.';
  }

  @override
  String get personaGalleryShowHidden => '일부 공개와 비공개도 표시';

  @override
  String get personaGalleryManage => '페르소나 관리';

  @override
  String get personaGalleryNonePublic =>
      '아직 공개된 페르소나가 없어요. 페르소나의 공개 범위를 공개로 설정하면 다른 사람에게도 여기에 표시됩니다.';

  @override
  String get personaGalleryNoBio => '아직 소개가 없습니다.';

  @override
  String personaGalleryCreated(String date) {
    return '$date에 생성됨';
  }

  @override
  String get personaBulkSelect => '선택';

  @override
  String get personaBulkSelectAll => '모두 선택';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get personaFilterAll => '전체';

  @override
  String get personaBulkMakePublic => '공개로 설정';

  @override
  String get personaBulkMakeUnlisted => '일부 공개로 설정';

  @override
  String get personaBulkMakePrivate => '비공개로 설정';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개',
    );
    return '$_temp0를 공개로 설정할까요?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개',
    );
    return '$_temp0를 비공개로 설정할까요?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개',
    );
    return '$_temp0를 삭제할까요?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      '다른 사람이 내 페르소나 목록에서 볼 수 있고 프로필을 열 수 있게 됩니다. 언제든 다시 바꿀 수 있습니다.';

  @override
  String get personaBulkConfirmPrivateBody =>
      '프로필이 다른 사람에게 숨겨집니다. 이름과 아바타는 메시지와 반응에 계속 표시됩니다.';

  @override
  String get personaBulkConfirmDeleteBody =>
      '삭제된 페르소나는 나중에 설정 › 페르소나의 삭제된 페르소나에서 복원할 수 있습니다.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개가 공개로 설정됨',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개가 일부 공개로 설정됨',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개가 비공개로 설정됨',
    );
    return '$_temp0';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개 삭제됨',
    );
    return '$_temp0';
  }

  @override
  String get personaBulkFailed => '페르소나를 변경하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get personaFilterEmpty => '여기에는 페르소나가 없습니다.';

  @override
  String get personaGalleryChooseFeatured => '보여 줄 페르소나 선택';

  @override
  String get personaUndo => '실행 취소';

  @override
  String get personaReactionsTitle => '내 반응';

  @override
  String get personaReactionsEveryoneElse => '그 외 모두';

  @override
  String get personaReactionsCurrent => '현재';

  @override
  String get personaReactionsAccount => '계정';

  @override
  String get personaReactionsSomeoneElse => '다른 누군가로 반응하기...';

  @override
  String get personaReactionsDone => '완료';

  @override
  String get personaSettingsReactionsHeader => '반응';

  @override
  String get personaSettingsMultiReactions => '여러 페르소나로 동시에 반응하기';

  @override
  String get personaDuplicateButton => '페르소나 복제';

  @override
  String personaCopyOf(String name) {
    return '$name의 사본';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채팅 $count개',
    );
    return '모든 곳의 내 시그널 · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '채팅 $count개',
    );
    return '모든 곳에 설정 ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return '모든 곳에 $label 설정';
  }

  @override
  String get signalsEverywhereTurnAllOff => '모두 끄기';

  @override
  String get signalsEverywhereRestore => '복원…';

  @override
  String get signalsEverywhereNone => '어디에도 켜진 시그널이 없어요.';

  @override
  String get signalsRestoreTitle => '시그널을 복원할까요?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return '$time에 $label 시그널을 모든 곳에 설정하기 전에 켜져 있던 시그널을 되돌려요. 지금 그곳에 켜져 있는 시그널은 꺼져요.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return '$time에 모두 끄기 전에 켜져 있던 시그널을 되돌려요. 지금 그곳에 켜져 있는 시그널은 꺼져요.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return '$time에 마지막으로 복원하기 전에 켜져 있던 시그널을 되돌려요. 지금 그곳에 켜져 있는 시그널은 꺼져요.';
  }

  @override
  String get signalsRestoreNow => '현재';

  @override
  String get signalsRestoreAfter => '이후';

  @override
  String signalsRestoreLeftOut(String chats) {
    return '더 이상 글을 올릴 수 없어 제외됨: $chats';
  }

  @override
  String get signalsRestoreConfirm => '복원';

  @override
  String get signalsRestoreUnavailable => '복원으로 바뀔 내용을 불러오지 못했어요. 다시 시도해 주세요.';

  @override
  String get signalsRestoreNothing => '복원할 내용이 없어요.';

  @override
  String get signalsProfileMenu => '시그널';

  @override
  String get signalsEverywhereTurnOffChat => '시그널 끄기';

  @override
  String signalsRestoreBeforeChange(String time) {
    return '$time에 모든 곳에서 마지막으로 변경하기 전에 켜져 있던 시그널을 되돌려요. 지금 그곳에 켜져 있는 시그널은 꺼져요.';
  }

  @override
  String get personaCopyBadge => '새 페르소나';

  @override
  String get deletedPersonasTitle => '삭제된 페르소나';

  @override
  String get deletedPersonasDescription =>
      '삭제된 페르소나는 예전 메시지에 계속 표시되지만, 아무도 선택할 수 없고 한도에도 포함되지 않아요. 복원하면 같은 페르소나가 기록과 함께 돌아와요.';

  @override
  String get deletedPersonasShow => '삭제된 페르소나 보기';

  @override
  String get deletedPersonasLoadFailed => '삭제된 페르소나를 불러오지 못했어요.';

  @override
  String get deletedPersonasEmpty => '삭제된 페르소나가 없어요.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return '$date에 삭제됨';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count회 사용됨',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => '복원';

  @override
  String personaRestored(String name) {
    return '$name이(가) 돌아왔어요.';
  }

  @override
  String personaRestoredWithout(String items) {
    return '$items 없이 돌아왔어요: 이제 다른 페르소나가 사용하고 있어요.';
  }

  @override
  String get personaRestoreFailed => '페르소나를 복원하지 못했어요.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return '$name 복원';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return '스티커는 원래 크기를 유지하며(각 변 최대 2048픽셀) $maxSize 이하여야 합니다. 이보다 큰 정지된 이미지는 자동으로 축소되고 압축됩니다. 애니메이션 스티커와 SVG는 이미 제한 내에 있어야 합니다.';
  }

  @override
  String get importedUserTag => '가져옴';

  @override
  String get importedUserTooltip =>
      'Tyne에 없는 사람을 위한 자리 표시 계정: 이 메시지들은 Discord에서 가져왔습니다.';

  @override
  String importedDmBarrier(String name) {
    return '$name님은 Tyne에 없습니다. 이 대화는 Discord에서 가져온 것이며, 새 메시지는 전달되지 않습니다.';
  }

  @override
  String get guildEmojiSortAndGroup => '정렬 및 그룹화';

  @override
  String get guildEmojiSortName => '이름순 (A–Z)';

  @override
  String get guildEmojiSortRecent => '최근 추가됨';

  @override
  String get guildEmojiGroupSplit => '움직이지 않는 이모티콘과 움직이는 이모티콘 따로';

  @override
  String get guildEmojiGroupTogether => '모두 한 목록에';

  @override
  String guildEmojiAllSection(int count) {
    return '이모티콘($count)';
  }

  @override
  String get forwardAs => '전달할 이름';

  @override
  String forwardAsName(String name) {
    return '$name(으)로 전달';
  }

  @override
  String get personaGroupNew => '새 그룹';

  @override
  String get personaGroupNameLabel => '그룹 이름';

  @override
  String get personaGroupCreate => '그룹 만들기';

  @override
  String get personaGroupRename => '그룹 이름 바꾸기';

  @override
  String get personaGroupDelete => '그룹 삭제';

  @override
  String personaGroupDeleteConfirm(String name) {
    return '‘$name’ 그룹을 삭제할까요? 그룹 안의 페르소나는 그대로 남습니다.';
  }

  @override
  String get personaGroupNone => '그룹 없음';

  @override
  String get personaGroups => '그룹';

  @override
  String get personaGroupAddTo => '그룹에 추가';

  @override
  String get personaGroupNewEllipsis => '새 그룹…';

  @override
  String get personaGroupSelectMembers => '그룹 안의 페르소나 선택';

  @override
  String get personaGroupsDone => '완료';

  @override
  String personaGroupOptions(String name) {
    return '$name 옵션';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return '\'$name\'에서 제거';
  }

  @override
  String get personaGroupFailed => '그룹을 변경하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get personaMentionableByLabel => '멘션 허용 대상';

  @override
  String get personaMentionableByEveryone => '모든 사람';

  @override
  String get personaMentionableBySelf => '나만';

  @override
  String get personaMentionableByNobody => '아무도 없음';

  @override
  String get personaMentionableByEveryoneDescription =>
      '누구나 @를 입력하거나 검색할 때 이 페르소나를 찾을 수 있어요.';

  @override
  String get personaMentionableBySelfDescription =>
      '@를 입력하거나 검색할 때 내 계정에서만 찾을 수 있어요.';

  @override
  String get personaMentionableByNobodyDescription =>
      '내 것을 포함해 @ 추천과 검색 필터에서 제외돼요. 여전히 말할 수 있고, 프로필은 공개 범위를 따라요.';

  @override
  String get personaMentionableByFollows => '직접 선택하기 전까지 공개 범위를 따라요.';

  @override
  String get personaMentionableByFollowVisibility => '공개 범위 따르기';

  @override
  String get personaBulkMentions => '멘션';

  @override
  String get personaBulkMentionsEveryone => '모든 사람에게 멘션 허용';

  @override
  String get personaBulkMentionsSelf => '나에게만 멘션 허용';

  @override
  String get personaBulkMentionsNobody => '아무에게도 멘션 허용 안 함';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이제 모든 사람이 페르소나 $count개를 멘션할 수 있음',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이제 나만 페르소나 $count개를 멘션할 수 있음',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이제 아무도 페르소나 $count개를 멘션할 수 없음',
    );
    return '$_temp0';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '페르소나 $count개의 멘션이 이제 공개 범위를 따름',
    );
    return '$_temp0';
  }

  @override
  String get personaNotMentionable => '아무에게도 멘션 추천에 이 페르소나가 표시되지 않음';

  @override
  String get bookmarkRemoveConfirmDescription => '이 북마크를 삭제할까요?';

  @override
  String get chatAudioViewCover => '커버 보기';

  @override
  String get mediaViewerShowControls => '컨트롤 표시';

  @override
  String get mediaViewerHideControls => '컨트롤 숨기기';

  @override
  String get personaBlockButton => '차단';

  @override
  String get personaUnblockButton => '차단 해제';

  @override
  String get personaBlockConfirmTitle => '페르소나 차단';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return '$personaName을(를) 차단할까요? 차단한 사용자처럼 이 페르소나의 메시지가 접힙니다. $ownerName의 다른 페르소나에는 영향이 없습니다.';
  }

  @override
  String get personaUnblockConfirmTitle => '페르소나 차단 해제';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return '$personaName의 차단을 해제할까요?';
  }

  @override
  String get personaBlockFailed => '페르소나를 차단하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get personaUnblockFailed => '페르소나 차단을 해제하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => '이모지 뒤에 공백 추가';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      '여러 이모지로 만든 그림처럼 이모지를 서로 붙여 쓰려면 끄세요.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => '이모지 간격';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyne 앱 개인정보처리방침';

  @override
  String get gatewayOfflineToastTyne =>
      '오프라인 상태입니다. 다시 온라인이 되면 Tyne이 다시 연결됩니다.';

  @override
  String get matureContentAppLockedBodyTyne =>
      'iPhone 및 iPad에서는 18+ 콘텐츠가 꺼져 있습니다. 여기에서 18+로 표시된 커뮤니티와 채널을 보려면 웹이나 데스크톱에서 Tyne을 열고 설정의 \"개인정보 보호\"로 이동한 다음 \"iPhone 및 iPad에서 18+ 콘텐츠 허용\"을(를) 켜세요.';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      '여기에서 \"표시\"를 선택하려면 웹이나 데스크톱에서 Tyne을 열고 설정의 \"개인정보 보호\"로 이동한 다음 \"iPhone 및 iPad에서 18+ 콘텐츠 허용\"을(를) 켜세요.';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return '$processor을(를) 사용 중인 것 같습니다. 그 위에 Tyne의 처리를 더하면 펌핑이나 왜곡이 생길 수 있습니다. 원본 입력은 오디오를 그대로 전달합니다.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      '백그라운드 전달이 제한되어 있습니다. 알림이 제때 도착하도록 Tyne의 백그라운드 실행을 허용하세요';

  @override
  String get observabilityReportingConsentBodyTyne =>
      '보고서에는 충돌 로그, 오류, 성능 데이터, 네트워크 요청 시간, 문제가 발생하기까지의 화면과 탭 기록이 포함되며, 이 설치에 대한 임의 ID와 연결됩니다. 메시지 내용은 절대 포함되지 않으며, 보고서는 Tyne 자체 오류 추적기로만 전송됩니다. 언제든지 이 기능을 끌 수 있습니다.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return '이 인스턴스는 이 앱을 지원하기에는 버전이 오래되었습니다. $domain 운영자에게 업데이트를 요청하세요.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain은(는) 이 앱이 지원하는 것보다 최신 버전의 서버를 실행 중입니다. 앱을 업데이트한 후 다시 시도해 주세요.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain은(는) 보안 연결(https)을 사용하지 않습니다. Tyne은 로컬 네트워크에 있는 인스턴스에만 http로 연결합니다.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Tyne을 열고 먼저 로그인하세요.';

  @override
  String get assistantNotFoundTyne => 'Tyne에서 찾을 수 없습니다.';

  @override
  String get assistantFailedTyne => 'Tyne이 작업을 완료할 수 없습니다.';

  @override
  String get assistantOkOpenedTyne => 'Tyne을 엽니다.';

  @override
  String get appLockSettingDescriptionTyne =>
      '선택한 시간 동안 백그라운드에 있으면 Tyne이 PIN을 요청합니다. 앱 잠금은 이 기기의 모든 계정에 적용됩니다.';

  @override
  String get appLockTurnOffConfirmBodyTyne => 'Tyne이 PIN을 묻지 않고 열립니다.';

  @override
  String get appLockUnlockTitleTyne => 'Tyne 잠금 해제';

  @override
  String get appLockBiometricReasonTyne => 'Tyne 잠금 해제';

  @override
  String get appLockRowDescriptionTyne => 'Tyne을 열 때 PIN 요구';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      '켜짐. Tyne에서 나가면 바로 잠깁니다.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Tyne을 열 때 PIN 또는 $method 요구';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      '이 연결에서는 아직 이 스테이지에 참여할 수 없습니다. Tyne을 다시 시작한 후 다시 시도하세요.';

  @override
  String messageA11yAccount(String name) {
    return '계정: $name';
  }

  @override
  String get personaRemoveTagPair => '태그 쌍 제거';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne은 모든 즐겨찾기를 이 휴대폰에 파일로 저장하고, 즐겨찾기를 추가하거나 삭제할 때 사본을 업데이트합니다. 즐겨찾기의 원본 파일을 더 이상 사용할 수 없으면 이 사본에서 복원할 수 있습니다.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne은 모든 즐겨찾기를 선택한 폴더에 파일로 저장하고, 즐겨찾기를 추가하거나 삭제할 때 폴더를 업데이트합니다. 즐겨찾기의 원본 파일을 더 이상 사용할 수 없으면 이 사본에서 복원할 수 있습니다.';

  @override
  String get favoriteItemsImportNewerTyne =>
      '이 압축 파일은 더 새로운 버전의 Tyne으로 만들어졌습니다. 앱을 업데이트한 후 다시 시도해 주세요.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      '이 파일을 읽을 수 없습니다. Tyne 즐겨찾기 압축 파일(.zip) 또는 링크 목록(.txt)을 선택하세요.';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne이 이 휴대폰에 사본을 저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne이 폴더를 찾을 수 없습니다. 드라이브를 다시 연결하거나 다른 폴더를 선택하세요.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne에 이 폴더에 쓸 권한이 없습니다. 다른 폴더를 선택하거나 권한을 변경하세요.';

  @override
  String get backupCodesGenerateNew => '새 코드 생성';

  @override
  String get backupCodesGenerateNewDescription =>
      '계정 복구용 백업 코드를 새로 받습니다. 이전 코드는 더 이상 작동하지 않습니다.';

  @override
  String get backupCodesRegenerateTitle => '백업 코드 재생성';

  @override
  String get backupCodesRegenerateDescription =>
      '기존 백업 코드는 무효화되고 새로운 코드가 생성됩니다.';

  @override
  String get discardChangesTitle => '저장되지 않은 변경 사항을 버릴까요?';

  @override
  String get discardChangesDescription =>
      '변경 사항이 저장되지 않았습니다. 버린 변경 사항은 되돌릴 수 없습니다.';

  @override
  String get discardChangesKeepEditing => '계속 편집';

  @override
  String get discardChangesConfirm => '변경 사항 버리기';

  @override
  String personaDraftRestored(String time) {
    return '저장되지 않은 변경 사항을 복원했습니다($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return '저장되지 않은 변경 사항을 복원했습니다($time). 새 이미지는 제외됩니다.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Tyne과 다른 인스턴스에서 여러 계정에 동시에 로그인한 상태를 유지하세요. 계정 막대와 계정 전환기, 모든 계정을 모은 받은 메시지함을 쓸 수 있습니다.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne이 다시 연결하고 있습니다. 다시 온라인이 되면 다시 시도해 주세요.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      '연결이 잠시 끊겼습니다. Tyne이 다시 연결하고 있습니다.';

  @override
  String get voicePanelReasonNoReplyTyne => 'Tyne이 참여 요청에 제때 응답하지 않았습니다.';

  @override
  String get voicePanelReasonTransportTyne => 'Tyne이 음성 서버에 연결하지 못했습니다.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      '채널이 가득 찼거나 더 최신 버전의 Tyne이 필요할 수 있습니다.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne이 바빠서 $filename 파일을 준비하지 못했습니다. 잠시 후 다시 시도해 주세요.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename 파일을 보내지 못했습니다. Tyne은 사진과 동영상에서 위치 같은 숨겨진 정보를 제거하는데, 이 파일에서는 제거할 수 없었습니다. PNG나 JPEG로 새 사본을 저장해 보세요.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename 파일을 보내지 못했습니다. Tyne은 사진과 동영상에서 위치 같은 숨겨진 정보를 제거하는데, 이 파일에서는 제거할 수 없었습니다. 다른 형식으로 변환해 보세요.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel => '사용하지 않은 이모지와 프로필 사진 보관 기간';

  @override
  String get advancedSettingKeepSmallImagesDescription => '커뮤니티 아이콘도 포함됩니다.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1년';

  @override
  String get voiceMinimizeOwnPicture => '내 사진 최소화';

  @override
  String get voiceShowOwnPicture => '내 사진 표시';
}
