import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'fork_localizations_ar.dart';
import 'fork_localizations_art.dart';
import 'fork_localizations_be.dart';
import 'fork_localizations_bg.dart';
import 'fork_localizations_bn.dart';
import 'fork_localizations_ca.dart';
import 'fork_localizations_cs.dart';
import 'fork_localizations_da.dart';
import 'fork_localizations_de.dart';
import 'fork_localizations_el.dart';
import 'fork_localizations_en.dart';
import 'fork_localizations_es.dart';
import 'fork_localizations_fi.dart';
import 'fork_localizations_fil.dart';
import 'fork_localizations_fr.dart';
import 'fork_localizations_he.dart';
import 'fork_localizations_hi.dart';
import 'fork_localizations_hr.dart';
import 'fork_localizations_hu.dart';
import 'fork_localizations_id.dart';
import 'fork_localizations_it.dart';
import 'fork_localizations_ja.dart';
import 'fork_localizations_ko.dart';
import 'fork_localizations_lt.dart';
import 'fork_localizations_lv.dart';
import 'fork_localizations_nb.dart';
import 'fork_localizations_nl.dart';
import 'fork_localizations_pl.dart';
import 'fork_localizations_pt.dart';
import 'fork_localizations_ro.dart';
import 'fork_localizations_ru.dart';
import 'fork_localizations_sk.dart';
import 'fork_localizations_sl.dart';
import 'fork_localizations_sq.dart';
import 'fork_localizations_sv.dart';
import 'fork_localizations_th.dart';
import 'fork_localizations_tr.dart';
import 'fork_localizations_uk.dart';
import 'fork_localizations_vi.dart';
import 'fork_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ForkLocalizations
/// returned by `ForkLocalizations.of(context)`.
///
/// Applications need to include `ForkLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/fork_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ForkLocalizations.localizationsDelegates,
///   supportedLocales: ForkLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the ForkLocalizations.supportedLocales
/// property.
abstract class ForkLocalizations {
  ForkLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ForkLocalizations of(BuildContext context) {
    return Localizations.of<ForkLocalizations>(context, ForkLocalizations)!;
  }

