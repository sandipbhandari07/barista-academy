# Barista Academy

**Learn Coffee. Master Skills.**

A complete, production-quality, **100% offline-first** Flutter mobile application designed to train learners from absolute beginner to professional specialty barista — with zero login, zero user account, zero backend dependency, and zero locked content.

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
