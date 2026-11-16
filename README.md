# NovaWeave

**Connecting knowledge. Protecting agriculture. Transforming food systems.**

NovaWeave is an AI-powered agricultural ecosystem. One Flutter codebase delivers it to
Android, iOS, the web, Windows, macOS and Linux, so farmers, researchers, extension
officers, students, food processors, agribusinesses and innovators work from one place,
including on low-end phones and on laptops.

---

## What is in the app

| Module | What it does | Status |
|---|---|---|
| **AI Crop Protection** | Symptom-based diagnosis of diseases and pests for 10 crops, with management steps. Disease-risk model from temperature, humidity and leaf wetness, a 7-day outlook and early warnings. | Working (rule-based engines) |
| **Food Loss Prevention** | Predicts remaining shelf life from storage temperature, humidity and days since harvest, with specific actions. | Working (Q10 storage model) |
| **Research Intelligence** | Live search of the open OpenAlex scholarly index, topic shortcuts, abstracts and DOI links. | Working (needs internet) |
| **AgriCommunity** | Share techniques, questions and ideas. Tags, likes, comments. | Working (on-device storage) |
| **Food Processing & Value Addition** | Batch cost estimator, suggested pack price at a target margin, step-by-step processing guides. | Working |
| **Agricultural Marketplace** | Post sell and buy listings, filter, and view average price insights. | Working (on-device storage) |
| **AgriLearn** | Short courses (IPM, post-harvest, value addition, soil health) with lesson progress. | Working (on-device storage) |
| **Profile** | Role, region, local data reset. | Working |

### Honest status

* **Sample data** is clearly labelled in the app. Yields, shelf-life base values, and risk
  thresholds are illustrative defaults. They are meant to be calibrated with local data.
* **Diagnosis and risk outputs are decision support**, not a replacement for an extension
  officer or a lab. Every diagnosis card says so.
* **Photo-based (computer-vision) diagnosis** is on the roadmap and is not in this build.
* **Multi-device sync, buyer-seller messaging and a server-side AI model** are planned. The
  storage and repository layers are already separated so a backend can replace them without
  rewriting the UI.

---

## Architecture

```
lib/
├── main.dart                 # bootstrap (async storage init)
├── app.dart                  # providers + MaterialApp.router + theme mode
├── core/
│   ├── router/app_router.dart    # routes, adaptive shell branches
│   ├── storage/local_store.dart  # failure-tolerant key/value store (JSON)
│   ├── theme/app_theme.dart      # Material 3 tokens, light + dark
│   └── widgets/                  # adaptive nav shell, cards, banners, helpers
└── features/
    ├── crop_protection/   knowledge_base · diagnosis_engine · risk_model · screen
    ├── food_loss/         spoilage_model · screen
    ├── processing/        processing_calculator · screen
    ├── research/          research_service (OpenAlex) · screen
    ├── community/         community_store · screen
    ├── marketplace/       marketplace_store · screen
    ├── learn/             learn_store · screen
    ├── profile/           profile_store · screen
    └── home/              home_screen (dashboard + module grid)
```

Design principles:

* **Pure models, thin UI.** Diagnosis, risk, shelf-life and cost logic are plain Dart with
  no Flutter imports. They are unit-tested and easy for extension officers to audit.
* **Offline-first.** Everything except live research search works without a connection.
* **Adaptive layout.** Bottom navigation on phones, navigation rail on wide screens, and
  responsive grids. No fixed-width layouts.
* **Platform-safe storage.** If browser or device storage is unavailable, data stays in
  memory instead of crashing the app.
* **Icons and fonts are built in.** Material icons ship with Flutter. No external icon packs
  or paid assets are needed.

---

## Getting started

Requirements: Flutter stable with Dart 3.13 or newer (developed on Flutter 3.47.7) and the
platform toolchain for the target you want.

```bash
git clone https://github.com/novasec-spec/NovaWeave.git
cd NovaWeave
flutter pub get

flutter run -d chrome          # web (needs Chrome)
flutter run -d linux           # desktop
flutter run                    # connected Android/iOS device or emulator
```

Quality checks (the same ones run in CI):

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
```

---

## Platform targets

| Platform | Build command |
|---|---|
| Web | `flutter build web --release` |
| Android | `flutter build apk --release` |
| iOS | `flutter build ios --release` (requires macOS + Xcode) |
| Linux | `flutter build linux --release` |
| Windows | `flutter build windows --release` (requires Visual Studio) |
| macOS | `flutter build macos --release` (requires macOS + Xcode) |

---

## Roadmap

1. **Computer-vision diagnosis:** photo of leaf or pest → on-device classifier (TFLite or
   ONNX) feeding the same knowledge base.
2. **Live weather feed** for the risk model, plus region-calibrated thresholds from
   extension services.
3. **Backend and sync:** accounts, cross-device community and marketplace, moderation.
4. **Messaging** between buyers and sellers, and escrow-ready listings.
5. **Multilingual UI** and low-bandwidth mode (offline pack of knowledge and lessons).
6. **Verified expert badges** for AgriCommunity and AgriLearn content.

---

## Contributing

Pull requests are welcome. Please keep:

* Domain logic in pure Dart files under `features/*` with unit tests in `test/`.
* Every new knowledge-base claim sourced or marked as a general practice guideline.
* CI green (`format`, `analyze`, `test`, `build web`).

## License

To be decided by the team before public release.
