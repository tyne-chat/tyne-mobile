# Tyne mobile architecture

How the Flutter app is put together: its layers, how it starts, where state lives, how the main flows
run, and where the fork's features sit. Read it before changing something that crosses folders. Rules
for making changes are in `AGENTS.md`; folders with traps of their own have an `AGENTS.md` too (listed at
the end). When a change makes this file wrong, fix it in the same commit.

Paths are from the repository root. Upstream (Fluxer's `flutter_client`) renames and moves files often:
trust a class or folder name more than a file path, and check before relying on either. Checked against
the code on 2026-10-17. The server side is described in tyne-chat/tyne's `ARCHITECTURE.md`.

## The app

The Flutter client of Tyne (package `fluxer_app`) for Android and iOS; upstream's desktop code paths
exist but are not shipped. The shipped build is the `canaryUnifiedpush` release flavour, given Tyne's
identity (`chat.tyne.app`, the `tyne://` scheme, the name from `tool/dart_defines/canary.json`). Android
APKs are published as GitHub releases of this repository, which the app's own updater installs; iOS
builds go to TestFlight from a GitHub workflow.

Layers, bottom up: the generated **SDK** (`dart_sdk/`, package `fluxer_dart`), **core** (`lib/core/`:
session, transport, storage, routing), **features** (`lib/features/<area>/`), **shared** (`lib/shared/`:
helpers several features use), and local **packages** (`packages/`: markdown, Android notifications).
Dependencies mostly point down, with known exceptions: `core/providers/gateway_provider.dart` imports
42 feature files (3 of them the fork's) to route events, and `shared` imports feature code in about half
its files.

## Layers

**SDK (`dart_sdk/`).** Generated from the server's OpenAPI spec: one API class per tag
(`lib/<tag>/<tag>_api.dart`), the models (`lib/models/`) and `FluxerClient`. Hand-written only in
`lib/gateway_client/` (exported by `lib/gateway.dart`): `GatewayConnection` (WebSocket with zstd,
heartbeat, resume) and `EventParser`, which turns frames into typed `GatewayEvent`s and anything else
into `UnknownGatewayEvent`. A missing or wrong type is fixed in the server's schema and regenerated
(`dart_sdk/AGENTS.md`).

**core (`lib/core/`):**

| Folder | What it holds |
|---|---|
| `api` | two Dio clients with their SDK clients: `fluxerDioProvider` for the signed-in session and `authFluxerDioProvider` for sign-in; interceptors for auth, retries, rate limits, captcha and sudo; the fork's `X-Tyne-Call-Site` header |
| `account_sessions` | the loaded accounts, each an `AccountSession` with a `ProviderContainer`, a database and navigator keys of its own (`AccountSessionsController`): one at a time, or more with account tabs on. `sessionAccountIdProvider` names a container's account |
| `instance` | which instance the app talks to: `InstanceConstants`, `InstanceEndpoints`, discovery from `/.well-known/fluxer`, the runtime config. The instance's limits are read in `core/limits` |
| `providers` | app start-up (`appStartupProvider`), the session's bindings, the gateway connection and event listener (`gateway_provider.dart`), app lifecycle |
| `gateway` | `GatewayEventHandler`: one `switch` over 82 event cases that writes Drift and calls about 57 callbacks; `GatewayEventDispatcher`, a serial queue that typing events skip; ephemeral state (typing, voice states, calls) |
| `database` | Drift: `FluxerDatabase`, one file per account, with its tables and DAOs, upstream's numbered migrations and the fork's `fork_schema.dart` (below); `DeviceDatabase` (`device/`), one per install: stored accounts, push registrations, local settings |
| `router` | go_router (`fluxerRouterProvider`): a `redirect` that re-runs on eight providers (auth, start-up, gateway ready, splash, account switch…), a shell route around `AppLayout` with the home, favourites and channel routes; `CurrentUserId` and `AuthState` live here |
| `push` | push: `ApplePushService` on iOS always; on Android `PUSH_PROVIDER` chooses, and the shipped build uses UnifiedPush |
| `synced_preferences` | settings synced through the account: protobuf fields in a base64 blob in the user settings |
| `permissions` | channel permissions from READY's member and roles, cached per channel |
| `observability` | Measure telemetry and error hooks (the logger itself is `lib/core/talker.dart`) |
| `updater` | the fork's in-app updater for the Android APK (GitHub releases) |

**features (`lib/features/<area>/`).** One folder per area, usually split into `presentation/`,
`providers/`, `data/`, `domain/`, `services/` and `utils/`. The largest is `chat` (the message engine,
list, composer and chat screen; it has its own `AGENTS.md`), then `settings`, `ui` (the widget kit, plus
the media viewer and call UI pieces), `voice`, `guilds` and `channels`. `shell` is the frame around every
screen: layouts, the drawer, Back handling, the splash and reconnecting screens. `profile` holds the
fork's persona domain.

**shared (`lib/shared/`).** Name and avatar resolution (`GuildUserDisplay`), member fetching
(`GuildMemberHydrationService`), the markdown adapter, links, gestures, and
`RebuildSafeLayoutBuilder`, one of the message list's layout guards.

**packages (`packages/`).** `fluxer_markdown` renders the markdown AST as widgets;
`fluxer_markdown_native` builds the server's Rust parser from the `fluxer/` submodule
(`fluxer_common/js/fluxer-markdown-parser/rust` in tyne-chat/tyne, `packages/markdown_parser/rust`
before upstream's move of 2026-12-13) through a native-assets build hook and binds it;
`fluxer_android_notifications` backs notifications and the sound check; a `unifiedpush_linux` stub.

## Start-up

1. `main.dart` picks the account to open from the device database, opens its `AccountSession` (or a signed-out
   one), restores its instance and starts `appStartupProvider` without waiting, then `runApp(FluxerApp)`.
2. The router holds `/loading` (`SplashScreen`) until start-up, READY and the unread counts allow it to
   leave (`splashExitAllowedProvider`).
3. `AppStartup` reads the container's account. Without one it goes to `/login`; signing in stores a
   session (`AuthRepository`) and opens the account's own container.
4. With a session it sets the token and `currentUserIdProvider`, binds the gateway (connects when the app
   is in the foreground) and its event listener, and fetches the current user. A 401 from the stored
   instance moves on to the next stored account.
5. READY rewrites the account's data in Drift in one transaction (messages are kept for the same
   account), marks the gateway ready, bumps the full-recovery counter (which empties typing, voice and
   call state), and the fork reloads personas, empties every channel's signals and refetches the bar
   (the open channel's strip then refetches its channel). Deep links and notification taps waiting
   since launch are handled at the end of a successful restore.

On Android, `main` also runs without a screen. A push that finds Tyne not running starts an engine of
its own (`FluxerUnifiedPushService`) whose `main` gets `--unifiedpush-bg` and returns after setting up
push handling. The full app can start with no activity too, in audio_service's engine (Android starting
its media service), and `MainActivity` later attaches to that engine. Until then, the channels
`MainActivity.configureFlutterEngine` registers do not exist (`android/AGENTS.md`, "Bridges to Dart").
Up to 2026-10-23, every such push started the full app as well, because audio_service's plugin starts
its media service from any engine (tyne-chat/tyne#210).

## State

- **Riverpod, generated providers mostly.** Each loaded account has a `ProviderContainer` of its own, so
  switching accounts shows another container and resets nothing; signing out disposes the account's. State that
  belongs to an account must therefore live in a provider, or name the account where it is shared (a static,
  SharedPreferences, a file); after an `await`, a provider checks `ref.mounted`, since its account may have
  closed. Session-wide state lives in kept-alive notifiers. A kept-alive notifier keeps its instance
  fields across `invalidate`: reset them in `build()` (`AGENTS.md`, "Flutter and Riverpod rules").
- **Drift is the durable cache of an account:** guilds, channels, DMs, members, messages, read states.
  Most lists read DAO `watch*` streams; unread state runs on `ChannelUnreadSources`; the live member list
  is gateway rows held in memory, with Drift as a side cache.
- **Memory:** `chatViewModelProvider` holds the open channel's window of messages plus a few parked
  windows; typing, voice states and permissions are providers; the fork's persona mention lists
  are a cache per account.
- **Gateway to state:** the handler writes Drift (through write batchers) and calls callbacks that update
  notifiers; new messages reach the chat through `MessageRealtimeBus`.

## Main flows

**A message arrives.**
1. `GatewayConnection` → `EventParser` → `MessageCreateEvent` → `GatewayEventDispatcher` →
   `GatewayEventHandler`: channel, mentions, `Message.fromSdk`, users and (fork) the personas it names
   are upserted, the read state and notification level decided.
2. The handler calls `onMessageCreate`, then queues the Drift write itself (`MessageWriteBatcher`).
   `gateway_provider.dart` passes the message to `MessageRealtimeBus`.
3. `ChatViewModel` applies new messages at the start of the next frame
   (`MessageRealtimeFrameBatcher`): other channels are ignored, a local send is replaced by nonce, a
   message that comes late goes to its place (fork), the window is trimmed.
4. `MessageList` follows the tail if it was there; `MessageItem` draws the row through
   `MessageMarkdown` and the native parser.

**Sending.**
1. `ChannelTextarea`: slash commands, slowmode, then (fork) `resolveOutgoingPersona` (tags, the persona
   selected for the channel, signals), the @everyone confirmation, then `ChatViewModel.sendMessage`.
2. An optimistic message is added (its id is the nonce) and the send is recorded in Drift
   (`local_message_sends`).
3. `MessageRepository.sendMessage` posts `/channels/{id}/messages` (with `persona_id` when sent as a
   persona) and stores the reply; the server message replaces the optimistic one, and the gateway echo
   is matched by nonce.
4. A failed send is adopted if the server did create it, or marked failed for retry.

**Opening a channel.**
1. The route (guild: `ChannelLayout`; DM: `DMLayout`) → `ChannelChatContent` → `ChatViewModel.switchChannel`,
   only for the active route.
2. The old window is parked. A parked window with nothing new is shown at once and refreshed in the
   background; otherwise Drift's cached messages, then a page from the server.
3. Scrolling pages older or newer messages through `MessagePaginationCoordinator`: at most a few
   requests per pump, and a failed page waits for the next gesture.

## Where the fork plugs in

- **Personas.**
  - Domain and state in `features/profile`: `Persona`, `persona_matcher.dart`, `myPersonasProvider`,
    `activePersonaProvider` (mode manual or last, scope global or per channel, `latchedPersonaFor`),
    `persona_gateway_events.dart`, the `known_personas` table.
  - Chat: the composer's pill and "sending as" row, `resolveOutgoingPersona`, the persona picker and
    "React as…" sheets, persona fields on `Message`, the header badge, persona mentions.
  - Profiles: the account's display tag after its name and its public personas behind "Personas (N)",
    a gallery searched and sorted on the device (`persona_gallery_sheet.dart`).
  - Threads and forum posts start as the persona that created them; typing as a persona
    (`core/gateway/providers/typing_personas_provider.dart`); settings: the Personas page (mode,
    scope, display tag, the persona list; `lib/features/settings/AGENTS.md`). PluralKit import and
    export are web-only.
  - Only the persona's id goes to the server; the server builds the `subprofile` object messages
    carry.
- **Signal bar:** `features/signal_bar` (the strip in the composer, its notifiers and the gateway
  events; guide in its `AGENTS.md`).
- **Threads in DMs** (tyne-chat/tyne#699): `features/threads/fork_dm_threads/`. A DM thread is a thread
  row in `channels` and `thread_members` under the guild id `''`, so upstream's thread screen, menu,
  composer gate and read states work on it; it opens on the DM routes (`/channels/@me/<thread>`) and Back
  leaves it for its DM. Events arrive wrapped in `FORK_DM_THREAD_EVENT` and READY's `fork_dm_threads`
  (`dm_thread_gateway.dart`); the rules of a DM (1:1: both may rename or close; group: the owner
  moderates) are a fork `ThreadActor` handed to upstream's thread rules. The DM list's threads mark, the
  DM header's Threads button, the counts on the chip, the browser rows and a channel's Threads button
  are fork widgets (`dm_thread_widgets.dart`). An in-memory index of known DM threads (READY and the
  thread events fill it) decides Back and whether a DM row or header looks for threads at all, so a DM
  without threads opens no query. A push carrying `fork_thread_id` opens the thread.
- **Server commands:** `features/guild_commands` (the commands in the `/` list, running one on send,
  the chip on its messages, the Commands tab of community settings; guide in its `AGENTS.md`).
- **Settings through READY** (tyne-chat/tyne#274): `features/guilds/providers/held_guild_permissions_provider.dart`
  keeps a guild's last permissions while READY refills them, and `guildSettingsPermissions` reads it,
  so an open settings tab is not closed for lack of an answer.
- **Pinned emojis:** `features/emoji` (`EmojiPins`, `emojiPinsProvider`), synced with the web through
  the fork's `emoji_pins` field (`core/synced_preferences/AGENTS.md`); in chat, the emoji info sheet,
  the picker's frequently used row and the quick reactions (`features/chat/AGENTS.md`).
- **Animated emoji in step** (tyne-chat/tyne#91): every animated custom emoji shows the frame the
  clock for its loop length gives, so a left and a right wing flap together wherever and whenever
  they were loaded; a clock restarts at frame 1 when no emoji with its loop length is on screen. The
  app binding (`core/zoom/fluxer_app_zoom.dart`) installs `ForkSyncedEmojiImageCache`, which
  recognises those images by URL whichever upstream widget draws them
  (`core/media/fork_synced_emoji_*.dart`).
- **Members after a reconnect** (tyne-chat/tyne#614): cached members a READY kept count as unconfirmed
  until the server writes them again, and are then refreshed by embedded members and one op 8 request
  per connection, as the web does (`core/gateway/fork_member_confirmation.dart`, guide in
  `lib/core/gateway/AGENTS.md`). A community profile stores the member it brings
  (`shared/providers/fork_profile_member.dart`).
- **Audio player** (tyne-chat/tyne#873): audio attachments play in the fork's card
  (`features/chat/presentation/widgets/attachments/attachment_audio_card_fork.dart`, one hand-over
  line in upstream's `attachment_audio.dart`): the name with its extension always shown, the
  server's waveform as the seek bar, and the embedded cover the server kept (flag `HAS_COVER`,
  served with `cover=1`; `features/chat/utils/attachments/attachment_cover_fork.dart`), which opens
  in a viewer and is the lock-screen artwork
  (`core/audio/chat_attachment/chat_attachment_audio_media_item.dart`). A pasted link to an audio
  file (an embed) loads the linked file's waveform once, with `waveform=1`
  (`attachment_linked_waveform_fork.dart`). Saved audio in Favorites shows its cover or else its
  waveform (`features/favorites/presentation/widgets/display/audio_thumbnail_fork.dart`, one
  hand-over in upstream's `thumbnail.dart`, with helpers in `saved_audio_preview_fork.dart`;
  tyne-chat/tyne#879, #1279). The server side is in tyne's `ARCHITECTURE.md`.
- **Media viewer swipes** (tyne-chat/tyne#865): on touch, a swipe's direction decides it at any
  speed. While the media is not zoomed, `ForkMediaViewerInteractiveViewer` (in the place of one
  `InteractiveViewer` call in upstream's `touch_media_viewer_page.dart`) keeps the zoom recognizer
  off one-finger gestures, and the page swipe and swipe-to-close recognizers only accept a gesture
  that moves mainly along their axis (`media_viewer_drag_recognizers_fork.dart`, mixed into
  upstream's recognizers). The long press gives way to a second finger as the drags do
  (`ForkMediaViewerPageGestures` in `media_viewer_page_gestures_fork.dart`, in the place of the
  page's `FluxerGestureDetector` call).
- **Media viewer controls** (tyne-chat/tyne#866): on touch, the image viewer opens with its controls
  hidden and a single tap on the media shows or hides them; a screen reader starts with them shown
  (`media_viewer_controls_fork.dart`). `ForkMediaViewerControlsStack`, in the place of the
  `Stack` call in upstream's `AttachmentMediaViewerShell`, holds the choice for the viewer;
  `ForkMediaViewerTouchControls`, in the place of the touch layout's `TabletopHingeColumn` call,
  hides them, and the system bars with them; the tap is `ForkMediaViewerPageGestures`', beside the
  double tap.
- **Instance defaults:** Tyne's instance as the default, upstream's hosts treated as ordinary instances,
  the server-list buttons. Fluxer's own pages (help center, feedback board, Labs) only on an instance
  that is not self-hosted (`core/providers/instance/fork_fluxer_hosted_provider.dart`), and Fluxer's
  terms and privacy policy as a fallback only once the instance's `.well-known` says so
  (tyne-chat/tyne#1021-#1023).
- **Updater** (`core/updater`), **inline timestamps** (picker sheet, composer chips, message pills),
  **quick switcher** additions (persistent recents, personal notes, names behind an emoji ranked as
  plain names, one list of every category by rank, the floating button), and the fork's translation
  catalogues (`l10n_fork/`, used as `l10n.fork.<key>`).
- **Starts without a screen** (tyne-chat/tyne#210): the push engine, upstream's
  `BackgroundFlutterEngine` since tyne-chat/tyne#1082, leaves audio_service out; release builds keep
  plugins' class names, which its list needed until upstream's `208c471341` (`android/AGENTS.md`,
  tyne-chat/tyne#1220). The crash-report flag is set only on
  screen (`app_foreground_session_watchdog.dart`). Measure is started again at the first resume when
  the start had no screen (`core/observability/fork_measure_start_on_resume.dart`).
- **Build identity:** `tool/dart_defines/canary.json` (`FORK_*` defines), Android's `canary` flavour
  (`android/app/build.gradle.kts`) and source set (`android/AGENTS.md`), and
  `tool/fork_ios_identity.py`, which gives the iOS project Tyne's identifiers at build time.

## Rules that cut across folders

Most are in `AGENTS.md`; the ones that most often surprise:

- **Numbers upstream hands out:** protobuf fields from 2200, no Drift schema versions of the fork's own
  (`lib/core/database/fork_schema.dart` adds the fork's columns and tables on open), fork enum values
  last, the markdown persona mention kind 255.
- **Network calls:** the server signs a session out over 50 requests per second. Code that runs per
  channel, message or member must share requests and not retry a failure on the next build. Computing
  permissions never asks the server for the user's own member: READY brings it.
- **Message list layout:** never change state while the list lays out (`lib/features/chat/AGENTS.md`).
- **Start-up may have no screen:** on Android, a call at start-up to a channel that `MainActivity`
  registers can fail with `MissingPluginException` and is not repeated by itself. Code that runs at
  start-up and needs one must try again at the first resume. Today only Measure does
  (`fork_measure_start_on_resume.dart`). Upstream's animator-scale provider
  (`core/platform/android_animator_duration_scale.dart`) stays in error for such a process; that is
  left as is, because nothing we have seen still starts one (tyne-chat/tyne#210).
- **Sheets with unsaved edits:** a sheet closes itself when the router's path changes, and a lost
  connection sends the app to Reconnecting. A sheet holding edits marks its route in
  `forkUnsavedSheets` (`features/ui/bottom_sheet/fork_unsaved_sheets.dart`) to stay and hold that
  redirect, and clears the mark once saved, reset or closed; Reset goes through `forkConfirmedReset`
  (tyne-chat/tyne#1258, #1270). Code that leaves from outside the sheet (deep links, notification
  taps, opening a call) asks first with `forkAskBeforeLeavingUnsavedSheets`; a new such path should
  too. Settings pages on phones are marked by `ForkUnsavedPageGuard`, which also refuses Back and Close
  while they hold edits (`lib/features/settings/AGENTS.md`).
- **Tests** go in fork-owned files; upstream's private helpers are named in a block appended to its test
  file, never copied.

## Glossary

- **guild = community = server:** code and API, UI text, Drift (`Servers`).
- **thread, forum post:** a thread is a channel of a thread type; a forum post is a thread whose parent is
  a forum or media channel, and its first message has the post's id. **Personal notes** is a DM type.
- **persona, subprofile, profile:** an account's alternate identity; the field naming a message's persona
  (built by the server); upstream's user profile. **Known persona:** a persona the device has seen,
  cached in Drift. **Display tag:** the account's tag shown after a persona's name. **Latched / selected:**
  the persona untagged messages go out as.
- **signal:** an emoji a member lights in a channel, from the instance's signal bar.
- **saved media:** Favorites (`FavoriteItem`); favourite memes until upstream's 35953b9548.
- **fluxer_dart, fluxer_app, `fluxer/`:** the SDK, the app, the server repository submodule.
- **Message, MessageResponseSchema, db.Message:** the app's model, the SDK's, the Drift row.
- **READY, RESUMED:** a full rebuild of the account's state, or a light resume.

## Folder guides

These folders have an `AGENTS.md` with their design and traps; read it before changing code under the
folder. A new folder guide is added to this list in the same commit.

- `android/AGENTS.md`: the Android host: build variants and Tyne's identity, the Kotlin bridges, the
  keyboard inset fix, and what breaks installs and releases.
- `lib/core/database/AGENTS.md`: the local Drift database and how the fork changes its schema.
- `lib/core/gateway/AGENTS.md`: how gateway events reach Drift and the providers.
- `lib/core/synced_preferences/AGENTS.md`: settings synced through the account: the generated protobuf files,
  how the store merges and pushes, and the fork's mobile layout fields.
- `lib/features/chat/AGENTS.md`: the message engine and list, the composer, the chat screen.
- `lib/features/guild_commands/AGENTS.md`: server commands on the phone: the list of usable commands,
  running one from the composer, the chip.
- `lib/features/profile/AGENTS.md`: profiles, and the app's persona core.
- `lib/features/settings/AGENTS.md`: the settings screens, where each setting is stored, and the
  Personas page.
- `lib/features/signal_bar/AGENTS.md`: the signal bar strip, its state and the persona hand-overs.
