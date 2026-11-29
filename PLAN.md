# Execution plan — Sleep Cycle Calculator

## 1. Scientific basis and product decisions

| Fact | Source | Decision in the app |
|---|---|---|
| A sleep cycle lasts **~90 min on average** (range 90–110 min); 4–6 cycles per night (N1 → N2 → N3 → N2 → REM) | [StatPearls / NCBI](https://www.ncbi.nlm.nih.gov/books/NBK526132/) | 90 min is the default, but **configurable (80–120 min)** |
| The 1st cycle is often shorter (70–100 min); later ones 90–120 min | [Sleep Foundation](https://www.sleepfoundation.org/stages-of-sleep) | The "How it works" screen explains it is an approximation |
| Normal time to fall asleep: **10–20 min**; < 8 min suggests sleep deprivation | [Sleep Foundation](https://www.sleepfoundation.org/sleep-latency); [2023 meta-analysis](https://pubmed.ncbi.nlm.nih.gov/37442016/) | 5/10/15/30 min flags kept; hint shown when choosing "Exhausted" |
| Waking from **deep sleep (N3)** causes more *sleep inertia* than from N1/N2 (REM in between) | [Sleep Med Rev](https://pubmed.ncbi.nlm.nih.gov/12531174/); [PMC6710480](https://pmc.ncbi.nlm.nih.gov/articles/PMC6710480) | Supports the premise: wake up at the end of a cycle |
| Adults: **≥ 7 h per night** | [AASM/SRS consensus 2015](https://aasm.org/seven-or-more-hours-of-sleep-per-night-a-health-necessity-for-adults/); [PMC4434546](https://pmc.ncbi.nlm.nih.gov/articles/PMC4434546/) | Rating based on **total sleep duration** |

Quality rating (based on total duration, so it works with any cycle length):

- 🟢 **Ideal:** ≥ 7 h (with 90 min: 5–6 cycles)
- 🟡 **Below recommended:** 6 h to < 7 h (with 90 min: 4 cycles)
- 🔴 **Too short:** < 6 h (with 90 min: 1–3 cycles)

The app is an **educational estimate, not a medical device** — this is stated on the "How it works" screen.

## 2. Phases

| Phase | Content |
|---|---|
| 0 — Setup | `flutter create`, `flutter_lints`, CI (GitHub Actions: format, analyze, test) |
| 1 — Domain | `lib/domain/` in pure Dart + tests (midnight crossover, time window, flags, rating) |
| 2 — UI | Dark M3 theme with AA contrast, home screen, results with color **+ icon + label** |
| 3 — Time window | "Wake me up before X" highlighting the best option; reverse mode "When to sleep?" |
| 4 — Polish | About/Sources screen, saved settings, pt-BR/en i18n, "Set alarm" button (Android) |
| 5 — Delivery | Icon, release build, updated README |

## 3. Structure

```
lib/
  core/      theme, formatting, utilities
  domain/    calculation rules (no Flutter)
  data/      settings persistence
  l10n/      translations (ARB)
  ui/        screens and widgets
test/
```
