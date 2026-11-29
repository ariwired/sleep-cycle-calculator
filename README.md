# Sleep Cycle Calculator

A minimalist mobile application built with Flutter to calculate optimal wake-up times based on the 90-minute sleep cycle rule.

This project was developed as a practical study for a mobile development course, aiming to solve the problem of calculating sleep cycles quickly before bed without relying on web browsers or bloated alarm apps.

> 🌐 **Available in English and Portuguese (Brazil).** The app follows your device language, or you can choose it in **Settings → Language** (*System / Português / English*).

<p align="center">
  <img src="docs/screenshots/1_home.png" width="200" alt="Home screen">
  <img src="docs/screenshots/2_results.png" width="200" alt="Wake-up times">
  <img src="docs/screenshots/3_window.png" width="200" alt="Wake-before window">
  <img src="docs/screenshots/4_about.png" width="200" alt="How it works">
  <img src="docs/screenshots/6_select.png" width="200" alt="Select an option and add it to the sleep log">
  <img src="docs/screenshots/5_sleep_log.png" width="200" alt="Sleep log with charts">
</p>

<p align="center"><sub>Screenshots show the Portuguese version.</sub></p>

## Features

- **Cycle Calculation:** Shows all 6 sleep cycles (1.5 h to 9 h of sleep), longest first.
- **Two modes:** *When to wake up?* (from a bedtime, default "now") and *When to sleep?* (from a wake-up time; bedtimes already in the past are hidden).
- **Tiredness Flags:** Adjusts the time it takes to fall asleep:
  * Exhausted (~5 min) — also shows a sleep deprivation hint
  * Tired (~10 min)
  * Normal (~15 min)
  * Not sleepy (~30 min)
- **Time Window Constraint:** "Wake me up before X" keeps only the cycles that fit and highlights the best one.
- **Visual Feedback:** Each result is labelled with color **and** icon + text (accessible without relying on color):

  | Label | Total sleep | With 90-min cycles |
  |---|---|---|
  | 🟢 Ideal | ≥ 7 h | 5–6 cycles |
  | 🟡 Below recommended | 6 h – 7 h | 4 cycles |
  | 🔴 Too short | < 6 h | 1–3 cycles |

- **Calculation history:** every tap on *Calculate* is saved (last 100). Open it again, load it back into the calculator (*Edit*), swipe to delete, clear all (with undo) or export as CSV.
- **Sleep log:** select an option on the results screen and tap *Add to sleep log*, or add a night manually. Edit or delete any night, clear the log (with undo) and export it as CSV.
- **Charts & stats:** hours slept per night (last 7 / 14 / 30 nights) with the 7 h goal line and tap-for-details, night quality breakdown, average sleep, nights meeting the goal and average bedtime.
- **CSV export:** shared through the system share sheet (Drive, e-mail, WhatsApp…). UTF-8 with BOM for Excel; free-text notes are protected against spreadsheet formula injection.
- **Set alarm (Android):** Opens the clock app with the alarm pre-filled.
- **Settings:** Language, cycle length (80–120 min), default tiredness, 12 h / 24 h format — saved on the device.
- **Dark Mode First:** Dark-only UI with WCAG AA contrast to avoid eye strain at night.
- **Languages:** English and Brazilian Portuguese — follows the device by default, or pick one in Settings.
- **"How it works" screen** with the science, limitations and sources.

## How the math works

The app takes the bedtime, adds the fall-asleep delay (based on the selected tiredness flag) and then adds 90-minute blocks to generate the recommended wake-up times. The *When to sleep?* mode does the same in reverse.

```
wake-up time = bedtime + fall-asleep delay + N × cycle length     (N = 1…6)
bedtime      = wake-up time − N × cycle length − fall-asleep delay
```

Times crossing midnight are handled with real dates (e.g. a "wake before 06:00" limit set at 23:00 means tomorrow).

## The science behind it

| Fact | Source |
|---|---|
| A sleep cycle (N1 → N2 → N3 → N2 → REM) lasts **~90 min on average**, 4–6 cycles per night | [StatPearls — Physiology, Sleep Stages](https://www.ncbi.nlm.nih.gov/books/NBK526132/) |
| The first cycle is often shorter (70–100 min), later ones 90–120 min | [Sleep Foundation — Stages of Sleep](https://www.sleepfoundation.org/stages-of-sleep) |
| Healthy adults take **10–20 min** to fall asleep; < 8 min suggests sleep deprivation | [Sleep Foundation — Sleep Latency](https://www.sleepfoundation.org/sleep-latency), [Meta-analysis, 2023](https://pubmed.ncbi.nlm.nih.gov/37442016/) |
| Waking from deep sleep (N3) causes more grogginess (*sleep inertia*) than waking from light sleep | [Tassi & Muzet, Sleep Med Rev](https://pubmed.ncbi.nlm.nih.gov/12531174/), [Hilditch & McHill, 2019](https://pmc.ncbi.nlm.nih.gov/articles/PMC6710480) |
| Adults should sleep **7 or more hours** per night | [AASM/SRS consensus, 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4434546/), [AASM](https://aasm.org/seven-or-more-hours-of-sleep-per-night-a-health-necessity-for-adults/) |

> **Disclaimer:** 90 minutes is an average and sleep need varies between people. This app is an educational estimate, not a medical device. If you have persistent trouble sleeping, talk to a healthcare professional.

## Getting started

Requirements: [Flutter](https://docs.flutter.dev/get-started/install) (Dart ≥ 3.13).

```bash
flutter pub get
flutter run                 # on a connected device / emulator
flutter test                # unit + widget tests
flutter build apk --release # Android APK → build/app/outputs/flutter-apk/
```

Regenerating assets (optional):

```bash
flutter test tool/generate_icon_test.dart                 # app icon PNGs
dart run flutter_launcher_icons                          # platform icons
flutter test --update-goldens tool/screenshots_test.dart # README screenshots
```

## Project structure

```
lib/
  domain/   pure-Dart sleep math (no Flutter) — calculator, tiredness, quality
  data/     settings, sleep log & calculation history (shared_preferences), CSV, stats
  core/     theme, formatting, sources, Android alarm intent
  l10n/     translations (ARB → generated AppLocalizations)
  ui/       screens and widgets
test/       unit tests (domain, data) and widget tests
tool/       icon and screenshot generators
```

See [PLAN.md](PLAN.md) for the execution plan.

## Tech Stack

* Flutter / Dart
* Material 3
* shared_preferences, flutter_localizations / intl, url_launcher, android_intent_plus, share_plus
* Charts drawn with `CustomPainter` (no chart library)

## License

This project is open-source and available under the MIT License.
