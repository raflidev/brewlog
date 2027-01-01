<div align="center">

# Brewlog

**A coffee journal that keeps score — every cup logged, every bag tracked, every rupiah accounted for.**

[![CI](https://github.com/raflidev/brewlog/actions/workflows/ci.yml/badge.svg)](https://github.com/raflidev/brewlog/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.50.4-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Release](https://img.shields.io/github/v/release/raflidev/brewlog?color=245C40)](https://github.com/raflidev/brewlog/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-245C40)](LICENSE)

</div>

<p align="center">
  <img src="docs/screenshots/01-home.png" width="24%" alt="Home">
  <img src="docs/screenshots/02-beans.png" width="24%" alt="Beans">
  <img src="docs/screenshots/03-journal.png" width="24%" alt="Journal">
  <img src="docs/screenshots/04-insights.png" width="24%" alt="Insights">
</p>

Brewlog is a mobile-first Flutter app for people who drink coffee on purpose: log what you
brew at home, log what you drink at a café, keep your bean shelf honest, and see what it all
costs. It was built from a
[pen.dev](https://pen.dev) design document (`brewlog-coffee-journal.pen`) — the palette,
typography, spacing and every screen below come from that file, not from a template.

Runs as a **Flutter app** (Android + Web); `flutter build web` produces a deployable
web bundle, and the Android build ships as a release APK.

---

## What it does

### Home — the daily dashboard
- Greeting, active day streak pill, and a date eyebrow.
- Dark **monthly overview** card: cups drank and total coffee cost this month.
- Quick actions to log a brew / log a café / add beans (bottom-sheet picker on the `+` FAB).
- **26-week heatmap** of daily cups (5-step heat scale) with month labels.
- Recent journal entries and the current bean shelf, one tap away.

### Journal — five ways to look at the same history
Filter by **All Coffee / Home Brew / Café / Favorites**, then switch views:

| View | What it does |
|---|---|
| **Timeline** | Entries grouped by day (`TODAY`, `YESTERDAY`, …), price + star rating. Swipe an entry to favorite, edit or delete; long days collapse into "N more entries". |
| **Photo grid** | Three-column wall of every coffee photo. |
| **Stickers** | The sticker cards you made in the Sticker studio. |
| **Carousel** | Paged, swipeable entry cards. |
| **Calendar** | Month grid with per-day cups; tap a day to see its entries. |

### Beans — inventory, not just a list
- **Active / Archived** tabs with live counts, favorites strip, search and sort.
- Bean card: photo, remaining grams, `Rp / brew`, roast level, process, default dose.
- Bean detail: stock bar, cost per cup, servings left, brew history, "Log a brew with this bag".
- **Add bean** form with a live cost preview (`cost per gram`, `cost per brew`, total servings).

### Logging
- **Log a brew** — pick the bag, method (V60, Immersion, AeroPress, French Press, Espresso,
  Cold Brew, Clever Dripper, Custom), dose, water, time, temperature, extras, rating, notes.
  Brewing **deducts stock** from that bag automatically.
- **Log a café** — café name, location, price, rating, photo; counts as a café cup, not stock.
- **Entry detail** — the full story of one cup, with a jump into the Sticker studio.

### Sticker studio
Two-step mini editor straight from the design: dark **crop** step (aspect ratio chips, zoom
slider, auto-framed around the cup) → light **compose** step (card colour, layer list,
size/angle sliders) → saved to the journal entry.

### Insights — "coffee, in numbers"
Month picker, then:
- **Monthly coffee budget** — donut + bar, `left` amount, % of month passed.
- **Avg / day**, **avg / cup**, **home-brew savings**.
- **Actual cash out** (beans bought + café visits) vs **consumed coffee value**
  (home brews + café cups) — with a note explaining why a bag is counted once.
- **Monthly spending** line chart with % change vs previous month.
- **Home brew vs café** split donut, and the savings card (`Rp saved`, avg home vs avg café).
- **Daily cups** (last 7 days) and **monthly cups** bar charts.
- **Most brewed beans**, **favourite brewing methods** (stacked bar), **most visited cafés**.

### Settings
Profile card, default dose, favourite method, monthly budget (stepper), appearance
(**Light / Dark / Auto**), daily reminder + low-stock alert toggles, units/currency,
export & about rows. Everything is persisted locally.

> All state is stored on-device via `shared_preferences` under one JSON key (`brewlog-v1`).
> On first launch the app seeds deterministic demo data relative to today, so the charts,
> streak and monthly numbers are never empty on a fresh install.

---

## Design system

Taken from `brewlog-coffee-journal.pen` — light tokens, with a dark pair for every colour.

| Token | Light | Dark | Use |
|---|---|---|---|
| `bg` | `#F7F5F0` | `#14120F` | App background (warm paper) |
| `surface` | `#FFFFFF` | `#1E1B17` | Cards |
| `surfaceMuted` | `#F1EEE7` | `#27231E` | Chip tracks, inset panels |
| `primary` | `#245C40` | `#7BB892` | Forest green — CTAs, active states |
| `primarySoft` | `#E8F0EA` | `#22372A` | Green-tinted panels |
| `espresso` | `#30241C` | `#F5EFE6` | Primary text |
| `muted` | `#78716C` | `#A9A29A` | Secondary text |
| `sage` | `#A8BBA3` | `#8FA78B` | Soft accents |
| `caramel` | `#C49A6C` | `#D5B085` | Café moments, charts |
| `caramelSoft` | `#F5EBDD` | `#3B2D1F` | Savings card |
| `border` | `#E8E5DE` | `#39332C` | Hairlines |
| `star` | `#D8A13E` | `#D8A13E` | Ratings |
| `danger` | `#B54A35` | `#B54A35` | Destructive actions |
| `heat0…heat4` | `#EBEDE8 → #245C40` | `#26231F → #7CC594` | Heatmap scale |
| `editorBg` / `editorSurface` | `#16120F` / `#241D18` | same | Sticker crop step |

- **Type**: *Playfair Display* for display/serif headings, *Inter* for UI — both bundled in
  `assets/fonts/` (no network fetch at runtime).
- **Shape**: 12–22 px rounded cards, pill chips and a floating pill bottom nav with a raised
  centre `+` button. Charts are hand-painted `CustomPainter`s (heatmap, bars, line, donut,
  stacked bar) — no chart dependency.
- **Wide screens**: the app caps itself to a 430 px column on a tinted backdrop, so the web
  build keeps the phone composition instead of stretching.

---

## Tech stack

| | |
|---|---|
| Framework | Flutter 3.50.4 / Dart 3.14 (Material via `material_ui`) |
| State | `AppStore extends ChangeNotifier` + `InheritedNotifier` (`StoreScope.of / .read`) |
| Persistence | `shared_preferences` (single JSON document, key `brewlog-v1`) |
| Charts | custom `CustomPainter`s in `lib/widgets/charts.dart` |
| Platforms | Android, Web |
| Web host | Bun static server (`server.ts`) behind cloudflared, fronted by Cloudflare |

---

## Getting started

```bash
# prerequisites: Flutter 3.50.x (stable), Dart 3.14+
flutter pub get

# run on a device/emulator
flutter run

# run in a browser
flutter run -d chrome

# tests and static analysis (what CI runs)
flutter analyze
flutter test

# production web build
flutter build web --release
node tool/hash_entrypoint.mjs        # content-hashes main.dart.js -> main.<hash>.js
bun run server.ts                    # or: PORT=8080 bun run server.ts
```

`tool/hash_entrypoint.mjs` exists because Flutter emits an un-versioned `main.dart.js`;
hashing it after every build keeps a CDN (Cloudflare) from serving a stale app after a
redeploy. `server.ts` then revalidates everything except `/canvaskit/`.

### Android

```bash
flutter build apk --release      # needs JDK 17 + Android SDK on the machine
```

CI builds a release APK on every push and uploads it as an artifact (see below).

---

## Project structure

```
lib/
  main.dart            app entry, theme + light/dark/auto wiring, 430 px wide-screen cap
  theme.dart           BrewColors ThemeExtension (exact .pen tokens) + text styles
  models.dart          Entry, Bean, BeanBatch, AppSettings, seed generator, method/roast/process lists
  store.dart           AppStore (ChangeNotifier) + StoreScope (InheritedNotifier)
  fmt.dart             rupiah/date/time formatting helpers
  screens/
    shell.dart         ScreenScaffold, TopBar, FloatingNav, EntryRow, openQuickAdd, nav helpers
    home_screen.dart   dashboard, streak, heatmap, recent entries
    journal_screen.dart  5 views (timeline, photo grid, stickers, carousel, calendar) + filters
    beans_screen.dart / bean_detail_screen.dart / add_bean_screen.dart
    log_brew_screen.dart / log_cafe_screen.dart
    entry_detail_screen.dart / sticker_studio_screen.dart
    insights_screen.dart / settings_screen.dart / activity_screen.dart
  widgets/
    common.dart        cards, pills, buttons, steppers, toggles, text fields, segmented control
    charts.dart        Heatmap, HeatMonths, BarsChart, LineChartPainter, Donut, StackBar
assets/
  img/                 coffee photography + avatars (from the design file)
  fonts/               PlayfairDisplay.ttf, Inter.ttf
tool/hash_entrypoint.mjs   post-build cache-busting for the web export
server.ts            Bun static server for build/web (SPA fallback + cache policy)
test/widget_test.dart    unit tests for formatting helpers
docs/screenshots/    the screenshots in this README
```

## CI

`.github/workflows/ci.yml` runs on every push and pull request:

1. **analyze + test** — `flutter pub get`, `flutter analyze`, `flutter test`.
2. **build web** — `flutter build web --release` + `node tool/hash_entrypoint.mjs`,
   uploads `build/web` as an artifact.
3. **build android** — `flutter build apk --release`, uploads the APK as an artifact.

## Releases

`.github/workflows/release.yml` runs on every `v*` tag (or manually via *Run workflow*):
it verifies the code, builds the release **APK**, **AAB** and the **web zip**, and
publishes them on a GitHub Release.

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Roadmap / known gaps

- No cloud sync or accounts yet — everything lives in local storage.
- No import/export of the journal (CSV/JSON) despite the settings row.
- Android build is configured (`id.brewlog.brewlog`) but not yet released to a store.
- Sticker studio edits are in-session; the composition isn't persisted to the entry yet.
- Reminder / low-stock toggles are stored but not wired to notifications.

## License

MIT — see [LICENSE](LICENSE).