  static const LocalizationsDelegate<ForkLocalizations> delegate =
      _ForkLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('art'),
    Locale('be'),
    Locale('bg'),
    Locale('bn'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('en', 'GB'),
    Locale('en', 'US'),
    Locale('es'),
    Locale('es', '419'),
    Locale('fi'),
    Locale('fil'),
    Locale('fr'),
    Locale('he'),
    Locale('hi'),
    Locale('hr'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('lt'),
    Locale('lv'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sl'),
    Locale('sq'),
    Locale('sv'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Action label for changing the persona of a message.
  ///
  /// In en, this message translates to:
  /// **'Change Persona'**
  String get chatMessageChangePersona;

  /// Label for the voice recording action on the attachment panel.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get chatAttachmentPanelVoice;

  /// No description provided for @advancedSettingQuickSwitcherButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Switcher button'**
  String get advancedSettingQuickSwitcherButtonLabel;

  /// No description provided for @advancedSettingQuickSwitcherButtonDescription.
  ///
  /// In en, this message translates to:
  /// **'Replace the voice message button in the message input with a Quick Switcher button for fast navigation'**
  String get advancedSettingQuickSwitcherButtonDescription;

  /// Button and navigation item to check for application updates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get userSettingsCheckForUpdates;

  /// Toast message indicating that the app is checking for updates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get userSettingsCheckingForUpdates;

  /// Toast message indicating that the app is already on the latest version.
  ///
  /// In en, this message translates to:
  /// **'Tyne is up to date'**
  String get userSettingsAppUpToDate;

  /// Title of the modal sheet notifying the user that a new version of the app is available.
  ///
  /// In en, this message translates to:
  /// **'Update Available'**
  String get userSettingsUpdateAvailableTitle;

  /// Button action to download and install the new update.
  ///
  /// In en, this message translates to:
  /// **'Download & Install'**
  String get userSettingsUpdateDownloadAction;

  /// Button action to launch package installer for a downloaded update.
  ///
  /// In en, this message translates to:
  /// **'Install Update'**
  String get userSettingsUpdateInstallAction;

  /// Progress message while downloading an in-app update.
  ///
  /// In en, this message translates to:
  /// **'Downloading update ({percent}%)…'**
  String userSettingsDownloadingUpdate(int percent);

  /// Toast or error message shown when checking for or downloading an update fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to check or download update.'**
  String get userSettingsUpdateFailed;

  /// Title of the persona selection modal sheet.
  ///
  /// In en, this message translates to:
  /// **'Select Persona'**
  String get personaSelectTitle;

  /// Header for persona settings row in the persona picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Persona Settings'**
  String get personaSettingsHeader;

  /// Action button to open settings to manage personas.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get personaManageAction;

  /// Placeholder in the persona picker search input.
  ///
  /// In en, this message translates to:
  /// **'Search personas, tags, pronouns...'**
  String get personaSearchPlaceholder;

  /// Label for Manual mode in persona active mode selector.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get personaModeManual;

  /// Label for Last Used mode in persona active mode selector.
  ///
  /// In en, this message translates to:
  /// **'Last Used'**
  String get personaModeLast;

  /// Helper text explaining Manual persona mode.
  ///
  /// In en, this message translates to:
  /// **'Always sends as selected persona until changed.'**
  String get personaModeManualDescription;

  /// Helper text explaining Last Used persona mode.
  ///
  /// In en, this message translates to:
  /// **'Auto-switches to the persona used in your last message.'**
  String get personaModeLastDescription;

  /// Section header for recently used personas.
  ///
  /// In en, this message translates to:
  /// **'RECENT PERSONAS'**
  String get personaRecentHeader;

  /// Section header for all user personas with count.
  ///
  /// In en, this message translates to:
  /// **'ALL PERSONAS ({count})'**
  String personaAllHeader(int count);

  /// Section header for search results with count.
  ///
  /// In en, this message translates to:
  /// **'SEARCH RESULTS ({count})'**
  String personaSearchResultsHeader(int count);

  /// Label for the user's default/root account in persona picker.
  ///
  /// In en, this message translates to:
  /// **'Root Account (Default)'**
  String get personaRootAccountLabel;

  /// Empty state text when user has no personas.
  ///
  /// In en, this message translates to:
  /// **'No personas configured yet. Create one via Manage Personas.'**
  String get personaEmptyState;

  /// Empty state text when search yields no personas.
  ///
  /// In en, this message translates to:
  /// **'No matching personas found.'**
  String get personaEmptySearch;

  /// Title of the edit persona sheet.
  ///
  /// In en, this message translates to:
  /// **'Edit Persona'**
  String get personaEditTitle;

  /// Title of the create persona sheet.
  ///
  /// In en, this message translates to:
  /// **'Create Persona'**
  String get personaCreateTitle;

  /// Form label for persona display name field.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get personaDisplayNameLabel;

  /// Form label for persona pronouns field.
  ///
  /// In en, this message translates to:
  /// **'Pronouns'**
  String get personaPronounsLabel;

  /// Hint text for persona pronouns input.
  ///
  /// In en, this message translates to:
  /// **'e.g. they/them'**
  String get personaPronounsHint;

  /// Heading of the persona aliases in the persona editor: other names, never shown, that find the persona when searching or mentioning (tyne-chat/tyne#707).
  ///
  /// In en, this message translates to:
  /// **'Aliases'**
  String get personaAliasesLabel;

  /// Spoken name of one alias field in the persona editor: another name, never shown, that finds the persona when searching or mentioning.
  ///
  /// In en, this message translates to:
  /// **'Alias'**
  String get personaAliasLabel;

  /// Helper text under the persona aliases heading.
  ///
  /// In en, this message translates to:
  /// **'Other names for finding this persona'**
  String get personaAliasesHelp;

  /// Button that adds an alias row to a persona, with how many it has out of the maximum.
  ///
  /// In en, this message translates to:
  /// **'Add alias ({count}/{max})'**
  String personaAddAlias(int count, int max);

  /// Accessible name of the button that removes one alias of a persona.
  ///
  /// In en, this message translates to:
  /// **'Remove alias'**
  String get personaRemoveAlias;

  /// Hint text for persona biography input.
  ///
  /// In en, this message translates to:
  /// **'Tell others about this persona...'**
  String get personaBioHint;

  /// Toast message displayed when persona is successfully updated.
  ///
  /// In en, this message translates to:
  /// **'Persona updated'**
  String get personaUpdatedToast;

  /// Toast message displayed when persona update fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to update persona: {error}'**
  String personaUpdateFailedToast(String error);

  /// Title for the personas settings section.
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get personaSectionTitle;

  /// Hint text for persona display name input.
  ///
  /// In en, this message translates to:
  /// **'Persona name'**
  String get personaDisplayNameHint;

  /// Tooltip when composer will send as persona matched by tag.
  ///
  /// In en, this message translates to:
  /// **'Sending as {name} (Matched by tag)'**
  String personaSendingAsTag(String name);

  /// Tooltip when composer will send as latched persona.
  ///
  /// In en, this message translates to:
  /// **'Sending as {name} (Latched)'**
  String personaSendingAsLatched(String name);

  /// Row in the new thread sheet saying who the thread and its first message are sent as. name is a persona's name, or @username for the account.
  ///
  /// In en, this message translates to:
  /// **'Sending as {name}'**
  String personaSendingAs(String name);

  /// Row in the new forum post sheet saying who the post is made as. name is a persona's name, or @username for the account.
  ///
  /// In en, this message translates to:
  /// **'Posting as {name}'**
  String personaPostingAs(String name);

  /// Tooltip when composer will send as root user account.
  ///
  /// In en, this message translates to:
  /// **'Sending as @{username}'**
  String personaSendingAsRoot(String username);

  /// Toast when a message is not sent because the account's personas have not loaded yet, so it could go out under the account (tyne-chat/tyne#30). The text stays in the composer.
  ///
  /// In en, this message translates to:
  /// **'Not sent: your personas haven\'t loaded yet.'**
  String get personaSendHeldNotLoaded;

  /// The same toast when it offers to send the held message as the account itself, named by its username; the action below does that.
  ///
  /// In en, this message translates to:
  /// **'Not sent: your personas haven\'t loaded yet. Send it as @{username} instead?'**
  String personaSendHeldAskAccount(String username);

  /// Action on that toast: send the held message once as the account, as the message asks.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get personaSendAsAccountAction;

  /// Header for root account section in persona profile card.
  ///
  /// In en, this message translates to:
  /// **'Main account'**
  String get personaMainAccount;

  /// Button to edit persona in persona profile card.
  ///
  /// In en, this message translates to:
  /// **'Edit persona'**
  String get personaEditPersona;

  /// Navigation item label for Personas in user settings.
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get userSettingsNavPersonas;

  /// Description at the top of the persona settings section.
  ///
  /// In en, this message translates to:
  /// **'Configure your active persona mode, custom display tag, and manage individual personas.'**
  String get personaSettingsDescription;

  /// Header for display tag section in persona settings.
  ///
  /// In en, this message translates to:
  /// **'Display Tag'**
  String get personaDisplayTagSection;

  /// Description explaining what the display tag does.
  ///
  /// In en, this message translates to:
  /// **'Display tag will appear next to all persona names in messages. If no display tag is set, your account profile picture will be shown.'**
  String get personaDisplayTagDescription;

  /// Label for the display tag text input.
  ///
  /// In en, this message translates to:
  /// **'Display Tag Text'**
  String get personaDisplayTagLabel;

  /// Placeholder for the display tag text input.
  ///
  /// In en, this message translates to:
  /// **'e.g. SYS'**
  String get personaDisplayTagHint;

  /// Label for display tag icon upload in persona settings.
  ///
  /// In en, this message translates to:
  /// **'Display Tag Icon'**
  String get personaDisplayTagIconLabel;

  /// Button to upload an icon for the display tag.
  ///
  /// In en, this message translates to:
  /// **'Upload Icon'**
  String get personaUploadTagIcon;

  /// Button to change the display tag icon.
  ///
  /// In en, this message translates to:
  /// **'Change Icon'**
  String get personaChangeTagIcon;

  /// Button to remove the display tag icon.
  ///
  /// In en, this message translates to:
  /// **'Remove Icon'**
  String get personaRemoveTagIcon;

  /// Title of the live chat message preview card in persona settings.
  ///
  /// In en, this message translates to:
  /// **'Chat Preview'**
  String get personaChatPreviewTitle;

  /// Sample message body shown in the chat preview.
  ///
  /// In en, this message translates to:
  /// **'Hello! This is a preview of how messages look with your display tag and active persona.'**
  String get personaChatPreviewSampleMessage;

  /// Title of the configured personas list in settings.
  ///
  /// In en, this message translates to:
  /// **'Configured Personas'**
  String get personaListTitle;

  /// Button to create a new persona in settings.
  ///
  /// In en, this message translates to:
  /// **'Add Persona'**
  String get personaAddButton;

  /// Badge indicating this persona is currently active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get personaActiveBadge;

  /// Button to make this persona the active one.
  ///
  /// In en, this message translates to:
  /// **'Set Active'**
  String get personaMakeActive;

  /// Title of confirmation dialog when deleting a persona.
  ///
  /// In en, this message translates to:
  /// **'Delete Persona'**
  String get personaDeleteTitle;

  /// Confirmation message when deleting a persona.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? You can restore deleted personas later in Settings › Personas, under Deleted personas.'**
  String personaDeleteMessage(String name);

  /// Confirmation button to delete a persona.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get personaDeleteConfirm;

  /// Toast shown after deleting a persona.
  ///
  /// In en, this message translates to:
  /// **'Persona deleted'**
  String get personaDeletedToast;

  /// Toast shown after successfully creating a new persona.
  ///
  /// In en, this message translates to:
  /// **'Persona created'**
  String get personaCreatedToast;

  /// Toast shown when persona creation fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to create persona: {error}'**
  String personaCreateFailedToast(String error);

  /// Button to change persona avatar.
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get personaChangeAvatar;

  /// Button to remove persona avatar.
  ///
  /// In en, this message translates to:
  /// **'Remove Avatar'**
  String get personaRemoveAvatar;

  /// Button to upload persona avatar.
  ///
  /// In en, this message translates to:
  /// **'Upload Avatar'**
  String get personaUploadAvatar;

  /// Label for persona tags section in persona form.
  ///
  /// In en, this message translates to:
  /// **'Persona Tags'**
  String get personaTagsLabel;

  /// Switch in the persona form. When on, typing one of the persona's tags does not switch to this persona.
  ///
  /// In en, this message translates to:
  /// **'Don\'t match this persona\'s tags'**
  String get personaAutoTagDisabledLabel;

  /// Explanation under the persona form's switch for not matching a persona's tags.
  ///
  /// In en, this message translates to:
  /// **'Typing one of these tags won\'t switch to this persona. The tag is sent as written.'**
  String get personaAutoTagDisabledDescription;

  /// Label for tag prefix input.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get personaTagPrefixLabel;

  /// Label for tag suffix input.
  ///
  /// In en, this message translates to:
  /// **'Suffix'**
  String get personaTagSuffixLabel;

  /// Label for persona visibility selector.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get personaVisibilityLabel;

  /// Label for unlisted visibility option.
  ///
  /// In en, this message translates to:
  /// **'Unlisted'**
  String get personaVisibilityUnlisted;

  /// Label for public visibility option.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get personaVisibilityPublic;

  /// Label for private visibility option.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get personaVisibilityPrivate;

  /// Validation toast error when saving a persona with an empty display name.
  ///
  /// In en, this message translates to:
  /// **'Please enter a persona display name'**
  String get personaNameRequired;

  /// Validation toast error when persona display name exceeds 100 characters.
  ///
  /// In en, this message translates to:
  /// **'Persona display name must be 100 characters or less'**
  String get personaNameTooLong;

  /// Validation toast error when persona tag prefix exceeds 32 characters.
  ///
  /// In en, this message translates to:
  /// **'Persona tag prefix must be 32 characters or less'**
  String get personaTagPrefixTooLong;

  /// Validation toast error when persona tag suffix exceeds 32 characters.
  ///
  /// In en, this message translates to:
  /// **'Persona tag suffix must be 32 characters or less'**
  String get personaTagSuffixTooLong;

  /// Validation toast error when a persona prefix/suffix matches an existing persona's tag.
  ///
  /// In en, this message translates to:
  /// **'The tag \'{tag}\' is already in use by \'{name}\'.'**
  String personaTagCollisionError(String tag, String name);

  /// Menu action to insert a timestamp markdown pill into composer.
  ///
  /// In en, this message translates to:
  /// **'Insert timestamp'**
  String get chatInsertTimestamp;

  /// Menu item to open the voice message recorder.
  ///
  /// In en, this message translates to:
  /// **'Send voice message'**
  String get chatAttachmentSendVoiceMessage;

  /// Title of the timestamp picker modal/sheet.
  ///
  /// In en, this message translates to:
  /// **'Insert Timestamp'**
  String get timestampPickerTitle;

  /// Action button to insert timestamp.
  ///
  /// In en, this message translates to:
  /// **'Insert'**
  String get timestampPickerInsert;

  /// Toast message when timestamp pill text is copied to clipboard.
  ///
  /// In en, this message translates to:
  /// **'Timestamp copied'**
  String get timestampCopied;

  /// Short label for time button in the attachment panel source bar.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timestampPickerTimeLabel;

  /// Label for date section in timestamp picker.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get timestampPickerDateLabel;

  /// Label for time section in timestamp picker.
  ///
  /// In en, this message translates to:
  /// **'TIME'**
  String get timestampPickerTimeSectionLabel;

  /// Label for timezone section in timestamp picker.
  ///
  /// In en, this message translates to:
  /// **'TIME ZONE'**
  String get timestampPickerTimezoneLabel;

  /// Label for format preview section in timestamp picker.
  ///
  /// In en, this message translates to:
  /// **'FORMAT PREVIEW'**
  String get timestampPickerFormatPreviewLabel;

  /// Placeholder for natural language timestamp input.
  ///
  /// In en, this message translates to:
  /// **'e.g. tomorrow at 3pm, in 2 hours, now'**
  String get timestampPickerNlpPlaceholder;

  /// Placeholder for timezone search input.
  ///
  /// In en, this message translates to:
  /// **'Search time zones...'**
  String get timestampPickerSearchTimezones;

  /// Label for timezone setting in user profile settings.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get userProfileTimezoneSettingLabel;

  /// Description for timezone setting in user profile settings.
  ///
  /// In en, this message translates to:
  /// **'Used to show your local time on your profile.'**
  String get userProfileTimezoneSettingDescription;

  /// Option to clear timezone in user profile settings.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get userProfileTimezoneNone;

  /// Menu action and sheet title to react as a persona.
  ///
  /// In en, this message translates to:
  /// **'React as...'**
  String get chatReactAs;

  /// Action to copy an emoji character or markdown code to clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy emoji'**
  String get emojiCopy;

  /// Action to copy a custom emoji image URL to clipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get emojiCopyLink;

  /// Action in the emoji info sheet that keeps the emoji at the front of the frequently used emojis and quick reactions, whoever the account writes as. Not upstream's 'Pin to emoji picker' (tyne-chat/tyne#1317).
  ///
  /// In en, this message translates to:
  /// **'Mark as frequently used'**
  String get emojiMarkFrequentlyUsed;

  /// Undoes 'Mark as frequently used'. The emoji can still show among the frequently used ones because of how often it is used.
  ///
  /// In en, this message translates to:
  /// **'Unmark as frequently used'**
  String get emojiUnmarkFrequentlyUsed;

  /// Action in the emoji info sheet that keeps the emoji at the front of the frequently used emojis only for the persona the account is writing as.
  ///
  /// In en, this message translates to:
  /// **'Mark as frequently used by this persona'**
  String get emojiMarkFrequentlyUsedByPersona;

  /// Undoes 'Mark as frequently used by this persona'.
  ///
  /// In en, this message translates to:
  /// **'Unmark as frequently used by this persona'**
  String get emojiUnmarkFrequentlyUsedByPersona;

  /// Section header for signature emojis on persona.
  ///
  /// In en, this message translates to:
  /// **'Signature Emojis'**
  String get personaSignatureEmojisLabel;

  /// Explanation text for persona signature emojis.
  ///
  /// In en, this message translates to:
  /// **'Reacting with a signature emoji will always react as this persona, regardless of active persona.'**
  String get personaSignatureEmojisDescription;

  /// Button to add a signature emoji to persona.
  ///
  /// In en, this message translates to:
  /// **'Add Emoji'**
  String get personaAddSignatureEmoji;

  /// Toast when attempting to add duplicate signature emoji to same persona.
  ///
  /// In en, this message translates to:
  /// **'This emoji is already added as a signature emoji'**
  String get personaSignatureEmojiAlreadyAdded;

  /// Toast when attempting to add signature emoji already assigned to another persona.
  ///
  /// In en, this message translates to:
  /// **'Signature emoji already in use by persona \"{name}\"'**
  String personaSignatureEmojiAlreadyUsedByOther(String name);

  /// Aria label for removing signature emoji from persona.
  ///
  /// In en, this message translates to:
  /// **'Remove signature emoji'**
  String get personaRemoveSignatureEmoji;

  /// Accessible label for the row of toggleable signal icons above the message box.
  ///
  /// In en, this message translates to:
  /// **'Signal bar'**
  String get signalBarLabel;

  /// Tooltip for the arrow button that expands the collapsed signal bar above the message box.
  ///
  /// In en, this message translates to:
  /// **'Show signal bar'**
  String get signalBarShow;

  /// Tooltip for the arrow button that collapses the signal bar above the message box.
  ///
  /// In en, this message translates to:
  /// **'Hide signal bar'**
  String get signalBarHide;

  /// Label of a lit signal icon. label is the signal name such as Reading; names is a comma-separated list of the people who turned it on.
  ///
  /// In en, this message translates to:
  /// **'{label}: {names}'**
  String signalBarSignalWithNames(String label, String names);

  /// Shown in the signal details sheet when no one has the signal on.
  ///
  /// In en, this message translates to:
  /// **'Nobody has this signal on'**
  String get signalBarNobody;

  /// Destructive action in the signal details sheet, for moderators, that turns the signal off for everyone.
  ///
  /// In en, this message translates to:
  /// **'Reset signal for everyone'**
  String get signalBarReset;

  /// Action in the signal details sheet, for moderators, that turns one person's signal off. name is the persona or account name the signal is shown as.
  ///
  /// In en, this message translates to:
  /// **'Turn off {name}'**
  String signalBarTurnOff(String name);

  /// Item in the menu of a direct message or group DM (long press in the list, or More in its details) that shows the signal bar above the message box there, for everyone in it. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Turn on signal bar'**
  String get signalBarDmTurnOn;

  /// Item in the menu of a direct message or group DM (long press in the list, or More in its details) that hides the signal bar there for everyone in it and clears its signals. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Turn off signal bar'**
  String get signalBarDmTurnOff;

  /// Helper text under the instance URL field on the login screen. domain is the host of this build's default instance.
  ///
  /// In en, this message translates to:
  /// **'Use {domain} for the default instance, or the exact URL of another instance.'**
  String instanceUrlHelperDefault(String domain);

  /// Button on the instance selector that switches back to this build's default instance.
  ///
  /// In en, this message translates to:
  /// **'Reset to default instance'**
  String get instanceResetToDefault;

  /// Title of the setting that chooses whether the selected persona applies in every channel or is remembered per channel.
  ///
  /// In en, this message translates to:
  /// **'Persona applies to'**
  String get personaScopeTitle;

  /// Option of the persona scope setting: one persona for every channel.
  ///
  /// In en, this message translates to:
  /// **'Everywhere'**
  String get personaScopeGlobal;

  /// Helper text for the Everywhere option of the persona scope setting.
  ///
  /// In en, this message translates to:
  /// **'One persona for all channels.'**
  String get personaScopeGlobalDescription;

  /// Option of the persona scope setting: each channel remembers its own persona.
  ///
  /// In en, this message translates to:
  /// **'In each channel'**
  String get personaScopeChannel;

  /// Helper text for the In each channel option of the persona scope setting.
  ///
  /// In en, this message translates to:
  /// **'Each channel keeps its own persona. New channels start as your account.'**
  String get personaScopeChannelDescription;

  /// What the small # on the corner of the persona button in the message box means, shown on a long press while each channel keeps its own persona.
  ///
  /// In en, this message translates to:
  /// **'Active persona for this channel'**
  String get personaActiveForChannel;

  /// Note in the persona picker when personas are remembered per channel: the persona picked is used in the current channel only.
  ///
  /// In en, this message translates to:
  /// **'Only for this channel'**
  String get personaPickerChannelOnly;

  /// Shown on a persona's profile card in place of its bio and banner when the owner has made the persona private.
  ///
  /// In en, this message translates to:
  /// **'This persona’s profile is private.'**
  String get personaProfilePrivate;

  /// Error shown when a picked avatar, banner or icon is larger than the instance's image upload limit.
  ///
  /// In en, this message translates to:
  /// **'Image file is too large. Please choose a file smaller than {maxSize}.'**
  String imageFileTooLargeMaxSize(String maxSize);

  /// Placeholder of the GIF picker search box when GIFs come from KLIPY. KLIPY's attribution guidelines require the brand name in capitals.
  ///
  /// In en, this message translates to:
  /// **'Search KLIPY'**
  String get gifPickerSearchKlipyBrand;

  /// Shown in the in-app updater when downloading the new version fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to download update'**
  String get appUpdateDownloadFailed;

  /// Shown in the in-app updater when the downloaded update cannot be handed to the system installer, for example because the file failed its checks.
  ///
  /// In en, this message translates to:
  /// **'Failed to install update'**
  String get appUpdateInstallFailed;

  /// Error when changing which persona a sent message is from fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to change message persona'**
  String get personaChangeMessageFailed;

  /// Toast after the backslash command clears the active persona.
  ///
  /// In en, this message translates to:
  /// **'Active persona cleared'**
  String get personaActiveCleared;

  /// Accessible name of the KLIPY attribution mark in the GIF picker. KLIPY is a brand name, in capitals.
  ///
  /// In en, this message translates to:
  /// **'Powered by KLIPY'**
  String get klipyPoweredBy;

  /// Toast when saving a persona that lists the same tag pair twice; {pattern} shows the pair, such as a:text.
  ///
  /// In en, this message translates to:
  /// **'Duplicate tag pair \'{pattern}\' on this persona'**
  String personaTagPairDuplicate(String pattern);

  /// Button that adds a tag pair to a persona, with how many it has out of the maximum of five.
  ///
  /// In en, this message translates to:
  /// **'Add Tag Pair ({count}/5)'**
  String personaAddTagPair(int count);

  /// Stands for the message text between a tag pair's prefix and suffix inputs, as in a:text.
  ///
  /// In en, this message translates to:
  /// **'text'**
  String get personaTagExampleText;

  /// Name in the display tag preview when neither a persona nor the account has a name to show.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get personaPreviewNameFallback;

  /// Subtitle of the sheet that asks, after the app closed unexpectedly, whether to send crash reports. Replaces upstream's observabilityReportingConsentSubtitle, which names Fluxer.
  ///
  /// In en, this message translates to:
  /// **'Tyne closed unexpectedly. Sharing anonymous crash and error data helps us fix issues faster.'**
  String get crashReportingConsentSubtitle;

  /// Description of the crash and performance reporting section in Advanced settings. Replaces upstream's advancedCrashReportingSectionDescription, which names Fluxer.
  ///
  /// In en, this message translates to:
  /// **'Help fix bugs in Tyne by sharing crash and performance data. This is off by default.'**
  String get crashReportingSectionDescription;

  /// Description of the crash and performance reporting switch: where reports go and what they leave out. Replaces upstream's advancedCrashReportingDescription, which names Fluxer's error tracker.
  ///
  /// In en, this message translates to:
  /// **'Reports go to Tyne\'s own error tracker, even when you\'re signed in to another instance. They don\'t include instance names, IDs or message content.'**
  String get crashReportingDescription;

  /// Link to the instance's status page when that page is a Signal group chat; other status pages use upstream's splashStatusPageLink ("Status page").
  ///
  /// In en, this message translates to:
  /// **'Join our Signal chat for updates'**
  String get instanceStatusSignalLink;

  /// Text under upstream's instanceUnavailableTitle ("Can't reach {domain}") on the reconnecting and splash screens while the instance cannot be reached. Replaces upstream's instanceUnavailableBody, which names Fluxer and points to other instances (tyne-chat/tyne#1005).
  ///
  /// In en, this message translates to:
  /// **'Attempting to reconnect…'**
  String get instanceOutageBody;

  /// Text under upstream's instanceMaintenanceTitle on the reconnecting screen while the instance is under maintenance. Replaces upstream's instanceMaintenanceBody, which names Fluxer (tyne-chat/tyne#1005).
  ///
  /// In en, this message translates to:
  /// **'{domain} is undergoing maintenance. Tyne reconnects on its own once it\'s back.'**
  String instanceMaintenanceReconnectBody(String domain);

  /// Shown in the channel when a community command fails. {name} is the command, {detail} the reason. Keep the same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t run /{name}: {detail}'**
  String guildCommandFailed(String name, String detail);

  /// Why a community command could not run, shown after "Couldn't run /name:".
  ///
  /// In en, this message translates to:
  /// **'Its script has a problem.'**
  String get guildCommandBroken;

  /// Shown in the channel when a community command is sent with a line break in its input. {name} is the command.
  ///
  /// In en, this message translates to:
  /// **'What you type after /{name} has to fit on one line.'**
  String guildCommandOneLine(String name);

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Create commands'**
  String get permissionCreateCommands;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Manage commands'**
  String get permissionManageCommands;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Use external commands'**
  String get permissionUseExternalCommands;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Create commands for this community, and edit or delete your own.'**
  String get permissionCreateCommandsDescription;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete anyone\'s commands in this community.'**
  String get permissionManageCommandsDescription;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Use commands from other communities.'**
  String get permissionUseExternalCommandsDescription;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Use commands from other communities in this channel.'**
  String get permissionUseExternalCommandsChannelDescription;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Message Tools'**
  String get guildSettingsCategoryMessageTools;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Commands'**
  String get guildSettingsCommands;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the commands.'**
  String get guildCommandsLoadFailed;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Messages members can post by typing /name.'**
  String get guildCommandsSubtitle;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Command slots'**
  String get guildCommandsSlots;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'New command'**
  String get guildCommandsNew;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Search commands'**
  String get guildCommandsSearch;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'No commands'**
  String get guildCommandsEmptyTitle;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'This community doesn\'t have any commands yet.'**
  String get guildCommandsEmptyBody;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Commands saved'**
  String get guildCommandsSaved;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save /{name}: {detail}'**
  String guildCommandSaveFailed(String name, String detail);

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Edit /{name}'**
  String guildCommandEdit(String name);

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Delete /{name}?'**
  String guildCommandDeleteTitle(String name);

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. Messages made with it still show which command made them.'**
  String get guildCommandDeleteBody;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get guildCommandDelete;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Delete command'**
  String get guildCommandDeleteCommand;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get guildCommandSectionCommand;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get guildCommandName;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Use lowercase letters, numbers, - and _, up to 32 characters.'**
  String get guildCommandNameInvalid;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Another command or a built-in command already has this name.'**
  String get guildCommandNameTaken;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get guildCommandDescription;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get guildCommandSectionInput;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get guildCommandInputNone;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get guildCommandInputOptional;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get guildCommandInputRequired;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get guildCommandHint;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get guildCommandMessage;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Insert:'**
  String get guildCommandInsert;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Person running it'**
  String get guildCommandInsertPerson;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'What they type'**
  String get guildCommandInsertInput;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get guildCommandPreview;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Sample input'**
  String get guildCommandSampleInput;

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Made with /{name}'**
  String guildCommandMadeWith(String name);

  /// Community commands on the phone. Same wording as the web app's string.
  ///
  /// In en, this message translates to:
  /// **'Clear the message box to use /{name}'**
  String guildCommandClearBox(String name);

  /// Shown on the phone when a community command's message is left empty, so it cannot be saved.
  ///
  /// In en, this message translates to:
  /// **'This would post nothing, so the command would fail.'**
  String get guildCommandEmptyMessage;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Use the script editor'**
  String get guildCommandUseScriptEditor;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Use the basic editor'**
  String get guildCommandUseBasicEditor;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get guildCommandScript;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Run again'**
  String get guildCommandRunAgain;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'There\'s no tag called {name}.'**
  String guildCommandIssueUnknownTag(String name);

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'There\'s no filter called {name}.'**
  String guildCommandIssueUnknownFilter(String name);

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'{name} is never closed.'**
  String guildCommandIssueNotClosed(String name);

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'The script is too long.'**
  String get guildCommandIssueTooLong;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'The script builds too much text.'**
  String get guildCommandIssueTooLarge;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'The script took too long to run.'**
  String get guildCommandIssueTooSlow;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'This part can\'t be read.'**
  String get guildCommandIssueInvalid;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'This part stopped with an error.'**
  String get guildCommandIssueFailed;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Line {line}, column {column}: {problem}'**
  String guildCommandIssueAt(String line, String column, String problem);

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Script reference'**
  String get guildCommandReferenceTitle;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'The person running it, as a mention'**
  String get guildCommandReferencePerson;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get guildCommandReferencePersonName;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'The first person they mention, if any'**
  String get guildCommandReferenceTarget;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'That person’s name'**
  String get guildCommandReferenceTargetName;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'The channel, as a mention'**
  String get guildCommandReferenceChannel;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'The name of this community'**
  String get guildCommandReferenceCommunity;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Pick one option at random'**
  String get guildCommandExampleRandom;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Change the message depending on what they typed'**
  String get guildCommandExampleDepends;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Pick one word at random'**
  String get guildCommandExampleOneWord;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Pick the word for a number'**
  String get guildCommandExampleWordForNumber;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Write a number as 1st, 2nd, 3rd'**
  String get guildCommandExampleOrdinal;

  /// Community command scripts on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Full script guide'**
  String get guildCommandFullGuide;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Counters'**
  String get guildCommandCounters;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Add counter'**
  String get guildCommandCounterAdd;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Count separately for each:'**
  String get guildCommandCounterSeparately;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Person mentioned'**
  String get guildCommandCounterPersonMentioned;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get guildCommandCounterChannel;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Count personas separately'**
  String get guildCommandCounterPersonas;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Remove counter'**
  String get guildCommandCounterRemove;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Reset counts'**
  String get guildCommandCounterReset;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Reset the counts of {name}? This can\'t be undone.'**
  String guildCommandCounterResetConfirm(String name);

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Use lowercase letters, numbers and _, starting with a letter, and not a name scripts already use.'**
  String get guildCommandCounterNameInvalid;

  /// Community command counters on the phone. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Use it in a script as {variable}. Each run adds one first, so the first run reads 1.'**
  String guildCommandCounterHowToUse(String variable);

  /// Settings switch in Notifications (Android): when on, every message alerts; when off, a busy conversation alerts once (tyne-chat/tyne#468).
  ///
  /// In en, this message translates to:
  /// **'Alert for every message'**
  String get notificationsAlertEveryMessageLabel;

  /// Description under the "Alert for every message" switch.
  ///
  /// In en, this message translates to:
  /// **'When off, a busy conversation alerts once, then updates quietly until you read it or dismiss it.'**
  String get notificationsAlertEveryMessageDescription;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Pill and row on a profile, and the gallery sheet's title: the account's public personas and how many there are.
  ///
  /// In en, this message translates to:
  /// **'Personas ({count})'**
  String personaGalleryTitle(int count);

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Search field of someone else's persona gallery; {name} is the account's name.
  ///
  /// In en, this message translates to:
  /// **'Search {name}\'s personas'**
  String personaGallerySearchOther(String name);

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Search field of your own persona gallery.
  ///
  /// In en, this message translates to:
  /// **'Search your personas'**
  String get personaGallerySearchOwn;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Title of the sort menu of the persona gallery.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get personaGallerySortBy;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Sort option: by name, alphabetically.
  ///
  /// In en, this message translates to:
  /// **'Name (A–Z)'**
  String get personaGallerySortName;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Sort option: the most used personas first.
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get personaGallerySortMostUsed;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Sort option, only in your own gallery: the personas you used most recently first.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get personaGallerySortRecentlyUsed;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Layout chip: cards with banner, avatar and bio.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get personaGalleryViewGallery;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Layout chip: one row per persona.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get personaGalleryViewList;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Layout chip: a grid of avatars with names.
  ///
  /// In en, this message translates to:
  /// **'Avatars'**
  String get personaGalleryViewAvatars;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. How many personas the gallery lists.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} persona} other{{count} personas}}'**
  String personaGalleryCount(int count);

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. How many personas match the search, of how many.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} personas'**
  String personaGalleryCountFiltered(int shown, int total);

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. The search matches no persona.
  ///
  /// In en, this message translates to:
  /// **'No personas match your search.'**
  String get personaGalleryNoMatch;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. The account's personas could not be loaded; a Retry action follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load personas.'**
  String get personaGalleryLoadFailed;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Top of your own gallery: how many of your personas others see.
  ///
  /// In en, this message translates to:
  /// **'Others see {count, plural, one{{count} public persona} other{{count} public personas}}.'**
  String personaGalleryOthersSee(int count);

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Switch in your own gallery: also list your unlisted and private personas, dimmed.
  ///
  /// In en, this message translates to:
  /// **'Show unlisted and private'**
  String get personaGalleryShowHidden;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Button in your own gallery that opens the Personas settings.
  ///
  /// In en, this message translates to:
  /// **'Manage personas'**
  String get personaGalleryManage;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. Your own gallery when none of your personas is public.
  ///
  /// In en, this message translates to:
  /// **'None of your personas are public yet. Others see a persona here once you set its visibility to Public.'**
  String get personaGalleryNonePublic;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. A persona card without a bio.
  ///
  /// In en, this message translates to:
  /// **'No bio yet.'**
  String get personaGalleryNoBio;

