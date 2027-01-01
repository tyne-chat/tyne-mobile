// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fork_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ForkLocalizationsEn extends ForkLocalizations {
  ForkLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chatMessageChangePersona => 'Change Persona';

  @override
  String get chatAttachmentPanelVoice => 'Voice';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Quick Switcher button';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Replace the voice message button in the message input with a Quick Switcher button for fast navigation';

  @override
  String get userSettingsCheckForUpdates => 'Check for updates';

  @override
  String get userSettingsCheckingForUpdates => 'Checking for updates…';

  @override
  String get userSettingsAppUpToDate => 'Tyne is up to date';

  @override
  String get userSettingsUpdateAvailableTitle => 'Update Available';

  @override
  String get userSettingsUpdateDownloadAction => 'Download & Install';

  @override
  String get userSettingsUpdateInstallAction => 'Install Update';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Downloading update ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed => 'Failed to check or download update.';

  @override
  String get personaSelectTitle => 'Select Persona';

  @override
  String get personaSettingsHeader => 'Persona Settings';

  @override
  String get personaManageAction => 'Manage';

  @override
  String get personaSearchPlaceholder => 'Search personas, tags, pronouns...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Last Used';

  @override
  String get personaModeManualDescription =>
      'Always sends as selected persona until changed.';

  @override
  String get personaModeLastDescription =>
      'Auto-switches to the persona used in your last message.';

  @override
  String get personaRecentHeader => 'RECENT PERSONAS';

  @override
  String personaAllHeader(int count) {
    return 'ALL PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'SEARCH RESULTS ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Root Account (Default)';

  @override
  String get personaEmptyState =>
      'No personas configured yet. Create one via Manage Personas.';

  @override
  String get personaEmptySearch => 'No matching personas found.';

  @override
  String get personaEditTitle => 'Edit Persona';

  @override
  String get personaCreateTitle => 'Create Persona';

  @override
  String get personaDisplayNameLabel => 'Display Name';

  @override
  String get personaPronounsLabel => 'Pronouns';

  @override
  String get personaPronounsHint => 'e.g. they/them';

  @override
  String get personaAliasesLabel => 'Aliases';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Other names for finding this persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Add alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Remove alias';

  @override
  String get personaBioHint => 'Tell others about this persona...';

  @override
  String get personaUpdatedToast => 'Persona updated';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Failed to update persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Persona name';

  @override
  String personaSendingAsTag(String name) {
    return 'Sending as $name (Matched by tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Sending as $name (Latched)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Sending as $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Posting as $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Sending as @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Not sent: your personas haven\'t loaded yet.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Not sent: your personas haven\'t loaded yet. Send it as @$username instead?';
  }

  @override
  String get personaSendAsAccountAction => 'Send anyway';

  @override
  String get personaMainAccount => 'Main account';

  @override
  String get personaEditPersona => 'Edit persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configure your active persona mode, custom display tag, and manage individual personas.';

  @override
  String get personaDisplayTagSection => 'Display Tag';

  @override
  String get personaDisplayTagDescription =>
      'Display tag will appear next to all persona names in messages. If no display tag is set, your account profile picture will be shown.';

  @override
  String get personaDisplayTagLabel => 'Display Tag Text';

  @override
  String get personaDisplayTagHint => 'e.g. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Display Tag Icon';

  @override
  String get personaUploadTagIcon => 'Upload Icon';

  @override
  String get personaChangeTagIcon => 'Change Icon';

  @override
  String get personaRemoveTagIcon => 'Remove Icon';

  @override
  String get personaChatPreviewTitle => 'Chat Preview';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hello! This is a preview of how messages look with your display tag and active persona.';

  @override
  String get personaListTitle => 'Configured Personas';

  @override
  String get personaAddButton => 'Add Persona';

  @override
  String get personaActiveBadge => 'Active';

  @override
  String get personaMakeActive => 'Set Active';

  @override
  String get personaDeleteTitle => 'Delete Persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? You can restore deleted personas later in Settings › Personas, under Deleted personas.';
  }

  @override
  String get personaDeleteConfirm => 'Delete';

  @override
  String get personaDeletedToast => 'Persona deleted';

  @override
  String get personaCreatedToast => 'Persona created';

  @override
  String personaCreateFailedToast(String error) {
    return 'Failed to create persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Change Avatar';

  @override
  String get personaRemoveAvatar => 'Remove Avatar';

  @override
  String get personaUploadAvatar => 'Upload Avatar';

  @override
  String get personaTagsLabel => 'Persona Tags';

  @override
  String get personaAutoTagDisabledLabel => 'Don\'t match this persona\'s tags';

  @override
  String get personaAutoTagDisabledDescription =>
      'Typing one of these tags won\'t switch to this persona. The tag is sent as written.';

  @override
  String get personaTagPrefixLabel => 'Prefix';

  @override
  String get personaTagSuffixLabel => 'Suffix';

  @override
  String get personaVisibilityLabel => 'Visibility';

  @override
  String get personaVisibilityUnlisted => 'Unlisted';

  @override
  String get personaVisibilityPublic => 'Public';

  @override
  String get personaVisibilityPrivate => 'Private';

  @override
  String get personaNameRequired => 'Please enter a persona display name';

  @override
  String get personaNameTooLong =>
      'Persona display name must be 100 characters or less';

  @override
  String get personaTagPrefixTooLong =>
      'Persona tag prefix must be 32 characters or less';

  @override
  String get personaTagSuffixTooLong =>
      'Persona tag suffix must be 32 characters or less';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'The tag \'$tag\' is already in use by \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Insert timestamp';

  @override
  String get chatAttachmentSendVoiceMessage => 'Send voice message';

  @override
  String get timestampPickerTitle => 'Insert Timestamp';

  @override
  String get timestampPickerInsert => 'Insert';

  @override
  String get timestampCopied => 'Timestamp copied';

  @override
  String get timestampPickerTimeLabel => 'Time';

  @override
  String get timestampPickerDateLabel => 'DATE';

  @override
  String get timestampPickerTimeSectionLabel => 'TIME';

  @override
  String get timestampPickerTimezoneLabel => 'TIME ZONE';

  @override
  String get timestampPickerFormatPreviewLabel => 'FORMAT PREVIEW';

  @override
  String get timestampPickerNlpPlaceholder =>
      'e.g. tomorrow at 3pm, in 2 hours, now';

  @override
  String get timestampPickerSearchTimezones => 'Search time zones...';

  @override
  String get userProfileTimezoneSettingLabel => 'Time zone';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Used to show your local time on your profile.';

  @override
  String get userProfileTimezoneNone => 'None';

  @override
  String get chatReactAs => 'React as...';

  @override
  String get emojiCopy => 'Copy emoji';

  @override
  String get emojiCopyLink => 'Copy link';

  @override
  String get emojiMarkFrequentlyUsed => 'Mark as frequently used';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Unmark as frequently used';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Mark as frequently used by this persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Unmark as frequently used by this persona';

  @override
  String get personaSignatureEmojisLabel => 'Signature Emojis';

  @override
  String get personaSignatureEmojisDescription =>
      'Reacting with a signature emoji will always react as this persona, regardless of active persona.';

  @override
  String get personaAddSignatureEmoji => 'Add Emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'This emoji is already added as a signature emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Signature emoji already in use by persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Remove signature emoji';

  @override
  String get signalBarLabel => 'Signal bar';

  @override
  String get signalBarShow => 'Show signal bar';

  @override
  String get signalBarHide => 'Hide signal bar';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nobody has this signal on';

  @override
  String get signalBarReset => 'Reset signal for everyone';

  @override
  String signalBarTurnOff(String name) {
    return 'Turn off $name';
  }

  @override
  String get signalBarDmTurnOn => 'Turn on signal bar';

  @override
  String get signalBarDmTurnOff => 'Turn off signal bar';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Use $domain for the default instance, or the exact URL of another instance.';
  }

  @override
  String get instanceResetToDefault => 'Reset to default instance';

  @override
  String get personaScopeTitle => 'Persona applies to';

  @override
  String get personaScopeGlobal => 'Everywhere';

  @override
  String get personaScopeGlobalDescription => 'One persona for all channels.';

  @override
  String get personaScopeChannel => 'In each channel';

  @override
  String get personaScopeChannelDescription =>
      'Each channel keeps its own persona. New channels start as your account.';

  @override
  String get personaActiveForChannel => 'Active persona for this channel';

  @override
  String get personaPickerChannelOnly => 'Only for this channel';

  @override
  String get personaProfilePrivate => 'This persona’s profile is private.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Image file is too large. Please choose a file smaller than $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Search KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Failed to download update';

  @override
  String get appUpdateInstallFailed => 'Failed to install update';

  @override
  String get personaChangeMessageFailed => 'Failed to change message persona';

  @override
  String get personaActiveCleared => 'Active persona cleared';

  @override
  String get klipyPoweredBy => 'Powered by KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Duplicate tag pair \'$pattern\' on this persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Add Tag Pair ($count/5)';
  }

  @override
  String get personaTagExampleText => 'text';

  @override
  String get personaPreviewNameFallback => 'User';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne closed unexpectedly. Sharing anonymous crash and error data helps us fix issues faster.';

  @override
  String get crashReportingSectionDescription =>
      'Help fix bugs in Tyne by sharing crash and performance data. This is off by default.';

  @override
  String get crashReportingDescription =>
      'Reports go to Tyne\'s own error tracker, even when you\'re signed in to another instance. They don\'t include instance names, IDs or message content.';

  @override
  String get instanceStatusSignalLink => 'Join our Signal chat for updates';

  @override
  String get instanceOutageBody => 'Attempting to reconnect…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain is undergoing maintenance. Tyne reconnects on its own once it\'s back.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Couldn\'t run /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Its script has a problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'What you type after /$name has to fit on one line.';
  }

  @override
  String get permissionCreateCommands => 'Create commands';

  @override
  String get permissionManageCommands => 'Manage commands';

  @override
  String get permissionUseExternalCommands => 'Use external commands';

  @override
  String get permissionCreateCommandsDescription =>
      'Create commands for this community, and edit or delete your own.';

  @override
  String get permissionManageCommandsDescription =>
      'Edit or delete anyone\'s commands in this community.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Use commands from other communities.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Use commands from other communities in this channel.';

  @override
  String get guildSettingsCategoryMessageTools => 'Message Tools';

  @override
  String get guildSettingsCommands => 'Commands';

  @override
  String get guildCommandsLoadFailed => 'Couldn\'t load the commands.';

  @override
  String get guildCommandsSubtitle =>
      'Messages members can post by typing /name.';

  @override
  String get guildCommandsSlots => 'Command slots';

  @override
  String get guildCommandsNew => 'New command';

  @override
  String get guildCommandsSearch => 'Search commands';

  @override
  String get guildCommandsEmptyTitle => 'No commands';

  @override
  String get guildCommandsEmptyBody =>
      'This community doesn\'t have any commands yet.';

  @override
  String get guildCommandsSaved => 'Commands saved';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Couldn\'t save /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Edit /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Delete /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'This can\'t be undone. Messages made with it still show which command made them.';

  @override
  String get guildCommandDelete => 'Delete';

  @override
  String get guildCommandDeleteCommand => 'Delete command';

  @override
  String get guildCommandSectionCommand => 'Command';

  @override
  String get guildCommandName => 'Name';

  @override
  String get guildCommandNameInvalid =>
      'Use lowercase letters, numbers, - and _, up to 32 characters.';

  @override
  String get guildCommandNameTaken =>
      'Another command or a built-in command already has this name.';

  @override
  String get guildCommandDescription => 'Description';

  @override
  String get guildCommandSectionInput => 'Input';

  @override
  String get guildCommandInputNone => 'None';

  @override
  String get guildCommandInputOptional => 'Optional';

  @override
  String get guildCommandInputRequired => 'Required';

  @override
  String get guildCommandHint => 'Hint';

  @override
  String get guildCommandMessage => 'Message';

  @override
  String get guildCommandInsert => 'Insert:';

  @override
  String get guildCommandInsertPerson => 'Person running it';

  @override
  String get guildCommandInsertInput => 'What they type';

  @override
  String get guildCommandPreview => 'Preview';

  @override
  String get guildCommandSampleInput => 'Sample input';

  @override
  String guildCommandMadeWith(String name) {
    return 'Made with /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Clear the message box to use /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'This would post nothing, so the command would fail.';

  @override
  String get guildCommandUseScriptEditor => 'Use the script editor';

  @override
  String get guildCommandUseBasicEditor => 'Use the basic editor';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Run again';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'There\'s no tag called $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'There\'s no filter called $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name is never closed.';
  }

  @override
  String get guildCommandIssueTooLong => 'The script is too long.';

  @override
  String get guildCommandIssueTooLarge => 'The script builds too much text.';

  @override
  String get guildCommandIssueTooSlow => 'The script took too long to run.';

  @override
  String get guildCommandIssueInvalid => 'This part can\'t be read.';

  @override
  String get guildCommandIssueFailed => 'This part stopped with an error.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Line $line, column $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Script reference';

  @override
  String get guildCommandReferencePerson =>
      'The person running it, as a mention';

  @override
  String get guildCommandReferencePersonName => 'Their name';

  @override
  String get guildCommandReferenceTarget =>
      'The first person they mention, if any';

  @override
  String get guildCommandReferenceTargetName => 'That person’s name';

  @override
  String get guildCommandReferenceChannel => 'The channel, as a mention';

  @override
  String get guildCommandReferenceCommunity => 'The name of this community';

  @override
  String get guildCommandExampleRandom => 'Pick one option at random';

  @override
  String get guildCommandExampleDepends =>
      'Change the message depending on what they typed';

  @override
  String get guildCommandExampleOneWord => 'Pick one word at random';

  @override
  String get guildCommandExampleWordForNumber => 'Pick the word for a number';

  @override
  String get guildCommandExampleOrdinal => 'Write a number as 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Full script guide';

  @override
  String get guildCommandCounters => 'Counters';

  @override
  String get guildCommandCounterAdd => 'Add counter';

  @override
  String get guildCommandCounterSeparately => 'Count separately for each:';

  @override
  String get guildCommandCounterPersonMentioned => 'Person mentioned';

  @override
  String get guildCommandCounterChannel => 'Channel';

  @override
  String get guildCommandCounterPersonas => 'Count personas separately';

  @override
  String get guildCommandCounterRemove => 'Remove counter';

  @override
  String get guildCommandCounterReset => 'Reset counts';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Reset the counts of $name? This can\'t be undone.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Use lowercase letters, numbers and _, starting with a letter, and not a name scripts already use.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Use it in a script as $variable. Each run adds one first, so the first run reads 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Alert for every message';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'When off, a busy conversation alerts once, then updates quietly until you read it or dismiss it.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Search $name\'s personas';
  }

  @override
  String get personaGallerySearchOwn => 'Search your personas';

  @override
  String get personaGallerySortBy => 'Sort by';

  @override
  String get personaGallerySortName => 'Name (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Most used';

  @override
  String get personaGallerySortRecentlyUsed => 'Recently used';

  @override
  String get personaGalleryViewGallery => 'Gallery';

  @override
  String get personaGalleryViewList => 'List';

  @override
  String get personaGalleryViewAvatars => 'Avatars';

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
    return '$shown of $total personas';
  }

  @override
  String get personaGalleryNoMatch => 'No personas match your search.';

  @override
  String get personaGalleryLoadFailed => 'Couldn\'t load personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count public personas',
      one: '$count public persona',
    );
    return 'Others see $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Show unlisted and private';

  @override
  String get personaGalleryManage => 'Manage personas';

  @override
  String get personaGalleryNonePublic =>
      'None of your personas are public yet. Others see a persona here once you set its visibility to Public.';

  @override
  String get personaGalleryNoBio => 'No bio yet.';

  @override
  String personaGalleryCreated(String date) {
    return 'Created $date';
  }

  @override
  String get personaBulkSelect => 'Select';

  @override
  String get personaBulkSelectAll => 'Select all';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get personaFilterAll => 'All';

  @override
  String get personaBulkMakePublic => 'Make public';

  @override
  String get personaBulkMakeUnlisted => 'Make unlisted';

  @override
  String get personaBulkMakePrivate => 'Make private';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Make $_temp0 public?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Make $_temp0 private?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Delete $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Others will see them in your Personas list and can open their profiles. You can change this back at any time.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Their profiles will be hidden from others. Their names and avatars still show on their messages and reactions.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'You can restore deleted personas later in Settings › Personas, under Deleted personas.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now public';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now unlisted';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now private';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '$_temp0 deleted';
  }

  @override
  String get personaBulkFailed => 'Couldn\'t change the personas. Try again.';

  @override
  String get personaFilterEmpty => 'No personas here.';

  @override
  String get personaGalleryChooseFeatured => 'Choose personas to feature';

  @override
  String get personaUndo => 'Undo';

  @override
  String get personaReactionsTitle => 'Your reactions';

  @override
  String get personaReactionsEveryoneElse => 'EVERYONE ELSE';

  @override
  String get personaReactionsCurrent => 'CURRENT';

  @override
  String get personaReactionsAccount => 'Account';

  @override
  String get personaReactionsSomeoneElse => 'React as someone else...';

  @override
  String get personaReactionsDone => 'Done';

  @override
  String get personaSettingsReactionsHeader => 'Reactions';

  @override
  String get personaSettingsMultiReactions =>
      'React as several personas at once';

  @override
  String get personaDuplicateButton => 'Duplicate Persona';

  @override
  String personaCopyOf(String name) {
    return 'Copy of $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Your signals everywhere · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Set everywhere ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Set $label everywhere';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Turn all off';

  @override
  String get signalsEverywhereRestore => 'Restore…';

  @override
  String get signalsEverywhereNone => 'None of your signals are on anywhere.';

  @override
  String get signalsRestoreTitle => 'Restore your signals?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Puts back what you had on before $label everywhere at $time. What you have on there now goes off.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Puts back what you had on before you turned all off at $time. What you have on there now goes off.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Puts back what you had on before your last restore at $time. What you have on there now goes off.';
  }

  @override
  String get signalsRestoreNow => 'Now';

  @override
  String get signalsRestoreAfter => 'After';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Left out, since you can no longer post there: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restore';

  @override
  String get signalsRestoreUnavailable =>
      'Could not load what Restore would change. Try again.';

  @override
  String get signalsRestoreNothing => 'There is nothing to restore.';

  @override
  String get signalsProfileMenu => 'Signals';

  @override
  String get signalsEverywhereTurnOffChat => 'Turn off signals';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Puts back what you had on before your last change everywhere at $time. What you have on there now goes off.';
  }

  @override
  String get personaCopyBadge => 'New Persona';

  @override
  String get deletedPersonasTitle => 'Deleted personas';

  @override
  String get deletedPersonasDescription =>
      'Deleted personas still show on their old messages, but nobody can pick them and they don\'t count towards your limit. Restoring one brings the same persona back, with its history.';

  @override
  String get deletedPersonasShow => 'Show deleted personas';

  @override
  String get deletedPersonasLoadFailed =>
      'The deleted personas could not be loaded.';

  @override
  String get deletedPersonasEmpty => 'No deleted personas.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Deleted $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used once',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restore';

  @override
  String personaRestored(String name) {
    return '$name is back.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Came back without $items: another persona has them now.';
  }

  @override
  String get personaRestoreFailed => 'The persona could not be restored.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restore $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Stickers keep their own size, up to 2048 pixels on each side, and must be under $maxSize. Larger static images are shrunk and compressed automatically. Animated stickers and SVGs must already fit the limit.';
  }

  @override
  String get importedUserTag => 'Imported';

  @override
  String get importedUserTooltip =>
      'Placeholder for someone not on Tyne: these messages were imported from Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name isn\'t on Tyne: this conversation was imported from Discord, and new messages can\'t reach them.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sort and group';

  @override
  String get guildEmojiSortName => 'Name (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Recently added';

  @override
  String get guildEmojiGroupSplit => 'Non-animated and animated apart';

  @override
  String get guildEmojiGroupTogether => 'All in one list';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Forward as';

  @override
  String forwardAsName(String name) {
    return 'Forward as $name';
  }

  @override
  String get personaGroupNew => 'New Group';

  @override
  String get personaGroupNameLabel => 'Group Name';

  @override
  String get personaGroupCreate => 'Create Group';

  @override
  String get personaGroupRename => 'Rename Group';

  @override
  String get personaGroupDelete => 'Delete Group';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Delete the group “$name”? The personas in it are kept.';
  }

  @override
  String get personaGroupNone => 'Not in a Group';

  @override
  String get personaGroups => 'Groups';

  @override
  String get personaGroupAddTo => 'Add to Group';

  @override
  String get personaGroupNewEllipsis => 'New Group…';

  @override
  String get personaGroupSelectMembers => 'Select the personas in it';

  @override
  String get personaGroupsDone => 'Done';

  @override
  String personaGroupOptions(String name) {
    return 'Options for $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Remove from $name';
  }

  @override
  String get personaGroupFailed => 'Couldn’t change the groups. Try again.';

  @override
  String get personaMentionableByLabel => 'Allow mentions by';

  @override
  String get personaMentionableByEveryone => 'Everyone';

  @override
  String get personaMentionableBySelf => 'Only you';

  @override
  String get personaMentionableByNobody => 'Nobody';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Anyone can find this persona when typing @ or searching.';

  @override
  String get personaMentionableBySelfDescription =>
      'Only your account finds it when typing @ or searching.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Left out of @ suggestions and search filters, yours too. It can still speak, and its profile follows Visibility.';

  @override
  String get personaMentionableByFollows =>
      'Follows Visibility until you choose.';

  @override
  String get personaMentionableByFollowVisibility => 'Follow Visibility';

  @override
  String get personaBulkMentions => 'Mentions';

  @override
  String get personaBulkMentionsEveryone => 'Allow mentions by everyone';

  @override
  String get personaBulkMentionsSelf => 'Allow mentions only by you';

  @override
  String get personaBulkMentionsNobody => 'Allow mentions by nobody';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed by everyone';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed only by you';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed by nobody';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now follow Visibility';
  }

  @override
  String get personaNotMentionable =>
      'Nobody gets this persona in mention suggestions';

  @override
  String get bookmarkRemoveConfirmDescription => 'Remove this bookmark?';

  @override
  String get chatAudioViewCover => 'View cover';

  @override
  String get mediaViewerShowControls => 'Show controls';

  @override
  String get mediaViewerHideControls => 'Hide controls';

  @override
  String get personaBlockButton => 'Block';

  @override
  String get personaUnblockButton => 'Unblock';

  @override
  String get personaBlockConfirmTitle => 'Block persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Block $personaName? Their messages will be collapsed, like a blocked user\'s. $ownerName\'s other personas won\'t be affected.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Unblock persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Unblock $personaName?';
  }

  @override
  String get personaBlockFailed => 'Couldn\'t block the persona. Try again.';

  @override
  String get personaUnblockFailed =>
      'Couldn\'t unblock the persona. Try again.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'Add a space after emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Turn off to put emoji right next to each other, for pictures made of several emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'emoji spacing';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyne app privacy policy';

  @override
  String get gatewayOfflineToastTyne =>
      'You\'re offline. Tyne reconnects when you\'re back online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+ content is off on iPhone and iPad. To view communities and channels marked 18+ here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'To choose \"Show\" here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Looks like you\'re using $processor. Stacking Tyne\'s processing on top can cause pumping or distortion. Direct input passes your audio through untouched.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Background delivery restricted. Allow Tyne to run in the background so notifications arrive on time';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Reports include crash logs, errors, performance data, network request timings and the screens and taps that led up to a problem, linked to a random ID for this install. They never include message content, and they go only to Tyne\'s own error tracker. You can turn this off at any time.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'This instance is out of date for this app. Ask whoever runs $domain to update it.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain runs a newer server version than this app supports. Update the app, then try again.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain doesn\'t use a secure connection (https). Tyne connects over http only to instances on your local network.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Open Tyne and sign in first.';

  @override
  String get assistantNotFoundTyne => 'Tyne could not find that.';

  @override
  String get assistantFailedTyne => 'Tyne could not complete that.';

  @override
  String get assistantOkOpenedTyne => 'Opening Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne asks for your PIN after it has been in the background for the time you choose. App lock applies to every account on this device.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne will open without asking for your PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Unlock Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Unlock Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Require a PIN to open Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'On. Locks as soon as you leave Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Require a PIN or $method to open Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'This stage can\'t be joined from this connection yet. Restart Tyne and try again.';

  @override
  String messageA11yAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get personaRemoveTagPair => 'Remove tag pair';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne saves every favorite as a file on this phone and updates the copies when you add or remove favorites. If the original file of a favorite is no longer available, you can restore it from this copy.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne saves every favorite as a file in a folder you choose and updates the folder when you add or remove favorites. If the original file of a favorite is no longer available, you can restore it from this copy.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'This archive was made by a newer version of Tyne. Update the app and try again.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'That file can\'t be read. Choose a Tyne favorites archive (.zip) or a list of links (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne couldn\'t save copies on this phone. Try again.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne can\'t find the folder. Reconnect the drive or choose another folder.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne isn\'t allowed to write to this folder. Choose another folder or change its permissions.';

  @override
  String get backupCodesGenerateNew => 'Generate new codes';

  @override
  String get backupCodesGenerateNewDescription =>
      'Get a new set of backup codes for account recovery. Your old codes stop working.';

  @override
  String get backupCodesRegenerateTitle => 'Regenerate backup codes';

  @override
  String get backupCodesRegenerateDescription =>
      'This will invalidate your existing backup codes and generate new ones.';

  @override
  String get discardChangesTitle => 'Discard unsaved changes?';

  @override
  String get discardChangesDescription =>
      'Your changes haven\'t been saved. Once discarded, they can\'t be brought back.';

  @override
  String get discardChangesKeepEditing => 'Keep editing';

  @override
  String get discardChangesConfirm => 'Discard changes';

  @override
  String personaDraftRestored(String time) {
    return 'Restored unsaved changes ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Restored unsaved changes ($time), without the new pictures.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Keep several accounts signed in at once, on Tyne and on other instances, with an account bar, an account switcher and one inbox for all of them.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne is reconnecting. Wait until you\'re back online, then try again.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'The connection dropped for a moment. Tyne is getting you back in.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne didn\'t reply to the join in time.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne couldn\'t reach the voice server.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'The channel may be full, or it may need a newer version of Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne is busy and couldn\'t get $filename ready. Try again in a moment.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try saving a new copy as PNG or JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try converting it to another format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Keep unused emoji and avatars for';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Includes community icons.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 year';

  @override
  String get voiceMinimizeOwnPicture => 'Minimize my own picture';

  @override
  String get voiceShowOwnPicture => 'Show my own picture';
}

