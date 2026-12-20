# The signal bar in the mobile app

The mobile half of the signal bar: a strip of emoji at the top of the composer. A tap lights a signal
or turns it off, as the account or as the persona the composer writes as; a long press lists who has
it on and lets managers turn one off or reset it. Mobile shows, toggles and moderates, and switches
the bar on or off in a DM (tyne-chat/tyne#743); the bar and the community switches are edited on
the web. Every file here is the fork's. What
the signal bar is, its data and events, the rules every client follows and where the web and mobile
clients differ are in the server guide, tyne-chat/tyne `fluxer_api/src/api/signal_bar/AGENTS.md`
(also under `fluxer/` when that submodule is checked out); read it first. The web client is
tyne-chat/tyne `fluxer_app/src/features/signal_bar/`.

## Where things are

| Concern | File |
|---|---|
| REST: twelve raw Dio calls | `data/signal_bar_repository.dart` |
| The device's copy: what is kept, the store, the start-up read (tyne-chat/tyne#645) | `data/signal_bar_snapshot.dart`; written by `providers/signal_bar_snapshot_writer.dart` |
| Models, hand-written parsers, `applySignalUpdate`, the summary's `withChannelUpdate` | `domain/signal_bar_models.dart` |
| The bar, each channel's entries, event routing, `affirmPersona`; the account's signals everywhere (`mySignalsProvider`) | `providers/signal_bar_providers.dart` |
| Signals everywhere: the sheet, its rows, the restore confirmation | `presentation/signals_everywhere_sheet.dart` |
| "Signals" in the profile menu and on your own profile | `presentation/signals_profile_menu_item.dart` (in upstream's `profile_tab_menu_sheet.dart`; `watchSignalsProfileEntryShown`), `presentation/signals_profile_row.dart` (under "Personas (N)" in the fork's `profile/presentation/widgets/persona_gallery_entry.dart`) |
| Hand-overs from the composer, the picker and sends | `providers/signal_persona_affirmation.dart` |
| The strip, rights, loading on entry, the details sheet, sizing | `presentation/signal_bar_strip.dart` |
| The DM switch in DM menus (tyne-chat/tyne#743) | `presentation/signal_bar_dm_menu_item.dart` (`signalBarDmMenuItems`), `ChannelSignalsNotifier.setDmEnabled` |
| Event routing by name | the `UnknownGatewayEvent` case of `core/gateway/gateway_event_handler.dart`, then `onSignalBarEvent` in `core/providers/gateway_provider.dart` |
| Strings | `signalBar*` and `signals*` keys in `l10n_fork/fork_*.arb` |

The SDK has a generated `SignalBarApi` and models, signals everywhere included; the app does not
use them and parses every shape by hand.

## Where the strip shows

- `features/chat/presentation/widgets/composer/channel_textarea.dart` mounts `SignalBarStrip`, except
  while a message is being edited: on phones first in the composer header (`_forkSignalBarStrip`;
  `_forkHeaderAlwaysOnMobile` keeps that header on every mobile composer), on wide layouts first in
  the `WideComposerFloatingBox` column.
- `channelId` is the open channel, thread or forum post; `guildId` comes from the channel list (`''`
  when the channel is missing there). `ChannelTextarea` is keyed by channel, so each switch builds a
  new strip.
- Where a barrier replaces the composer (a blocked user, no access, a system DM, an announcement
  channel) there is no strip.

## State

| Provider | Holds |
|---|---|
| `signalBarConfigProvider` (`SignalBarConfigNotifier`) | `SignalBarConfig`: `version` (-1 until known), `signals`, and the unused `guildId` and `canManage`; starts from the device's copy. `refresh()` shares the request in flight; `ensureLoaded()` (until the server has answered once since start) and `ensureVersion(v)` call it; a failure keeps the old state |
| `channelSignalsProvider` (`ChannelSignalsNotifier`) | every channel loaded this session or kept on the device, id to entries; instance fields outside `state`: `_disabledChannels`, `_confirmed` (answered since the last READY), `_loading` (requests sent since then), `_askedAt` (when each was last asked for since then, for the cooldown), `_recent` (load order, for the copy), `_wanted` (taps waiting for an answer), `_expected` and `_checks` (accepted writes to see on the strip, and one timer per channel), `_refusedRepoints` (per channel, the last re-point that did not take and when) |
| `mySignalsProvider` (`MySignalsNotifier`) | `MySignalsState`: the summary from `GET /users/@me/signals` (from the device's copy, or null, until loaded) and `busy`. `ensureLoaded()` loads once, again after READY (`markStale()`, which `ChannelSignalsNotifier.invalidate()` calls), and after a failure not again for a minute (`kMySignalsRetryDelay`); `refresh()` shares the request in flight |
| `signalBarCollapsedProvider` (`signal_bar_collapsed_provider.dart`) | the caret: one value per account on this device, for every channel, in `SharedPreferences`, not synced. It watches the account, and the strip watches it before it has anything to show, so the value is in before a collapsed bar could appear open |

- A channel is on when it is in the map and not in `_disabledChannels`. An unknown channel is off,
  so the strip stays hidden until its GET returns, unless the device kept it.
- **Confirmed** means the server answered for the channel since the last READY. Until then the strip
  shows the device's copy, or what was loaded before READY, as it is (tyne-chat/tyne#644, #645).
- The three providers are not `autoDispose` and do not watch the account; each listens to
  `currentUserIdProvider` and, on a change, starts again from the new account's copy. READY drops
  nothing (`invalidate()` and `refresh()` in `onReady`), and nothing calls `ref.invalidate` on them.
- **An answer that comes back too late is dropped:** the bar and the summary note, when they ask,
  the account and a `_generation` that every build and account change bumps (a channel's load notes
  `_account` and `_session`). An answer after disposal, an account change or a rebuild writes
  nothing, and an account change forgets the shared request, so the new account asks for its own
  (tyne-chat/tyne#1020).
- **The device's copy** (`data/signal_bar_snapshot.dart`): per account under
  `signal_bar_snapshot_v1_<user>` in SharedPreferences, not synced: the bar, the enabled flag and
  entries of the 50 channels loaded last (`snapshotChats`), and the summary. `main.dart` loads the
  preferences at start (`preloadSignalBarSnapshots`), so the providers read the copy synchronously as
  they are built and a strip draws it on its first frame. `signalBarSnapshotWriterProvider` (started
  by the first strip) writes it a second after a change, once per burst. Sign-out and
  "Remove account" drop it (`forkForgetAccountOnDevice`); an account switch keeps each account's own. An unreadable copy is
  ignored.
- `SignalEntry` keeps the user's id, `username`, `global_name` and avatar hash, and the persona's id,
  name and avatar hash, parsed by hand with hard casts. `applySignalUpdate` replaces an account's
  entry in place or appends it, so the server's order holds.

## Flows

- **Loading.** `_loadChannelIfNeeded` runs after the first frame and on a channel change (both
  *entering* the channel), on any change of the bar, and when the channel stops being confirmed
  (READY). It asks `shouldLoad`, which sends nothing while the bar has no signals, while a GET for
  that channel sent since the last READY is in flight, or when one went out less than
  `kSignalChannelRefetchCooldown` (10 s, the web's `FRESH_CHANNEL_ANSWER_MS`) ago, whatever its
  answer. Otherwise it loads a channel that is not confirmed, and, on entering, one that is: a
  session can miss events (tyne-chat/tyne#313), so a chat entered again is asked for again
  (tyne-chat/tyne#447). READY clears the cooldown.
  `loadChannel` replaces the entries and the flag and calls `ensureVersion(bar_version)`, and answers
  `current`, `outdated` or `failed`. An answer to a request sent before the last READY updates the
  copy without confirming it (the strip asks again), and is dropped if a newer answer already
  confirmed the channel; one sent before an account change is dropped. A failure stores nothing.
- **Events.** `handleSignalBarGatewayEvent` routes the three events. `CHANNEL_SIGNAL_UPDATE`:
  `ensureVersion`, then the change for a loaded channel. `CHANNEL_SIGNAL_BAR_UPDATE` off marks the
  channel off and empties it; on marks it on and stores an empty list for a channel never loaded,
  which then counts as loaded. `SIGNAL_BAR_UPDATE`: `ensureVersion`.
- **Writes.** Lighting is not optimistic. `deactivate` and `removeUser` remove the entry first;
  `reset` waits for the event. A failure (`on Exception`) refetches the channel once. Re-pointing
  shows at once ("Signals and personas").
- **Checking accepted writes** (tyne-chat/tyne#729). After the server accepts `activate`,
  `deactivate` or a re-point that changed the channel, the notifier remembers what it now holds for
  each signal written (`_expected`; after a re-point, every signal it sent, lit as the new persona)
  and, `kSignalWriteEventWait` (2 s) after the channel's last accepted write, compares it with what
  the strip shows. If the entry is missing, names another persona, or is still there after turning
  off, it loads the channel once, unless a GET is on its way. A write sent for the same signal drops
  the older expectation; a channel not loaded, a READY or an account change drops the checks.
  Without this, a missed `CHANNEL_SIGNAL_UPDATE` left the signal unlit, and every further tap was a
  PUT for a signal already lit as that persona, which the server answers with no event.
- **The DM switch** (`setDmEnabled`, tyne-chat/tyne#743): `PUT /channels/:id/signal-bar`. The 204 is
  the switch's new state, so it shows at once through `handleEnabledUpdate`, as its
  `CHANNEL_SIGNAL_BAR_UPDATE` would (the web waits for that event; the server sends none when the
  switch was already so). Switching on a chat not loaded loads it instead, since it may already have
  signals lit. A failure loads the chat once. No toast, as on the web.
- **Lighting.** A tap on an unlit signal lights it as `composerSignalPersona`: `previewPersona` over
  the open composer's text and attachments, with the channel's selected persona (`latchedIdFor`).
  Before personas load, that is the account.
- **Taps on an unconfirmed channel** (`want`): remembered as the state wanted per signal, with the
  persona taken at the tap, the last tap winning. Turning off still shows at once; lighting waits
  for the event. With the channel's answer, only what differs from it is sent; after a failed answer,
  everything as it is. A tap with no GET for the channel on its way sends one.

## Signals everywhere

The design, routes and server rules are in the server guide (tyne-chat/tyne#223); the web client
has the same panel.

- **The strip's end:** a full-height divider, then the globe and the caret, side by side while the
  signals fit on one row beside that pair and stacked over each other otherwise
  (`signalBarEndLayout`, which tries the pair first so the choice does not flip). Collapsed with
  nothing lit in the chat, only the caret is left. The globe's badge counts the summary's chats:
  brand colour, grey at 0, nothing until loaded.
- **Sizes:** 6 dp between signals and 26–48 dp per signal, so sixteen signals make two rows of
  eight on a phone (`signalBarSignalSize`; not yet checked on a device).
- **Sheet** (`SignalsEverywhereSheet.show`, the same from the globe and the profile menu): "Set
  everywhere (N chats)" over the signals ticked `everywhere`, N being the chats listed below, Turn all off
  and Restore…, then every chat the app knows (the DM list, or the local database with a community
  the account is in), newest first: icon (the person in a DM; the community with the channel type
  in the corner), bold name, community or Direct message / Group DM on a second line, and the
  chat's signals in columns against the right edge, as large as the icon and animated, as lit
  signals on the strip are. The tiles are larger than the icons (52 dp) and still. A tap on a row
  closes the sheet and opens the chat; a tile or Turn all off acts and closes the sheet (Chiara,
  2026-11-11); a long press on a row offers "Turn off signals" for that chat
  (`MySignalsNotifier.turnOffChat`, through `ChannelSignalsNotifier.withdrawOwn`) and the sheet stays
  open. A tile changes only the listed chats, never the open one besides (Seraphim,
  tyne-chat/tyne#995); each keeps the persona of its newest signal.
- **Restore…** loads the preview (one GET), then a `FluxerConfirmSheet` with what the last change
  was and when, every chat with what is on now and after (`SignalsRestorePreview`; past ten the
  rows scroll under a separate heading table, with fixed column widths keeping the two in line),
  and the chats left out.
- **Your profile:** `SignalsProfileRow` under "Personas (N)", in the same section, with how many
  chats have your signals on; shown by the same rule as the menu item.
- **Profile menu:** `SignalsProfileMenuItem` after the status row of `ProfileTabMenuSheetBody`,
  shown while the account has a signal on anywhere (every chat the server lists) or Restore has
  something to put back. The summary loads with the bar (`SignalBarConfigNotifier`), after READY
  too, so the item works before any strip has mounted. The
  wide layout's user popout (`shell/presentation/user_area_popout.dart`) has no such row yet.
- **Events:** `handleChannelUpdate` passes every `CHANNEL_SIGNAL_UPDATE` to the summary before it
  looks at loaded channels, so the summary follows chats the strip never loaded. A channel switched
  off drops out of the summary (`dropChat`), since the server clears it without a signal event.
- **Counting:** the badge counts `knownSignalChatIdsProvider`, the chats the sheet can show, which
  also keeps their database lookups warm for its first frame; Turn all off goes by every chat the
  server lists, so signals left in chats the app cannot show (tyne-chat/tyne#305) can be cleared.
- **Opening a chat** from the sheet navigates while the sheet is still open and then closes it:
  the navigation reads providers after its own waits, through the sheet's `ref`.
- The bar editor is web only, and so is the `everywhere` tick.

## Signals and personas

`ChannelSignalsNotifier.affirmPersona` is the one place that re-points: the account's own entries in
a confirmed channel whose persona differs change locally at once, and one
`PUT /users/@me/signals/persona` with `channel_ids: [channelId]` re-points them all on the server,
in place (tyne-chat/tyne#310). It names only the channel where the person did something, though the
route takes up to 200. `persona_id` is always in the body, null for the account: the server answers
400 without the key. The route counts toward the toggle bucket. Callers go through
`affirmSignalPersona` or `affirmSignalPersonaData`, which take a `SignalProviderReader` (the
`ref.read` of a widget or of a notifier).

- **Accepted** (the channel in `changed_channel_ids`): checked for as any accepted write; the event
  carries the entries under `added`, the persona the strip already shows.
- **Did not take**: refused (400, 404, 429, offline), or accepted with the channel not in
  `changed_channel_ids` (the server already had them so, has them no longer, or the account may not
  light there). The strip may then show what the server does not hold: the channel is asked for
  once (not when a GET for it is on its way), and that channel and persona go in `_refusedRepoints`.
  For `kSignalRepointRetryDelay` (10 s, by `clock`) a change of text as that persona there sends
  nothing and re-points nothing locally, so the answer, which brings the old persona back, stays on
  screen. A different persona, or the same after 10 s, is sent. READY and an account change forget
  it.

| Action | Caller |
|---|---|
| typing | `ChatViewModel.updateMessageText`: every non-empty change, not while editing, not while the composer may not send, not while a tag is half typed (`isUnfinishedPersonaTag`) |
| a pick in the persona picker | `PersonaPickerSheet._affirmPick`, given `signalChannelId` by `PersonaComposerPill` |
| a send | `resolveOutgoingPersona` (`chat/utils/composer/composer_persona_resolution.dart`), which every send path calls; a thread or post not created yet passes no channel and changes nothing |
| a voice message | `ChatViewModel._sendVoiceMessageInner` |

Opening or loading a channel re-points nothing, and neither does a selection made elsewhere.

## The DM switch

`signalBarDmMenuItems(ref, dm)` returns `SignalBarDmMenuItem` ("Turn on signal bar" / "Turn off
signal bar", the web's `SignalBarDMMenuItem` wording) as a list to spread into a menu group, so a
hidden item leaves no empty row and divider. Shown, as on the web, to anyone in a DM or group DM
(tyne-chat/tyne#265) while the instance has a bar; not in personal notes or the system DM, where no
composer shows the strip. The bar is read when the menu builds. The item asks for the chat as
entering it would (`shouldLoad(entering: true)`) so its label follows the server; a chat not loaded
counts as off meanwhile. A tap closes the menu, then sends the switch.

| Menu | Where |
|---|---|
| The DM list's long-press sheet | `_DmBottomSheet` in `features/dm/presentation/widgets/dm_list.dart`, after Mute, as on the web; no icon, like the Mute row |
| More in the DM's details (the chat header) | `_showDetailsMoreSheet` in `features/chat/presentation/sheets/channel_details_more_sheet.dart`, after Pin, with a switch icon (`showIcon`) like its neighbours, closed through the sheet's `close` |

## The strip

- **Visible** when the bar has signals and the channel is loaded and on.
- **Rights:** `canToggle` is `canSendMessages`, `true` while unknown; without it taps do nothing.
  `canReset` is `guildId.isEmpty`, or Manage Community in `guildPermissionsProvider`.
- **Collapsed** (the caret): only lit signals stay, laid out and sized as their own set; with none lit,
  only the caret is left.
- **Display:** unlit signals in greyscale; at most three badges, then `+N`. A badge is
  `FluxerAvatar.user` with the account's `userId`, so a persona's avatar hash resolves under that
  account's avatars, and a persona without one shows the account's default avatar. `displayName` is
  the persona's name, else `global_name`, else `username`.
- **Long press** opens `SignalDetailsSheet` for everyone. With `canReset` its rows turn one person off
  (one's own through `deactivate`, others through `removeUser`) and a last row resets the signal.
- **Size:** `signalBarSignalSize` keeps 40 dp while one row holds every signal; past that it picks
  26–48 dp so that no row is less than half full, fewest rows first, then nearest 40. Signals sit
  6 dp apart.
- `SignalBarView` reads no providers and is tested alone. `SignalBarStrip.build` watches no composer
  state, so typing does not rebuild it.

## Network calls

`RetryInterceptor` replays a GET, PUT or DELETE up to 3 times after a connection error, a timeout or a
503, never a 429; after a 429, `RateLimitInterceptor` answers that method and path locally until
`retry_after`. Counts are before retries. Without a bar, only bar GETs go out.

| Action | Requests |
|---|---|
| READY | 1 bar GET and 1 `GET /channels/:id/signals` for the open channel; others are fetched when next opened. The strip keeps showing what it had meanwhile |
| Start | none for the device's copy (read from the preferences start-up loads); the strip then asks as on a first mount |
| A tap on an unconfirmed channel | nothing until the channel's answer, and 1 channel GET if none is on its way; then 1 PUT or DELETE per signal only if the answer differs (as it is after a failed answer) |
| Opening a channel | 1 GET, bar on or off, unless a GET for it is on its way or went out less than 10 s ago (whatever its answer): switching A → B → A → B within 10 s is 2, and each chat entered again after 10 s is 1 more (tyne-chat/tyne#447). A thread or forum post: 1 failing GET at most every 10 s |
| Typing, a pick, a send, a voice message | none, unless own lit signals in that channel name another persona: 1 `PUT /users/@me/signals/persona` for all of them. If it does not take, 1 channel GET (none while one is on its way), and nothing for that channel and persona for 10 s; with every request failing, nothing more until the persona changes, as the strip keeps showing it. Accepted, the 2 s check as for a tap |
| Tapping a signal | 1 PUT or DELETE, and 1 channel GET if it fails; if it succeeds and the strip does not show it 2 s after the last such write in that channel, 1 channel GET for all of them (none with the event in time; none if that GET fails) |
| Opening a DM's long-press menu or its More sheet | with a bar: 1 channel GET for the DM, by the opening-a-channel rule (none within 10 s of the last) |
| "Turn on/off signal bar" | 1 PUT; 1 channel GET if it fails, or when switching on a chat not loaded; nothing more after a failure |
| Long press | none; "Turn off" or "Reset": 1 DELETE, and 1 channel GET if it fails |
| READY, then the first strip | 1 `GET /users/@me/signals`; after a failure, none for a minute |
| Opening the signals sheet | 1 summary GET; a tile or Turn all off: 1 PUT, Restore: 1 preview GET and, confirmed, 1 POST; 1 summary GET after a failed change. Nothing is sent while a change is on its way |
| A row's "Turn off signals" | 1 DELETE per own signal in that chat, all at once; if any fails, 1 summary GET and 1 channel GET (when loaded) |
| `SIGNAL_BAR_UPDATE` (one copy per community) | 1 bar GET when the version is newer; later copies share it or find it current |

A failed bar GET is tried again by the next strip mounted, with no cooldown. A failed channel GET is
tried again at the next mount or bar change at least 10 s after it was sent, or by a tap
(`want`). Neither repeats on rebuilds.

## Rules and traps

- Re-point only through `affirmPersona`, and only for something done in that channel. Never from
  `build` or a listener: a selection made on another device would move the open channel's signals.
  It does nothing in an unconfirmed channel.
- Keep `SignalBarStrip.build` free of composer state: read the composer at the tap.
- Selectors use `isEnabledIn(snapshot, id)`; reading `state` inside a selector trips a Riverpod
  assertion.
- Follow every change to `_disabledChannels` or `_confirmed` with a new `state`, or the selectors
  (`isEnabledIn`, `isConfirmedIn`) do not re-run.
  Before anything calls `ref.invalidate(channelSignalsProvider)`, clear `_disabledChannels` in
  `build()` (root `AGENTS.md`, "Reset instance fields in kept-alive notifiers").
- `composerSignalPersona` reads the open composer's text, whatever `channelId` it is given.
- A change in the server's shapes lands in `signal_bar_models.dart` by hand.

## Known gaps

- `canReset` treats every DM, group DMs included, and any channel missing from the channel list as
  manageable. The server refuses a group DM member who is not its owner: the entry vanishes, then
  comes back with the refetch (tyne-chat/tyne#312).
- An event the session misses stays missed while the chat stays open: only entering it again (after
  10 s), a READY or one's own write (the 2 s check) asks for it again (tyne-chat/tyne#447, #313).
- A GET answer sent before one's own write and arriving after it can show the old state; the 2 s
  check corrects one's own signals, not other people's.
- Threads and forum posts mount the strip and send a GET the API refuses with 400 (tyne-chat/tyne#309).
- Re-pointing needs a server with `PUT /users/@me/signals/persona` (tyne-chat/tyne#310). One
  without it answers 404, so every re-point there costs 1 PUT and 1 GET, at most every 10 s per
  channel and persona, and never sticks.
- A re-point that did not take, with its GET failing too, leaves the strip showing the new persona,
  which the server does not hold, until the channel is next answered.
- A selected persona with `auto_tag_disabled` is dropped by the matcher (tyne-chat/tyne#130), so
  signals light and re-point as the account.
- A malformed event payload throws out of the hand parsers, and the gateway handler does not catch
  it (`lib/core/gateway/AGENTS.md`).

## Where this code hooks into upstream files

- `core/providers/gateway_provider.dart`: the import, two lines at the top of upstream's `onReady`
  (no `// Fork:` comment), the `onSignalBarEvent:` argument.
- `main.dart`: the import and `preloadSignalBarSnapshots()` after the fork's Measure line in the
  settings step.
- `features/auth/providers/account_manager_provider.dart`: the import and one line in `signOut` that
  drops the account's copy.
- `core/gateway/gateway_event_handler.dart`: the `onSignalBarEvent` parameter and field, and the
  routing branch in the `UnknownGatewayEvent` case, shared with personas.
- `channel_textarea.dart`: the import; `_forkSignalBarStrip` and `_forkHeaderAlwaysOnMobile` at the
  end; `|| _forkHeaderAlwaysOnMobile` and two lines in the mobile header; ten lines in the wide
  column, which could be one `_forkSignalBarStrip` call.
- `chat_view_model.dart`: one call each in `updateMessageText` and `_sendVoiceMessageInner`, inside
  the fork's persona blocks.
- `profile/presentation/sheets/profile_tab_menu_sheet.dart`: the fork import and one
  `SignalsProfileMenuItem` line after the status item.
- `features/dm/presentation/widgets/dm_list.dart`: the import in its fork group and one
  `...signalBarDmMenuItems(ref, convo)` line, under a `// Fork:` comment, after Mute in
  `_DmBottomSheet`.
- `features/chat/presentation/sheets/channel_details_sheet.dart`: a `// Fork imports.` group with the
  import (before the `part` lines); its part `channel_details_more_sheet.dart`: one
  `...signalBarDmMenuItems(ref, dm, showIcon: true, close: close)` line, under a `// Fork:` comment,
  after the DM's Pin item.
- Fork-owned files: `composer_persona_resolution.dart`, `persona_picker_sheet.dart`,
  `persona_composer_pill.dart`.

## Tests

- `test/features/signal_bar/signal_bar_snapshot_test.dart` (tyne-chat/tyne#644, #645): READY keeping
  channels unconfirmed, older answers, no re-pointing while unconfirmed, the device's copy (seeding,
  50 chats, one write a second after a burst, account switch, sign-out), remembered taps with
  request counts, and the first tests that mount `SignalBarStrip` (the copy on its first frame,
  staying on screen across READY).
- `test/features/signal_bar/signals_everywhere_test.dart`: the summary's parsing and events, one
  request per action, the busy guard, the minute's wait, READY, where the globe goes, the badge, the
  collapsed strip, the sheet's tiles, rows, columns and taps.
- `test/features/signal_bar/signal_bar_refetch_test.dart` (tyne-chat/tyne#729, #447): the check after
  accepted writes (a missed event, a PUT the server answers with no event, a burst, failures, a
  channel not loaded, READY, a turned-off signal brought back), `shouldLoad` and its cooldown, and
  strips switched back and forth counting GETs, also with every request failing. Requests go through
  the real repository to `signal_bar_server_fixture.dart`, a recording Dio adapter that answers the
  routes and sends no events.
- `test/features/signal_bar/signal_bar_repoint_test.dart` (tyne-chat/tyne#310): one PUT for forty
  own signals, the body, nothing when nothing is stale, a refusal (one GET, then nothing for 10 s
  for that persona, another persona sent), every request failing, accepted with nothing changed,
  READY and an account change, and the 2 s check after an accepted re-point. Through the real
  repository to `signal_bar_server_fixture.dart`, which answers the route as the API does.
- `test/features/signal_bar/signal_bar_dm_switch_test.dart` (tyne-chat/tyne#743): `setDmEnabled`
  (on, off, the event as well, a chat not loaded, failures) and the menu item (when it is left out, a
  group DM, the GET on opening and its cooldown, the tap, every request failing), counting requests.
- `test/features/signal_bar/`: `signal_bar_providers_test.dart` (a fake repository that records
  calls: parsing, in-place replacement, version refetch, the enabled flag, local removal, the scope of
  `affirmPersona`, loading never re-pointing); `signal_persona_affirmation_test.dart`;
  `signal_bar_repository_test.dart` (each call's method, path and body; the re-point's null
  persona);
  `signal_bar_collapsed_provider_test.dart` (restarts, accounts, a read that lands late); `signal_bar_view_test.dart`
  (`SignalBarView`, `SignalDetailsSheet`, the size table).
- `test/core/gateway/event_handler_missing_events_fork_test.dart`: the three events reach
  `onSignalBarEvent` unparsed.
- The nightly gate runs every test under `test/` since tyne-chat/tyne#132, this folder included.
- Not covered: the strip's rights and the lighting persona; what the hand-overs do to signals.
- After a change: `flutter test test/features/signal_bar` and the gateway test above. If a hand-over
  moved, also `test/features/chat/composer_persona_resolution_test.dart`,
  `voice_message_persona_test.dart`, `presentation/sheets/persona_picker_sheet_test.dart` and
  `test/features/profile/persona_per_channel_test.dart`. Then the root list.
