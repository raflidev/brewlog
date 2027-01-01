# Security review: offline storage and in-app updates

Scope: Brewlog 1.1.0. Covers the offline data store (replaces any server-side login for now), the
in-app updater on Android, and the migration path to a future backend. Login, OTP and PIN were
built and then removed from the product on request; their backend was taken offline.

## What the app stores

| Data | Where | Sensitivity |
| --- | --- | --- |
| Coffee log (entries, beans, settings, favourites) | Android app-private documents dir (`brewlog-data.json` + `brewlog-data.prev.json`), Android SharedPreferences mirror (`brewlog-v1`), web `localStorage` (`flutter.brewlog-v1`, `-prev`, `-before-import`) | Personal habits and spend; no credentials, no payment data, no location |

The profile name/email in Settings are user-typed display strings, not identity records.

## Threat model and controls

### 1. Data at rest on a lost or rooted device

- Exposure: app-private storage is readable on a rooted/jailbroken device, through a full device
  backup, or by the device owner without a screen lock.
- Control: data stays inside the OS sandbox (no external storage, no world-readable files). Nothing
  is written to logs. No tokens or credentials exist to steal.
- Residual: plaintext at rest. Encryption would need a key held by the user (PIN/biometrics), which
  the deferred login would provide. Encrypting without that key would only move the key onto the same
  disk. Accepted for a coffee journal; revisit with login.

### 2. Web origin and supply chain

- Exposure: anything running on `brewlog.nzmj.my.id` (or a browser extension) can read
  `localStorage`, so third-party scripts on the page are a data exfiltration path.
- Control: the web build is compiled with `--no-web-resources-cdn`. CanvasKit and fonts are served
  from our own origin (114 MB build, `flutter_bootstrap.js` carries `useLocalCanvasKit: true`).
  `index.html` loads no analytics, ads or remote fonts.
- Residual: no CSP header yet (Cloudflare zone settings), and browser extensions remain out of
  reach of any page. Low impact given the data, but a CSP is the next cheap win.

### 3. Data loss across app updates

- Android updates keep app-private storage when the APK is signed with the same key, which is why
  the release keystore is pinned (see section 6) and `applicationId` never changes.
- Payload carries `schemaVersion` (currently 2). A payload without `schemaVersion` is read as v1 and
  rewritten as v2 on next save. Parsing ignores unknown keys, and every import parses into fresh
  values before assigning, so a bad file never partially overwrites live state.
- Writes are double-buffered: the current value is copied to `-prev` before the new one lands; on
  phones the JSON file is written through a flushed temp file and an atomic rename, keeping the
  previous good copy. Startup picks the newest readable copy across file, current key and previous
  key, falling back to seed data only when every copy is corrupt.
- Tests cover v1 to v2 migration, newer-copy-wins, corrupt-current recovery and import rejection
  (`test/store_test.dart`).

### 4. Data loss on reinstall, device change or signing key change

- `Backup data` copies the full JSON payload to the clipboard; `Pulihkan dari backup` accepts that
  text back and stores the current payload under `brewlog-v1-before-import` before replacing it.
- v1.0.1 APKs were debug-signed (CI runner's throwaway key). Builds from v1.1.0 are signed with the
  project release key, so Android refuses to install them over a v1.0.1 install. One-time path:
  install v1.1.0 fresh, or export the backup in v1.0.1 first, uninstall, install, restore.
- Residual: uninstalling or clearing browser storage without a backup loses the data; the UI copy
  says so and the backup sits one tap away.

### 5. Future backend migration

- Records already have stable ids. Deletes leave tombstones (`{kind, id, deletedAt}`) instead of
  disappearing, and every payload carries `savedAt`. A later sync can replay tombstones and merge by
  id without rewriting or clearing local data; first sync can stamp `updatedAt` on existing rows.
- Rules for that phase: local store stays the source of truth until sync is proven; server scopes
  rows per authenticated user; tokens go to Keychain/Keystore on mobile (never `localStorage` on
  web); OTP flows are rate-limited server-side; the API never accepts client timestamps as truth.

### 6. In-app updater (Android)

- Download source is restricted to `https://` on `github.com`, `objects.githubusercontent.com` and
  `release-assets.githubusercontent.com`; anything else is refused before a request is made
  (unit-tested in `test/store_test.dart`).
- Only offered when the release version is newer than the installed one (`compareVersions`), so the
  updater cannot be steered into a downgrade.
- The download streams into a private temp file while hashing with SHA-256. The file is renamed to
  `brewlog-update.apk` only when the digest equals the `sha256:` digest GitHub publishes on the
  release asset. Missing checksum aborts the download; size is capped at 160 MB.
- Installation goes through the OS package installer via `FileProvider` scoped to the app cache dir
  and `REQUEST_INSTALL_PACKAGES`. Android prompts for "install unknown apps" and the user confirms
  the install; there is no silent install.
- Android itself rejects an update whose signing certificate differs from the installed app, so a
  tampered APK without the project key cannot replace an existing install.
- Keystore: RSA 2048, valid 10,000 days, lives at `~/.config/brewlog/upload-keystore.jks` (mode 600)
  with `android/key.properties` gitignored. CI receives it through encrypted repository secrets
  (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) and prints the APK
  certificate digest with `apksigner verify --print-certs` during the release build.
- Residual: whoever holds the keystore can sign updates that existing installs accept. Back the
  keystore up offline; if it is lost, existing installs can only move to a new key via uninstall
  plus restore-from-backup. A GitHub account takeover can publish a release but cannot produce an
  installable APK without the key.

### 7. Clipboard and export surfaces

- CSV export and JSON backup copy to the system clipboard; other apps with clipboard access can read
  it. Both are explicit user actions. Import validates shape and reports errors without touching
  live data.

## Removed in this change

- The phone + WhatsApp OTP + PIN login built earlier in the same session is not part of the app: no
  auth screens, no token storage, no auth dependency in `main.dart` or Settings.
- Its backend (`brewlog-api`) was stopped and disabled, its tunnel ingress was removed (the public
  hostname now answers 404 from the tunnel), and its SQLite file with the test account was deleted.
  The service code stays under `~/apps/brewlog-api` for when login returns.