/// The translations for English, as used in the United Kingdom (`en_GB`).
class ForkLocalizationsEnGb extends ForkLocalizationsEn {
  ForkLocalizationsEnGb() : super('en_GB');

  @override
  String get chatMessageChangePersona => 'Change Persona';

  @override
  String get chatAttachmentPanelVoice => 'Voice';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Quick Switcher button';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Replace the voice message button in the message input with a Quick Switcher button for fast navigation';

  @override
  String get userSettingsCheckForUpdates => 'Check for updates';

  @override
  String get userSettingsCheckingForUpdates => 'Checking for updates…';

  @override
  String get userSettingsAppUpToDate => 'Tyne is up to date';

  @override
  String get userSettingsUpdateAvailableTitle => 'Update Available';

  @override
  String get userSettingsUpdateDownloadAction => 'Download & Install';

  @override
  String get userSettingsUpdateInstallAction => 'Install Update';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Downloading update ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed => 'Failed to check or download update.';

  @override
  String get personaSelectTitle => 'Select Persona';

  @override
  String get personaSettingsHeader => 'Persona Settings';

  @override
  String get personaManageAction => 'Manage';

  @override
  String get personaSearchPlaceholder => 'Search personas, tags, pronouns...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Last Used';

  @override
  String get personaModeManualDescription =>
      'Always sends as selected persona until changed.';

