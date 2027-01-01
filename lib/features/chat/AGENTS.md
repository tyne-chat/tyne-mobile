# The chat feature

Everything about one open conversation: the message engine and list, the composer, the chat screen
with its header, search and sheets. It is upstream's design (about 110,000 lines, and the code
upstream changes most). The fork threads personas through it (sending, editing, reactions, typing,
mentions, the header) and adds inline timestamps and a few composer changes. Most fork code here sits
inside upstream's files, so read "Where the fork's code sits" before editing.

## Map

| Part | Folders | Start with |
|---|---|---|
| Messages: engine, data, list, rows | `providers/core`, `providers/messages`, `data`, `domain`, `presentation/widgets/{messages,message_actions,embeds,media,attachments}`, `utils/{messages,media,embeds,attachments}` | `ChatViewModel` (`providers/core/chat_view_model.dart`), `MessageRepository`, `MessageList`, `Message` |
| Composer | `presentation/widgets/{composer,pickers}`, `utils/composer`, `providers/{pickers,upload,slowmode}`, `presentation/menus` | `ChannelTextarea`, `ChatComposerColumn`, `CloudUploadController` |
| Screen, sheets, services | `presentation/{sheets,pages}`, `presentation/widgets/channel`, `providers/channel`, `services`, `utils/search`, `wallpaper` | `ChannelLayout`, `ChannelChatContent`, `ChannelChatPanel`, `ChannelHeader`, `services/composer_*` |

`services/` holds plain classes the composer owns (`ComposerMentionController`, `ComposerTextSession`,
`ComposerKeyboardSession` and others): created and disposed by their widget, not providers.

## The message engine

- **One `ChatViewModel`** (kept alive) holds the open channel's window of messages, plus up to four
  parked windows. A widget compares `state.channelId` with its own channel before trusting
  `messages`. `ChannelChatContent` calls `switchChannel`, and only while its channel is the active
  route (`activeChannelIdProvider`) and no shell popup is open.
- **Every write to `messages` carries a `MessagesOrigin`**
  (`copyWith(write: (messages: …, origin: MessagesOrigin.x))`). `MessageList` reacts per origin:
  follows the tail for new and own messages, reveals older pages gradually, re-anchors on a window
  swap. A write without an origin gets none of this.
- **`Message` is immutable.** A field that changes how a row looks must be in `isRenderEquivalent`,
  or `MessageTileCache` keeps showing the old row.
- **Realtime:** new messages are batched to the start of the next frame
  (`MessageRealtimeFrameBatcher`); reactions are written to Drift (`ReactionWriteBatcher`) and the view
  model re-reads the row.
- **Paging** (`MessagePaginationCoordinator`): at most `PumpBudget.maxRequestsPerPump` requests per
  pump, then a pause; a failed page parks that edge until the next scroll gesture. Identical page
  requests share one future.
