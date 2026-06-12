## Why

The app works but feels like a collection of disconnected screens — data doesn't refresh after actions, navigation is scattered across 5 bottom tabs, and there's no central hub for quick actions. Users shouldn't hunt through tabs to add a note or start a session. This change unifies the app around a floating dock, fixes data staleness with reactive streams, adds barcode scanning for rapid book entry, and moves foundational config (API key) out of the UI.

## What Changes

- **Floating dock navigation**: Replace the 5-tab bottom nav with a 3-tab layout (Library, Dashboard, Settings) plus a contextual actions section that changes based on the current screen. Includes a FAB-style floating dock with blur/transparency.
- **Reactive data layer**: **BREAKING** — Migrate all `FutureProvider` / `FutureProvider.family` queries to `StreamProvider` using Drift's `.watch()`. Eliminates all manual `ref.invalidate()` bugs. Data auto-refreshes on any DB write.
- **Domain services**: Extract business logic from UI and DAO layers into `features/*/domain/` use cases (streak calc, finish detection, speed calc, goal progress, book dedup).
- **Barcode scanner**: New `mobile_scanner` integration. Scan ISBN barcodes to instantly look up books via Google Books + Open Library APIs and add to library.
- **API config**: Move DeepSeek API key from Settings UI into a config file (`lib/core/api/api_config.dart`). File added to `.gitignore`.
- **Quick note**: Add notes from any screen via a bottom sheet triggered from the dock.
- **Search as overlay**: Remove Search as a bottom tab. Access it from the dock as an overlay/dialog.
- **Stats accessible from dock**: Remove Stats as a bottom tab. Access it from Dashboard or dock.

## Capabilities

### New Capabilities
- `navigation-dock`: Floating contextual dock with 3 primary tabs + dynamic action buttons. Replaces bottom navigation bar.
- `barcode-scanner`: Camera-based ISBN scanning via mobile_scanner with lookup and add-to-library flow.
- `api-config`: DeepSeek API key stored in source code config file, excluded via .gitignore.
- `quick-note`: Add notes/quotes from any screen via bottom sheet overlay.

### Modified Capabilities
- `book-library`: Add reactive stream-based queries. Add domain service for shelf transitions. Add barcode scanner entry point.
- `book-search`: Convert to overlay/dialog accessible from dock. Remove as standalone tab.
- `reading-sessions`: Add domain service for finish detection and speed calculation. Reactive session lists.
- `notes-quotes`: Add quick-note entry point from dock. Reactive note lists.
- `reading-statistics`: Add domain service for streak calc. Reactive stats data. Remove as standalone tab.
- `reading-goals`: Add domain service for goal progress computation. Reactive goal data.

## Impact

- **Breaking changes**: All `FutureProvider` data queries replaced with `StreamProvider`. Existing screens will need provider rewiring.
- **New dependency**: `mobile_scanner` (ML Kit barcode scanning)
- **Removed dependencies**: `dart_openai` (no longer needed — using direct HTTP for DeepSeek, already implemented)
- **Restructured navigation**: `go_router` routes updated. Search and Stats removed from ShellRoute. New FloatingActionButton location logic.
- **New files**: `lib/core/api/api_config.dart`, `lib/shared/widgets/floating_dock.dart`, `lib/shared/widgets/quick_note_sheet.dart`, `lib/features/*/domain/*.dart` (6+ use cases)
- **Modified files**: All screen files, all provider files, `app/router.dart`, `main.dart`