  @override
  String get personaModeLastDescription =>
      'Auto-switches to the persona used in your last message.';

  @override
  String get personaRecentHeader => 'RECENT PERSONAS';

  @override
  String personaAllHeader(int count) {
    return 'ALL PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'SEARCH RESULTS ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Root Account (Default)';

  @override
  String get personaEmptyState =>
      'No personas configured yet. Create one via Manage Personas.';

  @override
  String get personaEmptySearch => 'No matching personas found.';

  @override
  String get personaEditTitle => 'Edit Persona';

  @override
  String get personaCreateTitle => 'Create Persona';

  @override
  String get personaDisplayNameLabel => 'Display Name';

  @override
  String get personaPronounsLabel => 'Pronouns';

  @override
  String get personaPronounsHint => 'e.g. they/them';

  @override
  String get personaAliasesLabel => 'Aliases';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Other names for finding this persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Add alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Remove alias';

  @override
  String get personaBioHint => 'Tell others about this persona...';

  @override
  String get personaUpdatedToast => 'Persona updated';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Failed to update persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Persona name';

  @override
  String personaSendingAsTag(String name) {
    return 'Sending as $name (Matched by tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Sending as $name (Latched)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Sending as $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Posting as $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Sending as @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Not sent: your personas haven\'t loaded yet.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Not sent: your personas haven\'t loaded yet. Send it as @$username instead?';
  }

  @override
  String get personaSendAsAccountAction => 'Send anyway';

  @override
  String get personaMainAccount => 'Main account';

  @override
  String get personaEditPersona => 'Edit persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configure your active persona mode, custom display tag, and manage individual personas.';

  @override
  String get personaDisplayTagSection => 'Display Tag';

  @override
  String get personaDisplayTagDescription =>
      'Display tag will appear next to all persona names in messages. If no display tag is set, your account profile picture will be shown.';

  @override
  String get personaDisplayTagLabel => 'Display Tag Text';

  @override
  String get personaDisplayTagHint => 'e.g. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Display Tag Icon';

  @override
  String get personaUploadTagIcon => 'Upload Icon';

  @override
  String get personaChangeTagIcon => 'Change Icon';

  @override
  String get personaRemoveTagIcon => 'Remove Icon';

  @override
  String get personaChatPreviewTitle => 'Chat Preview';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hello! This is a preview of how messages look with your display tag and active persona.';

  @override
  String get personaListTitle => 'Configured Personas';

  @override
  String get personaAddButton => 'Add Persona';

  @override
  String get personaActiveBadge => 'Active';

  @override
  String get personaMakeActive => 'Set Active';

  @override
  String get personaDeleteTitle => 'Delete Persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? You can restore deleted personas later in Settings › Personas, under Deleted personas.';
  }

  @override
  String get personaDeleteConfirm => 'Delete';

  @override
  String get personaDeletedToast => 'Persona deleted';

  @override
  String get personaCreatedToast => 'Persona created';

  @override
  String personaCreateFailedToast(String error) {
    return 'Failed to create persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Change Avatar';

  @override
  String get personaRemoveAvatar => 'Remove Avatar';

  @override
  String get personaUploadAvatar => 'Upload Avatar';

  @override
  String get personaTagsLabel => 'Persona Tags';

  @override
  String get personaAutoTagDisabledLabel => 'Don\'t match this persona\'s tags';

  @override
  String get personaAutoTagDisabledDescription =>
      'Typing one of these tags won\'t switch to this persona. The tag is sent as written.';

  @override
  String get personaTagPrefixLabel => 'Prefix';

  @override
  String get personaTagSuffixLabel => 'Suffix';

  @override
  String get personaVisibilityLabel => 'Visibility';

  @override
  String get personaVisibilityUnlisted => 'Unlisted';

  @override
  String get personaVisibilityPublic => 'Public';

  @override
  String get personaVisibilityPrivate => 'Private';

  @override
  String get personaNameRequired => 'Please enter a persona display name';

  @override
  String get personaNameTooLong =>
      'Persona display name must be 100 characters or less';

  @override
  String get personaTagPrefixTooLong =>
      'Persona tag prefix must be 32 characters or less';

  @override
  String get personaTagSuffixTooLong =>
      'Persona tag suffix must be 32 characters or less';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'The tag \'$tag\' is already in use by \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Insert timestamp';

  @override
  String get chatAttachmentSendVoiceMessage => 'Send voice message';

  @override
  String get timestampPickerTitle => 'Insert Timestamp';

  @override
  String get timestampPickerInsert => 'Insert';

  @override
  String get timestampCopied => 'Timestamp copied';

  @override
  String get timestampPickerTimeLabel => 'Time';

  @override
  String get timestampPickerDateLabel => 'DATE';

  @override
  String get timestampPickerTimeSectionLabel => 'TIME';

  @override
  String get timestampPickerTimezoneLabel => 'TIME ZONE';

  @override
  String get timestampPickerFormatPreviewLabel => 'FORMAT PREVIEW';

  @override
  String get timestampPickerNlpPlaceholder =>
      'e.g. tomorrow at 3pm, in 2 hours, now';

  @override
  String get timestampPickerSearchTimezones => 'Search time zones...';

  @override
  String get userProfileTimezoneSettingLabel => 'Time zone';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Used to show your local time on your profile.';

  @override
  String get userProfileTimezoneNone => 'None';

  @override
  String get chatReactAs => 'React as...';

  @override
  String get emojiCopy => 'Copy emoji';

  @override
  String get emojiCopyLink => 'Copy link';

  @override
  String get emojiMarkFrequentlyUsed => 'Mark as frequently used';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Unmark as frequently used';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Mark as frequently used by this persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Unmark as frequently used by this persona';

  @override
  String get personaSignatureEmojisLabel => 'Signature Emojis';

  @override
  String get personaSignatureEmojisDescription =>
      'Reacting with a signature emoji will always react as this persona, regardless of active persona.';

  @override
  String get personaAddSignatureEmoji => 'Add Emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'This emoji is already added as a signature emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Signature emoji already in use by persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Remove signature emoji';

  @override
  String get signalBarLabel => 'Signal bar';

  @override
  String get signalBarShow => 'Show signal bar';

  @override
  String get signalBarHide => 'Hide signal bar';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nobody has this signal on';

  @override
  String get signalBarReset => 'Reset signal for everyone';

  @override
  String signalBarTurnOff(String name) {
    return 'Turn off $name';
  }

  @override
  String get signalBarDmTurnOn => 'Turn on signal bar';

  @override
  String get signalBarDmTurnOff => 'Turn off signal bar';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Use $domain for the default instance, or the exact URL of another instance.';
  }

