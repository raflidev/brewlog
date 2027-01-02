<div align="center">

# Brewlog

**A quiet coffee journal for the cups you actually drink.**

[![CI](https://github.com/raflidev/brewlog/actions/workflows/ci.yml/badge.svg)](https://github.com/raflidev/brewlog/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/raflidev/brewlog?color=245C40)](https://github.com/raflidev/brewlog/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-245C40)](LICENSE)

</div>

<p align="center">
  <img src="docs/screenshots/01-home.png" width="24%" alt="Home">
  <img src="docs/screenshots/02-beans.png" width="24%" alt="Your beans">
  <img src="docs/screenshots/03-journal.png" width="24%" alt="Journal">
  <img src="docs/screenshots/04-insights.png" width="24%" alt="Insights">
</p>

Brewlog keeps track of your coffee: the bag you opened this morning, the latte you grabbed at
noon, the beans left on the shelf, and what all of it costs by the end of the month. It takes a
few taps to log a cup, and in return you get an honest picture of your habit: what you drank,
what you spent, and how much staying in saved you.

No account, no feed, no notifications begging for attention. Just your coffee, on your phone.

---

## A day with Brewlog

**Morning.** You brew a V60 with the Kintamani bag. Tap **Log a Brew**, pick the bean, check the
dose it remembers for you, hit save. Brewlog takes 15 g off that bag and adds the cup to your day.

**Noon.** Iced latte at Kopi Tuku. Tap **Log a Café**, write the price, add a photo, rate it.
Café cups stay in the journal and count toward your spending, without touching your bean shelf.

**Evening.** You open **Journal**, scroll today's photos, swipe a cup to make it a favourite,
and turn one photo into a **sticker** for your collection.

**End of the month.** **Insights** tells you how many cups you had, what they cost, how the spend
compares to the month before, and the one number that makes home brewing feel worth it: how much
you kept by brewing at home.

---

## What you can do

### Home
A dashboard that fits on one screen: a greeting, your current streak, this month's cups and
total coffee cost, a yearly heatmap of every day you drank coffee, and one-tap shortcuts to log
a brew, log a café, or add beans. The heatmap expands into a full year view with your longest
streak and a day-by-day sheet.

### Journal
Opens on the **sticker tray**, a wall of your coffee stickers in different sizes. Tap one for a
sheet with when, where, how much and how it tasted, or jump straight to the full entry. The tabs
cover the rest: **Timeline** groups entries by day and swipes to favourite or delete (with undo),
**Photo grid** is a wall of every cup, **Carousel** flips through entries, **Calendar** shows the
month as a grid. Filter everything by All Coffee, Home Brew, Café, or Favourites.

### Your beans
Your shelf, not a spreadsheet. Each bag shows a photo, how many grams are left, the cost per
brew, roast level and process, with Active and Archived tabs, a favourites strip, search and
sort. Open a bag to see its stock bar, cost per cup, brew history and a button to brew with it.
Adding a bag shows the cost per gram, cost per brew and servings before you save, and lets you
take or pick a photo of the packaging.

### Logging
**Log a brew** walks through the bean, the method (V60, Immersion, AeroPress, French Press,
Espresso, Cold Brew, Clever Dripper, or your own), dose, water, time, temperature, extras, a
rating and notes. Photos are optional: attach a gallery while logging, or open the saved brew
later to add or remove photos without re-logging it. Brewing deducts stock from the bag for you.
**Log a café** records the café, place, price, rating and photo (from your gallery or camera).
Either entry can be opened later to read the whole story of that cup, log it again, or turn it
into a sticker.

### Sticker studio
Brewlog crops and cuts out the cup for you. A short auto crop screen confirms cup detected,
4:5 frame and background removed, then you pick a card colour, adjust size and angle, and save
it as a sticker card. Your journal becomes a scrapbook of mornings rather than a list of rows.

### Insights
Coffee, in numbers. Pick a month and see your budget and how much is left, your average spend
per day and per cup, the split between home brews and café visits, monthly spending next to last
month, your favourite beans, the brewing methods you reach for, and the cafés you visit most.
The savings card is the one to show your friends: what those home brews would have cost at a
café, minus what you actually paid.

### Settings
Default dose, favourite method, monthly budget, appearance (light, dark, or follow the system),
reminders, units and a profile card. Everything is saved on the device.

---

## Good to know

- **Private by default.** Everything lives on your phone. A fresh install starts empty and asks
  for your name and email once; there is no sign-up, no cloud and no analytics.
- **Works offline.** Log a cup on the train; the numbers are already on your device. Writes are
  double-buffered and schema-versioned, so app updates never wipe your log.
- **Backup and restore.** Settings → *Backup data* copies your whole journal as JSON; paste it back
  under *Pulihkan dari backup* after a reinstall or on a new phone.
- **Updates from inside the app.** Android builds check GitHub Releases from Settings, verify the
  APK's SHA-256 checksum, and open the system installer. Details and the threat model:
  [docs/security.md](docs/security.md).
- **Light and dark.** The whole app has a dark theme that follows your system, or you can pin it.
- **Made from a design, not a template.** Layout, colour and type come from
  [brewlog-coffee-journal.pen](https://pen.dev), a pen.dev design file.

---

## Get Brewlog

- **Android:** download the latest APK from the
  [Releases page](https://github.com/raflidev/brewlog/releases). Builds from v1.1.0 are signed with
  the project release key; Android will ask once to allow installing from this source, and later
  updates install in place from Settings. Older v1.0.1 installs were debug-signed: back up first,
  then reinstall (see [docs/security.md](docs/security.md)).
- **Web:** the release also ships a `brewlog-vX.Y.Z-web.zip` bundle you can host anywhere.
- **iPhone:** no signed release yet; build from source and run it in the iOS Simulator
  (needs Xcode, see [DEVELOPING.md](DEVELOPING.md)).
- **From source:** see [DEVELOPING.md](DEVELOPING.md) for the three commands it takes.

---

## Credits

Designed in [pen.dev](https://pen.dev) as `brewlog-coffee-journal.pen`, built with Flutter.
Coffee photographs are placeholders from the design file. MIT licensed, see [LICENSE](LICENSE).
