# CLAUDE.md

Guidance for Claude Code working in this repository.

## What this is

`screenguard-mobile` — a **Flutter** (Dart) Android companion app for
[ScreenGuard](https://github.com/adambie/screenguard), a self-hosted parental-control
system for Linux. Despite living under `~/programy/rust/`, there is no Rust here.

The app talks directly to a ScreenGuard server on the local network (no cloud).
~5.5k lines of Dart under `lib/`.

## Layout

```
lib/
  main.dart            App + AuthGate: serverUrl==null → ServerSetupScreen
                       → !isLoggedIn → LoginScreen → MainShell
  api_client.dart      Thin http wrapper; base = <serverUrl>/api/v1, Bearer token,
                       10s timeout, 401 → UnauthorizedException
  auth_provider.dart   AuthNotifier (StateNotifier). server_url in SharedPreferences;
                       token + username/password in FlutterSecureStorage.
                       relogin() replays stored credentials on 401.
  data_providers.dart  Riverpod FutureProviders (autoDispose) — one per read endpoint
  models.dart          Hand-written fromJson: Profile, Schedule, DailyLimit, Agent,
                       AgentUser, ProfileStatus, UsageEntry, BlockedDomain
  l10n.dart            Hand-rolled 1007-line localization map, 6 locales
                       (en/pl/es/fr/de/pt). NOT gen-l10n — no ARB files.
                       Adding a string = add a getter + entries in every locale map.
  settings_provider.dart  theme mode / language / show-logs, in SharedPreferences
  screens/             dashboard, profile_detail, apps (apps board + GroupSheet),
                       agents, agent_detail, login, server_setup, settings, about
  widgets/             daily_limits_editor, schedule_editor, usage_chart (fl_chart),
                       screen_guard_logo, adjust_time_dialog, collapsible_card,
                       board (BoardTile/BoardBox: tap-to-move + long-press drag),
                       apps_card, sites_board (SitesCard + web pages screen)
test/                 widget_test.dart: model-parsing unit tests (despite the name);
                       boards_test.dart: domain clean-up, week summaries, apps parsing;
                       adjust_time_dialog_test.dart: widget tests
```

Server discovery is mDNS over `_parctrl._tcp.local.` in `server_setup_screen.dart`,
with a custom `rawDatagramSocketFactory` forcing `reusePort: false` (GrapheneOS and
some Android kernels reject reusePort — don't "simplify" that back).

mDNS does not cross a Tailscale network, so the same scan also probes tailnet peers.
The peer list comes from `MainActivity.kt` over the
`cc.screenguard.mobile/tailnet` method channel (`lib/tailnet.dart`): Tailscale's
Android client installs one /32 VPN route per peer, readable by any app through
`ConnectivityManager.getLinkProperties()`; addresses in 100.64.0.0/10 minus its
100.100.100.100 resolver are the peers. Each peer's MagicDNS name comes from a
reverse lookup; `https://<name>` (a server published with `tailscale serve`) is
preferred over `http://<ip>:8080`, both probed at once. Peers are probed 16 at a
time with a 4 s timeout (offline peers drop packets rather than refuse); the probe
requires the `version` / `setup_needed` field, so another service answering 200
is not listed.

Connect probe is `probeScreenGuardServer()` in `api_client.dart`, which both checks
reachability **and classifies the server**. There are two flavours, on independent
version axes (cloud versions the product, community the wire protocol) — so never
discriminate on the version number, only on which endpoints answer:

| endpoint | community (self-hosted) | cloud (`api.screenguard.cc`) |
|---|---|---|
| `/api/v1/version` | 200, since v0.10.2 | 200 |
| `/api/v1/auth/status` | 200 `{"setup_needed":…}` | **404** |
| `/api/v1/auth/setup` | 200 | **404** |
| `/api/v1/auth/signup` | — | 200 (not called by the app) |

Ask `/version` first (both modern servers have it), fall back to `/auth/status` for
community servers older than v0.10.2. `/auth/status` is community-only *by construction*
— it reads the public admin table, which multi-tenant cloud does not have — so a clean
404 there is the cloud signal. Everything else (dashboard, profiles, agents, usage) is
byte-identical between the two; a response-shape mismatch is not a plausible diagnosis,
so look at auth or tenant resolution instead.

The result is persisted as `server_kind` alongside `server_url` and lives on
`AuthState.serverKind` / `.isCloud`. A null kind (installs from before 0.0.11) means
community — the safe default, since misreading community as cloud would make a fresh
self-hosted server impossible to set up from the app.

**Cloud has no onboarding path in the app.** Accounts are created on the web UI
(`/auth/signup`); mobile only signs in, and `login_screen.dart` skips the setup check
entirely when `isCloud`. Adding mobile signup means calling `/auth/signup`, which returns
the same `{token, expires_at}` shape as `/auth/login`.

Server entry (`server_setup_screen.dart`): a **Use ScreenGuard Cloud** button connects to
the fixed `cloudServerUrl` with `assume: ServerKind.cloud` (kind is known at compile time,
never probed — otherwise a cloud server that ever answered `/auth/status` would start
offering admin creation). Self-hosted keeps mDNS discovery and manual entry; manual entry
defaults the port to **8080** when none is typed, while an explicit `http://`/`https://`
scheme is used verbatim (so `https://host` stays on 443).

## Server behaviours the app relies on (verified in both server repos, Dec 2026)

- **Feature detection, not versions.** `today.parent_lock` is always sent by servers with
  the parent lock (#28, null when unlocked); its *absence* makes the app fall back to
  `/lock-now`. `GET /profiles/{id}/apps`, `/app-approvals` and `/app-requests` answering
  404 hides apps (providers return null/empty via `_getOrNull`).
- **Accept needs the pairing code** typed by the parent: `POST /agents/{id}/accept
  {"pairing_code"}` (403 `wrong_code` + `attempts_left`, 409 `not_waiting`). New servers
  send `pairing_requested`, never the code; old ones sent `pairing_code` and ignore the body.
- **Moving an app to Allowed** (no group) can leave it claimed by another group's category
  or prefix rule, so `_move` repeats `membership {member:false}` and re-reads the board (≤5),
  the same loop the web UI runs in Flask.
- **Web pages:** a new profile is pre-filled with ~11 common domains (disabled), and a second
  POST of an existing domain is a 500 (UNIQUE), so adding PATCHes an existing entry.
  `enabled` = blocked; "Allowed" = listed but not blocked.
- Group limits/extra time/delete are refused for the `blocked` builtin group.

## Release / CI

`.github/workflows/release.yml` is the **only** workflow. Trigger: `push` of a tag
matching `v*`. There is no `workflow_dispatch`, no PR/push-to-main CI.

Steps: checkout → JDK 17 (temurin) → `subosito/flutter-action@v2` (`channel: stable`,
`flutter-version: '3.47.2'`) → `flutter pub get` → `flutter build apk --release
--dart-define=APP_VERSION=${GITHUB_REF_NAME#v}` → rename to
`dist/screenguard-android-<version>.apk` → `softprops/action-gh-release@v2` with
`generate_release_notes: true`.

### Two version tracks, nothing reconciles them

| Source | Drives |
|---|---|
| Git tag `vX.Y.Z` | APK filename, and the About screen (`APP_VERSION` dart-define → `String.fromEnvironment` in `about_screen.dart:5`) |
| `pubspec.yaml` `version: X.Y.Z+N` | What's *inside* the APK: `flutter.versionName` / `flutter.versionCode` in `android/app/build.gradle.kts:25-26` |

Tagging without bumping `pubspec.yaml` ships an APK *named* 0.1.0 whose manifest still
says 0.0.9 with an unchanged `versionCode` — the About screen and the package manager
then disagree, and Android will refuse a later downgrade because versionCode never moved.
Always bump both.

### Cutting a release

History pairs the build number with the patch (`0.0.8+8`, `0.0.9+9`), so next is `0.0.10+10`:

```bash
sed -i 's/^version: .*/version: 0.0.10+10/' pubspec.yaml
git commit -am "chore: bump mobile version to 0.0.10"
git push
git tag -a v0.0.10 -m "v0.0.10"
git push origin v0.0.10        # this alone starts the pipeline
gh run watch                   # ~6 min; gh release view v0.0.10 when done
```

Redoing a release: `gh run rerun <id>`, or delete + re-push the tag
(`git push origin :refs/tags/v0.0.10`, then re-tag). `action-gh-release@v2` updates an
existing release rather than failing, so a re-run replaces the asset in place.

Current state: tag `v0.0.21` (Dec 2026).

## Update notice

`lib/update_check.dart`: at most once a day the app asks GitHub for the latest
`screenguard-mobile` release; if it is newer than `APP_VERSION` a dialog offers it once per
version (About keeps a Download button). Download opens the APK in the browser
(`url_launcher`) — no install permission in the app; the parent opens the file and taps
Update. Settings has an on/off switch. F-Droid builds pass `--dart-define=UPDATE_CHECK=false`
(their APK is signed with F-Droid's key, so the GitHub one can't update it).

## Notifications

`lib/notifications.dart`, no push service and no server change: a `workmanager` periodic
job (15 min, Android delays it while idle) reads `/time-requests`, `/app-requests` and
`/agents`, and shows with `flutter_local_notifications` what it hasn't shown before
(remembered ids in SharedPreferences, `notified_<kind>`). It also announces an app update.
On by default, switch in Settings. Without the Android permission the check does nothing,
so nothing counts as shown. A phone away from the home network finds nothing until it is
back. `/time-requests` is community only, server v0.10.36+ (404 reads as none).

- The job runs in its own isolate: no Riverpod, no widgets; re-login goes through
  `storedRelogin()` in `auth_provider.dart`.
- `flutter_local_notifications` stays on 22.x: 23.x needs compileSdk 37 and AGP 9.1.
- `res/raw/keep.xml` keeps the notification icon (named only from Dart) through shrinking.
- WorkManager's two `FOREGROUND_SERVICE*` permissions are removed in the manifest.

`lib/whats_new.dart` shows a dialog once after an update (not on a fresh install), before
the notification permission is asked. A release with news changes `whatsNewId` and the
`whatsNewText` strings; otherwise leave both.

## F-Droid

Submitted 2026-12-22 (v0.0.17, revised to v0.0.18 split APKs after review): <https://gitlab.com/fdroid/fdroiddata/-/merge_requests/63619>
(fork branch `cc.screenguard.mobile`, pipeline green, `NonFreeNet` declared for the
optional ScreenGuard Cloud button). Listed at
<https://f-droid.org/packages/cc.screenguard.mobile/> (seen 2027-01-02, v0.0.21). Two pieces live
in this repo:

- `fastlane/metadata/android/en-US/` — F-Droid harvests this from the source repo to
  build the listing. F-Droid builds one APK per ABI, versionCode `10 * N + 1/2/3` (see
  below), and matches changelogs to *those* codes: **every release needs
  `changelogs/<10N+1>.txt`, `<10N+2>.txt` and `<10N+3>.txt`** (same text, max 500 chars;
  `<10N+3>` is also the listing's "what's new"). A plain `<N>.txt` matches nothing in
  F-Droid; GitHub releases use generated notes.
  `full_description.txt` takes F-Droid's HTML subset (`b`, `i`, `ul`, `li`, `a href`, …) —
  markdown is not rendered. Only `en-US` exists so far; the other 5 shipped locales could
  get their own dirs.
- `docs/fdroid/cc.screenguard.mobile.yml` — reference copy of the build recipe, kept
  byte-identical to what `fdroid rewritemeta` outputs (no comments: the notes, the
  signingConfig gotcha and the local test-build steps are in `docs/fdroid/README.md`). The real
  one lives in fdroiddata; this copy exists so a new release can append a Builds block
  without rediscovering the recipe. It pulls Flutter via the `flutter` **srclib** (not a
  submodule, so the SDK stays out of this repo) and derives both the Flutter version and
  `APP_VERSION` by `sed`ing `release.yml` and `pubspec.yaml` — both verified to match
  exactly once. Since v0.0.18 it has three build blocks (`--split-per-abi
  --target-platform=android-arm|android-arm64|android-x64`, versionCodes `10N+1..3`,
  `VercodeOperation`), as the F-Droid reviewer asked. `build.gradle.kts` overrides the
  split APKs' versionCode to `10 * N + abi` (Flutter's own `1000 * abi + N` doesn't fit);
  the universal GitHub APK has no ABI filter and keeps plain `N`. `pub get` runs with
  `--enforce-lockfile`, so `pubspec.lock` must stay resolvable as committed.

`docs/icon.svg` is the source for the 512x512 listing icon (the launcher icon is only
defined as Android vector drawables, max 192x192 as PNG). Regeneration command is in the
SVG's own comment.

IzzyOnDroid was considered and dropped: their inclusion policy rejects "vibe-coded" apps
and wants the code itself free of LLM-generated content, which this repo's commit
trailers contradict. F-Droid proper has no equivalent clause. Their 30 MB per-file cap
would also have forced `--split-per-abi` (the universal APK is 57.7 MB, ~54 MB of it
three ABIs' Flutter engine).

## Constraints to respect

- **Release APKs are signed with a permanent release key** (from v0.0.14). `release.yml`
  writes `android/release.jks` + `android/key.properties` from the repo secrets
  `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` (PKCS12, so
  key password = store password), and fails the release if they're missing or the APK
  still carries `CN=Android Debug`. `build.gradle.kts` uses the key only when
  `key.properties` exists, otherwise debug — so local `flutter run --release` still works.
  Up to v0.0.13 every release had a different throwaway debug key, so each update needed an
  uninstall; v0.0.14 needs one last uninstall. **Never rotate or lose the key**: it is the
  identity of every installed copy, and a new key forces every user to reinstall.
- **CI verifies nothing before a tag** — no `flutter analyze`, no `flutter test` in the
  workflow, so a compile error surfaces only when a tag is pushed. Check locally instead:
  Flutter 3.47.2 (the CI pin) is installed at `~/sdk/flutter` (not on PATH by default):
  ```bash
  export PATH=$HOME/sdk/flutter/bin:$PATH
  flutter analyze && flutter test
  git checkout analysis_options.yaml   # see below
  ```
  `android/gradle.properties` asks for an 8 GB heap, which got the owner's 14 GB laptop
  OOM-killed; cap local builds with `GRADLE_OPTS='-Dorg.gradle.jvmargs="-Xmx3g"'`.
  Every flutter run rewrites `analysis_options.yaml` (adds an `analyzer: exclude:` block);
  restore it before committing. `pubspec.lock` now resolves unchanged under 3.47.2 and
  F-Droid builds with `pub get --enforce-lockfile`, so commit a lock change only together
  with the `pubspec.yaml` change that needs it.
  An Android SDK is at `~/sdk/android` (JDK at `~/sdk/jdk17`, set `ANDROID_HOME`/`JAVA_HOME`),
  so `flutter build apk` runs locally (debug key, no `key.properties`). The owner's phone
  (Pixel 8 Pro, `~/sdk/android/platform-tools/adb`) carries the release-signed app, so a local
  build can't replace it: to try one, change `applicationId` to `cc.screenguard.mobile.preview`
  for the build only (never commit it), install it side by side, remove it afterwards. The
  phone runs apps in user 13: pass `--user 13` to `pm clear` / `am start`.
- `applicationId` / `namespace` is `cc.screenguard.mobile` (renamed from the scaffold
  placeholder `com.parentalcontrol.mobile` before F-Droid submission; the Kotlin source
  lives at `android/app/src/main/kotlin/cc/screenguard/mobile/`). Changing it again breaks
  upgrades for existing installs, and after an F-Droid publish it is the permanent app
  identity — don't. The unbuilt ios/macos/linux/windows runner dirs still carry the old
  id; harmless, since Android is the only shipped target.
- Flutter is pinned to `3.47.2` in `release.yml` (the version the green v0.0.11 build ran
  on, matching `sdk: ^3.12.2`). Two reasons not to unpin: unpinned `stable` makes builds
  unreproducible, and F-Droid's Flutter recipe `sed`s that exact
  `flutter-version: '…'` line to check out the matching Flutter revision — the recipe
  asserts a non-empty match, so removing or reformatting it fails their build. Keep it
  the *only* such line in the file: their `sed -n …p` prints every match, so a second
  `flutter-version:` (a matrix entry, another job) would break their checkout.
- Android permissions (`android/app/src/main/AndroidManifest.xml`): INTERNET,
  ACCESS_WIFI_STATE, ACCESS_NETWORK_STATE, CHANGE_WIFI_MULTICAST_STATE (the last is what
  makes mDNS discovery work). The notification plugins add POST_NOTIFICATIONS, VIBRATE,
  WAKE_LOCK and RECEIVE_BOOT_COMPLETED.
- iOS/macOS/Linux/Windows runner dirs exist from `flutter create` but are unused and
  unbuilt — Android is the only shipped target.

## Conventions

- Conventional-commit subjects (`feat:`, `fix:`, `chore:`, `docs:`, `ci:`), sometimes
  scoped (`fix(mobile):`). Server-related commits historically carried the server version
  in parens.
- `flutter_lints` via `analysis_options.yaml`, unmodified.
- State is Riverpod `StateNotifierProvider` / `FutureProvider.autoDispose`; new read
  endpoints go in `data_providers.dart`, writes are called inline from screens.
- Every user-facing string goes through `AppLocalizations` (`l10n.dart`) — check that all
  6 locales get an entry, English is the fallback.