  @override
  String get instanceResetToDefault => 'Reset to default instance';

  @override
  String get personaScopeTitle => 'Persona applies to';

  @override
  String get personaScopeGlobal => 'Everywhere';

  @override
  String get personaScopeGlobalDescription => 'One persona for all channels.';

  @override
  String get personaScopeChannel => 'In each channel';

  @override
  String get personaScopeChannelDescription =>
      'Each channel keeps its own persona. New channels start as your account.';

  @override
  String get personaActiveForChannel => 'Active persona for this channel';

  @override
  String get personaPickerChannelOnly => 'Only for this channel';

  @override
  String get personaProfilePrivate => 'This persona’s profile is private.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Image file is too large. Please choose a file smaller than $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Search KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Failed to download update';

  @override
  String get appUpdateInstallFailed => 'Failed to install update';

  @override
  String get personaChangeMessageFailed => 'Failed to change message persona';

  @override
  String get personaActiveCleared => 'Active persona cleared';

  @override
  String get klipyPoweredBy => 'Powered by KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Duplicate tag pair \'$pattern\' on this persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Add Tag Pair ($count/5)';
  }

  @override
  String get personaTagExampleText => 'text';

  @override
  String get personaPreviewNameFallback => 'User';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne closed unexpectedly. Sharing anonymous crash and error data helps us fix issues faster.';

  @override
  String get crashReportingSectionDescription =>
      'Help fix bugs in Tyne by sharing crash and performance data. This is off by default.';

  @override
  String get crashReportingDescription =>
      'Reports go to Tyne\'s own error tracker, even when you\'re signed in to another instance. They don\'t include instance names, IDs or message content.';

  @override
  String get instanceStatusSignalLink => 'Join our Signal chat for updates';

  @override
  String get instanceOutageBody => 'Attempting to reconnect…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain is undergoing maintenance. Tyne reconnects on its own once it\'s back.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Couldn\'t run /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Its script has a problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'What you type after /$name has to fit on one line.';
  }

  @override
  String get permissionCreateCommands => 'Create commands';

  @override
  String get permissionManageCommands => 'Manage commands';

  @override
  String get permissionUseExternalCommands => 'Use external commands';

  @override
  String get permissionCreateCommandsDescription =>
      'Create commands for this community, and edit or delete your own.';

  @override
  String get permissionManageCommandsDescription =>
      'Edit or delete anyone\'s commands in this community.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Use commands from other communities.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Use commands from other communities in this channel.';

  @override
  String get guildSettingsCategoryMessageTools => 'Message Tools';

  @override
  String get guildSettingsCommands => 'Commands';

  @override
  String get guildCommandsLoadFailed => 'Couldn\'t load the commands.';

  @override
  String get guildCommandsSubtitle =>
      'Messages members can post by typing /name.';

  @override
  String get guildCommandsSlots => 'Command slots';

  @override
  String get guildCommandsNew => 'New command';

  @override
  String get guildCommandsSearch => 'Search commands';

  @override
  String get guildCommandsEmptyTitle => 'No commands';

  @override
  String get guildCommandsEmptyBody =>
      'This community doesn\'t have any commands yet.';

  @override
  String get guildCommandsSaved => 'Commands saved';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Couldn\'t save /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Edit /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Delete /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'This can\'t be undone. Messages made with it still show which command made them.';

  @override
  String get guildCommandDelete => 'Delete';

  @override
  String get guildCommandDeleteCommand => 'Delete command';

  @override
  String get guildCommandSectionCommand => 'Command';

  @override
  String get guildCommandName => 'Name';

  @override
  String get guildCommandNameInvalid =>
      'Use lowercase letters, numbers, - and _, up to 32 characters.';

  @override
  String get guildCommandNameTaken =>
      'Another command or a built-in command already has this name.';

  @override
  String get guildCommandDescription => 'Description';

  @override
  String get guildCommandSectionInput => 'Input';

  @override
  String get guildCommandInputNone => 'None';

  @override
  String get guildCommandInputOptional => 'Optional';

  @override
  String get guildCommandInputRequired => 'Required';

  @override
  String get guildCommandHint => 'Hint';

  @override
  String get guildCommandMessage => 'Message';

  @override
  String get guildCommandInsert => 'Insert:';

  @override
  String get guildCommandInsertPerson => 'Person running it';

  @override
  String get guildCommandInsertInput => 'What they type';

  @override
  String get guildCommandPreview => 'Preview';

  @override
  String get guildCommandSampleInput => 'Sample input';

  @override
  String guildCommandMadeWith(String name) {
    return 'Made with /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Clear the message box to use /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'This would post nothing, so the command would fail.';

  @override
  String get guildCommandUseScriptEditor => 'Use the script editor';

  @override
  String get guildCommandUseBasicEditor => 'Use the basic editor';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Run again';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'There\'s no tag called $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'There\'s no filter called $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name is never closed.';
  }

  @override
  String get guildCommandIssueTooLong => 'The script is too long.';

  @override
  String get guildCommandIssueTooLarge => 'The script builds too much text.';

  @override
  String get guildCommandIssueTooSlow => 'The script took too long to run.';

  @override
  String get guildCommandIssueInvalid => 'This part can\'t be read.';

  @override
  String get guildCommandIssueFailed => 'This part stopped with an error.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Line $line, column $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Script reference';

  @override
  String get guildCommandReferencePerson =>
      'The person running it, as a mention';

  @override
  String get guildCommandReferencePersonName => 'Their name';

  @override
  String get guildCommandReferenceTarget =>
      'The first person they mention, if any';

  @override
  String get guildCommandReferenceTargetName => 'That person’s name';

  @override
  String get guildCommandReferenceChannel => 'The channel, as a mention';

  @override
  String get guildCommandReferenceCommunity => 'The name of this community';

  @override
  String get guildCommandExampleRandom => 'Pick one option at random';

  @override
  String get guildCommandExampleDepends =>
      'Change the message depending on what they typed';

  @override
  String get guildCommandExampleOneWord => 'Pick one word at random';

  @override
  String get guildCommandExampleWordForNumber => 'Pick the word for a number';

  @override
  String get guildCommandExampleOrdinal => 'Write a number as 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Full script guide';

  @override
  String get guildCommandCounters => 'Counters';

  @override
  String get guildCommandCounterAdd => 'Add counter';

  @override
  String get guildCommandCounterSeparately => 'Count separately for each:';

  @override
  String get guildCommandCounterPersonMentioned => 'Person mentioned';

  @override
  String get guildCommandCounterChannel => 'Channel';

  @override
  String get guildCommandCounterPersonas => 'Count personas separately';

  @override
  String get guildCommandCounterRemove => 'Remove counter';

  @override
  String get guildCommandCounterReset => 'Reset counts';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Reset the counts of $name? This can\'t be undone.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Use lowercase letters, numbers and _, starting with a letter, and not a name scripts already use.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Use it in a script as $variable. Each run adds one first, so the first run reads 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Alert for every message';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'When off, a busy conversation alerts once, then updates quietly until you read it or dismiss it.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Search $name\'s personas';
  }

  @override
  String get personaGallerySearchOwn => 'Search your personas';

  @override
  String get personaGallerySortBy => 'Sort by';

  @override
  String get personaGallerySortName => 'Name (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Most used';

  @override
  String get personaGallerySortRecentlyUsed => 'Recently used';

  @override
  String get personaGalleryViewGallery => 'Gallery';

  @override
  String get personaGalleryViewList => 'List';

  @override
  String get personaGalleryViewAvatars => 'Avatars';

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
    return '$shown of $total personas';
  }

  @override
  String get personaGalleryNoMatch => 'No personas match your search.';

  @override
  String get personaGalleryLoadFailed => 'Couldn\'t load personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count public personas',
      one: '$count public persona',
    );
    return 'Others see $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Show unlisted and private';

  @override
  String get personaGalleryManage => 'Manage personas';

  @override
  String get personaGalleryNonePublic =>
      'None of your personas are public yet. Others see a persona here once you set its visibility to Public.';

  @override
  String get personaGalleryNoBio => 'No bio yet.';

  @override
  String personaGalleryCreated(String date) {
    return 'Created $date';
  }

  @override
  String get personaBulkSelect => 'Select';

  @override
  String get personaBulkSelectAll => 'Select all';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get personaFilterAll => 'All';

  @override
  String get personaBulkMakePublic => 'Make public';

  @override
  String get personaBulkMakeUnlisted => 'Make unlisted';

  @override
  String get personaBulkMakePrivate => 'Make private';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Make $_temp0 public?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Make $_temp0 private?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Delete $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Others will see them in your Personas list and can open their profiles. You can change this back at any time.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Their profiles will be hidden from others. Their names and avatars still show on their messages and reactions.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'You can restore deleted personas later in Settings › Personas, under Deleted personas.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now public';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now unlisted';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now private';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '$_temp0 deleted';
  }

  @override
  String get personaBulkFailed => 'Couldn\'t change the personas. Try again.';

  @override
  String get personaFilterEmpty => 'No personas here.';

  @override
  String get personaGalleryChooseFeatured => 'Choose personas to feature';

  @override
  String get personaUndo => 'Undo';

  @override
  String get personaReactionsTitle => 'Your reactions';

  @override
  String get personaReactionsEveryoneElse => 'EVERYONE ELSE';

  @override
  String get personaReactionsCurrent => 'CURRENT';

  @override
  String get personaReactionsAccount => 'Account';

  @override
  String get personaReactionsSomeoneElse => 'React as someone else...';

  @override
  String get personaReactionsDone => 'Done';

  @override
  String get personaSettingsReactionsHeader => 'Reactions';

  @override
  String get personaSettingsMultiReactions =>
      'React as several personas at once';

  @override
  String get personaDuplicateButton => 'Duplicate Persona';

  @override
  String personaCopyOf(String name) {
    return 'Copy of $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Your signals everywhere · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Set everywhere ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Set $label everywhere';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Turn all off';

  @override
  String get signalsEverywhereRestore => 'Restore…';

  @override
  String get signalsEverywhereNone => 'None of your signals are on anywhere.';

  @override
  String get signalsRestoreTitle => 'Restore your signals?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Puts back what you had on before $label everywhere at $time. What you have on there now goes off.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Puts back what you had on before you turned all off at $time. What you have on there now goes off.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Puts back what you had on before your last restore at $time. What you have on there now goes off.';
  }

  @override
  String get signalsRestoreNow => 'Now';

  @override
  String get signalsRestoreAfter => 'After';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Left out, since you can no longer post there: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restore';

  @override
  String get signalsRestoreUnavailable =>
      'Could not load what Restore would change. Try again.';

  @override
  String get signalsRestoreNothing => 'There is nothing to restore.';

  @override
  String get signalsProfileMenu => 'Signals';

  @override
  String get signalsEverywhereTurnOffChat => 'Turn off signals';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Puts back what you had on before your last change everywhere at $time. What you have on there now goes off.';
  }

  @override
  String get personaCopyBadge => 'New Persona';

  @override
  String get deletedPersonasTitle => 'Deleted personas';

  @override
  String get deletedPersonasDescription =>
      'Deleted personas still show on their old messages, but nobody can pick them and they don\'t count towards your limit. Restoring one brings the same persona back, with its history.';

  @override
  String get deletedPersonasShow => 'Show deleted personas';

  @override
  String get deletedPersonasLoadFailed =>
      'The deleted personas could not be loaded.';

  @override
  String get deletedPersonasEmpty => 'No deleted personas.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Deleted $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used once',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restore';

  @override
  String personaRestored(String name) {
    return '$name is back.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Came back without $items: another persona has them now.';
  }

  @override
  String get personaRestoreFailed => 'The persona could not be restored.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restore $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Stickers keep their own size, up to 2048 pixels on each side, and must be under $maxSize. Larger static images are shrunk and compressed automatically. Animated stickers and SVGs must already fit the limit.';
  }

  @override
  String get importedUserTag => 'Imported';

  @override
  String get importedUserTooltip =>
      'Placeholder for someone not on Tyne: these messages were imported from Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name isn\'t on Tyne: this conversation was imported from Discord, and new messages can\'t reach them.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sort and group';

  @override
  String get guildEmojiSortName => 'Name (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Recently added';

  @override
  String get guildEmojiGroupSplit => 'Non-animated and animated apart';

  @override
  String get guildEmojiGroupTogether => 'All in one list';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Forward as';

  @override
  String forwardAsName(String name) {
    return 'Forward as $name';
  }

  @override
  String get personaGroupNew => 'New Group';

  @override
  String get personaGroupNameLabel => 'Group Name';

  @override
  String get personaGroupCreate => 'Create Group';

  @override
  String get personaGroupRename => 'Rename Group';

  @override
  String get personaGroupDelete => 'Delete Group';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Delete the group “$name”? The personas in it are kept.';
  }

  @override
  String get personaGroupNone => 'Not in a Group';

  @override
  String get personaGroups => 'Groups';

  @override
  String get personaGroupAddTo => 'Add to Group';

  @override
  String get personaGroupNewEllipsis => 'New Group…';

  @override
  String get personaGroupSelectMembers => 'Select the personas in it';

  @override
  String get personaGroupsDone => 'Done';

  @override
  String personaGroupOptions(String name) {
    return 'Options for $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Remove from $name';
  }

  @override
  String get personaGroupFailed => 'Couldn’t change the groups. Try again.';

  @override
  String get personaMentionableByLabel => 'Allow mentions by';

  @override
  String get personaMentionableByEveryone => 'Everyone';

  @override
  String get personaMentionableBySelf => 'Only you';

  @override
  String get personaMentionableByNobody => 'Nobody';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Anyone can find this persona when typing @ or searching.';

  @override
  String get personaMentionableBySelfDescription =>
      'Only your account finds it when typing @ or searching.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Left out of @ suggestions and search filters, yours too. It can still speak, and its profile follows Visibility.';

  @override
  String get personaMentionableByFollows =>
      'Follows Visibility until you choose.';

  @override
  String get personaMentionableByFollowVisibility => 'Follow Visibility';

  @override
  String get personaBulkMentions => 'Mentions';

  @override
  String get personaBulkMentionsEveryone => 'Allow mentions by everyone';

  @override
  String get personaBulkMentionsSelf => 'Allow mentions only by you';

  @override
  String get personaBulkMentionsNobody => 'Allow mentions by nobody';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed by everyone';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed only by you';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed by nobody';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now follow Visibility';
  }

  @override
  String get personaNotMentionable =>
      'Nobody gets this persona in mention suggestions';

  @override
  String get bookmarkRemoveConfirmDescription => 'Remove this bookmark?';

  @override
  String get chatAudioViewCover => 'View cover';

  @override
  String get mediaViewerShowControls => 'Show controls';

  @override
  String get mediaViewerHideControls => 'Hide controls';

  @override
  String get personaBlockButton => 'Block';

  @override
  String get personaUnblockButton => 'Unblock';

  @override
  String get personaBlockConfirmTitle => 'Block persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Block $personaName? Their messages will be collapsed, like a blocked user\'s. $ownerName\'s other personas won\'t be affected.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Unblock persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Unblock $personaName?';
  }

  @override
  String get personaBlockFailed => 'Couldn\'t block the persona. Try again.';

  @override
  String get personaUnblockFailed =>
      'Couldn\'t unblock the persona. Try again.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'Add a space after emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Turn off to put emoji right next to each other, for pictures made of several emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'emoji spacing';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyne app privacy policy';

  @override
  String get gatewayOfflineToastTyne =>
      'You\'re offline. Tyne reconnects when you\'re back online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+ content is off on iPhone and iPad. To view communities and channels marked 18+ here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'To choose \"Show\" here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Looks like you\'re using $processor. Stacking Tyne\'s processing on top can cause pumping or distortion. Direct input passes your audio through untouched.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Background delivery restricted. Allow Tyne to run in the background so notifications arrive on time';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Reports include crash logs, errors, performance data, network request timings and the screens and taps that led up to a problem, linked to a random ID for this install. They never include message content, and they go only to Tyne\'s own error tracker. You can turn this off at any time.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'This instance is out of date for this app. Ask whoever runs $domain to update it.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain runs a newer server version than this app supports. Update the app, then try again.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain doesn\'t use a secure connection (https). Tyne connects over http only to instances on your local network.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Open Tyne and sign in first.';

  @override
  String get assistantNotFoundTyne => 'Tyne could not find that.';

  @override
  String get assistantFailedTyne => 'Tyne could not complete that.';

  @override
  String get assistantOkOpenedTyne => 'Opening Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne asks for your PIN after it has been in the background for the time you choose. App lock applies to every account on this device.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne will open without asking for your PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Unlock Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Unlock Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Require a PIN to open Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'On. Locks as soon as you leave Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Require a PIN or $method to open Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'This stage can\'t be joined from this connection yet. Restart Tyne and try again.';

  @override
  String messageA11yAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get personaRemoveTagPair => 'Remove tag pair';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne saves every favourite as a file on this phone and updates the copies when you add or remove favourites. If the original file of a favourite is no longer available, you can restore it from this copy.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne saves every favourite as a file in a folder you choose and updates the folder when you add or remove favourites. If the original file of a favourite is no longer available, you can restore it from this copy.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'This archive was made by a newer version of Tyne. Update the app and try again.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'That file can\'t be read. Choose a Tyne favourites archive (.zip) or a list of links (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne couldn\'t save copies on this phone. Try again.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne can\'t find the folder. Reconnect the drive or choose another folder.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne isn\'t allowed to write to this folder. Choose another folder or change its permissions.';

  @override
  String get backupCodesGenerateNew => 'Generate new codes';

  @override
  String get backupCodesGenerateNewDescription =>
      'Get a new set of backup codes for account recovery. Your old codes stop working.';

  @override
  String get backupCodesRegenerateTitle => 'Regenerate backup codes';

  @override
  String get backupCodesRegenerateDescription =>
      'This will invalidate your existing backup codes and generate new ones.';

  @override
  String get discardChangesTitle => 'Discard unsaved changes?';

  @override
  String get discardChangesDescription =>
      'Your changes haven\'t been saved. Once discarded, they can\'t be brought back.';

  @override
  String get discardChangesKeepEditing => 'Keep editing';

  @override
  String get discardChangesConfirm => 'Discard changes';

  @override
  String personaDraftRestored(String time) {
    return 'Restored unsaved changes ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Restored unsaved changes ($time), without the new pictures.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Keep several accounts signed in at once, on Tyne and on other instances, with an account bar, an account switcher and one inbox for all of them.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne is reconnecting. Wait until you\'re back online, then try again.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'The connection dropped for a moment. Tyne is getting you back in.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne didn\'t reply to the join in time.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne couldn\'t reach the voice server.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'The channel may be full, or it may need a newer version of Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne is busy and couldn\'t get $filename ready. Try again in a moment.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try saving a new copy as PNG or JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try converting it to another format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Keep unused emoji and avatars for';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Includes community icons.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 year';

  @override
  String get voiceMinimizeOwnPicture => 'Minimise my own picture';

  @override
  String get voiceShowOwnPicture => 'Show my own picture';
}

