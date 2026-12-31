<p align="center">
  <img src="assets/images/app_logo.jpg" alt="Barista Academy Logo" width="88" style="border-radius: 20px;" />
</p>

<h1 align="center">Barista Academy</h1>

<p align="center">
  <strong>Learn Coffee. Master Skills.</strong><br/>
  A complete, production-quality, <strong>100% offline-first</strong> Flutter mobile application designed to train learners from absolute beginner to professional specialty barista — with zero login, zero user account, zero backend dependency, and zero locked content.
</p>

<p align="center">
  <a href="https://sandipbhandari07.github.io/barista-academy/">Live Showcase</a> &bull;
  <a href="https://sandipbhandari07.github.io/barista-academy/Barista_Academy_Final_App_Development_Report.pdf">Final Development Report (PDF)</a> &bull;
  <a href="https://sandipbhandari07.github.io/barista-academy/privacy-policy.html">Privacy Policy</a> &bull;
  <a href="https://github.com/sandipbhandari07/barista-academy/releases">Releases</a>
</p>

---

## App Output Showcase

<p align="center">
  <img src="docs/screenshots/app_showcase.png" alt="Barista Academy Mobile App Output Showcase" width="100%" />
</p>

### Screen-by-Screen Overview

| # | Page | What's Inside |
| :-: | :--- | :--- |
| **1** | **Home Page (Dashboard)** | Mastery progress overview (`0–100%`), completed lessons, quiz average, study streak, achievement badges, 5 quick-action shortcuts (`64 Recipes`, `AI Coach`, `Timers`, `Latte Art`, `Progress`), Continue Learning card, Daily Learning Challenge, Daily Tip, Daily Coffee Fact, and top-bar Search & Settings (`Light / Dark Mode`). |
| **2** | **Learn Page (13 Academy Modules)** | Interactive Libraries (`64 Café Recipes`, `Equipment Guide`, `Latte Art Studio`, `Brewing Methods`), skill-level filters (`All`, `Beginner`, `Intermediate`, `Advanced`, `Professional`), and all 13 structured curriculum modules with studio photography and progress bars. |
| **3** | **Offline AI Coach Page** | 100% offline conversational barista assistant directly in the bottom navigation bar — answers recipe, extraction, equipment, milk steaming, latte art, troubleshooting, and live brew-ratio math questions, automatically paired with relevant visual coffee figures. |
| **4** | **Practice & Examinations Page** | Spaced-Repetition Flashcards deck hub (`64 cards` across 8 decks), 4 quick-launch Examination Modes (`Daily Challenge`, `Weak Topics Mode`, `Time Challenge`, `Pro Certification`), and 15 Quiz Categories (`105+` verified questions across 9 interactive question types). |
| **5** | **Barista Practice Tools (Espresso Calculator)** | Live brew ratio readout (`1:2.50`), target ratio presets (`Ristretto`, `Normale`, `Café Std`, `Single`, `Lungo`), dose/yield/time sliders, live Extraction Analysis, and Refractometer Extraction Yield (`EY %`) checker — alongside 6 additional offline bar tools. |
| **6** | **64 Café Recipes Library Page** | Searchable, category-filtered manual of 64 standardized specialty coffee drinks (freshly brewed, espresso classics, hot milk, iced, frappé & signature drinks) with scalable ingredient calculators, cup specs, and step-by-step preparation guides. |

<details>
<summary><strong>View Individual Screen Outputs</strong></summary>
<br/>

| 1. Home Page | 2. Learn & 13 Modules | 3. Offline AI Coach |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01_home.png" alt="Home Page" width="240" /> | <img src="docs/screenshots/02_learn.png" alt="Learn Page" width="240" /> | <img src="docs/screenshots/03_ai_coach.png" alt="Offline AI Coach Page" width="240" /> |

| 4. Practice & Exams | 5. Espresso Calculator (Tools) | 6. 64 Café Recipes |
| :---: | :---: | :---: |
| <img src="docs/screenshots/04_practice.png" alt="Practice and Examinations Page" width="240" /> | <img src="docs/screenshots/05_espresso_calc.png" alt="Espresso Calculator Page" width="240" /> | <img src="docs/screenshots/06_recipes.png" alt="Cafe Recipe Library Page" width="240" /> |

</details>

---

## Highlights

- **100% Offline-First**: All 13 modules, 27 deep lessons, 64 standardized café recipes, 12 equipment guides, 8 latte art patterns, 10 manual brewing methods, 105+ quiz questions, 64 spaced-repetition flashcards, studio photos, SVG illustrations, offline AI Coach, SQLite progress, and local backup/restore work without internet.
- **Clean Minimalist UI (Light & Dark Mode)**: Airy pearlescent mist Light Mode and crisp deep-slate Dark Mode with smooth page transitions, font scaling, haptics toggle, low-end device animation toggle, and custom app branding.
- **Offline Barista AI Coach**: Built-in offline coffee assistant in the bottom navigation bar that answers recipe, extraction, equipment, milk steaming, latte art, troubleshooting, and live brew-ratio math questions — always paired with relevant visual figures.
- **Interactive Learning**: Coffee Cherry Anatomy diagram, Roast Curve simulator, Grind-Size Particle visualizer, Espresso Machine Anatomy & Shot Extraction simulator, 4-Step Milk Steaming guide, SCA-inspired Coffee Flavour Wheel, Brewing Control Chart, and Layered Drink Visualizers.
- **Interactive Quiz & Examination Engine**: 15 categories, 5 examination modes (Practice, Examination, Time Challenge, Weak Topics, Daily Challenge), 9 question types (Single Choice, Multiple Select, True/False, Image ID, Equipment ID, Match Pairs, Order Steps, Scenario, Recipe Calculation), confetti results, and category breakdown.
- **7 Barista Practice Tools**: Espresso Calculator (with EY % check), Coffee-to-Water Calculator, Milk Pitching Calculator, Grind Size Visual Guide, Troubleshooting Assistant, Coffee Unit Converter, and 3-Mode Barista Timer.
- **Local Progress, Achievements & Backup/Restore**: Versioned SQLite database (`sqflite`) + SharedPreferences, 8 Barista Achievement Badges, Bookmarks, Personal Study Notes, Global Offline Search, and portable JSON Backup & Restore.

## Running & Testing

```powershell
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze --no-fatal-infos

# Run full unit, AI engine, database, backup/restore, content integrity, and widget navigation tests
flutter test

# Run on a connected Android phone or emulator
flutter run

# Build a release Android APK (requires Android SDK / Gradle)
flutter build apk --release
```
