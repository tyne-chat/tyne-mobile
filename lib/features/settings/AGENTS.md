# Settings

User settings (account, profile, appearance, accessibility, chat, notifications, advanced, billing,
developer pages) and community settings, plus the preference providers the rest of the app reads. The
design is upstream's (about 420 files, mostly page widgets). The fork adds the Personas page and a
device switch for the composer's quick-switcher button, and edits upstream's files to register that
page, add "Check for updates" and a push clean-up on sign-out, and change the profile page. The persona
state the page drives is in `lib/features/profile` (its `AGENTS.md`); how a synced setting is stored
and pushed is in `lib/core/synced_preferences/AGENTS.md`.

## Where things are

| Concern | File |
|---|---|
| The sheet in both layouts, the section `switch`, sign-out | `presentation/user_settings_modal.dart` |
| The sections | `domain/user_settings_section.dart` (`UserSettingsSection`) |
| Navigation lists, icons | `presentation/user_settings_nav.dart` |
| Labels, deep-link tabs | `utils/user_settings_nav_l10n.dart`, `utils/user_settings_deep_link_scope.dart`, `utils/user_settings_field_registry.dart`, `core/deep_links/user_settings_deep_link.dart` |
| Search, scroll to a field | `utils/user_settings_search_index.dart`, `utils/user_settings_section_scroll.dart` |
| Profile editor, server-side user settings | `providers/user_settings_view_model.dart`, `providers/user_settings_sync_service.dart` |
| Preference providers | `providers/*_preferences_provider.dart` |
| Community settings | `presentation/guild_settings_modal.dart`, `domain/guild/guild_settings_tab.dart`, `presentation/pages/guild/`, `providers/guild/`, `data/` |
| Personas page; quick-switcher switch (fork) | `presentation/widgets/user_persona_settings.dart`; `providers/quick_switcher_button_preferences_provider.dart` |
| The Personas page's filter chips and select mode (fork, tyne-chat/tyne#542) | `presentation/widgets/persona_bulk_edit.dart`, `providers/persona_settings_launch_provider.dart`; the requests in the profile folder's `providers/persona_bulk_actions.dart` |
| The Personas page's Deleted personas section and Restore (fork, tyne-chat/tyne#610) | `presentation/widgets/deleted_personas_section.dart`; the requests in the profile folder's `providers/deleted_personas.dart` |
| The Personas page's groups: section headers, a group's menu, the select mode's Groups sheet (fork, tyne-chat/tyne#829) | `presentation/widgets/persona_group_sections.dart`; the groups, folds and requests in the profile folder (`domain/persona_group.dart`, `providers/persona_groups_provider.dart`, `providers/persona_group_folds_provider.dart`) |
| Widget kit (`FluxerSettingsSheet`, `FluxerSettingsSection`) | `lib/features/ui/settings/` |

## Reaching a section

User settings have no go_router routes: everything goes through `UserSettingsModal.show(context,
{initialSection, initialFieldId, sectionOnly, …})`.

- **Phones** (`isMobileLayout`): a root `FluxerPageSheet` with the searchable list
  (`_MobileSettingsNavBody`); a section opens as a nested sheet (`_showMobileSettingsSection`).
  `sectionOnly` opens the section alone.
- **Wide layouts:** `showWideSettingsBottomSheet`, a sidebar and content (`_UserSettingsModalState`).
- Both build the page through `_buildUserSettingsSectionContent` (visibility gates, deep-link scope)
  and `_buildUserSettingsSectionBody`, one `switch` over `UserSettingsSection`.
- Deep links (`/settings/user?tab=…`) go through `openUserSettingsDeepLink` to the same `show`; the
  persona picker's "Manage" opens `UserSettingsSection.personas`.
- **Community settings** (`GuildSettingsModal.show`) are go_router routes on phones
  (`RoutePaths.guildSettingsPath`, `GuildSettingsPageShell`) and a sheet on wide layouts
  (`GuildSettingsTabBody`); tabs are `GuildSettingsTab`, shown by permission.

**Adding a user-settings section** (as the Personas page did):

1. A value in `UserSettingsSection`; a fork value goes last, under `// Fork values.` Nothing stores a
   section by its index.