  /// The "Personas (N)" gallery of an account's profile (tyne-chat/tyne#189). Same wording as the web app's. When a persona was created, in the gallery's list; {date} is a date.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String personaGalleryCreated(String date);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Button in the persona list's header that starts select mode.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get personaBulkSelect;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Checkbox while selecting: select every persona the search and filter show, or none when all are.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get personaBulkSelectAll;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Top of the persona list while selecting: how many are selected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String personaBulkSelectedCount(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Filter chip: every persona, whatever its visibility; the count follows it.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get personaFilterAll;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Confirm button, and the label read out for the Public action.
  ///
  /// In en, this message translates to:
  /// **'Make public'**
  String get personaBulkMakePublic;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Label read out for the Unlisted action, which applies at once.
  ///
  /// In en, this message translates to:
  /// **'Make unlisted'**
  String get personaBulkMakeUnlisted;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Confirm button, and the label read out for the Private action.
  ///
  /// In en, this message translates to:
  /// **'Make private'**
  String get personaBulkMakePrivate;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Title of the confirmation before making the selected personas public.
  ///
  /// In en, this message translates to:
  /// **'Make {count, plural, one{{count} persona} other{{count} personas}} public?'**
  String personaBulkConfirmPublicTitle(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Title of the confirmation before making the selected personas private.
  ///
  /// In en, this message translates to:
  /// **'Make {count, plural, one{{count} persona} other{{count} personas}} private?'**
  String personaBulkConfirmPrivateTitle(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Title of the confirmation before deleting the selected personas.
  ///
  /// In en, this message translates to:
  /// **'Delete {count, plural, one{{count} persona} other{{count} personas}}?'**
  String personaBulkConfirmDeleteTitle(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. What making personas public does.
  ///
  /// In en, this message translates to:
  /// **'Others will see them in your Personas list and can open their profiles. You can change this back at any time.'**
  String get personaBulkConfirmPublicBody;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. What making personas private does.
  ///
  /// In en, this message translates to:
  /// **'Their profiles will be hidden from others. Their names and avatars still show on their messages and reactions.'**
  String get personaBulkConfirmPrivateBody;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Body of the confirmation before deleting personas, under its title "Delete N personas?": where deleted personas can be restored (tyne-chat/tyne#610).
  ///
  /// In en, this message translates to:
  /// **'You can restore deleted personas later in Settings › Personas, under Deleted personas.'**
  String get personaBulkConfirmDeleteBody;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Snack bar after the change, with Undo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} persona is} other{{count} personas are}} now public'**
  String personaBulkNowPublic(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Snack bar after the change, with Undo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} persona is} other{{count} personas are}} now unlisted'**
  String personaBulkNowUnlisted(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Snack bar after the change, with Undo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} persona is} other{{count} personas are}} now private'**
  String personaBulkNowPrivate(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Snack bar after deleting personas.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} persona} other{{count} personas}} deleted'**
  String personaBulkDeleted(int count);

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. A bulk change or deletion failed; the selection is kept.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the personas. Try again.'**
  String get personaBulkFailed;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. The chosen visibility filter has no personas.
  ///
  /// In en, this message translates to:
  /// **'No personas here.'**
  String get personaFilterEmpty;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Button in your own Personas gallery when none is public: opens the settings with your unlisted personas selectable.
  ///
  /// In en, this message translates to:
  /// **'Choose personas to feature'**
  String get personaGalleryChooseFeatured;

  /// Selecting many personas in the Personas settings (tyne-chat/tyne#542). Same wording as the web app's. Snack bar action that puts back each persona's previous visibility.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get personaUndo;

  /// Title of the sheet a tap on a reaction chip opens when one of your own identities reacted with that emoji (tyne-chat/tyne#86). Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Your reactions'**
  String get personaReactionsTitle;

  /// Section heading in the reaction sheets above the personas that have not reacted (tyne-chat/tyne#86). Shown as written: uppercase where the script has case, like the other persona list headings.
  ///
  /// In en, this message translates to:
  /// **'EVERYONE ELSE'**
  String get personaReactionsEveryoneElse;

  /// Small badge next to the persona you are currently writing as, in the reaction sheets (tyne-chat/tyne#86). Shown as written: uppercase where the script has case.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get personaReactionsCurrent;

  /// Small label next to your own account (as opposed to a persona) in the reaction sheets (tyne-chat/tyne#86).
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get personaReactionsAccount;

  /// Row in the "Your reactions" sheet that opens the search field and the full persona list (tyne-chat/tyne#86).
  ///
  /// In en, this message translates to:
  /// **'React as someone else...'**
  String get personaReactionsSomeoneElse;

  /// Button that closes the reaction sheets (tyne-chat/tyne#86).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get personaReactionsDone;

  /// Section heading in the Personas settings above the reaction switch (tyne-chat/tyne#86).
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get personaSettingsReactionsHeader;

  /// Switch in the Personas settings: when on, several of your personas can react to a message with the same emoji (tyne-chat/tyne#86). Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'React as several personas at once'**
  String get personaSettingsMultiReactions;

  /// Button in a persona's editor that starts a new persona as a copy of this one.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Persona'**
  String get personaDuplicateButton;

  /// Shown at the bottom of the editor for a new persona that starts as a copy of another; name is the persona it was copied from. Nothing is created until the person presses Create.
  ///
  /// In en, this message translates to:
  /// **'Copy of {name}'**
  String personaCopyOf(String name);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Tooltip and accessible label of the globe button at the end of the signal bar. count is how many chats have your signals on.
  ///
  /// In en, this message translates to:
  /// **'Your signals everywhere · {count, plural, one{{count} chat} other{{count} chats}}'**
  String signalsEverywhereTooltip(int count);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Small section heading above the signals that can be set in every chat at once. count is how many chats a tap would change.
  ///
  /// In en, this message translates to:
  /// **'Set everywhere ({count, plural, one{{count} chat} other{{count} chats}})'**
  String signalsEverywhereHeading(int count);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Tooltip and accessible label on a signal in the signals-everywhere sheet. label is the signal name, such as Sleeping.
  ///
  /// In en, this message translates to:
  /// **'Set {label} everywhere'**
  String signalsEverywhereSet(String label);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Button that turns off every signal you have on, in every chat. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Turn all off'**
  String get signalsEverywhereTurnAllOff;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Button that opens a confirmation showing how your last change everywhere would be undone. Keep the ellipsis.
  ///
  /// In en, this message translates to:
  /// **'Restore…'**
  String get signalsEverywhereRestore;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Shown in place of the list of chats when you have no signal on in any chat.
  ///
  /// In en, this message translates to:
  /// **'None of your signals are on anywhere.'**
  String get signalsEverywhereNone;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Title of the confirmation that undoes your last change to your signals in every chat at once.
  ///
  /// In en, this message translates to:
  /// **'Restore your signals?'**
  String get signalsRestoreTitle;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Body of the restore confirmation when the last change set one signal in every chat. label is the signal name; time is when, such as 11:58 PM or Nov 9, 11:58 PM.
  ///
  /// In en, this message translates to:
  /// **'Puts back what you had on before {label} everywhere at {time}. What you have on there now goes off.'**
  String signalsRestoreBeforeSet(String label, String time);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Body of the restore confirmation when the last change turned off all your signals. time is when, such as 11:58 PM.
  ///
  /// In en, this message translates to:
  /// **'Puts back what you had on before you turned all off at {time}. What you have on there now goes off.'**
  String signalsRestoreBeforeOff(String time);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Body of the restore confirmation when the last change was itself a restore, so this one swaps back. time is when, such as 11:58 PM.
  ///
  /// In en, this message translates to:
  /// **'Puts back what you had on before your last restore at {time}. What you have on there now goes off.'**
  String signalsRestoreBeforeRestore(String time);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Column heading over the signals you have on in each chat now. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get signalsRestoreNow;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Column heading over the signals each chat will have after restoring. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get signalsRestoreAfter;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Line in the restore confirmation naming chats the restore will skip. chats is a comma-separated list of chat names.
  ///
  /// In en, this message translates to:
  /// **'Left out, since you can no longer post there: {chats}'**
  String signalsRestoreLeftOut(String chats);

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Confirm button of the restore confirmation. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get signalsRestoreConfirm;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Shown in place of the restore confirmation when its preview could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load what Restore would change. Try again.'**
  String get signalsRestoreUnavailable;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Shown in place of the restore confirmation when there is no earlier change to undo.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to restore.'**
  String get signalsRestoreNothing;

  /// Signals everywhere (tyne-chat/tyne#223): from the globe at the end of the signal bar, set one signal in every chat where you have one on, turn all off, or restore the last such change. Same wording as the web app's. Item in your profile menu, under your online status, that opens the sheet of every chat where you have a signal on. Signals are the icons above the message box.
  ///
  /// In en, this message translates to:
  /// **'Signals'**
  String get signalsProfileMenu;

  /// Signals everywhere (tyne-chat/tyne#223). Long-press menu item on a chat in the signals-everywhere sheet: turns off every signal you have on in that one chat or direct message. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Turn off signals'**
  String get signalsEverywhereTurnOffChat;

  /// Signals everywhere (tyne-chat/tyne#223). Body of the restore confirmation when the signal last set everywhere has since been taken off the bar. time is when, such as 11:58 PM. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Puts back what you had on before your last change everywhere at {time}. What you have on there now goes off.'**
  String signalsRestoreBeforeChange(String time);

  /// Badge on the banner of a copy's profile preview, telling the new persona from the one it was copied from (it looks the same otherwise). The same words as the web app's "New Persona".
  ///
  /// In en, this message translates to:
  /// **'New Persona'**
  String get personaCopyBadge;

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Section title.
  ///
  /// In en, this message translates to:
  /// **'Deleted personas'**
  String get deletedPersonasTitle;

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Explanation under the section title.
  ///
  /// In en, this message translates to:
  /// **'Deleted personas still show on their old messages, but nobody can pick them and they don\'t count towards your limit. Restoring one brings the same persona back, with its history.'**
  String get deletedPersonasDescription;

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Button that loads the list of deleted personas.
  ///
  /// In en, this message translates to:
  /// **'Show deleted personas'**
  String get deletedPersonasShow;

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Shown when the list fails to load, next to a Retry button.
  ///
  /// In en, this message translates to:
  /// **'The deleted personas could not be loaded.'**
  String get deletedPersonasLoadFailed;

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Shown when there are no deleted personas.
  ///
  /// In en, this message translates to:
  /// **'No deleted personas.'**
  String get deletedPersonasEmpty;

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. When a persona was deleted; date is a date such as Nov 11, 2026.
  ///
  /// In en, this message translates to:
  /// **'Deleted {date}'**
  String deletedPersonaDeletedAt(String date);

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. How often a deleted persona was used.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Used once} other{Used {count} times}}'**
  String deletedPersonaUseCount(int count);

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Button on a deleted persona that brings it back.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get deletedPersonaRestore;

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Snack bar after a deleted persona was restored.
  ///
  /// In en, this message translates to:
  /// **'{name} is back.'**
  String personaRestored(String name);

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Added after the restored snack bar when another persona took some of its proxy tags or signature emojis meanwhile; items lists them.
  ///
  /// In en, this message translates to:
  /// **'Came back without {items}: another persona has them now.'**
  String personaRestoredWithout(String items);

  /// Deleted personas, the last section of the Personas settings, where deleted personas can be restored (tyne-chat/tyne#610). Same wording as the web app's. Snack bar when a restore fails and the server gave no reason.
  ///
  /// In en, this message translates to:
  /// **'The persona could not be restored.'**
  String get personaRestoreFailed;

  /// Deleted personas, the last section of the Personas settings (tyne-chat/tyne#610). Screen reader label of a deleted persona's Restore button; name is the persona's name.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}'**
  String deletedPersonaRestoreLabel(String name);

  /// Community sticker settings, under the sticker slots (tyne-chat/tyne#658): what happens to an uploaded sticker. Replaces upstream's guildSettingsStickerUploadRequirements, which says stickers are saved at 320x320. Same wording as the web app's. 2048 is the largest side a sticker keeps; maxSize is the formatted byte limit.
  ///
  /// In en, this message translates to:
  /// **'Stickers keep their own size, up to 2048 pixels on each side, and must be under {maxSize}. Larger static images are shrunk and compressed automatically. Animated stickers and SVGs must already fit the limit.'**
  String stickerUploadRequirements(String maxSize);

  /// Tag after the name of a placeholder account that the Discord history import made for someone who is not on Tyne (tyne-chat/tyne#682); shown in capitals like the BOT tag. Keep it one short word. Same as the web app's "Imported".
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get importedUserTag;

  /// What the Imported tag means, shown when it is long-pressed or hovered and read by screen readers (tyne-chat/tyne#682). Same wording as the web app's tooltip.
  ///
  /// In en, this message translates to:
  /// **'Placeholder for someone not on Tyne: these messages were imported from Discord.'**
  String get importedUserTooltip;

  /// Shown instead of the message composer in a direct message with a placeholder account that the Discord history import made for someone who is not on Tyne (tyne-chat/tyne#685). name is their display name. Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'{name} isn\'t on Tyne: this conversation was imported from Discord, and new messages can\'t reach them.'**
  String importedDmBarrier(String name);

  /// Community settings → Emoji, the sort and grouping menu (tyne-chat/tyne#775). Same wording as the web app's. Title of the menu, and the sort button's spoken name.
  ///
  /// In en, this message translates to:
  /// **'Sort and group'**
  String get guildEmojiSortAndGroup;

  /// Community settings → Emoji, the sort and grouping menu (tyne-chat/tyne#775). Same wording as the web app's. Sort choice: emojis in alphabetical order.
  ///
  /// In en, this message translates to:
  /// **'Name (A–Z)'**
  String get guildEmojiSortName;

  /// Community settings → Emoji, the sort and grouping menu (tyne-chat/tyne#775). Same wording as the web app's. Sort choice: the newest uploaded emojis first.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get guildEmojiSortRecent;

  /// Community settings → Emoji, the sort and grouping menu (tyne-chat/tyne#775). Same wording as the web app's. Grouping choice: two sections, non-animated emojis and animated emojis.
  ///
  /// In en, this message translates to:
  /// **'Non-animated and animated apart'**
  String get guildEmojiGroupSplit;

  /// Community settings → Emoji, the sort and grouping menu (tyne-chat/tyne#775). Same wording as the web app's. Grouping choice: non-animated and animated emojis in one section.
  ///
  /// In en, this message translates to:
  /// **'All in one list'**
  String get guildEmojiGroupTogether;

  /// Community settings → Emoji, the sort and grouping menu (tyne-chat/tyne#775). Same wording as the web app's. Section heading when non-animated and animated emojis are listed together. count is the number of emojis.
  ///
  /// In en, this message translates to:
  /// **'Emoji ({count})'**
  String guildEmojiAllSection(int count);

  /// The Forward sheet's "Forward as" row (tyne-chat/tyne#817). Same wording as the web app's. Title of the persona picker it opens.
  ///
  /// In en, this message translates to:
  /// **'Forward as'**
  String get forwardAs;

  /// The Forward sheet's "Forward as" row (tyne-chat/tyne#817). Same wording as the web app's. The row's text: who the forward and its comment are sent as. name is a persona's name or the account's name.
  ///
  /// In en, this message translates to:
  /// **'Forward as {name}'**
  String forwardAsName(String name);

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Button in the Personas settings list's header, and the title of the dialog that names a new group.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get personaGroupNew;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Label of the name field when making or renaming a group.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get personaGroupNameLabel;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Button that makes the new group.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get personaGroupCreate;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Item in a group's menu, and the title of the dialog that renames it.
  ///
  /// In en, this message translates to:
  /// **'Rename Group'**
  String get personaGroupRename;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Item in a group's menu, and the button that confirms it. The personas in the group are not deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete Group'**
  String get personaGroupDelete;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Asked before deleting a group. name is the group's name.
  ///
  /// In en, this message translates to:
  /// **'Delete the group “{name}”? The personas in it are kept.'**
  String personaGroupDeleteConfirm(String name);

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Heading of the section that lists the personas in no group.
  ///
  /// In en, this message translates to:
  /// **'Not in a Group'**
  String get personaGroupNone;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Label of the persona editor's Groups field, of the select mode's Groups button, and title of the Groups sheet.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get personaGroups;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Button in the persona editor's Groups field that puts the persona in a group.
  ///
  /// In en, this message translates to:
  /// **'Add to Group'**
  String get personaGroupAddTo;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Last item of a list of groups: makes a new group, asking for its name.
  ///
  /// In en, this message translates to:
  /// **'New Group…'**
  String get personaGroupNewEllipsis;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Item in a group's menu: starts selecting, with every persona in the group selected.
  ///
  /// In en, this message translates to:
  /// **'Select the personas in it'**
  String get personaGroupSelectMembers;

  /// Persona groups (tyne-chat/tyne#829). Phone only. Button that applies the Groups sheet's changes and closes it.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get personaGroupsDone;

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Spoken label of the button that opens a group's menu. name is the group's name.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String personaGroupOptions(String name);

  /// Persona groups (tyne-chat/tyne#829). Phone only. Spoken label of the cross on a group's chip in the persona editor. name is the group's name.
  ///
  /// In en, this message translates to:
  /// **'Remove from {name}'**
  String personaGroupRemoveFrom(String name);

  /// Persona groups (tyne-chat/tyne#829). Same wording as the web app's. Shown when making, renaming or deleting a group, or changing who is in groups, fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change the groups. Try again.'**
  String get personaGroupFailed;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Label of the persona editor setting, above Everyone / Only you / Nobody.
  ///
  /// In en, this message translates to:
  /// **'Allow mentions by'**
  String get personaMentionableByLabel;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Option: everyone gets this persona in mention and search suggestions.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get personaMentionableByEveryone;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Option: only your own account gets it in suggestions.
  ///
  /// In en, this message translates to:
  /// **'Only you'**
  String get personaMentionableBySelf;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Option: nobody gets it in suggestions, not even you.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get personaMentionableByNobody;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Helper text under the setting when Everyone applies.
  ///
  /// In en, this message translates to:
  /// **'Anyone can find this persona when typing @ or searching.'**
  String get personaMentionableByEveryoneDescription;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Helper text under the setting when Only you applies.
  ///
  /// In en, this message translates to:
  /// **'Only your account finds it when typing @ or searching.'**
  String get personaMentionableBySelfDescription;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Helper text under the setting when Nobody applies; for copies of other people’s personas. Visibility is the setting above it.
  ///
  /// In en, this message translates to:
  /// **'Left out of @ suggestions and search filters, yours too. It can still speak, and its profile follows Visibility.'**
  String get personaMentionableByNobodyDescription;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Added to the helper text while the persona has no choice of its own: a private persona is then only for you, any other for everyone.
  ///
  /// In en, this message translates to:
  /// **'Follows Visibility until you choose.'**
  String get personaMentionableByFollows;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Button and menu item that drops the choice, so the setting follows Visibility again.
  ///
  /// In en, this message translates to:
  /// **'Follow Visibility'**
  String get personaMentionableByFollowVisibility;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Button in the persona selection bar; opens a sheet to choose who gets the selected personas in mention and search suggestions.
  ///
  /// In en, this message translates to:
  /// **'Mentions'**
  String get personaBulkMentions;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Choice in the selection bar’s Mentions sheet.
  ///
  /// In en, this message translates to:
  /// **'Allow mentions by everyone'**
  String get personaBulkMentionsEveryone;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Choice in the selection bar’s Mentions sheet: only your own account gets them in suggestions.
  ///
  /// In en, this message translates to:
  /// **'Allow mentions only by you'**
  String get personaBulkMentionsSelf;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Choice in the selection bar’s Mentions sheet: nobody gets them in suggestions, you included.
  ///
  /// In en, this message translates to:
  /// **'Allow mentions by nobody'**
  String get personaBulkMentionsNobody;

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Snack bar after the change, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Mentions of {count, plural, one {{count} persona} other {{count} personas}} now allowed by everyone'**
  String personaBulkNowMentionableByEveryone(int count);

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Snack bar after the change, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Mentions of {count, plural, one {{count} persona} other {{count} personas}} now allowed only by you'**
  String personaBulkNowMentionableBySelf(int count);

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Snack bar after the change, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Mentions of {count, plural, one {{count} persona} other {{count} personas}} now allowed by nobody'**
  String personaBulkNowMentionableByNobody(int count);

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Snack bar after making the selection follow its visibility again, with Undo.
  ///
  /// In en, this message translates to:
  /// **'Mentions of {count, plural, one {{count} persona} other {{count} personas}} now follow Visibility'**
  String personaBulkNowMentionableByFollowing(int count);

  /// Who gets a persona in mention suggestions (tyne-chat/tyne#652). Same wording as the web app’s. Read out for the small struck-through @ on a persona row in settings set to Nobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody gets this persona in mention suggestions'**
  String get personaNotMentionable;

  /// Body of the confirmation before a bookmark is removed, as unpinning a message asks first (tyne-chat/tyne#742). Its title and button are upstream’s "Remove bookmark". Same wording as the web app’s.
  ///
  /// In en, this message translates to:
  /// **'Remove this bookmark?'**
  String get bookmarkRemoveConfirmDescription;

  /// Accessible label of the cover art in an audio attachment player; tapping it opens the cover large (tyne-chat/tyne#873). Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'View cover'**
  String get chatAudioViewCover;

  /// Accessible label of the media in the phone's full-screen image viewer while its controls (close, favourite and options buttons, thumbnails, arrows, count) are hidden; tapping the media shows them (tyne-chat/tyne#866).
  ///
  /// In en, this message translates to:
  /// **'Show controls'**
  String get mediaViewerShowControls;

  /// Accessible label of the media in the phone's full-screen image viewer while its controls are shown; tapping the media hides them (tyne-chat/tyne#866).
  ///
  /// In en, this message translates to:
  /// **'Hide controls'**
  String get mediaViewerHideControls;

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Button beside Message on a persona's profile that blocks this persona only; its messages then collapse like a blocked user's.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get personaBlockButton;

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Button beside Message on the profile of a persona that is blocked.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get personaUnblockButton;

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Title of the confirmation before blocking a persona.
  ///
  /// In en, this message translates to:
  /// **'Block persona'**
  String get personaBlockConfirmTitle;

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Body of the confirmation before blocking a persona. {personaName} is the persona, {ownerName} the account it belongs to.
  ///
  /// In en, this message translates to:
  /// **'Block {personaName}? Their messages will be collapsed, like a blocked user\'s. {ownerName}\'s other personas won\'t be affected.'**
  String personaBlockConfirmDescription(String personaName, String ownerName);

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Title of the confirmation before unblocking a persona.
  ///
  /// In en, this message translates to:
  /// **'Unblock persona'**
  String get personaUnblockConfirmTitle;

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Body of the confirmation before unblocking a persona. {personaName} is the persona.
  ///
  /// In en, this message translates to:
  /// **'Unblock {personaName}?'**
  String personaUnblockConfirmDescription(String personaName);

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Toast when blocking a persona fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t block the persona. Try again.'**
  String get personaBlockFailed;

  /// Blocking one persona of another account (tyne-chat/tyne#921). Same wording as the web app's. Toast when unblocking a persona fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unblock the persona. Try again.'**
  String get personaUnblockFailed;

  /// Switch in Settings > Advanced > Chat. When on, choosing an emoji in the message box adds a space after it; turn off to let adjacent emoji touch (tyne-chat/tyne#650). Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Add a space after emoji'**
  String get advancedSettingSpaceAfterEmojiLabel;

  /// Description under the "Add a space after emoji" switch in Settings > Advanced > Chat (tyne-chat/tyne#650). Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Turn off to put emoji right next to each other, for pictures made of several emoji.'**
  String get advancedSettingSpaceAfterEmojiDescription;

  /// Search keyword in Settings search for the "Add a space after emoji" switch (tyne-chat/tyne#650). Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'emoji spacing'**
  String get advancedSettingSpaceAfterEmojiKeyword;

  /// Settings item that opens the privacy policy of the Tyne app itself (tyne-chat/tyne#1022), which applies whichever instance the account is on. It replaces upstream's "Fluxer app privacy policy". Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne app privacy policy'**
  String get userSettingsNavTyneAppPrivacyPolicy;

  /// Banner shown instead of the reconnecting message when the device has no network connection. The app keeps showing cached content and reconnects on its own. Replaces upstream's gatewayOfflineToast, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Tyne reconnects when you\'re back online.'**
  String get gatewayOfflineToastTyne;

  /// Body of the gate shown in place of an 18+ community or channel in the iOS app when the account has not allowed 18+ content on the web. The quoted labels must match the web app's Privacy tab and switch. Replaces upstream's matureContentAppLockedBody, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'18+ content is off on iPhone and iPad. To view communities and channels marked 18+ here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".'**
  String get matureContentAppLockedBodyTyne;

  /// Hint under the sensitive content settings in the iOS app when the account has not allowed 18+ content on the web. The quoted labels must match the web app's labels. Replaces upstream's sensitiveContentAppLockedHint, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'To choose \"Show\" here, open Tyne on the web or on desktop, go to \"Privacy\" in your settings and turn on \"Allow 18+ content on iPhone and iPad\".'**
  String get sensitiveContentAppLockedHintTyne;

  /// Warning when the input device belongs to external audio software. {processor} is a product name such as NVIDIA Broadcast. Replaces upstream's audioAndVideoExternalProcessorWarning, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Looks like you\'re using {processor}. Stacking Tyne\'s processing on top can cause pumping or distortion. Direct input passes your audio through untouched.'**
  String audioAndVideoExternalProcessorWarningTyne(String processor);

  /// Accessibility label for the row that opens the system prompt to lift battery restrictions. Replaces upstream's notificationsPushDeliveryBackgroundAllowAccessibility, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Background delivery restricted. Allow Tyne to run in the background so notifications arrive on time'**
  String get notificationsPushDeliveryBackgroundAllowAccessibilityTyne;

  /// Body copy on the post-crash crash reporting opt-in sheet explaining what is collected. Replaces upstream's observabilityReportingConsentBody, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Reports include crash logs, errors, performance data, network request timings and the screens and taps that led up to a problem, linked to a random ID for this install. They never include message content, and they go only to Tyne\'s own error tracker. You can turn this off at any time.'**
  String get observabilityReportingConsentBodyTyne;

  /// Error when the instance api_code_version is below what this client requires. Replaces upstream's instanceOutdatedForClient, which names Fluxer as the server software; the instance may run Tyne or Fluxer, so this names neither (tyne-chat/tyne#1067).
  ///
  /// In en, this message translates to:
  /// **'This instance is out of date for this app. Ask whoever runs {domain} to update it.'**
  String instanceOutdatedForClientTyne(String domain);

  /// Error when the instance speaks a protocol generation this client does not support. Replaces upstream's instanceRequiresNewerClient, which names Fluxer as the server software; the instance may run Tyne or Fluxer, so this names neither (tyne-chat/tyne#1067).
  ///
  /// In en, this message translates to:
  /// **'{domain} runs a newer server version than this app supports. Update the app, then try again.'**
  String instanceRequiresNewerClientTyne(String domain);

  /// Error when adding an instance whose address uses http on the public internet. domain is the instance address. Replaces upstream's instanceInsecureConnection, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'{domain} doesn\'t use a secure connection (https). Tyne connects over http only to instances on your local network.'**
  String instanceInsecureConnectionTyne(String domain);

  /// Siri/Shortcuts result when the user is logged out. Replaces upstream's assistantNeedsLogin, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Open Tyne and sign in first.'**
  String get assistantNeedsLoginTyne;

  /// Siri/Shortcuts result when a friend, channel, or community cannot be resolved. Replaces upstream's assistantNotFound, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne could not find that.'**
  String get assistantNotFoundTyne;

  /// Siri/Shortcuts fallback when an assistant command fails. Replaces upstream's assistantFailed, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne could not complete that.'**
  String get assistantFailedTyne;

  /// Siri/Shortcuts result when the app opens. Replaces upstream's assistantOkOpened, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Opening Tyne.'**
  String get assistantOkOpenedTyne;

  /// Description in the app lock settings sheet. Replaces upstream's appLockSettingDescription, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne asks for your PIN after it has been in the background for the time you choose. App lock applies to every account on this device.'**
  String get appLockSettingDescriptionTyne;

  /// Body of the confirmation shown before turning app lock off. Replaces upstream's appLockTurnOffConfirmBody, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne will open without asking for your PIN.'**
  String get appLockTurnOffConfirmBodyTyne;

  /// Title of the screen that asks for the PIN when the app is locked. Replaces upstream's appLockUnlockTitle, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Unlock Tyne'**
  String get appLockUnlockTitleTyne;

  /// Reason the system shows in the Face ID, Touch ID or fingerprint prompt when unlocking the app. Replaces upstream's appLockBiometricReason, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Unlock Tyne'**
  String get appLockBiometricReasonTyne;

  /// Description of the app lock row in settings while app lock is off. Replaces upstream's appLockRowDescription, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Require a PIN to open Tyne'**
  String get appLockRowDescriptionTyne;

  /// App lock: settings row description while app lock is on with no delay Replaces upstream's appLockRowDescriptionEnabledImmediately, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'On. Locks as soon as you leave Tyne.'**
  String get appLockRowDescriptionEnabledImmediatelyTyne;

  /// Description of the app lock row in settings while app lock is off, when the device has biometrics. {method} is Face ID, Touch ID or fingerprint. Replaces upstream's appLockRowDescriptionWithBiometric, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Require a PIN or {method} to open Tyne'**
  String appLockRowDescriptionWithBiometricTyne(String method);

  /// Error shown when the gateway does not support stage channels yet. Replaces upstream's stageJoinClientUnsupported, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'This stage can\'t be joined from this connection yet. Restart Tyne and try again.'**
  String get stageJoinClientUnsupportedTyne;

  /// Screen reader action on a persona's message that opens the profile of the account the persona belongs to (tyne-chat/tyne#1117). {name} is the account's display name. Same wording as the web app's tooltip on the persona badge, "Account: @{username}", without the @.
  ///
  /// In en, this message translates to:
  /// **'Account: {name}'**
  String messageA11yAccount(String name);

  /// Screen reader name of the button that removes a tag pair in the persona editor (tyne-chat/tyne#1117). Same wording as the web app's.
  ///
  /// In en, this message translates to:
  /// **'Remove tag pair'**
  String get personaRemoveTagPair;

  /// Description of the switch that keeps copies of favorites on this phone, also shown in the settings search. Replaces upstream's favoriteItemsKeepCopiesTextPhone, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne saves every favorite as a file on this phone and updates the copies when you add or remove favorites. If the original file of a favorite is no longer available, you can restore it from this copy.'**
  String get favoriteItemsKeepCopiesTextPhoneTyne;

  /// Description of the switch that keeps copies of favorites on this computer, also shown in the settings search. Replaces upstream's favoriteItemsKeepCopiesText, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne saves every favorite as a file in a folder you choose and updates the folder when you add or remove favorites. If the original file of a favorite is no longer available, you can restore it from this copy.'**
  String get favoriteItemsKeepCopiesTextTyne;

  /// Toast when the favorites archive has a newer format version. Replaces upstream's favoriteItemsImportNewer, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'This archive was made by a newer version of Tyne. Update the app and try again.'**
  String get favoriteItemsImportNewerTyne;

  /// Toast when the chosen import file is not a favorites archive. Replaces upstream's favoriteItemsImportUnreadable, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'That file can\'t be read. Choose a Tyne favorites archive (.zip) or a list of links (.txt).'**
  String get favoriteItemsImportUnreadableTyne;

  /// Error when copies of favorites can't be saved on a phone for another reason. Replaces upstream's favoriteItemsCopiesSaveFailedPhone, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne couldn\'t save copies on this phone. Try again.'**
  String get favoriteItemsCopiesSaveFailedPhoneTyne;

  /// Error when the folder for copies of favorites is gone, for example an unplugged drive. Replaces upstream's favoriteItemsCopiesMissingFolder, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne can\'t find the folder. Reconnect the drive or choose another folder.'**
  String get favoriteItemsCopiesMissingFolderTyne;

  /// Error when the folder for copies of favorites cannot be written to. Replaces upstream's favoriteItemsCopiesNoPermission, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne isn\'t allowed to write to this folder. Choose another folder or change its permissions.'**
  String get favoriteItemsCopiesNoPermissionTyne;

  /// Button in Security & login that replaces the account's backup codes with a new set and shows them once. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Generate new codes'**
  String get backupCodesGenerateNew;

  /// Description of the Backup codes row in Security & login. Saved codes cannot be shown again, only replaced by a new set. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Get a new set of backup codes for account recovery. Your old codes stop working.'**
  String get backupCodesGenerateNewDescription;

  /// Title of the confirmation before the account's backup codes are replaced by a new set. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Regenerate backup codes'**
  String get backupCodesRegenerateTitle;

  /// Body of the confirmation before the account's backup codes are replaced by a new set. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'This will invalidate your existing backup codes and generate new ones.'**
  String get backupCodesRegenerateDescription;

  /// Title of the confirmation shown when someone presses Reset on settings or a persona with unsaved changes, or Cancel on a changed persona copy. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get discardChangesTitle;

  /// Body of the confirmation shown before unsaved changes are thrown away. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Your changes haven\'t been saved. Once discarded, they can\'t be brought back.'**
  String get discardChangesDescription;

  /// Button in the discard confirmation that closes it and keeps the unsaved changes. It is the default and sits at the bottom. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get discardChangesKeepEditing;

  /// Red button in the discard confirmation that throws the unsaved changes away. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get discardChangesConfirm;

  /// Persona editor's bar after it brought back edits that were not saved before the editor closed. time says when they were last edited, such as 'Today at 3:12 PM'. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Restored unsaved changes ({time}).'**
  String personaDraftRestored(String time);

  /// Persona editor's bar after it brought back edits that were not saved, except newly picked avatar or banner pictures, which are not kept. time says when they were last edited, such as 'Today at 3:12 PM'. Same wording as the web app.
  ///
  /// In en, this message translates to:
  /// **'Restored unsaved changes ({time}), without the new pictures.'**
  String personaDraftRestoredWithoutPictures(String time);

  /// Replaces upstream's accountsSettingDescription, which names Fluxer. Description of the experimental setting for several accounts on tablets and computers.
  ///
  /// In en, this message translates to:
  /// **'Keep several accounts signed in at once, on Tyne and on other instances, with an account bar, an account switcher and one inbox for all of them.'**
  String get accountsSettingDescriptionTyne;

  /// Error shown when somebody starts or joins a call while the app has no connection to the server. Replaces upstream's voiceErrorGatewayReconnecting, which names Fluxer (tyne-chat/tyne#1067). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne is reconnecting. Wait until you\'re back online, then try again.'**
  String get voiceErrorGatewayReconnectingTyne;

  /// Explains the headline of the voice connection details while a call reconnects. Replaces upstream's voiceDetailsReconnectingHint, which names Fluxer (tyne-chat/tyne#1492). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped for a moment. Tyne is getting you back in.'**
  String get voiceDetailsReconnectingHintTyne;

  /// Short reason next to the Try again button in the voice panel, under the red status. Two short lines at most. Replaces upstream's voicePanelReasonNoReply, which names Fluxer (tyne-chat/tyne#1492). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne didn\'t reply to the join in time.'**
  String get voicePanelReasonNoReplyTyne;

  /// Short reason next to the Try again button in the voice panel, under the red status. Two short lines at most. Replaces upstream's voicePanelReasonTransport, which names Fluxer (tyne-chat/tyne#1492). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne couldn\'t reach the voice server.'**
  String get voicePanelReasonTransportTyne;

  /// Advice in the voice connection details after a call failed. Tells the person what to do next. Replaces upstream's voiceDetailsAdviceRefused, which names Fluxer (tyne-chat/tyne#1492). Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'The channel may be full, or it may need a newer version of Tyne.'**
  String get voiceDetailsAdviceRefusedTyne;

  /// Why a message with files was not sent. {filename} is the file, such as photo.jpg. Trying again may work. Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'Tyne is busy and couldn\'t get {filename} ready. Try again in a moment.'**
  String fileNotSentBusy(String filename);

  /// Why a message with a picture was not sent. {filename} is the file, such as photo.jpg. Trying again with the same file will not work. Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'{filename} couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try saving a new copy as PNG or JPEG.'**
  String fileNotSentPicture(String filename);

  /// Why a message with a video or audio file was not sent. {filename} is the file, such as clip.mp4. Trying again with the same file will not work. Keep the name Tyne as is.
  ///
  /// In en, this message translates to:
  /// **'{filename} couldn\'t be sent. Tyne removes hidden details such as location from photos and videos, and couldn\'t do that for this file. Try converting it to another format.'**
  String fileNotSentRecording(String filename);

  /// Label of a choice in Advanced settings, Media cache, next to upstream's "Keep unused media for". A length of time follows, such as 30 days or 1 year.
  ///
  /// In en, this message translates to:
  /// **'Keep unused emoji and avatars for'**
  String get advancedSettingKeepSmallImagesLabel;

  /// Below that label: these count as well. Upstream's "Keep unused media for" above it says how the setting works, and the space they take follows on a line of its own.
  ///
  /// In en, this message translates to:
  /// **'Includes community icons.'**
  String get advancedSettingKeepSmallImagesDescription;

  /// The longest choice of that setting, and the default. The shorter ones are upstream's "7 days", "30 days" and "90 days".
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get advancedSettingKeepSmallImagesYear;

  /// Tooltip and screen-reader label of the button on your own picture in a call: your camera, or your profile picture while it is off. It shrinks the picture into a corner of the call, where it stays as a small square; others see no change.
  ///
  /// In en, this message translates to:
  /// **'Minimize my own picture'**
  String get voiceMinimizeOwnPicture;

  /// Tooltip and screen-reader label of that small square in the corner. It brings your own picture back to its place in the call. It does not turn your camera on.
  ///
  /// In en, this message translates to:
  /// **'Show my own picture'**
  String get voiceShowOwnPicture;
}