/// The translations for English, as used in the United States (`en_US`).
class ForkLocalizationsEnUs extends ForkLocalizationsEn {
  ForkLocalizationsEnUs() : super('en_US');

  @override
  String get chatMessageChangePersona => 'Change Persona';

  @override
  String get chatAttachmentPanelVoice => 'Voice';

  @override
  String get advancedSettingQuickSwitcherButtonLabel => 'Quick Switcher button';

  @override
  String get advancedSettingQuickSwitcherButtonDescription =>
      'Replace the voice message button in the message input with a Quick Switcher button for fast navigation';

  @override
  String get userSettingsCheckForUpdates => 'Check for updates';

  @override
  String get userSettingsCheckingForUpdates => 'Checking for updates…';

  @override
  String get userSettingsAppUpToDate => 'Tyne is up to date';

  @override
  String get userSettingsUpdateAvailableTitle => 'Update Available';

  @override
  String get userSettingsUpdateDownloadAction => 'Download & Install';

  @override
  String get userSettingsUpdateInstallAction => 'Install Update';

  @override
  String userSettingsDownloadingUpdate(int percent) {
    return 'Downloading update ($percent%)…';
  }

  @override
  String get userSettingsUpdateFailed => 'Failed to check or download update.';

  @override
  String get personaSelectTitle => 'Select Persona';

  @override
  String get personaSettingsHeader => 'Persona Settings';

  @override
  String get personaManageAction => 'Manage';

  @override
  String get personaSearchPlaceholder => 'Search personas, tags, pronouns...';

  @override
  String get personaModeManual => 'Manual';

  @override
  String get personaModeLast => 'Last Used';

  @override
  String get personaModeManualDescription =>
      'Always sends as selected persona until changed.';

  @override
  String get personaModeLastDescription =>
      'Auto-switches to the persona used in your last message.';

  @override
  String get personaRecentHeader => 'RECENT PERSONAS';

  @override
  String personaAllHeader(int count) {
    return 'ALL PERSONAS ($count)';
  }

  @override
  String personaSearchResultsHeader(int count) {
    return 'SEARCH RESULTS ($count)';
  }

  @override
  String get personaRootAccountLabel => 'Root Account (Default)';

  @override
  String get personaEmptyState =>
      'No personas configured yet. Create one via Manage Personas.';

  @override
  String get personaEmptySearch => 'No matching personas found.';

  @override
  String get personaEditTitle => 'Edit Persona';

  @override
  String get personaCreateTitle => 'Create Persona';

  @override
  String get personaDisplayNameLabel => 'Display Name';

  @override
  String get personaPronounsLabel => 'Pronouns';

  @override
  String get personaPronounsHint => 'e.g. they/them';

  @override
  String get personaAliasesLabel => 'Aliases';

  @override
  String get personaAliasLabel => 'Alias';

  @override
  String get personaAliasesHelp => 'Other names for finding this persona';

  @override
  String personaAddAlias(int count, int max) {
    return 'Add alias ($count/$max)';
  }

  @override
  String get personaRemoveAlias => 'Remove alias';

  @override
  String get personaBioHint => 'Tell others about this persona...';

  @override
  String get personaUpdatedToast => 'Persona updated';

  @override
  String personaUpdateFailedToast(String error) {
    return 'Failed to update persona: $error';
  }

  @override
  String get personaSectionTitle => 'Personas';

  @override
  String get personaDisplayNameHint => 'Persona name';

  @override
  String personaSendingAsTag(String name) {
    return 'Sending as $name (Matched by tag)';
  }

  @override
  String personaSendingAsLatched(String name) {
    return 'Sending as $name (Latched)';
  }

  @override
  String personaSendingAs(String name) {
    return 'Sending as $name';
  }

  @override
  String personaPostingAs(String name) {
    return 'Posting as $name';
  }

  @override
  String personaSendingAsRoot(String username) {
    return 'Sending as @$username';
  }

  @override
  String get personaSendHeldNotLoaded =>
      'Not sent: your personas haven\'t loaded yet.';

  @override
  String personaSendHeldAskAccount(String username) {
    return 'Not sent: your personas haven\'t loaded yet. Send it as @$username instead?';
  }

