# SpareSwap

> **Platform:** Android & Web (Flutter)  
> **Latest Release:** `v1.0.0` — `apk/SpareSwap.apk`  
> **Status:** Local Marketplace Prototype (Offline Demo Mode)

---

## Description

**SpareSwap** is a local marketplace prototype for buying and selling used car and bike parts. It helps buyers find compatible parts nearby, compare options, inspect seller ratings, and arrange safe public pickups, while giving sellers a guided way to create listings with photo previews and manage incoming requests.

- Runs **offline-first** using `SharedPreferences` and clearly labelled **fictional demo data**.
- Keeps live multi-user networking separated behind `MarketplaceRepository` and `AuthenticatedMarketplaceBackend` interfaces so a real backend can be added later without rewriting the UI.
- Protects user privacy by masking contact details and exact street addresses; safe public meetup zones and relay codes unlock only after a pickup request is accepted.
- Built with an accessible **Material 3** design system (light and dark themes, 48×48dp minimum touch targets, semantic INR price tags).

---

## Key Features

- **Marketplace Dashboard (`Explore`):** Case-insensitive search by part name, category, model, area, and normalised manufacturer part number (distinguishing exact vs. partial matches). Includes vehicle selector, car/bike filters, category chips, condition and max-price filters, manual area entry (no GPS required), and sorting (Relevance / Price).
- **Listing Details:** Horizontal demo photo gallery, INR `PriceTag`, condition/demo chips, compatible vehicle models, seller alias & rating, and a **Specification & Verification Status** card separating seller-declared info from catalog-matched fitment.
- **Guided Seller Interface (`My Listings`):** Create, save as draft, edit (preserving unique listing ID), and delete listings with confirmation. Supports photo previews (up to 4) with camera/gallery selection, compression indicator, EXIF GPS stripping notice, and availability states (`Available`, `Reserved`, `Sold`).
- **Saved & Buyer Tools (`Saved`):** Quick access to parts matching your active vehicle, side-by-side comparison of up to 2 listings (price, condition, area), warning flags for missing part numbers or noted defects, compatibility notes, and a 5-item pre-purchase inspection checklist.
- **Pickup Workflow (`Requests`):** Buyer sent requests and Seller Inbox with pending badge count. Supports accept, decline, cancel, and mark picked up. Prevents duplicate reservations and automatically syncs listing availability (`accepted` → `reserved`, `completed` → `sold`, `declined`/`cancelled` → `available`).
- **Vehicle Profiles, Privacy & Preferences (`Profile`):** Save multiple cars and bikes (unknown year/variant left unspecified rather than guessed), manage notification/privacy toggles, review architecture summary, and delete/reset local demo data.
- **Trust, Safety & Ratings Services:** `FitmentService` (explicit catalog vs. seller-declared vs. unknown compatibility), `ReviewService` (one review per completed pickup, average rating, reporting, clearly labelled sample reviews), and `SafetyModerationService` (report/block users & listings, anti-stolen/counterfeit policy, safety-critical part disclaimers).
- **Resilient Screen States:** Reusable `LoadingStateView`, `EmptyStateView`, `ErrorStateView` (with Retry), and `OfflineBanner`.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter `3.50.3` (stable), Dart `3.14.3` |
| **UI & Design** | Material 3 (`material_ui: ^1.14.0`, light/dark themes, 48dp touch targets) |
| **State Management** | `ChangeNotifier` (`MarketplaceController`) + `ListenableBuilder` |
| **Local Storage** | `shared_preferences: ^2.5.3` (active runtime); `sqlite_schema.dart` (versioned DDL & FK schema ready for `sqflite`) |
| **Testing & Quality** | `flutter_test`, `flutter analyze`, `flutter_lints: ^6.0.0` |
| **Build & Release** | Android SDK, OpenJDK 17, Git, GitHub |

All dependencies are free, open-source packages (BSD-3-Clause / MIT). No paid services or API keys are required.

---

## Setup & Run Instructions

1. **Prerequisites:** Flutter `3.50.3+`, Dart `3.14.3+`, Android SDK, JDK 17.
2. **Install dependencies:**
   ```bash
   cd Source-Code
   flutter pub get
   ```
3. **Analyze & run tests:**
   ```bash
   flutter analyze
   flutter test
   ```
4. **Run the app:**
   ```bash
   flutter run          # Connected Android device/emulator
   flutter run -d chrome --web-port=8080   # Web browser
   ```
5. **Build release APK:**
   ```bash
   flutter build apk --release
   ```

---

## Demo Scope & Verification

- **Demo Scope:** All seeded users, listings, reviews, and meetup zones are **fictional demo data**. No live backend server is configured (`UnconfiguredBackend.isConfigured == false`).
- **Static Analysis:** `flutter analyze` — **0 issues found**.
- **Automated Tests:** `flutter test` — **21/21 tests passing** across 8 test files (`domain_models_test.dart`, `fitment_service_test.dart`, `input_validators_test.dart`, `listing_indexer_test.dart`, `review_service_test.dart`, `safety_moderation_service_test.dart`, `pickup_and_photo_test.dart`, `widget_test.dart`).
- **Physical Android Device:** Not yet tested on a physical device (`adb devices -l` reported no attached devices).

---

## Known Limitations

- **Offline-Only Runtime Storage:** `LocalDemoRepository` uses `SharedPreferences`; `SqliteSchema` (`lib/services/sqlite_schema.dart`) and `AuthenticatedMarketplaceBackend` (`lib/services/remote_backend_contract.dart`) are ready contracts not yet wired to native `sqflite` or a live server.
- **Simulated Photo Capture:** `LocalDemoPhotoService` simulates compression, EXIF GPS stripping, and private app storage paths without native `image_picker` camera/gallery binaries.
- **Notifications UI Only:** Pickup reminder and request alert toggles exist in `GarageScreen`; native `flutter_local_notifications` scheduling is not yet wired.
- **Template Package Name:** `Source-Code/pubspec.yaml` still uses `name: rainwater_calculator`.
- **Template Docs Conflicts:** `setup/AGENTS.md` and `setup/COMMIT_COMMAND.md` contain unresolved merge conflict markers from earlier template history.

---

## Latest Release & APK

- **Version:** `v1.0.0`
- **APK File:** [`apk/SpareSwap.apk`](apk/SpareSwap.apk)
- **Changelog:** See [CHANGELOG.md](CHANGELOG.md) for the complete commit-by-commit progression history.