class _ForkLocalizationsDelegate
    extends LocalizationsDelegate<ForkLocalizations> {
  const _ForkLocalizationsDelegate();

  @override
  Future<ForkLocalizations> load(Locale locale) {
    return SynchronousFuture<ForkLocalizations>(
      lookupForkLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'art',
    'be',
    'bg',
    'bn',
    'ca',
    'cs',
    'da',
    'de',
    'el',
    'en',
    'es',
    'fi',
    'fil',
    'fr',
    'he',
    'hi',
    'hr',
    'hu',
    'id',
    'it',
    'ja',
    'ko',
    'lt',
    'lv',
    'nb',
    'nl',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sl',
    'sq',
    'sv',
    'th',
    'tr',
    'uk',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_ForkLocalizationsDelegate old) => false;
}

ForkLocalizations lookupForkLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return ForkLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en':
      {
        switch (locale.countryCode) {
          case 'GB':
            return ForkLocalizationsEnGb();
          case 'US':
            return ForkLocalizationsEnUs();
        }
        break;
      }
    case 'es':
      {
        switch (locale.countryCode) {
          case '419':
            return ForkLocalizationsEs419();
        }
        break;
      }
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return ForkLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return ForkLocalizationsAr();
    case 'art':
      return ForkLocalizationsArt();
    case 'be':
      return ForkLocalizationsBe();
    case 'bg':
      return ForkLocalizationsBg();
    case 'bn':
      return ForkLocalizationsBn();
    case 'ca':
      return ForkLocalizationsCa();
    case 'cs':
      return ForkLocalizationsCs();
    case 'da':
      return ForkLocalizationsDa();
    case 'de':
      return ForkLocalizationsDe();
    case 'el':
      return ForkLocalizationsEl();
    case 'en':
      return ForkLocalizationsEn();
    case 'es':
      return ForkLocalizationsEs();
    case 'fi':
      return ForkLocalizationsFi();
    case 'fil':
      return ForkLocalizationsFil();
    case 'fr':
      return ForkLocalizationsFr();
    case 'he':
      return ForkLocalizationsHe();
    case 'hi':
      return ForkLocalizationsHi();
    case 'hr':
      return ForkLocalizationsHr();
    case 'hu':
      return ForkLocalizationsHu();
    case 'id':
      return ForkLocalizationsId();
    case 'it':
      return ForkLocalizationsIt();
    case 'ja':
      return ForkLocalizationsJa();
    case 'ko':
      return ForkLocalizationsKo();
    case 'lt':
      return ForkLocalizationsLt();
    case 'lv':
      return ForkLocalizationsLv();
    case 'nb':
      return ForkLocalizationsNb();
    case 'nl':
      return ForkLocalizationsNl();
    case 'pl':
      return ForkLocalizationsPl();
    case 'pt':
      return ForkLocalizationsPt();
    case 'ro':
      return ForkLocalizationsRo();
    case 'ru':
      return ForkLocalizationsRu();
    case 'sk':
      return ForkLocalizationsSk();
    case 'sl':
      return ForkLocalizationsSl();
    case 'sq':
      return ForkLocalizationsSq();
    case 'sv':
      return ForkLocalizationsSv();
    case 'th':
      return ForkLocalizationsTh();
    case 'tr':
      return ForkLocalizationsTr();
    case 'uk':
      return ForkLocalizationsUk();
    case 'vi':
      return ForkLocalizationsVi();
    case 'zh':
      return ForkLocalizationsZh();
  }

  throw FlutterError(
    'ForkLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