  @override
  String get personaSendAsAccountAction => 'Send anyway';

  @override
  String get personaMainAccount => 'Main account';

  @override
  String get personaEditPersona => 'Edit persona';

  @override
  String get userSettingsNavPersonas => 'Personas';

  @override
  String get personaSettingsDescription =>
      'Configure your active persona mode, custom display tag, and manage individual personas.';

  @override
  String get personaDisplayTagSection => 'Display Tag';

  @override
  String get personaDisplayTagDescription =>
      'Display tag will appear next to all persona names in messages. If no display tag is set, your account profile picture will be shown.';

  @override
  String get personaDisplayTagLabel => 'Display Tag Text';

  @override
  String get personaDisplayTagHint => 'e.g. SYS';

  @override
  String get personaDisplayTagIconLabel => 'Display Tag Icon';

  @override
  String get personaUploadTagIcon => 'Upload Icon';

  @override
  String get personaChangeTagIcon => 'Change Icon';

  @override
  String get personaRemoveTagIcon => 'Remove Icon';

  @override
  String get personaChatPreviewTitle => 'Chat Preview';

  @override
  String get personaChatPreviewSampleMessage =>
      'Hello! This is a preview of how messages look with your display tag and active persona.';

  @override
  String get personaListTitle => 'Configured Personas';

  @override
  String get personaAddButton => 'Add Persona';

  @override
  String get personaActiveBadge => 'Active';

  @override
  String get personaMakeActive => 'Set Active';

  @override
  String get personaDeleteTitle => 'Delete Persona';

  @override
  String personaDeleteMessage(String name) {
    return 'Are you sure you want to delete \"$name\"? You can restore deleted personas later in Settings › Personas, under Deleted personas.';
  }

  @override
  String get personaDeleteConfirm => 'Delete';

  @override
  String get personaDeletedToast => 'Persona deleted';

  @override
  String get personaCreatedToast => 'Persona created';

  @override
  String personaCreateFailedToast(String error) {
    return 'Failed to create persona: $error';
  }

  @override
  String get personaChangeAvatar => 'Change Avatar';

  @override
  String get personaRemoveAvatar => 'Remove Avatar';

  @override
  String get personaUploadAvatar => 'Upload Avatar';

  @override
  String get personaTagsLabel => 'Persona Tags';

  @override
  String get personaAutoTagDisabledLabel => 'Don\'t match this persona\'s tags';

  @override
  String get personaAutoTagDisabledDescription =>
      'Typing one of these tags won\'t switch to this persona. The tag is sent as written.';

  @override
  String get personaTagPrefixLabel => 'Prefix';

  @override
  String get personaTagSuffixLabel => 'Suffix';

  @override
  String get personaVisibilityLabel => 'Visibility';

  @override
  String get personaVisibilityUnlisted => 'Unlisted';

  @override
  String get personaVisibilityPublic => 'Public';

  @override
  String get personaVisibilityPrivate => 'Private';

  @override
  String get personaNameRequired => 'Please enter a persona display name';

  @override
  String get personaNameTooLong =>
      'Persona display name must be 100 characters or less';

  @override
  String get personaTagPrefixTooLong =>
      'Persona tag prefix must be 32 characters or less';

  @override
  String get personaTagSuffixTooLong =>
      'Persona tag suffix must be 32 characters or less';

  @override
  String personaTagCollisionError(String tag, String name) {
    return 'The tag \'$tag\' is already in use by \'$name\'.';
  }

  @override
  String get chatInsertTimestamp => 'Insert timestamp';

  @override
  String get chatAttachmentSendVoiceMessage => 'Send voice message';

  @override
  String get timestampPickerTitle => 'Insert Timestamp';

  @override
  String get timestampPickerInsert => 'Insert';

  @override
  String get timestampCopied => 'Timestamp copied';

  @override
  String get timestampPickerTimeLabel => 'Time';

  @override
  String get timestampPickerDateLabel => 'DATE';

  @override
  String get timestampPickerTimeSectionLabel => 'TIME';

  @override
  String get timestampPickerTimezoneLabel => 'TIME ZONE';

  @override
  String get timestampPickerFormatPreviewLabel => 'FORMAT PREVIEW';

  @override
  String get timestampPickerNlpPlaceholder =>
      'e.g. tomorrow at 3pm, in 2 hours, now';

  @override
  String get timestampPickerSearchTimezones => 'Search time zones...';

  @override
  String get userProfileTimezoneSettingLabel => 'Time zone';

  @override
  String get userProfileTimezoneSettingDescription =>
      'Used to show your local time on your profile.';

  @override
  String get userProfileTimezoneNone => 'None';

  @override
  String get chatReactAs => 'React as...';

  @override
  String get emojiCopy => 'Copy emoji';

  @override
  String get emojiCopyLink => 'Copy link';

  @override
  String get emojiMarkFrequentlyUsed => 'Mark as frequently used';

  @override
  String get emojiUnmarkFrequentlyUsed => 'Unmark as frequently used';

  @override
  String get emojiMarkFrequentlyUsedByPersona =>
      'Mark as frequently used by this persona';

  @override
  String get emojiUnmarkFrequentlyUsedByPersona =>
      'Unmark as frequently used by this persona';

  @override
  String get personaSignatureEmojisLabel => 'Signature Emojis';

  @override
  String get personaSignatureEmojisDescription =>
      'Reacting with a signature emoji will always react as this persona, regardless of active persona.';

  @override
  String get personaAddSignatureEmoji => 'Add Emoji';

  @override
  String get personaSignatureEmojiAlreadyAdded =>
      'This emoji is already added as a signature emoji';

  @override
  String personaSignatureEmojiAlreadyUsedByOther(String name) {
    return 'Signature emoji already in use by persona \"$name\"';
  }

  @override
  String get personaRemoveSignatureEmoji => 'Remove signature emoji';

  @override
  String get signalBarLabel => 'Signal bar';

  @override
  String get signalBarShow => 'Show signal bar';

  @override
  String get signalBarHide => 'Hide signal bar';

  @override
  String signalBarSignalWithNames(String label, String names) {
    return '$label: $names';
  }

  @override
  String get signalBarNobody => 'Nobody has this signal on';

  @override
  String get signalBarReset => 'Reset signal for everyone';

  @override
  String signalBarTurnOff(String name) {
    return 'Turn off $name';
  }

  @override
  String get signalBarDmTurnOn => 'Turn on signal bar';

  @override
  String get signalBarDmTurnOff => 'Turn off signal bar';

  @override
  String instanceUrlHelperDefault(String domain) {
    return 'Use $domain for the default instance, or the exact URL of another instance.';
  }

  @override
  String get instanceResetToDefault => 'Reset to default instance';

  @override
  String get personaScopeTitle => 'Persona applies to';

  @override
  String get personaScopeGlobal => 'Everywhere';

  @override
  String get personaScopeGlobalDescription => 'One persona for all channels.';

  @override
  String get personaScopeChannel => 'In each channel';

  @override
  String get personaScopeChannelDescription =>
      'Each channel keeps its own persona. New channels start as your account.';

  @override
  String get personaActiveForChannel => 'Active persona for this channel';

  @override
  String get personaPickerChannelOnly => 'Only for this channel';

  @override
  String get personaProfilePrivate => 'This persona’s profile is private.';

  @override
  String imageFileTooLargeMaxSize(String maxSize) {
    return 'Image file is too large. Please choose a file smaller than $maxSize.';
  }

  @override
  String get gifPickerSearchKlipyBrand => 'Search KLIPY';

  @override
  String get appUpdateDownloadFailed => 'Failed to download update';

  @override
  String get appUpdateInstallFailed => 'Failed to install update';

  @override
  String get personaChangeMessageFailed => 'Failed to change message persona';

  @override
  String get personaActiveCleared => 'Active persona cleared';

  @override
  String get klipyPoweredBy => 'Powered by KLIPY';

  @override
  String personaTagPairDuplicate(String pattern) {
    return 'Duplicate tag pair \'$pattern\' on this persona';
  }

  @override
  String personaAddTagPair(int count) {
    return 'Add Tag Pair ($count/5)';
  }

  @override
  String get personaTagExampleText => 'text';

  @override
  String get personaPreviewNameFallback => 'User';

  @override
  String get crashReportingConsentSubtitle =>
      'Tyne closed unexpectedly. Sharing anonymous crash and error data helps us fix issues faster.';

  @override
  String get crashReportingSectionDescription =>
      'Help fix bugs in Tyne by sharing crash and performance data. This is off by default.';

  @override
  String get crashReportingDescription =>
      'Reports go to Tyne\'s own error tracker, even when you\'re signed in to another instance. They don\'t include instance names, IDs or message content.';

  @override
  String get instanceStatusSignalLink => 'Join our Signal chat for updates';

  @override
  String get instanceOutageBody => 'Attempting to reconnect…';

  @override
  String instanceMaintenanceReconnectBody(String domain) {
    return '$domain is undergoing maintenance. Tyne reconnects on its own once it\'s back.';
  }

  @override
  String guildCommandFailed(String name, String detail) {
    return 'Couldn\'t run /$name: $detail';
  }

  @override
  String get guildCommandBroken => 'Its script has a problem.';

  @override
  String guildCommandOneLine(String name) {
    return 'What you type after /$name has to fit on one line.';
  }

  @override
  String get permissionCreateCommands => 'Create commands';

  @override
  String get permissionManageCommands => 'Manage commands';

  @override
  String get permissionUseExternalCommands => 'Use external commands';

  @override
  String get permissionCreateCommandsDescription =>
      'Create commands for this community, and edit or delete your own.';

  @override
  String get permissionManageCommandsDescription =>
      'Edit or delete anyone\'s commands in this community.';

  @override
  String get permissionUseExternalCommandsDescription =>
      'Use commands from other communities.';

  @override
  String get permissionUseExternalCommandsChannelDescription =>
      'Use commands from other communities in this channel.';

  @override
  String get guildSettingsCategoryMessageTools => 'Message Tools';

  @override
  String get guildSettingsCommands => 'Commands';

  @override
  String get guildCommandsLoadFailed => 'Couldn\'t load the commands.';

  @override
  String get guildCommandsSubtitle =>
      'Messages members can post by typing /name.';

  @override
  String get guildCommandsSlots => 'Command slots';

  @override
  String get guildCommandsNew => 'New command';

  @override
  String get guildCommandsSearch => 'Search commands';

  @override
  String get guildCommandsEmptyTitle => 'No commands';

  @override
  String get guildCommandsEmptyBody =>
      'This community doesn\'t have any commands yet.';

  @override
  String get guildCommandsSaved => 'Commands saved';

  @override
  String guildCommandSaveFailed(String name, String detail) {
    return 'Couldn\'t save /$name: $detail';
  }

  @override
  String guildCommandEdit(String name) {
    return 'Edit /$name';
  }

  @override
  String guildCommandDeleteTitle(String name) {
    return 'Delete /$name?';
  }

  @override
  String get guildCommandDeleteBody =>
      'This can\'t be undone. Messages made with it still show which command made them.';

  @override
  String get guildCommandDelete => 'Delete';

  @override
  String get guildCommandDeleteCommand => 'Delete command';

  @override
  String get guildCommandSectionCommand => 'Command';

  @override
  String get guildCommandName => 'Name';

  @override
  String get guildCommandNameInvalid =>
      'Use lowercase letters, numbers, - and _, up to 32 characters.';

  @override
  String get guildCommandNameTaken =>
      'Another command or a built-in command already has this name.';

  @override
  String get guildCommandDescription => 'Description';

  @override
  String get guildCommandSectionInput => 'Input';

