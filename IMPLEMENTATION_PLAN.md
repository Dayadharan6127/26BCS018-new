# SpareSwap — Flutter & Dart Implementation Plan

## Goal
Build **SpareSwap**, a fully usable local marketplace prototype for buying and selling used car and bike parts. It helps buyers discover parts, verify vehicle fitment, inspect seller ratings, and arrange safe pickups, while giving sellers a way to create photo listings and manage incoming requests.

- **Local-First Demo:** Fully functional offline using `SharedPreferences` and clearly labelled fictional demo users, listings, reviews, and pickup requests.
- **Backend-Ready Architecture:** All data access sits behind abstract repository interfaces so a live multi-user backend (REST, Firebase, or Supabase) can be swapped in later without rewriting screens or controllers.
- **Privacy by Default:** Public listings expose only masked aliases (e.g., `Aarav K. (Demo)`) and approximate area/zone (`Indiranagar Zone (~2.8 km)`). Safe public meetup zones and relay codes unlock only after a pickup request is accepted.

---

## Screens & Bottom Navigation

Bottom navigation uses a 4-destination Material 3 `NavigationBar`:
1. **Browse** (`browse_screen.dart`) — Search bar, vehicle/category/fitment filter chips, demo data banner, and listing cards with approximate zone badges.
2. **Sell** (`sell_screen.dart`) — Create listings (with photo attachment support planned in M3) using approximate zone only, plus manage/delete active listings.
3. **Requests** (`requests_screen.dart`) — Two-tab view (**Buyer** sent requests and **Seller Inbox** incoming requests) with pending badge count, accept/decline/cancel/complete actions, and unlocked safe meetup details.
4. **Garage** (`garage_screen.dart`) — Saved car/bike profiles, active vehicle switcher for fitment checks, privacy & architecture summary, and **Reset Demo Data**.

Secondary pushed screen:
- **Part Details** (`part_detail_screen.dart`) — Full description, fitment check against active vehicle, seller alias/rating/reviews card, privacy notice, and **Request Safe Pickup** bottom sheet.

---

## Data Model & Local Persistence (Offline-First)

### Core Models (`lib/models/marketplace_models.dart`)
- `VehicleProfile` — `id`, `type` (car/bike), `make`, `model`, `year`, `variant`.
- `PartListing` — `id`, `title`, `description`, `vehicleType`, `category`, `condition`, `priceInr`, `compatibleModels`, `approxArea`, `approxDistanceKm`, `sellerAlias`, `sellerRating`, `photoPaths` (M3), `isMine`, `isDemoData`, `createdAt`.
- `PickupRequest` — `id`, `listingId`, `listingTitle`, `approxArea`, `offeredPriceInr`, `buyerAlias`, `sellerAlias`, `preferredWindow`, `note`, `status`, `isIncomingToSeller`, `safeMeetupZone`, `relayCode`, `createdAt`.
- `SellerReview` *(planned in M4)* — `id`, `sellerAlias`, `reviewerAlias`, `rating`, `comment`, `isDemoData`, `createdAt`.

### Repository Layer (`lib/services/`)
- `MarketplaceRepository` — Abstract interface for listings, pickup requests, garage vehicles, (and reviews in M4).
- `LocalDemoRepository` — Active offline implementation using `SharedPreferences` + JSON serialization with clearly labelled fictional demo data.
- `RemoteMarketplaceRepository` *(future)* — Placeholder boundary for live multi-user networking (auth, real-time chat, cloud photo storage, server-side location fuzzing).

---

## Theme & `lib/` Folder Structure

**Theme:** Material 3 (`AppTheme.light` and `AppTheme.dark`) seeded with deep automotive teal (`#0F766E`), supporting system light/dark mode.

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── models/
│   └── marketplace_models.dart
├── providers/
│   └── marketplace_controller.dart
├── screens/
│   ├── browse_screen.dart
│   ├── part_detail_screen.dart
│   ├── sell_screen.dart
│   ├── requests_screen.dart
│   └── garage_screen.dart
├── services/
│   ├── marketplace_repository.dart
│   └── local_demo_repository.dart
├── theme/
│   └── app_theme.dart
└── utils/
    └── formatters.dart
```

---

## Milestones

| Milestone | Deliverable | Screenshot | Status |
|---|---|---|---|
| **M1** — Core Architecture & Local Repo | Models, `MarketplaceRepository` interface, `LocalDemoRepository`, `MarketplaceController`, `AppTheme`, `formatters.dart`. | — | Done (`b02ae7e`) |
| **M2** — Marketplace Prototype Screens | Browse, Part Details, Sell, Requests (Buyer/Seller Inbox), Garage, privacy masking, and demo data banners. | `01-browse.png` | Done (`b02ae7e`) |
| **M3** — Photo Listings & Template Cleanup | Add local photo picker/preview/fallback on `SellScreen` & `PartDetailScreen`; remove unused template screens (`calculator_screen.dart`, etc.). | `02-sell-photo.png` | Pending |
| **M4** — Fictional Seller Reviews & Ratings | Add `SellerReview` model, fictional demo reviews on `PartDetailScreen`, and optional post-pickup rating dialog in `RequestsScreen`. | `03-part-details-reviews.png` | Pending |
| **M5** — Comprehensive Tests & README | Unit/widget tests for fitment filter, pickup lifecycle, privacy masking, and review display; update `README.md` with SpareSwap details. | `04-requests-flow.png` | Pending |
| **M6** — Release Artifacts & Final Audit | Final `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release`, and size report in `apk/`. | `05-garage-privacy.png` | Pending |

---

## Verification at Each Milestone
- `flutter analyze` → **0 errors** (run inside `Source-Code/`)
- `flutter test` → **all tests pass**
- Capture screenshot in Chrome (`flutter run -d chrome --web-port=8080`) into `assets/screenshots/NN-short-name.png` where applicable
- Two-commit progression via `/commit-progression-changelog-builder` (`<change>` + `docs(changelog): record progression for <hash>`)

---

## Risks & Open Questions
- **Merge conflict markers:** `setup/AGENTS.md` and `setup/COMMIT_COMMAND.md` currently contain unresolved conflict markers (`<<<<<<< HEAD` … `>>>>>>> c3486bc`) and should be resolved cleanly.
- **Photo storage on Web vs. Android:** Local file paths differ across platforms; use `image_picker` with cross-platform preview/bytes or placeholder fallbacks so both Chrome and Android work reliably.
- **Package rename:** `Source-Code/pubspec.yaml` still uses `name: rainwater_calculator`; renaming to `spareswap` will update import paths in `test/widget_test.dart`.
- **Backend migration:** When moving past demo mode, server-side validation must enforce contact/location masking so clients never receive raw addresses before pickup acceptance.