- **The 400-message limit** (`kMaxLoadedMessagesHard`): a full list loads no further page until it
  trims, and upstream trims around the rows that are laid out, when a scroll comes to rest or after
  2 s without one. On the skeleton past the loaded messages no row is laid out, so the fork's
  `services/message_list/fork_skeleton_trim.dart` (a `part` of upstream's `detached_trim.dart`,
  called from `maybeTrimDetachedWindow`) keeps the 120 messages at that end and restarts paging
  (tyne-chat/tyne#633). Drop it once upstream trims there itself.
- **A deleted newest message:** the server's last-message pointer goes on naming it, and READY brings
  that back, so a pointer past the list's last message does not mean that something is left to load.
  `Pagination` asks the server (`deletedPointerPastTail`, `confirmProvisionalTail`). A kept
  answer must not outlive a deletion: the fork forgets the first one's "something is left" at once and
  the second one's "no" at a resync, and does not count messages the chat has dropped as deleted
  (tyne-chat/tyne#1313, tyne-chat/tyne#1314).
- **A jump inside the open channel** (`goToRepliedMessage`: a notification or link for the open
  channel, the jump to the first unread message, a reply preview) loads the page around its target.
  The server sends up to 25 newer messages, the target and up to 24 older ones, and does not make up
  for a short side, so only the older side says whether older messages remain:
  `forkAroundPageHasOlder` (`providers/core/fork_around_page.dart`, tyne-chat/tyne#199).
- **Opening at NEW** (upstream): `MessageList` anchors the first unread message at the middle and
  lowers it in a few settle passes, then never again. The fork's
  `services/message_list/fork_unread_open_fill.dart`, a `part` of upstream's
  `services/message_list/unread_open.dart` started from `_finishUnreadOpenSettle`, checks after every frame while the list
  stays in that layout. When nothing newer is left to load, it lowers NEW until the rows reach the
  bottom, measured from the slivers' layout extents because rows slide into place after a window
  swap (tyne-chat/tyne#495). Drop it once upstream refits the unread layout itself.

## Fragile: changing state while the list lays out

The list builds rows lazily during layout. Anything that marks a widget dirty while layout runs (a
scroll notification while the keyboard resizes the list, a row registering in
`didChangeDependencies`, a `setState` from a listener) lands mid-frame. Two failures were caught on
phones: a rebuild in the wrong build scope that detached the sliver being laid out (a null-check
crash, frozen list and composer), and a `LayoutBuilder` that lost a rebuild in release builds and
froze the panel on the previous conversation.

- Keep the scroll view's subtree inside `MessageListScrollViewBuildScope`
  (`messages/message_list_viewport.dart`).
- A layout builder whose subtree holds the message list must be a `RebuildSafeLayoutBuilder`
  (`lib/shared/widgets/`); `ChannelChatPanel` wraps the list and the composer in one.
- Never write provider state, call `setState` or notify listeners synchronously from the scroll
  handlers, a row's `didChangeDependencies`, or anything else that can run during layout. Defer to a
  post-frame callback that checks `mounted` (and, in `MessageList`, the anchor epoch).
- Regression tests: `presentation/widgets/messages/message_list_build_scope_test.dart` and
  `test/shared/widgets/rebuild_safe_layout_builder_test.dart`. Their control cases fail on purpose
  without the guard. The second is not in the nightly gate yet (tyne-chat/tyne#132): run it by hand.
- Unit tests cannot show a release-only freeze is gone: have the change tried on a phone (fast
  scrolling while the keyboard opens, opening a DM from a notification, jumping to a reply).
  `[LayoutBuilderRescue]` in the log names a widget written during layout.

## Fragile: modals and `await`s opened from a message row

`MessageListViewport` keys its subtree by `ValueKey<int>(anchorEpoch)`. When the list is anchored
at a jumped message rather than parked at the live tail (`!_parkedAtLiveTail`), hiding the soft
keyboard (`_scheduleUnderfillBottomReanchor`) or a `READY` full-recovery resync in Reduced Motion /
far-from-tail windows calls `_reanchor`, incrementing `_anchorEpoch` and unmounting every
`MessageItem` in place while sheets, context menus, or fullscreen media viewers opened from that row
stay mounted (tyne-chat/tyne#942, tyne-chat/tyne#943).

- Never pass a row's `BuildContext` or `WidgetRef` into a modal callback or read it after an
  `await` without guarding `mounted` / `context.mounted` / `ref.context.mounted`.
- Route sheets, context menus, chained pickers (`handOffFluxerSheet`), link actions, and fullscreen
  media reactions through `ForkMessageActionHost`, `ForkMessageActionSession`, and
  `forkResolveActionHostContext` (`presentation/widgets/message_actions/fork_message_action_host.dart`),
  which sit above `KeyedSubtree(ValueKey<int>(anchorEpoch))`.
- `dart run tool/fork_async_ref_lint.dart` and `tool/fork_safety_lint.dart` check fork code for
  unguarded post-`await` `WidgetRef`/`BuildContext` reads and widget/provider safety rules (reviewed
  upstream `--all` exceptions live in `tool/fork_lint_reviewed.json`); regression and end-to-end
  storm tests live in
  `presentation/widgets/messages/message_list_sheet_reanchor_fork_test.dart` and
  `presentation/widgets/channel/notification_tap_reaction_storm_fork_test.dart`.

## The composer

- **`ChannelTextarea`** is keyed by channel in `ChatComposerColumn`. When writing is impossible it
  renders a barrier instead (system DM, blocked user, no permission, announcement channel).
- **Wire text, not display text.** The field shows inline tokens (mentions, emoji, timestamp chips);
  `ComposerMentionController.toWireText()` is what is measured, stored as the draft and sent.
- **The send order** in `ComposerSendFlow.onSendPressed` (`services/composer_send_flow.dart`)
  matters: commands → slowmode → a lone `\\` → persona → `_confirmMentionsIfNeeded` (@everyone,
  large roles) → reset → `sendMessage`. Until the reset the composer still holds the text, so a
  second tap on Send reads it and sends it again: nothing before the reset may wait for a request
  (tyne-chat/tyne#882). The fork's steps change state on the device and leave their saves running.
- **Outside widgets reach the composer only through the pending providers**
  (`pendingEmojiInsertProvider`, `pendingGifSelectionProvider`, `pendingStickerSelectionProvider`,
  `pendingFavoriteItemSelectionProvider`, `pendingTimestampInsertProvider`), which `ChannelTextarea`
  consumes.
- **Autocomplete** re-checks its generation after every `await`; keep that when adding a source.
  Upstream skips its 300 ms typing debounce while the list is open and for a slash command's
  fields, so a source that asks the server waits for typing to pause itself: `_syncGifs` does,
  through `utils/composer/fork_typing_pause.dart` (one `GET /gifs/search` per pause,
  tyne-chat/tyne#911).
- **Stickers and saved media in the `:` list** (tyne-chat/tyne#777): with "Show stickers" and "Show
  saved media in expression autocomplete" on, up to five of each follow the emojis, as on the web.
  The rules are in `utils/composer/fork_expression_autocomplete_media.dart`, the rows in
  `composer_autocomplete_expression_media_fork.dart` (a `part`, called once from `_syncEmoji`). A
  pick sends at once and empties the composer, so they are listed only while it holds nothing but
  the query or a persona tag the send uses up, checked again on the pick, which takes the query out
  and hands over to the `/sticker` and `/saved` handlers. Local data only: no request per keystroke.
- **`:` straight after an emoji & "Add a space after emoji"** (tyne-chat/tyne#650): upstream opens the
  `:` list only at the start or after a space. `services/composer_emoji_trigger_after_emoji_fork.dart`,
  called once from `ComposerAutocompleteTrigger.detect` after upstream's emoji rule, opens it after an
  emoji too (an inline token, an emoji the app knows, a typed `:name:`), as the web app does. A token's
  character does not say what it is, so a `:` straight after a mention or timestamp chip opens it as
  well. When `spaceAfterEmojiPreferenceProvider` (`AccessibilitySettings.space_after_emoji`, field 2229)
  is off, `utils/composer/fork_emoji_composer_spacing.dart` — handed off from
  `ComposerMentionController.insertEmoji` and `ComposerAutocompleteFieldState._applyEmoji` — inserts
  picked and autocompleted emojis without adding leading or trailing spaces so adjacent emojis touch.
- **Uploads:** `CloudUploadController(channelId)` stages attachments; `claimForMessage` hands them to
  the send, which falls back to multipart if a pre-upload failed. When the server refuses a message or
  an edit because of one file, `lib/shared/utils/fork_file_not_sent.dart` names it, also after its
  author went to another channel or shared it from another app.
- **Files in an edit** (tyne-chat/tyne#293): an edit happens in the composer, so its files are the
  composer's. `ForkEditFileSaves` (`providers/core/fork_edit_files.dart`), called from
  `MessageEdits._commitMessageEdit`, adds them to the message,
  under the web app's rules (`InlineEditUploads.ts`): the edit stays open until they
  land, uploading from the composer (`prepareComposerFiles`) rather than a claim, so a failure loses
  nothing. Send does nothing while a save runs. Text typed or files added meanwhile stay for the next
  Send. Removing or changing a file being saved stops the save, and so does closing the edit, but
  not opening another. `editMessageWithFiles` names the attachments the message keeps, read when the
  upload ends: the server drops the rest. The limit on files is checked at Send, because the
  composer's checks count only the composer's files.
- **Keyboard (Android IME).** The space under the composer is shared by the keyboard and the emoji and
  attachment panels. `MobileKeyboardMetrics` and `BottomInputSlot` (upstream) resolve its height;
  `ChatComposerColumn` re-syncs the keyboard metrics on resume (upstream). The fork's part is in
  `android/…/ForkMainActivity.kt` (`MainActivity`'s base class), which replays the window insets
  when the window regains focus because Flutter can lose the last one (`android/AGENTS.md`). Check
  keyboard changes on a device: keyboard ↔ panels, the notification shade, recents.

## Personas in chat

- **Sending:** every send path calls `resolveOutgoingPersona`
  (`utils/composer/composer_persona_resolution.dart`): text, stickers, GIFs, memes, drops, and thread
  and forum-post creation. It matches tags against the persona selected for the channel
  (`latchedIdFor`), applies the side effects (moving the selection in `last` mode, clearing it on
  `\\`, re-pointing the channel's signals) and returns the text without its tag plus a local
  `personaData` map. A selection it moves changes on the device at once; its save
  (`PUT …/personas/channel-states/:id` with personas per channel) is not waited for. Only the persona's id goes on the wire (`persona_id`); the map just draws the
  pending row. Voice messages use the selection only.
- **Before the personas load** (tyne-chat/tyne#30): when the persona list, or with the per-channel
  scope the per-channel selections, has not loaded, a message that could go out as a persona waits
  for it (up to `kPersonaSendWait`, joining the load in flight): the account had personas when the
  list last loaded here (`MyPersonasNotifier.hadPersonas`), and a persona is selected in the channel
  or the text carries one of the account's tags as they were then (`knownTags`). If it still has not
  loaded, `resolveOutgoingPersona` returns null: the caller sends nothing and keeps what was typed,
  and a toast offers "Send anyway", which runs the caller's `onSendAsAccount` once as the account
  (`personaSendAsAccountOnceProvider`). Any other message, and every message on a device where the
  list never loaded, goes out at once as before. A leading `\` with a persona selected sends as the
  account without waiting. Forwards and Shift-drops are held without the action. The pill stays
  while the list is missing (`watchPersonaPillVisible`), so the selection can be changed back.
- **The # on the persona pill's corner** (tyne-chat/tyne#1355), as on the web, shows while personas are
  kept per channel, also in the new thread and new post sheets. It is cut out of the avatar in the
  colour behind the pill, so a pill placed on another background passes its `surfaceColor`.
- **Forwards** (the Forward sheet, tyne-chat/tyne#817): `forwardMessage` runs `resolveSheetForward` once
  per forward, with the sheet's pick or, without one, what the sheet shows (`defaultForwardAs`: the
  persona selected where the forward started, else the account). A tag in the comment decides for the
  forward and its comment and a `\` sends as the account, but like a pick it changes no channel's
  selection, even in "last" mode, and records one use. A forward that could go out as a persona waits
  for the list and is held, as above. A stored send keeps its persona, so a retry after
  a restart goes out as it did before.
- **The selection** comes from `features/profile` (`activePersonaProvider`, `latchedPersonaFor`). Threads
  and forum posts resolve against the parent channel (`personaChannelId`).
- **Editing:** `saveEditedMessage` runs `matchEditMessage`; a persona change is a `PATCH` with
  `persona_id` through raw Dio, because the SDK's `editMessage` is multipart. "Change persona" uses
  `MessageRepository.editMessagePersona`, also on a forward (one's own interactive message, not one
  still sending). Whether the composer offers Send during an edit is
  `utils/composer/fork_edit_sendable.dart`, one hook in upstream's `composerHasSendableContent`
  (tyne-chat/tyne#904): a tag with nothing after it counts as no text, so on a message with nothing
  else it is not offered, and on one with attachments or stickers an edit that leaves no text is,
  as it removes the text (and with a tag changes the persona).
- **Showing:** `Message` carries the persona fields from the server's `subprofile`;
  `MessageItem._forkFittedPersonaBadge` draws the account badge, handed to upstream's
  `MessageAuthorLine` as `forkTags` (full, icon only, or left out, so the name is never shortened and
  the timestamp never moves for it, tyne-chat/tyne#1351, #1362). Persona mention chips read your own personas, then the device's `known_personas` table (`knownPersonaProvider`): no request per
  row.
- **Reactions:** `resolveEffectiveReactionPersona` picks the persona whose signature emoji it is, then
  a tag in the composer, then the channel's selection. Removing a reaction sends `persona_id`, or `'0'`
  for the account.
- **Your reactions and React as… (tyne-chat/tyne#86):** both are
  `presentation/sheets/persona_reaction_sheet.dart`, with the rules from the web app's
  `features/persona/` in `utils/reactions/own_reactions.dart` (order taken once when a list opens,
  recents, search). A tap on a chip one of your identities reacted with
  opens "Your reactions" (one hook in `message_reactions_bar.dart`, `openOwnReactionsSheetOnChipTap`),
  which a quiet caret on the chip announces (`persona_reaction_chip_caret.dart`); only with the account
  setting `multi_persona_reactions` on and personas on the account (`multiPersonaReactionsProvider` in
  the profile folder). Rows toggle and the sheet stays open until Done. With the setting off,
  `toggleReaction` removes all of your own reactions on a tap of your chip (`_forkRemoveOwnReactions`,
  one `DELETE` per identity in turn, no retry), and React as… is one choice (`reactAsOnly`) that
  closes. Upstream's scrollable sheet keeps its resting height once anything in it was tapped, so the
  body grows it through the scroll controller's drag target when "React as someone else…" opens the
  full list (`_growToFit`).
- **Pinned emojis** (`features/emoji`, `emojiPinsProvider`, tyne-chat/tyne#140): pinned and unpinned
  from the emoji info sheet, for the account or for the persona the picker writes as. The picker's
  frequently used row starts with the account's pins, then the persona's, ahead of the ranking it froze
  when it opened (`_withForkEmojiPins` in `emoji_picker_content.dart`), so a pin shows at once. The
  quick reaction row starts with the account's pins (`quick_reaction_loader.dart`): it knows no
  persona. Deleting a persona drops its pins (`MyPersonasNotifier.removePersona`).
- **Persona mention autocomplete** asks `GET /channels/:id/persona-mentions` through
  `ChannelPersonaMentionCache` (15-minute cache per channel). Mention syncs are not debounced, so with a
  stale cache one keystroke can send two requests; failures are not cached. A fresh answer without a
  query that came back under its limit is the channel's whole list (`complete`), and a query nothing
  matches is then answered from it. Personas seen in the loaded messages only rank the list: other
  accounts' come only from the route, which applies their mention setting, and the account's own
  from `myPersonasProvider`, unless set to nobody (tyne-chat/tyne#652). Do not add callers, and
  count requests in a test if you change it (root `AGENTS.md`, "Network calls").

## Which copy of a message is newer (fork)

Copies of a message come as events, as answers to a send or an edit, and in pages, and not in the order
the server read them. Whoever wrote last used to win, in Drift and on screen, so a late answer or page
undid what an event had brought (tyne-chat/tyne#1284, #1286, #1402). The rules, taken from a TLA+ model
of one message (tyne-chat/tyne#1405), are the web app's too
(`fluxer_app/src/features/messaging/AGENTS.md` in `tyne`):

- **A copy with a lower `version` never replaces one with a higher.** The server sends `version` with
  every copy and raises it with every change. `ForkMessageNews` (`data/fork_message_news.dart`) keeps the
  newest copy of the last 1,000 messages it has heard of, in `MessageDao.forkNews`, so Drift, every pane
  and every list compare with the same one. The gateway handler hears each event before anything else
  sees it, and drops an update that is older; `MessageRepository` hears pages and answers.
- **An equal version is applied** when it comes as an event: reactions, poll votes and a renamed author do
  not raise it.
- **A page is caught up** with the events that came while it was on its way (`_forkCatchUpPage`), before
  it is stored and again before it is returned. So is a parked window when its channel opens again
  (`forkNewestCopies`).
- **My unanswered edits lie on top of the server's copy**, and are never mixed into it. `ForkOwnEdits`
  (`providers/core/fork_own_edits.dart`) keeps the server's text underneath, so that a refused edit
  uncovers what the server has now, not what it had when I began (tyne-chat/tyne#1410, #1411). An
  answer goes through `forkSettleEdit`.
- **What the server no longer has goes at a reload.** A window that ends after the newest message in the
  reload's pages holds messages deleted while the phone was away, or newer ones that came meanwhile.
  `forkFindGoneEnds` (`providers/core/fork_around_page.dart`) asks once for what comes after the page and
  removes what the answer does not name (tyne-chat/tyne#1409); the same for what comes before it
  (tyne-chat/tyne#1435). If only that question fails, for good, the reload shows its pages and removes
  nothing (tyne-chat/tyne#1421).
- **A send that a new session has overtaken is asked about.** Between a lost connection and READY its message can
  have been deleted, and no event says so any more. So `MessageRepository._forkOvertakenSend`
  (`data/fork_overtaken_send.dart`) asks the server for the message once before it believes the answer; "not
  found" counts as a MESSAGE_DELETE (tyne-chat/tyne#1413). A copy in Drift proves nothing: another
  request, asked before the deletion, can have stored it. If the server cannot be asked, the answer counts. Likewise
  `fetchMessage`, which looks up a send whose answer was lost, the quote above a reply and a poll's results,
  asks again when a new session has begun meanwhile, and "not found" for a send that the channel had a moment
  ago counts as a MESSAGE_DELETE (`forkFetchFoundSend`, tyne-chat/tyne#1446).
- **An answer does not store what is gone.** Between its arrival and the write a new session can begin and find
  the message gone. So `_persistSdkMessage` stores the answer to a send only in the session that it was asked in,
  and any other answer only over a message that is still stored; both are asked inside the write's transaction
  (`forkUpsertMessagesIfAllowed`, tyne-chat/tyne#1446). The page of the new session stores what is there.
- **Nor does news of a change.** The server can announce a pin after the deletion, and a phone that was away hears only
  of the pin. So a MESSAGE_UPDATE changes a message that is stored and adds none (`MessageDao.forkUpdateMessage`,
  tyne-chat/tyne#1475). The open list was right all the while; a restarted app first shows what Drift has.
- **A session is the limit of a comparison.** A restored database counts from lower numbers again. So
  READY forgets everything heard, and versions are not stored: a copy read from Drift has none, and
  gives way to an event of this session only.
- **Without versions** (Fluxer's servers, older Tyne ones) nothing counts as older: a page gives way to
  the events that came meanwhile, and an edit's answer falls back on edit time and content. Keep that
  path working: this app connects to other servers.

- **A list that asks for messages itself follows the same rules** (tyne-chat/tyne#1412): pins, search,
  mentions and the first messages of forum posts. `data/fork_answered_list.dart` has the steps: `mark()`
  before the request, `hearPage` with the answer, then `forkStoreAnswered` and `forkCaughtUpEntries`. An
  answer from before a new session does not count, and an open list asks again. A tap on an entry does
  not store the list's copy.
- **Mentions have one rule more**, as the server files a mention some time after it has announced the
  message: one that the gateway has told of in this session stays, also when an answer lacks it
  (`../notifications/data/fork_mention_feed.dart`). Do not narrow this to what came after the question.
- **Saved messages are the exception**: the server keeps a copy from the moment of saving, and an old text
  there is on purpose.

New code that stores or shows a message from a response goes through `MessageRepository`'s
`_persistSdkMessage` or `ForkAnsweredList`, or asks `forkNews` itself.

**To change one of these rules, change the model first** (`fluxer_app/formal/tla/Shown.tla` in `tyne`, for lists
`Lists.tla`; "Changing something" in the README beside it). `test/features/chat/providers/core/chat_view_model_shown_runs_fork_test.dart`
plays random orders of everything that can happen to a message on the real gateway handler, view model, repository and
database.
`test/features/chat/data/fork_answered_list_runs_fork_test.dart` does the same to the pins and the mentions.
With `SHOWN_OUT` they write them down, and `fluxer_app/formal/run.sh runs` in `tyne` says whether the models allow them;
the maintainers' check before a push does both.

## Which messages the list holds (fork)

News, pages, database writes, deletions and new sessions come in any order. Whatever the order, the list
must hold every message that the phone was told of between its first and its last one, in order; when it
says that nothing more comes at an end, nothing may be missing there; and no message may stay that the phone
heard to be deleted. The rules for that come from a model with a proof for any number of messages
(`fluxer_app/formal/phone-history/` in `tyne`, tyne-chat/tyne#1425; its README names each rule):

- **News goes to its place** (`utils/messages/fork_message_place.dart`): the server announces a picture
  after a text that was written later. Between two shown messages it goes in; above the list, or below one
  that ends before the newest, it comes with the page that is asked for next. The same for parked windows.
- **A page knows nothing of what the phone heard while it was on its way.** `ForkMessageNews.withTold` adds
  what was told and belongs there, before the page prunes the database and before it goes into the list
  (tyne-chat/tyne#1429). `withoutGone` takes out what was deleted, and `MessageDao.upsertMessages` does not
  store it (tyne-chat/tyne#1428).
- **A session has to see for itself.** READY does not tell what was deleted, edited or sent meanwhile. The
  notes in `message_segments` outlive the session, so while the phone is online they count only as far as
  `ForkSessionHistory` (`data/fork_session_history.dart`) has seen the stretch too, in this session
  (tyne-chat/tyne#1430). A page asked for in an earlier session is not stored, nor shared with one who
  asks in this one (tyne-chat/tyne#1436). News of an earlier session is not shown: the lists hear of it with
  the next frame, which may be long after in the background, so the gateway's handler notes when it came
  (`MessagePersistSnapshot.forkHeardAt`, tyne-chat/tyne#1464).
- **News after a gap is left out,** and the list says that there is more below: for the open list, for the rest
  of the same batch, and for a list that is put away (tyne-chat/tyne#1466).
- **A page that is on its way is shared only while no news of the channel has come** since it was asked for
  (`_forkShareOnlyWhatIsNew` in `data/message_repository.dart`, tyne-chat/tyne#1462). All else here relies on
  a page being no older than the question.
- **What was heard is written before the database is read** (`Pagination.forkWriteNews`): the gateway's
  writes wait a moment to go in one batch (tyne-chat/tyne#1431).
- **The channel's last message** is `MessageDao.forkLastId`, for pages (`Pagination.channelLastMessagePointer`)
  and for news (`currentLastMessageId` in the gateway's handler), not the column. That goes back when the last
  message is deleted, maybe past one that never came (tyne-chat/tyne#1432), and lacks what waits to be written
  (tyne-chat/tyne#1463).
- **A list that runs empty asks for the newest page** (`providers/core/fork_refill.dart`), once for each time
  (tyne-chat/tyne#1433). Upstream shows the start of the channel there.
- **A check after a lost connection is owed until it is done** (`providers/core/fork_owed_check.dart`,
  tyne-chat/tyne#1437, #1460). Upstream asks for one when something happens (READY, a visit, the end of a load).
  `ForkOwedCheck` looks at the state after every change: nothing loads or is scrolled, and what is shown is older than
  the last lost connection. So a load that loses its turn asks for nothing; upstream's did, and two of them
  could start each other without end (tyne-chat/tyne#1459).
- **A page drops the list from an earlier visit**, or deleted messages come back with it at the next one
  (`parkedWindows` in `MessageSync.refreshMessagesFromNetwork`, tyne-chat/tyne#1461).
- **While a window is put together from the database, news waits for it** (`armWindowSwap`), or the window is not
  used: one that is not put away yet hears of nothing (`_forkHasMissedNews`, tyne-chat/tyne#1438).
- **A deletion that the server refuses** brings the message back as the news has it by then, and only where the
  list reaches (`_forkPutBack` in `message_edits.dart`, tyne-chat/tyne#1440).

**To change one of these rules, change the model first.** `chat_view_model_history_fork_test.dart` in
`test/features/chat/providers/core/` has a case for each, and `chat_view_model_history_runs_fork_test.dart`
plays random orders on the real event handler, database, repository and view model, and looks at the list
after every step (`HISTORY_RUNS`, `HISTORY_SEED`). `chat_view_model_rules_fork_test.dart` has what no other test
noticed when the code of a rule was taken out, one place at a time. Some places stand in for each other, and a test
fails only without both: `forkWriteNews` before stored pages and `withTold`; `hasToldAfter` and the channel's last
message; `upsertMessages`, which leaves out what is gone, and `forkHearCreated`, which does not lift its ban. The
line in `ForkRefill.check` that drops the parked list is a spare one.

Known gaps: the register remembers the last 1,000 messages it heard of, and with more than 100 messages loaded, one
that came late right above the first is missed when the list claims the start of the channel.

## Where the fork's code sits

The largest fork edits inside upstream's lines, which conflict first when upstream changes them:

- `providers/core/message_sender.dart` and `providers/core/message_edits.dart`, where upstream split
  `chat_view_model.dart`: persona parameters on the send methods, rewritten `toggleReaction` and
  edit paths. `chat_view_model.dart` keeps their forwarders and hands persona updates to
  `fork_message_persona.dart`.
- `presentation/widgets/messages/message_item.dart`: the persona header and badge.
- `presentation/widgets/composer/composer_autocomplete_field_state.dart`: a persona block in the middle
  of `_renderMentionRows`.
- `services/composer_send_flow.dart`: the persona step in `onSendPressed` (`forkResolvePersonaSend`,
  `services/fork_persona_send.dart`).
- `services/composer_expression_insert.dart`: `_forkHandleGifSelection`/`_forkHandleStickerSelection`
  (backed by `utils/composer/fork_sticker_staging.dart`), which wrap upstream's handler bodies: an
  upstream fix to those handlers has to be carried over by hand.
- `presentation/widgets/composer/mobile_layout.dart`: the persona pill (`PersonaComposerPillSlot`).
- `services/composer_mention_controller.dart`: persona mentions and timestamp chips.
- `presentation/sheets/message_reactions_sheet.dart`: persona reactors.

The fork-owned files are easier to change: the persona pill and "sending as" row, the persona picker
and "React as…" sheets, the timestamp picker, `composer_persona_resolution.dart`,
`data/channel_persona_mention_cache.dart`, `data/persona_emoji_usage_store.dart`. When you touch an
upstream file above, move fork code out of upstream's lines where you can.

**A persona's emoji use** counts where upstream counts the account's (`SentExpressionUsage`): from
a message sent as the persona and from a reaction it adds, with upstream's keys, never when an emoji
is picked. `data/persona_sent_emoji_usage.dart` does it, called next to upstream's
`recordSentExpressions` (`MessageSender.forkRecordPersonaSentEmojis`, also from `Outbox`'s retry),
in `MessageEdits.toggleReaction` and in the forum post composer (tyne-chat/tyne#1178).

**Tracking links.** Before sending, `utils/messages/url_sanitization_utils.dart` (upstream's) passes
each link through `fork_tracking_url_sanitizer.dart` first: a port of the web app's
`TrackingUrlSanitizer.ts`, function for function, so a link sent from the phone is cleaned like one
from the web (tyne-chat/tyne#844). Its rules, `utils/messages/generated/fork_tracking_url_rules.dart`,
are generated from the web's `TrackingUrlRules.ts` in the `fluxer` submodule by
`dart run tool/gen_fork_tracking_url_rules.dart` (`--check` compares); the nightly rebase reruns it
after moving the submodule, and `fork_tracking_url_rules_fresh_test.dart` fails while they differ.
When upstream changes the web's sanitizer, carry the change into the port; a new rule field makes
the generator fail until both learn it.

## Tests

- `flutter test test/features/chat` covers this folder and is in the nightly gate. For layout changes
  add `test/shared/widgets/rebuild_safe_layout_builder_test.dart`.
- Paging and jump scenarios: `presentation/widgets/messages/fork_message_list_scenario.dart` runs the
  real list on the real chat against `GapServer` (`test/helpers/fork_message_gap_harness.dart`), whose
  pages arrive when the test lets them and whose `around` page is built as the server builds it.
  Upstream's `PaginatingAdapter` fills an `around` page up to the limit, which the server does not.
- Helpers: `test/helpers/composer_channel_textarea_harness.dart` (`pumpComposerChannelTextareaHarness`),
  `pump_fluxer_app.dart`, `open_test_database.dart`; the list has `message_list_test_harness.dart`.
- Persona tests live in `*_fork_test.dart` and `*persona*_test.dart` files next to upstream's.
- Reaction sheets: `presentation/sheets/persona_reaction_sheet_test.dart`,
  `presentation/widgets/messages/message_reactions_bar_fork_test.dart` and
  `utils/reactions/own_reactions_test.dart`, with fakes in `test/helpers/persona_reaction_fakes.dart`.
- Not covered: `changeMessagePersona`; a failing persona edit; the autocomplete's persona
  requests per keystroke; persona resolution for stickers, GIFs, memes and drops.

## Known differences and gaps

- Stickers stage into a pending slot when the composer has visible text (past any persona tag or
  `\` escape), attachments, an active edit, or a slash command (`forkShouldStageStickerSelection`);
  empty/tag-only/escape-only picks send immediately and clear the composer prefix, matching web.
  Sending an auto-sent GIF or meme still clears the draft, as upstream's app does (`tyne-chat/tyne#122`).
- The wide (tablet) layout has no persona pill; tags and the selection still apply.
- Persona side effects run before the @everyone confirmation, so cancelling it keeps them.
- A selected persona with `auto_tag_disabled` is dropped from text sends (tyne-chat/tyne#130).