  @override
  String get guildCommandInputNone => 'None';

  @override
  String get guildCommandInputOptional => 'Optional';

  @override
  String get guildCommandInputRequired => 'Required';

  @override
  String get guildCommandHint => 'Hint';

  @override
  String get guildCommandMessage => 'Message';

  @override
  String get guildCommandInsert => 'Insert:';

  @override
  String get guildCommandInsertPerson => 'Person running it';

  @override
  String get guildCommandInsertInput => 'What they type';

  @override
  String get guildCommandPreview => 'Preview';

  @override
  String get guildCommandSampleInput => 'Sample input';

  @override
  String guildCommandMadeWith(String name) {
    return 'Made with /$name';
  }

  @override
  String guildCommandClearBox(String name) {
    return 'Clear the message box to use /$name';
  }

  @override
  String get guildCommandEmptyMessage =>
      'This would post nothing, so the command would fail.';

  @override
  String get guildCommandUseScriptEditor => 'Use the script editor';

  @override
  String get guildCommandUseBasicEditor => 'Use the basic editor';

  @override
  String get guildCommandScript => 'Script';

  @override
  String get guildCommandRunAgain => 'Run again';

  @override
  String guildCommandIssueUnknownTag(String name) {
    return 'There\'s no tag called $name.';
  }

  @override
  String guildCommandIssueUnknownFilter(String name) {
    return 'There\'s no filter called $name.';
  }

  @override
  String guildCommandIssueNotClosed(String name) {
    return '$name is never closed.';
  }

  @override
  String get guildCommandIssueTooLong => 'The script is too long.';

  @override
  String get guildCommandIssueTooLarge => 'The script builds too much text.';

  @override
  String get guildCommandIssueTooSlow => 'The script took too long to run.';

  @override
  String get guildCommandIssueInvalid => 'This part can\'t be read.';

  @override
  String get guildCommandIssueFailed => 'This part stopped with an error.';

  @override
  String guildCommandIssueAt(String line, String column, String problem) {
    return 'Line $line, column $column: $problem';
  }

  @override
  String get guildCommandReferenceTitle => 'Script reference';

  @override
  String get guildCommandReferencePerson =>
      'The person running it, as a mention';

  @override
  String get guildCommandReferencePersonName => 'Their name';

  @override
  String get guildCommandReferenceTarget =>
      'The first person they mention, if any';

  @override
  String get guildCommandReferenceTargetName => 'That person’s name';

  @override
  String get guildCommandReferenceChannel => 'The channel, as a mention';

  @override
  String get guildCommandReferenceCommunity => 'The name of this community';

  @override
  String get guildCommandExampleRandom => 'Pick one option at random';

  @override
  String get guildCommandExampleDepends =>
      'Change the message depending on what they typed';

  @override
  String get guildCommandExampleOneWord => 'Pick one word at random';

  @override
  String get guildCommandExampleWordForNumber => 'Pick the word for a number';

  @override
  String get guildCommandExampleOrdinal => 'Write a number as 1st, 2nd, 3rd';

  @override
  String get guildCommandFullGuide => 'Full script guide';

  @override
  String get guildCommandCounters => 'Counters';

  @override
  String get guildCommandCounterAdd => 'Add counter';

  @override
  String get guildCommandCounterSeparately => 'Count separately for each:';

  @override
  String get guildCommandCounterPersonMentioned => 'Person mentioned';

  @override
  String get guildCommandCounterChannel => 'Channel';

  @override
  String get guildCommandCounterPersonas => 'Count personas separately';

  @override
  String get guildCommandCounterRemove => 'Remove counter';

  @override
  String get guildCommandCounterReset => 'Reset counts';

  @override
  String guildCommandCounterResetConfirm(String name) {
    return 'Reset the counts of $name? This can\'t be undone.';
  }

  @override
  String get guildCommandCounterNameInvalid =>
      'Use lowercase letters, numbers and _, starting with a letter, and not a name scripts already use.';

  @override
  String guildCommandCounterHowToUse(String variable) {
    return 'Use it in a script as $variable. Each run adds one first, so the first run reads 1.';
  }

  @override
  String get notificationsAlertEveryMessageLabel => 'Alert for every message';

  @override
  String get notificationsAlertEveryMessageDescription =>
      'When off, a busy conversation alerts once, then updates quietly until you read it or dismiss it.';

  @override
  String personaGalleryTitle(int count) {
    return 'Personas ($count)';
  }

  @override
  String personaGallerySearchOther(String name) {
    return 'Search $name\'s personas';
  }

  @override
  String get personaGallerySearchOwn => 'Search your personas';

  @override
  String get personaGallerySortBy => 'Sort by';

  @override
  String get personaGallerySortName => 'Name (A–Z)';

  @override
  String get personaGallerySortMostUsed => 'Most used';

  @override
  String get personaGallerySortRecentlyUsed => 'Recently used';

  @override
  String get personaGalleryViewGallery => 'Gallery';

  @override
  String get personaGalleryViewList => 'List';

