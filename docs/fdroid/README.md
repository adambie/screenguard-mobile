# F-Droid

`cc.screenguard.mobile.yml` is the build recipe submitted to
<https://gitlab.com/fdroid/fdroiddata> as `metadata/cc.screenguard.mobile.yml`.
It is kept here **exactly as submitted**: F-Droid's `fdroid rewritemeta` strips
comments and their CI rejects a file that isn't in its output format, so the
notes live in this README instead.

## Why the recipe looks the way it does

- **Flutter comes from the `flutter@stable` srclib**, checked out at the version
  `release.yml` pins (`flutter-version: '…'`), so F-Droid builds with the same
  Flutter as our GitHub releases.
- **`PUB_CACHE` points inside the build dir** so F-Droid's scanner sees the Dart
  packages; `scandelete: .pub-cache` drops the prebuilt files it would flag.
- **`APP_VERSION` is read from `pubspec.yaml`**, not hardcoded, so build blocks
  that F-Droid's auto-update adds stay correct. Keep `version:\ ` written with
  the backslash: a plain `: ` makes YAML read the whole line as a key/value pair.
- **`--dart-define=UPDATE_CHECK=false`**: F-Droid signs with its own key, so the
  update notice pointing at the GitHub APK must stay off.
- **`commit:` is a full hash**, as F-Droid's merge request checklist requires.
- **One APK per ABI** (since v0.0.18, asked for in review): three build blocks with
  `--split-per-abi --target-platform=android-arm|android-arm64|android-x64`, versionCodes
  `10 * N + 1|2|3`, computed for later releases by `VercodeOperation`. The matching
  versionCode override is in `android/app/build.gradle.kts`; the universal GitHub APK
  keeps plain `N`.
- **`pub get --enforce-lockfile`** (asked for in review): the build uses
  `pubspec.lock` exactly as committed.

## Gotcha: signing lines in Gradle

F-Droid deletes every `signingConfig` line from `build.gradle(.kts)`. Keep the
release `signingConfig = …` expression on a single line in
`android/app/build.gradle.kts`, or a leftover continuation line breaks the build.

## Testing a recipe locally

Run fdroiddata's CI "fdroid build" job in
`registry.gitlab.com/fdroid/fdroidserver:buildserver-trixie` with a shallow
clone of fdroiddata mounted, the recipe in its `metadata/`:
`fdroid lint`, `fdroid rewritemeta` (must produce no diff), `fdroid fetchsrclibs`,
then `fdroid build --verbose --test --refresh-scanner --on-server --no-tarball
cc.screenguard.mobile:<versionCode>` as the `vagrant` user.

## Adding a release later

Once the app is in F-Droid, `AutoUpdateMode` adds new versions from the `v*`
tags by itself. Only the changelogs have to exist in the tagged commit, one per
split APK: `fastlane/metadata/android/en-US/changelogs/<10N+1>.txt`, `<10N+2>.txt`
and `<10N+3>.txt` (for 0.0.18: 181, 182, 183).