2. A case in each exhaustive `switch`: `userSettingsSectionLabel`, `_buildUserSettingsSectionBody`,
   `userSettingsDeepLinkTabForPage`.
3. An entry in a `_userSettingsDesktopNav*` list (the wide sidebar; search takes the icon from there)
   and in `buildUserSettingsMobileNavGroups`.
4. The tab in `userSettingsTabLabel`, `_userSettingsTabTypes` and `mapUserSettingsDeepLinkToSection`.
5. Search finds every section by its label. A single setting also needs an entry in
   `_userSettingsSearchOptions`, or a field id in `knownUserSettingsFieldIdsForTab` for a tab in
   `_searchableTabs` with the same `sectionId` on its `FluxerSettingsSection` (which registers the
   scroll key). The Personas page has none.

## How a page reads and saves a value

- Most pages apply each change at once: a control watches a provider and calls its setter. A save bar
  appears only in a `FluxerSettingsSheet` given `onSave` and `onReset`: the profile page (its sheet is
  built in the section `switch` from `UserSettingsViewModel`'s `edited*` state), the Personas page's
  display tag, an application's details.
- **Leaving with unsaved edits is refused, and the save bar flashes,** for whatever a
  `FluxerSettingsSheet` reports in `hasUnsavedChanges`. Wide windows have upstream's
  `FluxerUnsavedChangesGuard`; the fork's `ForkUnsavedPageGuard` (`fork_unsaved_page_guard.dart`, next
  to it) covers a phone's pages: every `FluxerPageSheet` (the user settings sections),
  `GuildSettingsPageShell`, and channel settings in both layouts (`ForkGuardedChannelSettingsGate`)
  (tyne-chat/tyne#463, #1274). It covers system Back, the back arrow or Close, and a drag of the sheet
  on iOS, and marks its route in `fork_unsaved_sheets.dart`, so a notification, link or call asks first.
  A button that closes the page uses `Navigator.maybePop` (`context.pop()` does not ask), and one that
  changes what the page shows checks `forkRefusesToLeave(context)`. Edits a page does not report are
  still dropped, and so are those of a community or channel page whose permission is lost.

Where the value is kept decides who sees it:

| Store | Examples | Other devices |
|---|---|---|
| User settings, `PATCH /users/@me/settings` | `UserSettingsViewModel` setters (compact mode, embeds, developer mode…), `UserSettingsSyncService` (theme, time format, AFK, locale) | yes; mirrored in Drift |
| Synced preferences | setters calling `markDirty(SyncedPreferenceField.x)` or `ref.markSyncedDirty`: sound, double-tap, swipe, voice prompts, parts of appearance and advanced | yes |
| Drift `user_preferences`, per account | appearance, chat, advanced, voice, default apps (`load(userId)` at start-up, `_persist()` on change) | no, unless the setter also marks a synced field |
| SharedPreferences | notifications, haptics, open communities to last channel, the quick-switcher switch, the community emoji list's sort and grouping (`guild_emoji_list_order_provider.dart`) | no; shared by every account on the device |
| Persona settings, `PATCH /users/@me/personas/settings` | the Personas page | yes |

`AppearancePreferences` persists every setter to Drift, then marks `accessibility`,
`accessibilityOverrides`, `sidebar` or `privacy` dirty, or nothing (`setShowNeko`). A synced setter
must not mark dirty while applying a remote value (`_isApplyingRemote`).

**The fork's synced appearance fields:** `LookAndFeelMessagesSection` writes the chat font size
(`ThemePreference.setChatFontSize`) and message spacing (`setMessageGroupSpacing`) to the fork's
`mobile_*` accessibility fields, so phone and desktop keep their own; `applySyncedAccessibility` keeps
the local spacing when a blob lacks them. "Show alt text on images" is upstream mobile's setting; its
field number is moving back to upstream's (tyne-chat/tyne#146).

## The Personas page

`UserPersonaSettings` holds only the unsaved display tag; the rest is the profile folder's providers,
whose values are a server resource mirrored in SharedPreferences.

- **Mode** (`manual`, `last`) and **scope** (`global`, `channel`): radio groups calling
  `activePersonaProvider.notifier.setMode` / `setScope`, applied at once.
- **Display tag** (text up to 32 characters and an icon, with a preview), behind the save bar:
  `_tagTextController` and `_pendingTagIcon`, compared by `_computeIsDirty`, saved by
  `systemDisplayTagProvider.notifier.updateDisplayTag`. The icon is uploaded when picked, after
  `isImageOverUploadLimit`, uncropped, as `data:image/png` whatever the file; the returned
  `avatar_hash` waits for Save.
- **Reactions:** "React as several personas at once" (`persona-settings-reactions`), on by default:
  `personaSettingsProvider.notifier.setMultiPersonaReactions`, applied at once (what it changes: the
  chat folder's `AGENTS.md`, "Your reactions and React as…").
- **List:** `sortedPersonasProvider`, searched on the device by name, pronouns, bio and tags. "Make
  active" / "Active" (`setActivePersona`, `unlatch`) only with the global scope. Add and edit open the
  profile folder's `EditPersonaSheet`, which sends every field: pass the whole persona
  (`persona.toPublicPersona()`). Delete is a raw `DELETE`, then `removePersona`, and `unlatch()` if it
  was the selection.
  Duplicate is only in that sheet, not on the cards (tyne-chat/tyne#599).
- **Filter chips and select mode** (tyne-chat/tyne#542): chips "All", "Public", "Unlisted",
  "Private" with what the search finds of each filter the cards (the section title counts the
  search, not the chip). "Select" in the list's header, or a long press on a card, starts select
  mode: a checkbox on each card, a tap toggles it, the card actions hide, a bar on top shows the
  count, closes select mode and selects all the cards that show (or none when all are). The
  selection is kept by id across chips and search; the actions apply to all of it. The bottom bar
  (`PersonaBulkActionBar`) is Groups, Visibility, Mentions and Delete (four buttons fit a phone's
  width; Chiara's choice, tyne-chat/tyne#652). Visibility opens a sheet of Public, Unlisted and
  Private (each disabled when every selected persona has it); Public, Private and Delete ask
  first, Unlisted applies at once. Mentions opens a sheet of the stored mention settings (Everyone,
  Only you, Nobody, Follow Visibility), the one every selected persona has picked; it applies at
  once and picking the shared one changes nothing. The work is the profile folder's
  `PersonaBulkActions`; a change ends with a toast with Undo, a failure with a toast that keeps the
  selection. A card set to Nobody shows a struck-through @ (`PersonaNotMentionableIcon`). The save
  bar hides while selecting.
- **Groups** (tyne-chat/tyne#829), PluralKit's idea: with at least one group the list shows a
  section per group, in the order the groups were made, then "Not in a group"; a persona in several
  groups shows in each (`buildPersonaGroupSections`). A tap on a section's header folds it; folds are
  kept on this device per account (`personaGroupFoldsProvider`, SharedPreferences
  `persona_group_folds_<account>`), never sent, and "Not in a group" folds under `none`. A search shows
  its matches in one flat list, folded groups included; a chip hides the groups it leaves empty.
  "Select all" takes only what shows, so not folded groups. With groups but no personas the groups
  still show. "New Group", under the visibility chips (the header's buttons already fill a phone's
  width), makes a group (a name dialog, 1 to 100 characters); a group's ⋯ opens Rename group, Select
  the personas in it (off for a group with none shown; select mode with its live personas, the
  group unfolded) and Delete group (asks first; its personas stay). A failure is a toast with the
  server's reason when it gave one (the 250-group limit), else "Couldn't change the groups". Select mode's bar gains Groups: a sheet with a box per group, ticked when every
  selected persona is in it and dashed when some are, a tap putting all in or, when all are, taking
  all out, "New group…" (made with the selected personas in it), and Done, which sends one request for
  every row changed and ends select mode. Without groups the page is as before.
- **Deleted personas** (tyne-chat/tyne#610), the last section, as on the web: Show loads the list
  (most recently deleted first; a long list scrolls in a box of its own, `kDeletedPersonasListMaxHeight`),
  a failure waits for Retry, and Restore brings a persona back at once, one at a time, with a toast
  naming any tag or signature emoji another persona took meanwhile. It is hidden, not removed, while
  selecting, so a list already shown stays loaded; personas deleted on this page or in their editor
  join a list that is showing without a request. The state (`deletedPersonasProvider`) is
  auto-disposed, so the page asks again each time it opens. The delete confirmations point here.
- **Opened from your Personas gallery** when none of your personas is public ("Choose personas to
  feature"): `personaSettingsLaunchProvider` holds the Unlisted chip and select mode for the next
  open; `initState` reads it and clears it after the first frame.
- The web's page (tyne-chat/tyne `fluxer_app/src/features/persona/`) also imports from PluralKit,
  exports, and rolls failed changes back with a toast; mobile does none of these.

Known gaps: the `ref.listen` meant to refresh the form tests `_isDirty`, which already reads the new
value, so a tag changed elsewhere shows as an unsaved change holding the old one, and Save writes it
back (tyne-chat/tyne#347). Select waits while the tag is unsaved, since select mode hides the save bar,
but a tag edited in select mode has no bar until it ends. A failed list load shows the empty state,
with no error or retry (tyne-chat/tyne#350). Every card is built (a `Column`, not a lazy list).
`_confirmDeletePersona` uses `ref` after the `DELETE` without checking `mounted`.

## Other fork changes and where they hook in

- **Registration:** `personas` last in the enum, one case in each `switch` named above, the last entry
  of the "your account" lists, the tab in the deep-link set.
- **Updater** (`user_settings_modal.dart`, Android only): a "Check for updates" item through a new
  `onCheckForUpdates` parameter on upstream's `buildUserSettingsMobileNavGroups`; a link in
  `_SettingsBuildInfoFooter`, whose returns became `Column`s; two identical check methods. The
  result's toast (up to date, or the check failed) comes from the shell's update listener
  (`toastManualUpdateCheck`, `lib/features/updater/presentation/app_update_check_toast.dart`), so
  both layouts get it once (tyne-chat/tyne#352). A fork widget handed one line would shrink these
  edits in upstream's most-changed file here.
- **Push clean-up:** both `_logout` methods await `forkPushSignOutCleanupProvider` before upstream's
  invalidations, which reset the user id it reads.
- **Fluxer's rows** (`user_settings_nav.dart`, `user_settings_nav_fork.dart`): upstream takes the
  default instance, Tyne's here, for Fluxer's main instance. `userSettingsIsMainFluxerInstance` asks
  whether the instance is not self-hosted (`forkInstanceIsFluxerHostedProvider`), which keeps "Join
  Fluxer Labs" to Fluxer's instance; "Give feedback" shows everywhere and opens Tyne's issues on a
  self-hosted instance (`forkFeedbackUrl`, tyne-chat/tyne#1021). The app privacy row, on every
  instance, is Tyne's app's policy under a fork label (`kForkAppPrivacyPolicyUrl`, tyne-chat/tyne#1022).
  The hand-overs are two gate bodies and three labels in the nav, and the two URLs in each layout of
  `user_settings_modal.dart`.
- **Quick-switcher button & "Add a space after emoji":** the quick-switcher button is a `Notifier<bool>`
  over the SharedPreferences key `show_quick_switcher_button`, loaded in `main.dart`; its switch is first
  in the "Chat" section of `user_advanced_settings.dart`. The composer reads it; the sidebars'
  `QuickSwitcherFab` does not. Directly below it sits `ForkSpaceAfterEmojiSwitch`
  (`presentation/widgets/fork_space_after_emoji_switch.dart`, indexed in `user_settings_search_index.dart`),
  backed by `spaceAfterEmojiPreferenceProvider` (`providers/preferences/space_after_emoji_preference.dart`,
  synced via `AccessibilitySyncedField` field 2229, tyne-chat/tyne#650).
- **Media cache** (Advanced, tyne-chat/tyne#1508): upstream's rows reach the fork's two pools of images because
  `ForkPooledImageCacheManager` (`lib/core/media/fork_image_cache_manager.dart`) answers as upstream's
  `DiskImageCache`. The limit is one for both: either pool may use what is free, and only one that holds more
  than half gives something up (`forkPoolShare`). "Keep unused media for" is about everything but the small
  images; the fork's row below it, `ForkMediaCacheKeepSmallSelect`, is about emoji, avatars and community icons
  (default 1 year, `fork_kept_images_setting.dart`), and shows their space.
- **Profile page** (`user_profile.dart`, `profile_preview_card.dart`, inside upstream's functions):
  accent colour defaults to the avatar's (`_defaultProfileAccentColor`); bio length from
  `instanceLimitProvider(LimitKeys.maxBioLength)`; image size by `isImageOverUploadLimit`
  (`lib/shared/utils/fork_image_upload_limit.dart`), also in `application_detail.dart` and
  `guild_overview_widget.dart` (tyne-chat/tyne#110).
- **Two time-zone controls:** the fork's `_buildTimezoneSection` (`kTimezoneOptions`, in
  `features/chat/utils/timezone_data.dart`) and upstream's later `ProfileLocalTimeSettingsSection` both
  call `vm.updateTimezone`; the fork's ignores `needsKnownEmailVerification`, and its `isDirty` line
  repeats upstream's. Which stays is a maintainer's decision (root `AGENTS.md`).
  Both menus offer IANA's current names; lookups use the whole database, and older names lead to
  their current entry (`features/chat/utils/timezone_menu.dart`, tyne-chat/tyne#429).
- **Community emojis A to Z:** `compareGuildEmojiSettingsEntriesByName` appended to
  `guild_emoji_settings_entry.dart`; `_forkSortedByName` appended to `guild_emoji_settings_provider.dart`
  and used at upstream's two `_sortNewestFirst` calls and after an update; upstream's helper stays under
  `// ignore: unused_element`. The order itself is `shared/utils/emoji/fork_custom_emoji_name_order.dart`,
  shared with the emoji picker and matching the web app's `compareEmojisByName`: case ignored, digits
  as numbers, same names newest first.
- **Sort and group the emoji list** (tyne-chat/tyne#775): `GuildEmojiSortRow`
  (`guild_emoji_sort_button.dart`) under the search field, `orderGuildEmojiSections`
  (`domain/guild/expressions/guild_emoji_list_order.dart`) and `guildEmojiListOrderProvider`; three small
  hand-offs in `guild_emoji_settings_widget.dart`. The row keeps its neighbours' gutter. A choice made before the
  saved ones are read keeps the other saved one.
- **Community content filtering** (tyne-chat/tyne#1049, `guild_moderation_widget.dart`): a community listed
  in Explore chooses its own filter (upstream locks "Filter everyone" and shows a note), and the section is
  hidden when the instance runs no NSFW classifier (`InstanceRuntimeConfig.nsfwClassifierEnabled`, from
  discovery's `features.nsfw_classifier_enabled`). The hand-overs are a key on the section and
  `_forkVisibleSections(ref, ...)` around the page's list, so upstream's lines keep their indentation.

## Other traps

- A new upstream `switch` over `UserSettingsSection` does not compile until it has a `personas` case.
- Staff-only sections (developer tools, limits, feature flags) show when `AppBuildConfig.isCanary`;
  Tyne builds as canary (`tool/dart_defines/canary.json`), so every user sees them
  (tyne-chat/tyne#353).
- `services/premium_store_purchase_client.dart` is overwritten by `tool/configure_build.dart` from its
  `.stub.dart` or `.billing.dart` variant: edit the variants.

## Network calls

| Action | Requests | On failure |
|---|---|---|
| Opening the Personas page | none, except the first time anything reads the groups: 1 `GET /users/@me/personas/groups`, shared (its other providers load at start-up and READY) | the page shows no groups; nothing asks again until the next READY |
| New group, Rename group, Delete group | 1 `POST`, `PATCH` or `DELETE` under `/users/@me/personas/groups` | toast; nothing changes |
| Select mode: Groups sheet's Done | 1 `PATCH /users/@me/personas/groups/members` for every row changed, none when nothing changes; "New group…" is 1 `POST`; the event then replaces the list with no request | toast; the sheet stays open |
| Folding a group | none (this device only) | |
| Mode, "Make active", "Active" | 1 `PATCH /users/@me/personas/settings` | state stays; the error escapes unhandled (`unawaited` inside a `try`) |
| Scope | 1 `PATCH` | put back silently |
| "React as several personas at once" | 1 `PATCH /users/@me/personas/settings` | logged and put back; no retry |
| Display tag Save | 1 `PATCH` | logged; the provider keeps the value, so it looks saved |
| Tag icon picked | 1 `POST /users/@me/personas/avatar` | logged |
| Delete persona | 1 `DELETE`, +1 `PATCH` if it was the selection; the delete event then reloads the list once per mobile session | logged; the persona stays |
| Select mode: Public, Unlisted, Private | 1 `PATCH /users/@me/personas/visibility` per 250 personas, none when nothing changes; Undo is 1 more; the event then reloads the list once per mobile session | toast; the selection stays |
| Select mode: Delete | 1 `POST /users/@me/personas/bulk-delete` per 250; the server clears the selections itself, so no `PATCH`; the events then reload the list once per mobile session | toast; the selection stays |
| Show deleted personas, Retry | 1 `GET /users/@me/personas/deleted`, shared while it runs | Retry button; nothing asks again by itself |
| Restore | 1 `POST /users/@me/personas/deleted/<id>/restore`, one at a time; the event then reloads the list once per mobile session | toast with the server's reason; the persona stays in the list |
| Profile Save | `PATCH /users/@me`, then `GET /users/@me` | error shown; edits kept |
| A user-settings toggle | 1 `PATCH /users/@me/settings` | reverted, rethrown |
| A synced preference | none here; the store sends a debounced `PATCH` | |
| Check for updates | 1 GitHub releases request | toast saying the check failed |

Each request answers a tap; nothing runs per item or per build, and the pages retry nothing.

## Tests

- `test/features/settings/`: upstream's page tests at the top level, then `providers/`, `utils/`,
  `data/`, `domain/`, `presentation/widgets/`.
- Fork, in the root `AGENTS.md` list: `presentation/widgets/user_persona_settings_test.dart` (render,
  search, latch, delete, display-tag dirty, reset and save, mode, icon removal, and the "select mode"
  group: chips, long press, select all, disabled actions, which actions ask, Undo, delete, a failure,
  opening from the gallery). Its Dio answers `{}` and records each request; the select mode tests
  count them and make them fail. The request rules themselves are in the profile folder's
  `providers/persona_bulk_actions_test.dart`. `presentation/widgets/deleted_personas_section_test.dart`
  (no request until Show, Retry, Restore, a long list in its box), with the request rules in the
  profile folder's `providers/deleted_personas_test.dart`. `presentation/widgets/persona_groups_settings_test.dart`
  (sections, folds, search, a chip, New group, "Select the personas in it", the Groups sheet's one
  request), with the request rules in the profile folder's `providers/persona_groups_provider_test.dart`.
  Also
  `test/core/deep_links/user_settings_deep_link_fork_test.dart`, through `test/core`.
- Fork, not in the list: `providers/quick_switcher_button_preferences_provider_test.dart`,
  `domain/guild/expressions/guild_emoji_list_order_test.dart`,
  `providers/guild/guild_emoji_list_order_provider_test.dart`,
  `test/shared/utils/emoji/fork_custom_emoji_name_order_test.dart`,
  `test/shared/utils/fork_image_upload_limit_test.dart` (tyne-chat/tyne#132),
  `presentation/widgets/user_applications_unsaved_fork_test.dart` and
  `presentation/widgets/guild/page_shell_unsaved_fork_test.dart`, with
  `test/features/ui/page_sheet/fluxer_page_sheet_unsaved_fork_test.dart` and
  `test/features/channels/presentation/settings/channel_settings_unsaved_fork_test.dart` (leaving with
  unsaved edits; helpers in `test/fork_support/unsaved_settings_pages.dart`). Upstream's
  `providers/guild/guild_emoji_settings_provider_test.dart`, whose expected order the fork changed
  under `// Fork:`, is not in it either.
- Not covered: a failed save, upload, single delete or `PATCH`; request counts outside select mode; a remote tag change; the
  accent default, the fork's time zone, the instance bio limit.
- After a change: the root list, `flutter test test/features/settings`, and the image-limit test if
  image checks changed.