  @override
  String get personaGalleryViewAvatars => 'Avatars';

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
    return '$shown of $total personas';
  }

  @override
  String get personaGalleryNoMatch => 'No personas match your search.';

  @override
  String get personaGalleryLoadFailed => 'Couldn\'t load personas.';

  @override
  String personaGalleryOthersSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count public personas',
      one: '$count public persona',
    );
    return 'Others see $_temp0.';
  }

  @override
  String get personaGalleryShowHidden => 'Show unlisted and private';

  @override
  String get personaGalleryManage => 'Manage personas';

  @override
  String get personaGalleryNonePublic =>
      'None of your personas are public yet. Others see a persona here once you set its visibility to Public.';

  @override
  String get personaGalleryNoBio => 'No bio yet.';

  @override
  String personaGalleryCreated(String date) {
    return 'Created $date';
  }

  @override
  String get personaBulkSelect => 'Select';

  @override
  String get personaBulkSelectAll => 'Select all';

  @override
  String personaBulkSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get personaFilterAll => 'All';

  @override
  String get personaBulkMakePublic => 'Make public';

  @override
  String get personaBulkMakeUnlisted => 'Make unlisted';

  @override
  String get personaBulkMakePrivate => 'Make private';

  @override
  String personaBulkConfirmPublicTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Make $_temp0 public?';
  }

  @override
  String personaBulkConfirmPrivateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Make $_temp0 private?';
  }

  @override
  String personaBulkConfirmDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Delete $_temp0?';
  }

  @override
  String get personaBulkConfirmPublicBody =>
      'Others will see them in your Personas list and can open their profiles. You can change this back at any time.';

  @override
  String get personaBulkConfirmPrivateBody =>
      'Their profiles will be hidden from others. Their names and avatars still show on their messages and reactions.';

  @override
  String get personaBulkConfirmDeleteBody =>
      'You can restore deleted personas later in Settings › Personas, under Deleted personas.';

  @override
  String personaBulkNowPublic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now public';
  }

  @override
  String personaBulkNowUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now unlisted';
  }

  @override
  String personaBulkNowPrivate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas are',
      one: '$count persona is',
    );
    return '$_temp0 now private';
  }

  @override
  String personaBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return '$_temp0 deleted';
  }

  @override
  String get personaBulkFailed => 'Couldn\'t change the personas. Try again.';

  @override
  String get personaFilterEmpty => 'No personas here.';

  @override
  String get personaGalleryChooseFeatured => 'Choose personas to feature';

  @override
  String get personaUndo => 'Undo';

  @override
  String get personaReactionsTitle => 'Your reactions';

  @override
  String get personaReactionsEveryoneElse => 'EVERYONE ELSE';

  @override
  String get personaReactionsCurrent => 'CURRENT';

  @override
  String get personaReactionsAccount => 'Account';

  @override
  String get personaReactionsSomeoneElse => 'React as someone else...';

  @override
  String get personaReactionsDone => 'Done';

  @override
  String get personaSettingsReactionsHeader => 'Reactions';

  @override
  String get personaSettingsMultiReactions =>
      'React as several personas at once';

  @override
  String get personaDuplicateButton => 'Duplicate Persona';

  @override
  String personaCopyOf(String name) {
    return 'Copy of $name';
  }

  @override
  String signalsEverywhereTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Your signals everywhere · $_temp0';
  }

  @override
  String signalsEverywhereHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats',
      one: '$count chat',
    );
    return 'Set everywhere ($_temp0)';
  }

  @override
  String signalsEverywhereSet(String label) {
    return 'Set $label everywhere';
  }

  @override
  String get signalsEverywhereTurnAllOff => 'Turn all off';

  @override
  String get signalsEverywhereRestore => 'Restore…';

  @override
  String get signalsEverywhereNone => 'None of your signals are on anywhere.';

  @override
  String get signalsRestoreTitle => 'Restore your signals?';

  @override
  String signalsRestoreBeforeSet(String label, String time) {
    return 'Puts back what you had on before $label everywhere at $time. What you have on there now goes off.';
  }

  @override
  String signalsRestoreBeforeOff(String time) {
    return 'Puts back what you had on before you turned all off at $time. What you have on there now goes off.';
  }

  @override
  String signalsRestoreBeforeRestore(String time) {
    return 'Puts back what you had on before your last restore at $time. What you have on there now goes off.';
  }

  @override
  String get signalsRestoreNow => 'Now';

  @override
  String get signalsRestoreAfter => 'After';

  @override
  String signalsRestoreLeftOut(String chats) {
    return 'Left out, since you can no longer post there: $chats';
  }

  @override
  String get signalsRestoreConfirm => 'Restore';

  @override
  String get signalsRestoreUnavailable =>
      'Could not load what Restore would change. Try again.';

  @override
  String get signalsRestoreNothing => 'There is nothing to restore.';

  @override
  String get signalsProfileMenu => 'Signals';

  @override
  String get signalsEverywhereTurnOffChat => 'Turn off signals';

  @override
  String signalsRestoreBeforeChange(String time) {
    return 'Puts back what you had on before your last change everywhere at $time. What you have on there now goes off.';
  }

  @override
  String get personaCopyBadge => 'New Persona';

  @override
  String get deletedPersonasTitle => 'Deleted personas';

  @override
  String get deletedPersonasDescription =>
      'Deleted personas still show on their old messages, but nobody can pick them and they don\'t count towards your limit. Restoring one brings the same persona back, with its history.';

  @override
  String get deletedPersonasShow => 'Show deleted personas';

  @override
  String get deletedPersonasLoadFailed =>
      'The deleted personas could not be loaded.';

  @override
  String get deletedPersonasEmpty => 'No deleted personas.';

  @override
  String deletedPersonaDeletedAt(String date) {
    return 'Deleted $date';
  }

  @override
  String deletedPersonaUseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used $count times',
      one: 'Used once',
    );
    return '$_temp0';
  }

  @override
  String get deletedPersonaRestore => 'Restore';

  @override
  String personaRestored(String name) {
    return '$name is back.';
  }

  @override
  String personaRestoredWithout(String items) {
    return 'Came back without $items: another persona has them now.';
  }

  @override
  String get personaRestoreFailed => 'The persona could not be restored.';

  @override
  String deletedPersonaRestoreLabel(String name) {
    return 'Restore $name';
  }

  @override
  String stickerUploadRequirements(String maxSize) {
    return 'Stickers keep their own size, up to 2048 pixels on each side, and must be under $maxSize. Larger static images are shrunk and compressed automatically. Animated stickers and SVGs must already fit the limit.';
  }

  @override
  String get importedUserTag => 'Imported';

  @override
  String get importedUserTooltip =>
      'Placeholder for someone not on Tyne: these messages were imported from Discord.';

  @override
  String importedDmBarrier(String name) {
    return '$name isn\'t on Tyne: this conversation was imported from Discord, and new messages can\'t reach them.';
  }

  @override
  String get guildEmojiSortAndGroup => 'Sort and group';

  @override
  String get guildEmojiSortName => 'Name (A–Z)';

  @override
  String get guildEmojiSortRecent => 'Recently added';

  @override
  String get guildEmojiGroupSplit => 'Non-animated and animated apart';

  @override
  String get guildEmojiGroupTogether => 'All in one list';

  @override
  String guildEmojiAllSection(int count) {
    return 'Emoji ($count)';
  }

  @override
  String get forwardAs => 'Forward as';

  @override
  String forwardAsName(String name) {
    return 'Forward as $name';
  }

  @override
  String get personaGroupNew => 'New Group';

  @override
  String get personaGroupNameLabel => 'Group Name';

  @override
  String get personaGroupCreate => 'Create Group';

  @override
  String get personaGroupRename => 'Rename Group';

  @override
  String get personaGroupDelete => 'Delete Group';

  @override
  String personaGroupDeleteConfirm(String name) {
    return 'Delete the group “$name”? The personas in it are kept.';
  }

  @override
  String get personaGroupNone => 'Not in a Group';

  @override
  String get personaGroups => 'Groups';

  @override
  String get personaGroupAddTo => 'Add to Group';

  @override
  String get personaGroupNewEllipsis => 'New Group…';

  @override
  String get personaGroupSelectMembers => 'Select the personas in it';

  @override
  String get personaGroupsDone => 'Done';

  @override
  String personaGroupOptions(String name) {
    return 'Options for $name';
  }

  @override
  String personaGroupRemoveFrom(String name) {
    return 'Remove from $name';
  }

  @override
  String get personaGroupFailed => 'Couldn’t change the groups. Try again.';

  @override
  String get personaMentionableByLabel => 'Allow mentions by';

  @override
  String get personaMentionableByEveryone => 'Everyone';

  @override
  String get personaMentionableBySelf => 'Only you';

  @override
  String get personaMentionableByNobody => 'Nobody';

  @override
  String get personaMentionableByEveryoneDescription =>
      'Anyone can find this persona when typing @ or searching.';

  @override
  String get personaMentionableBySelfDescription =>
      'Only your account finds it when typing @ or searching.';

  @override
  String get personaMentionableByNobodyDescription =>
      'Left out of @ suggestions and search filters, yours too. It can still speak, and its profile follows Visibility.';

  @override
  String get personaMentionableByFollows =>
      'Follows Visibility until you choose.';

  @override
  String get personaMentionableByFollowVisibility => 'Follow Visibility';

  @override
  String get personaBulkMentions => 'Mentions';

  @override
  String get personaBulkMentionsEveryone => 'Allow mentions by everyone';

  @override
  String get personaBulkMentionsSelf => 'Allow mentions only by you';

  @override
  String get personaBulkMentionsNobody => 'Allow mentions by nobody';

  @override
  String personaBulkNowMentionableByEveryone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed by everyone';
  }

  @override
  String personaBulkNowMentionableBySelf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed only by you';
  }

  @override
  String personaBulkNowMentionableByNobody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now allowed by nobody';
  }

  @override
  String personaBulkNowMentionableByFollowing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '$count persona',
    );
    return 'Mentions of $_temp0 now follow Visibility';
  }

  @override
  String get personaNotMentionable =>
      'Nobody gets this persona in mention suggestions';

  @override
  String get bookmarkRemoveConfirmDescription => 'Remove this bookmark?';

  @override
  String get chatAudioViewCover => 'View cover';

  @override
  String get mediaViewerShowControls => 'Show controls';

  @override
  String get mediaViewerHideControls => 'Hide controls';

  @override
  String get personaBlockButton => 'Block';

  @override
  String get personaUnblockButton => 'Unblock';

  @override
  String get personaBlockConfirmTitle => 'Block persona';

  @override
  String personaBlockConfirmDescription(String personaName, String ownerName) {
    return 'Block $personaName? Their messages will be collapsed, like a blocked user\'s. $ownerName\'s other personas won\'t be affected.';
  }

  @override
  String get personaUnblockConfirmTitle => 'Unblock persona';

  @override
  String personaUnblockConfirmDescription(String personaName) {
    return 'Unblock $personaName?';
  }

  @override
  String get personaBlockFailed => 'Couldn\'t block the persona. Try again.';

  @override
  String get personaUnblockFailed =>
      'Couldn\'t unblock the persona. Try again.';

  @override
  String get advancedSettingSpaceAfterEmojiLabel => 'Add a space after emoji';

  @override
  String get advancedSettingSpaceAfterEmojiDescription =>
      'Turn off to put emoji right next to each other, for pictures made of several emoji.';

  @override
  String get advancedSettingSpaceAfterEmojiKeyword => 'emoji spacing';

  @override
  String get userSettingsNavTyneAppPrivacyPolicy => 'Tyne app privacy policy';

  @override
  String get gatewayOfflineToastTyne =>
      'You\'re offline. Tyne reconnects when you\'re back online.';

  @override
  String get matureContentAppLockedBodyTyne =>
      '18+ content is off on iPhone and iPad. To view communities and channels marked 18+ here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".';

  @override
  String get sensitiveContentAppLockedHintTyne =>
      'To choose \"Show\" here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".';

  @override
  String audioAndVideoExternalProcessorWarningTyne(String processor) {
    return 'Looks like you\'re using $processor. Stacking Tyne\'s processing on top can cause pumping or distortion. Direct input passes your audio through untouched.';
  }

  @override
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne =>
      'Background delivery restricted. Allow Tyne to run in the background so notifications arrive on time';

  @override
  String get observabilityReportingConsentBodyTyne =>
      'Reports include crash logs, errors, performance data, network request timings and the screens and taps that led up to a problem, linked to a random ID for this install. They never include message content, and they go only to Tyne\'s own error tracker. You can turn this off at any time.';

  @override
  String instanceOutdatedForClientTyne(String domain) {
    return 'This instance is out of date for this app. Ask whoever runs $domain to update it.';
  }

  @override
  String instanceRequiresNewerClientTyne(String domain) {
    return '$domain runs a newer server version than this app supports. Update the app, then try again.';
  }

  @override
  String instanceInsecureConnectionTyne(String domain) {
    return '$domain doesn\'t use a secure connection (https). Tyne connects over http only to instances on your local network.';
  }

  @override
  String get assistantNeedsLoginTyne => 'Open Tyne and sign in first.';

  @override
  String get assistantNotFoundTyne => 'Tyne could not find that.';

  @override
  String get assistantFailedTyne => 'Tyne could not complete that.';

  @override
  String get assistantOkOpenedTyne => 'Opening Tyne.';

  @override
  String get appLockSettingDescriptionTyne =>
      'Tyne asks for your PIN after it has been in the background for the time you choose. App lock applies to every account on this device.';

  @override
  String get appLockTurnOffConfirmBodyTyne =>
      'Tyne will open without asking for your PIN.';

  @override
  String get appLockUnlockTitleTyne => 'Unlock Tyne';

  @override
  String get appLockBiometricReasonTyne => 'Unlock Tyne';

  @override
  String get appLockRowDescriptionTyne => 'Require a PIN to open Tyne';

  @override
  String get appLockRowDescriptionEnabledImmediatelyTyne =>
      'On. Locks as soon as you leave Tyne.';

  @override
  String appLockRowDescriptionWithBiometricTyne(String method) {
    return 'Require a PIN or $method to open Tyne';
  }

  @override
  String get stageJoinClientUnsupportedTyne =>
      'This stage can\'t be joined from this connection yet. Restart Tyne and try again.';

  @override
  String messageA11yAccount(String name) {
    return 'Account: $name';
  }

  @override
  String get personaRemoveTagPair => 'Remove tag pair';

  @override
  String get favoriteItemsKeepCopiesTextPhoneTyne =>
      'Tyne saves every favorite as a file on this phone and updates the copies when you add or remove favorites. If the original file of a favorite is no longer available, you can restore it from this copy.';

  @override
  String get favoriteItemsKeepCopiesTextTyne =>
      'Tyne saves every favorite as a file in a folder you choose and updates the folder when you add or remove favorites. If the original file of a favorite is no longer available, you can restore it from this copy.';

  @override
  String get favoriteItemsImportNewerTyne =>
      'This archive was made by a newer version of Tyne. Update the app and try again.';

  @override
  String get favoriteItemsImportUnreadableTyne =>
      'That file can\'t be read. Choose a Tyne favorites archive (.zip) or a list of links (.txt).';

  @override
  String get favoriteItemsCopiesSaveFailedPhoneTyne =>
      'Tyne couldn\'t save copies on this phone. Try again.';

  @override
  String get favoriteItemsCopiesMissingFolderTyne =>
      'Tyne can\'t find the folder. Reconnect the drive or choose another folder.';

  @override
  String get favoriteItemsCopiesNoPermissionTyne =>
      'Tyne isn\'t allowed to write to this folder. Choose another folder or change its permissions.';

  @override
  String get backupCodesGenerateNew => 'Generate new codes';

  @override
  String get backupCodesGenerateNewDescription =>
      'Get a new set of backup codes for account recovery. Your old codes stop working.';

  @override
  String get backupCodesRegenerateTitle => 'Regenerate backup codes';

  @override
  String get backupCodesRegenerateDescription =>
      'This will invalidate your existing backup codes and generate new ones.';

  @override
  String get discardChangesTitle => 'Discard unsaved changes?';

  @override
  String get discardChangesDescription =>
      'Your changes haven\'t been saved. Once discarded, they can\'t be brought back.';

  @override
  String get discardChangesKeepEditing => 'Keep editing';

  @override
  String get discardChangesConfirm => 'Discard changes';

  @override
  String personaDraftRestored(String time) {
    return 'Restored unsaved changes ($time).';
  }

  @override
  String personaDraftRestoredWithoutPictures(String time) {
    return 'Restored unsaved changes ($time), without the new pictures.';
  }

  @override
  String get accountsSettingDescriptionTyne =>
      'Keep several accounts signed in at once, on Tyne and on other instances, with an account bar, an account switcher and one inbox for all of them.';

  @override
  String get voiceErrorGatewayReconnectingTyne =>
      'Tyne is reconnecting. Wait until you\'re back online, then try again.';

  @override
  String get voiceDetailsReconnectingHintTyne =>
      'The connection dropped for a moment. Tyne is getting you back in.';

  @override
  String get voicePanelReasonNoReplyTyne =>
      'Tyne didn\'t reply to the join in time.';

  @override
  String get voicePanelReasonTransportTyne =>
      'Tyne couldn\'t reach the voice server.';

  @override
  String get voiceDetailsAdviceRefusedTyne =>
      'The channel may be full, or it may need a newer version of Tyne.';

  @override
  String fileNotSentBusy(String filename) {
    return 'Tyne is busy and couldn\'t get $filename ready. Try again in a moment.';
  }

  @override
  String fileNotSentPicture(String filename) {
    return '$filename couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try saving a new copy as PNG or JPEG.';
  }

  @override
  String fileNotSentRecording(String filename) {
    return '$filename couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try converting it to another format.';
  }

  @override
  String get advancedSettingKeepSmallImagesLabel =>
      'Keep unused emoji and avatars for';

  @override
  String get advancedSettingKeepSmallImagesDescription =>
      'Includes community icons.';

  @override
  String get advancedSettingKeepSmallImagesYear => '1 year';

  @override
  String get voiceMinimizeOwnPicture => 'Minimize my own picture';

  @override
  String get voiceShowOwnPicture => 'Show my own picture';
}
