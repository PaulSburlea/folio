## Context

Folio was recently built as a MVP reading tracker with 27 Dart files across 8 features. While functional, the app suffers from three core architectural issues:

1. **Stale data**: All data queries use `FutureProvider` (one-shot), so after any mutation (add book, end session, move shelf) the UI shows old data unless manually invalidated. Most mutations forget to invalidate.
2. **Scattered navigation**: 5 bottom tabs (Home, Library, Search, Stats, Settings) dilute focus. Search and Stats are actions, not destinations.
3. **Business logic in wrong layer**: Streak calc, finish detection, speed calc live in UI or DAO code, making them untestable.

## Goals / Non-Goals

**Goals:**
- Replace bottom nav with a floating dock (3 primary tabs + contextual actions)
- Migrate all data queries from `FutureProvider` to `StreamProvider` (Drift `.watch()`)
- Extract domain services for streak, finish, speed, goal progress, dedup
- Add barcode scanner for ISBN-based book lookup
- Move DeepSeek API key to config file (`.gitignore`-d)
- Add quick-note bottom sheet accessible from any screen
- Convert Search to overlay/dialog
- Convert Stats to be accessed from Dashboard and dock, not as its own tab

**Non-Goals:**
- No UI redesign beyond navigation (colors, fonts, spacing unchanged)
- No cloud sync
- No multi-user
- No iOS support in this iteration

## Decisions

### D1: Floating dock with 3 tabs + contextual actions
```
┌──────────────────────────────┐
│  ┌───┐ ┌───┐ ┌───┐  ┌───┐  │
│  │📖 │ │📊 │ │⚙️ │  │🔍 │  │
│  │Lib│ │Dash│ │Set │  │...│  │
│  └───┘ └───┘ └───┘  └───┘  │
│  navigare principală  acțiuni│
└──────────────────────────────┘
```
The dock is a custom widget (`FloatingDock`) rendered as a `Stack` overlay in the `ShellRoute`'s `AppShell`. Actions change based on `GoRouterState` location. The dock has a glassmorphism effect (blur + transparency).

**Alternative considered**: Bottom nav with dynamic tabs — rejected because it doesn't provide the "toolbar" feel of contextual actions.

### D2: Reactive layer via Drift `.watch()` streams
All `FutureProvider.family` → `StreamProvider.family`. Drift's `.watch()` returns a `Stream<List<T>>` that emits whenever the underlying table changes. This eliminates all manual invalidation.

```dart
// Before (stale after writes):
final booksByShelfProvider = FutureProvider.family<List<Book>, Shelf>((ref, shelf) {
  return ref.watch(bookDaoProvider).getBooksByShelf(shelf);
});

// After (auto-refreshes on any DB write):
final booksByShelfProvider = StreamProvider.family<List<Book>, Shelf>((ref, shelf) {
  return ref.watch(bookDaoProvider).watchBooksByShelf(shelf);
});
```

**Alternative considered**: Manual `ref.invalidate()` after every mutation — rejected because it's brittle and already proven to fail (5+ missing invalidation sites found).

### D3: Domain services in `features/*/domain/`
Each domain service is a plain Dart class with no Flutter dependency. They take simple types and return simple types, making them unit-testable.

```
features/session/domain/
├── session_service.dart     (finish detection, speed calc)
├── session_service_test.dart

features/library/domain/
├── library_service.dart     (shelf transition rules)
├── library_service_test.dart

features/stats/domain/
├── streak_service.dart      (streak calc, longest streak)
├── streak_service_test.dart

features/settings/domain/
├── goal_service.dart        (progress % toward daily/yearly goal)
├── goal_service_test.dart
```

### D4: Barcode scanner via `mobile_scanner` with ISBN lookup
`mobile_scanner` wraps ML Kit and provides a live camera preview widget. On barcode detection, it extracts the ISBN. The ISBN is then passed to `BookSearchService.search(isbn)` — which already handles Google Books + Open Library queries. A result preview card is shown over the camera feed.

**Why not `flutter_barcode_scanner`**: Less customizable, no live preview overlay, hard to style.

### D5: API key in config file
```dart
// lib/core/api/api_config.dart — added to .gitignore
class ApiConfig {
  static const deepseekApiKey = String.fromEnvironment('DEEPSEEK_KEY', defaultValue: 'sk-...');
}
```
Also supports env var for CI/CD. The `aiServiceProvider` reads from `ApiConfig.deepseekApiKey` instead of the UI state.

### D6: Quick note as bottom sheet
A reusable `showQuickNoteSheet(context, {int? bookId})` function that opens a modal bottom sheet. It creates a note via `NoteDao` and optionally pre-selects a book. Accessible from the dock's action section on any screen.

### D7: Search as dialog, not a route
Search is triggered from the dock's 🔍 button. It opens a full-screen dialog (`showSearch`) or an overlay page that pushes on top of the current route without a bottom tab transition. On result selection and add, it dismisses itself and navigates to the new book.

## Risks / Trade-offs

| Risk | Mitigation |
|------|-----------|
| Drift `.watch()` memory leaks if streams not closed | Riverpod auto-disposes streams when provider is no longer listened to |
| `mobile_scanner` requires camera permission on Android | Add `<uses-permission>` to manifest, handle denial gracefully |
| Dock blur effect might be janky on low-end devices | Add `clipRect` + `backdropFilter` judiciously; offer fallback solid background |
| Migrating all providers at once is risky | Do it incrementally: one feature at a time, test each before moving on |
| `mobile_scanner` version compatibility with current Flutter SDK | Pin version and test on physical device before committing |

## Migration Plan

1. Create domain services (no breaking changes — pure add)
2. Add `.watch()` methods to DAOs (backward compatible — old `.get()` still works)
3. Migrate providers one feature at a time (Library → Sessions → Notes → Stats → Home)
4. Create `api_config.dart` and wire into `aiServiceProvider`
5. Replace bottom nav with dock
6. Add barcode scanner
7. Add quick note bottom sheet
8. Convert Search to dialog
9. Remove old Search and Stats tabs from router

Rollback: Keep old bottom nav code commented. If dock fails, swap back in one commit.

## Open Questions

1. Should the dock animate in/out on scroll (hide on scroll down, show on scroll up)?
2. Barcode scanner: should it auto-add on detection, or show a preview card first?
3. Quick note: should it also support voice input (speech-to-text)?
