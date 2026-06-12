## 1. Setup & Config

- [x] 1.1 Add `mobile_scanner` dependency to pubspec.yaml
- [x] 1.2 Create `lib/core/api/api_config.dart` with DeepSeek API key, add to `.gitignore`
- [x] 1.3 Add camera permission to `AndroidManifest.xml`
- [x] 1.4 Create domain service directories under all features with `.gitkeep`

## 2. Domain Services

- [x] 2.1 Create `features/library/domain/library_service.dart`: shelf transition rules, date recording, auto-finish detection
- [x] 2.2 Create `features/session/domain/session_service.dart`: reading speed calc, finish detection
- [x] 2.3 Create `features/stats/domain/streak_service.dart`: current streak, longest streak from date set
- [x] 2.4 Create `features/settings/domain/goal_service.dart`: daily/yearly goal progress %
- [x] 2.5 Write unit tests for all 4 domain services

## 3. Reactive DAO Methods

- [x] 3.1 Add `watchBooksByShelf(Shelf)` to BookDao returning `Stream<List<Book>>`
- [x] 3.2 Add `watchBookById(int)` to BookDao returning `Stream<Book?>`
- [x] 3.3 Add `watchSessionsByBook(int)` to SessionDao returning `Stream<List<ReadingSession>>`
- [x] 3.4 Add `watchNotesByBook(int)` to NoteDao returning `Stream<List<Note>>`
- [x] 3.5 Add `watchGoal()` to GoalDao returning `Stream<Goal?>`

## 4. Migrate Providers to Streams

- [x] 4.1 Migrate `booksByShelfProvider` from `FutureProvider` to `StreamProvider`
- [x] 4.2 Migrate `_bookDetailProvider` and `_sessionsProvider` in book_detail_screen.dart
- [x] 4.3 Migrate `_notesProvider` in notes_screen.dart
- [x] 4.4 Migrate `_homeDataProvider` to use reactive streams
- [x] 4.5 Migrate `_statsProvider` to use reactive streams
- [x] 4.6 Migrate `_goalProvider` in settings_screen.dart
- [x] 4.7 Remove manual `ref.invalidate()` calls no longer needed
- [x] 4.8 Run `flutter analyze` and fix any provider type errors

## 5. Floating Dock Widget

- [x] 5.1 Create `lib/shared/widgets/floating_dock.dart`: dock widget with glassmorphism style
- [x] 5.2 Implement 3 primary navigation tabs: Library, Dashboard, Settings
- [x] 5.3 Implement contextual action buttons that change based on `GoRouterState` location
- [x] 5.4 Integrate dock into `AppShell` in `router.dart`, replacing old `BottomNavigationBar`
- [x] 5.5 Add dock animation (subtle fade/scale on tab switch)

## 6. Quick Note Bottom Sheet

- [x] 6.1 Create `lib/shared/widgets/quick_note_sheet.dart`
- [x] 6.2 Wire quick note action in dock
- [x] 6.3 Handle save via NoteDao

## 7. Search as Overlay

- [x] 7.1 Convert search UI to overlay route (custom transition page)
- [x] 7.2 Wire search action in dock
- [x] 7.3 Add ISBN text input field
- [x] 7.4 On book add, dismiss and navigate to new book

## 8. Barcode Scanner

- [x] 8.1 Create scanner screen with `mobile_scanner`
- [x] 8.2 Implement ISBN detection → lookup
- [x] 8.3 Show result preview card
- [x] 8.4 Handle add-to-library flow
- [x] 8.5 Handle camera permission denied
- [x] 8.6 Wire scanner action in dock

## 9. Update Router & Remove Old Tabs

- [x] 9.1 Keep Search and Stats routes but transition to dock-based navigation
- [x] 9.2 Add scanner route
- [x] 9.3 Remove old `BottomNavigationBar`, replaced by `FloatingDock`
- [x] 9.4 Update navigation logic to use `DockTab` enum

## 10. Wire API Config

- [x] 10.1 Update `aiServiceProvider` to read from `ApiConfig`
- [x] 10.2 Remove `apiKeyProvider` StateProvider
- [x] 10.3 Clean up `ai_providers.dart`

## 11. Cleanup & Verification

- [x] 11.1 Run `flutter analyze` — 0 issues
- [x] 11.2 Run `flutter test` — 35/35 pass
- [x] 11.3 Remove empty domain directories
- [x] 11.4 Verify all navigation flows work end-to-end
- [x] 11.5 Run `flutter build apk --debug` ✓
