# Developing Brewlog

The short version of everything the README keeps out of the way.

## Requirements

- Flutter 3.50.x stable (Dart 3.14). `flutter --version` should match.
- Full Xcode with an iOS Simulator runtime for iOS builds (`xcode-select -p` must point at
  Xcode, not Command Line Tools).
- Nothing else: no backend, no database, no API keys.

## Run it

```bash
flutter pub get
flutter run                  # device or emulator (Android, web, desktop)
flutter run -d chrome        # browser
open -a Simulator            # boot an iOS Simulator (needs full Xcode)
flutter run -d <udid>        # UDID from `flutter devices`
flutter analyze && flutter test
```

## Build

```bash
flutter build apk --release        # Android (needs JDK 17 + Android SDK)
flutter build appbundle --release  # Play Store bundle
flutter build ios --simulator      # iOS Simulator build (needs full Xcode, no signing)
flutter build web --release        # web export in build/web
node tool/hash_entrypoint.mjs      # rename main.dart.js -> main.<hash>.js
bun run server.ts                  # serve build/web on 127.0.0.1:8088
```

`tool/hash_entrypoint.mjs` exists because Flutter emits an un-versioned `main.dart.js`; hashing
it after each build stops a CDN (Cloudflare) from serving a stale app after a redeploy.
`server.ts` sends `no-cache` for everything except `/canvaskit/`.

## E2E (web, Playwright)

The web build has a Playwright suite in `e2e/` that drives the app through Flutter's semantic
tree (roles and labels, the same tree a screen reader sees). It covers the dashboard and tabs,
logging a brew (bean picker, stock deduction, monthly total, reload persistence), optional brew
photos attached at log time or added/removed later, logging a café,
adding beans, journal filters/search/swipe-delete undo, entry detail (favorite, sticker studio),
the appearance switch, profile edit, clipboard backup/restore, CSV export and the 430 px wide
screen cap. Each test starts with fresh storage and fails on browser errors; expectations are
derived from the fixture payload rather than hard-coded totals.

```bash
flutter build web --release
node tool/hash_entrypoint.mjs build/web
cd e2e
npm ci
npx playwright install chromium
npm test            # add --headed to watch
```

`npm test` starts `e2e/serve.mjs` itself when nothing serves `127.0.0.1:8088`; a server already
running there is reused. Run against a deployed build with `BASE_URL=https://... npm test` (no
server is started). Final screenshots, failure screenshots and traces land in
`build/e2e/test-results/`. The suite is local-only — it is not part of GitHub Actions.

## Where things live

```
lib/
  main.dart            entry point, theme + light/dark/auto wiring, 430 px cap on wide screens
  theme.dart           BrewColors ThemeExtension (design tokens) + text styles + page transitions
  models.dart          Entry, Bean, AppSettings, method/roast/process lists
  store.dart           AppStore (ChangeNotifier) + StoreScope (InheritedNotifier)
  fmt.dart             rupiah/date formatting
  screens/             shell (nav, scaffold, quick add) + one file per screen
  widgets/             common widgets + CustomPainter charts (heatmap, bars, line, donut, stack)
assets/
  img/                 coffee photography from the design file
  fonts/               Plus Jakarta Sans (400/500/600/700), instanced from the variable font
tool/hash_entrypoint.mjs
server.ts
test/widget_test.dart
docs/screenshots/
```

## Design system

Tokens come straight from the `.pen` file and live in `lib/theme.dart`: `bg #F7F5F0`,
`surface #FFFFFF`, `primary #245C40`, `espresso #30241C`, `sage #A8BBA3`, `caramel #C49A6C`,
`border #E8E5DE`, `muted #78716C`, plus `primarySoft`, `caramelSoft`, `surfaceMuted`, the
`heat0..heat4` scale, `star`, `danger`, and the dark counterpart of every one of them.

Typography is a single family, Plus Jakarta Sans: 700 for display (34/31/30), 600 for labels
and buttons, 500/400 for body. Text styles live in `ThemeData.textTheme`; the shared family
constant is `kUi` / `kDisplay`. `AppTextField` merges its visible label into the field's
semantics, so every input has an accessible name for screen readers and Playwright role queries.

Page transitions: `BrewPageTransitionsBuilder` in `theme.dart` (short slide + fade for pushed
routes) and `fadeThroughRoute` in `screens/shell.dart` (cross fade for bottom nav tabs).

## State and storage

One `AppStore extends ChangeNotifier`, exposed through `StoreScope` (`of(context)` to read and
rebuild, `read(context)` to write). Persisted as one JSON document in `shared_preferences` under
`brewlog-v1`. First launch starts empty and asks for a name and email before opening the shell.

Brew entries carry an optional `photos` gallery (schema v3). Photos are picked with
`image_picker` (gallery/file picker, multi-select) and stored inline on the entry as compressed
JPEG data URIs: `lib/photos.dart` passes small JPEGs through and otherwise resizes to 960 px /
quality 72, with at most 8 photos per entry. That keeps the single JSON document small enough
for web `localStorage`; on web the browser storage quota is the practical ceiling (a few dozen
photos), so heavy galleries should be backed up/exported. Bean packaging and café cover photos
use `lib/widgets/photo_picker.dart` (a small gallery/camera sheet that re-encodes the chosen
image to a JPEG data URI). iOS needs both `NSPhotoLibraryUsageDescription` and
`NSCameraUsageDescription` in `Info.plist`.

## CI and releases

- `.github/workflows/ci.yml` on every push / PR: analyze (`--no-fatal-infos`), test, build web
  (+ hash entrypoint, upload artifact `brewlog-web`), build Android APK (upload artifact
  `brewlog-apk`). The Playwright E2E suite runs locally only (`cd e2e && npm test`).
- `.github/workflows/ios.yml` on manual dispatch only: build the iOS Simulator app on
  `macos-latest` (kept out of `ci.yml` because the macOS runner queue is slow).
- `.github/workflows/release.yml` on any `v*` tag (or manual dispatch): verify, build APK, AAB
  and web zip, publish a GitHub Release with all three assets.

```bash
git tag v1.0.1 && git push origin v1.0.1
```

## Known gaps

- No cloud sync or accounts: data is local to the device.
- Export copies the journal to the clipboard as CSV. Import is still missing.
- Reminder and low-stock toggles are stored but not wired to notifications.
- Sticker compositions are not persisted to the entry yet.
- Search in Journal and Beans filters the current list in place.
- Android release builds are signed with the debug key; a real keystore is still needed.
