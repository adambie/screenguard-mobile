# ScreenGuard Mobile

Android companion app for [ScreenGuard](https://github.com/adambie/screenguard) — the self-hosted parental control system for Linux.

Manage screen time, apps and web pages for your children from your phone. No cloud
required: the app talks directly to your ScreenGuard server on the local network.

<p align="center">
  <b>Now available on F-Droid!</b><br>
  <a href="https://f-droid.org/packages/cc.screenguard.mobile/">
    <img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png" height="80" alt="Get it on F-Droid" />
  </a>
</p>

## Download

**[F-Droid](https://f-droid.org/packages/cc.screenguard.mobile/)** (recommended): search for *ScreenGuard* in the F-Droid app, which also keeps it up to date.

**GitHub:** grab `screenguard-android-<version>.apk` from the [latest release](https://github.com/adambie/screenguard-mobile/releases/latest) and sideload it (enable *Install unknown apps* in Android settings first).

The two are signed with different keys, so one can't update the other: to switch, uninstall the app, install it from the other source and sign in again.

**Updating from 0.0.13 or older:** uninstall the old app first, then install the new APK and sign in again. Releases up to 0.0.13 were each signed with a different temporary key, so Android refuses to install over them. From 0.0.14 on, releases share one permanent key and install over each other.

## Features

- **Today at a glance**: time left, ±15 min with a tap (tap the amount to set any time),
  and a parent lock for today or until you unlock, which keeps the child's remaining time.
- **Apps**: drag apps between *Blocked*, your groups and *Allowed*, or tap one to move it.
  Groups such as Games or Web browsers get their own daily limit and extra time for today.
  With **Block new apps** on, an app the child opens for the first time waits for you:
  allow it or keep it blocked straight from the dashboard.
- **Web pages**: block a site in one tap; it moves between *Blocked* and *Allowed* the
  same way as apps.
- **Limits and time windows** per weekday, with Mon–Fri, weekend and every-day shortcuts.
- **Devices**: approve new computers with their pairing code, update them, assign accounts.
- Finds your server on the local network (mDNS), or connects to ScreenGuard Cloud.
- Light and dark theme; English, Polish, Spanish, French, German and Portuguese.

Rarely changed settings stay folded, so the everyday actions fit on one screen.

## Screenshots

<p align="center">
  <img src="docs/screenshots/mobile-profiles.png" width="23%" alt="Children with a new-app request and a locked child" />
  <img src="docs/screenshots/mobile-profile-detail.png" width="23%" alt="Today: time left, adjust, lock" />
  <img src="docs/screenshots/mobile-profile-sections.png" width="23%" alt="Folded limits and windows, apps and web pages" />
  <img src="docs/screenshots/mobile-time-windows.png" width="23%" alt="Adding a time window for Mon–Fri at once" />
</p>
<p align="center">
  <img src="docs/screenshots/mobile-apps-drag.png" width="23%" alt="Dragging an app into Blocked" />
  <img src="docs/screenshots/mobile-apps.png" width="23%" alt="Apps board after the drop, with Undo" />
  <img src="docs/screenshots/mobile-app-group.png" width="23%" alt="A group's daily limits and extra time" />
  <img src="docs/screenshots/mobile-web-pages.png" width="23%" alt="Blocked and allowed web pages" />
</p>

## Requirements

- Android 7.0 or later
- A [ScreenGuard server](https://github.com/adambie/screenguard) reachable from the phone,
  or a ScreenGuard Cloud account. Apps, new-app approval and the parent lock need a
  community server v0.10.22 or later. On older servers the app hides what the server
  doesn't support and keeps the previous "Lock now".

## Building from source

```bash
flutter pub get
flutter build apk --release --dart-define=APP_VERSION=0.0.14
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Server compatibility

On connect the app asks `GET /api/v1/version`, falling back to `/api/v1/auth/status` for
community servers older than v0.10.2, and tells a self-hosted server from ScreenGuard Cloud
by which endpoints answer, never by version number. Newer features are detected the same
way: if the server doesn't offer them, the app hides them instead of failing.

## Related

- [screenguard](https://github.com/adambie/screenguard) — the server and agent

## License

GNU Affero General Public License, version 3 or (at your option) any later version —
`AGPL-3.0-or-later`. See [LICENSE](LICENSE) for the full text.
