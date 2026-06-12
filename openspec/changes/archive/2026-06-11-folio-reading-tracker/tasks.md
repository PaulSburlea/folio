## 1. Project Setup

- [x] 1.1 Run `flutter create` in the folio directory to scaffold Flutter project (overwrite existing CLI scaffold)
- [x] 1.2 Add dependencies to pubspec.yaml: flutter_riverpod, riverpod_generator, drift, sqlite3_flutter_libs, go_router, http, fl_chart, cached_network_image, flutter_local_notifications, dart_openai, build_runner
- [x] 1.3 Create feature-based directory structure under lib/features/ with empty folders: home, library, search, book, session, notes, stats, settings
- [x] 1.4 Set up shared/core directories: lib/core/database/, lib/core/api/, lib/core/models/, lib/shared/widgets/
- [x] 1.5 Configure go_router in lib/app/router.dart with bottom navigation shell and route paths per design D6
- [x] 1.6 Set up Riverpod ProviderScope in main.dart and enable riverpod_generator build_runner

## 2. Database Layer

- [x] 2.1 Define Drift database schema in lib/core/database/app_database.dart: BookTable, ReadingSessionTable, NoteTable, GoalTable
- [x] 2.2 Create Book DAO in features/library/data/book_dao.dart: CRUD operations, shelf queries, search
- [x] 2.3 Create ReadingSession DAO in features/session/data/session_dao.dart: insert, list by book, streak calculation query
- [x] 2.4 Create Note DAO in features/notes/data/note_dao.dart: CRUD, full-text search by content
- [x] 2.5 Create Goal DAO in features/settings/data/goal_dao.dart: read/write daily and yearly goals
- [x] 2.6 Set up Drift migration handling in AppDatabase with onUpgrade callback

## 3. Book Search Service

- [x] 3.1 Implement GoogleBooksApiService in lib/core/api/google_books_api.dart: query volumes by title/author, parse response to BookResult model
- [x] 3.2 Implement OpenLibraryApiService in lib/core/api/open_library_api.dart: query search.json, parse response to BookResult model
- [x] 3.3 Create BookSearchService in features/search/data/book_search_service.dart: parallel query with merge, deduplication by ISBN/OLID, error handling
- [x] 3.4 Implement search UI in features/search/presentation/search_screen.dart: search bar with debounce, results list with covers, manual add fallback
- [x] 3.5 Create Riverpod providers for book search in features/search/presentation/search_providers.dart

## 4. Book Library Feature

- [x] 4.1 Build library screen in features/library/presentation/library_screen.dart: 5 shelf tabs, book grid list with covers
- [x] 4.2 Build book detail screen in features/book/presentation/book_detail_screen.dart: cover, metadata, progress bar, shelf selector, action buttons
- [x] 4.3 Create Riverpod providers for library: book list by shelf, selected book, shelf mutation
- [x] 4.4 Implement add-to-library: from search result → save to Want to Read shelf
- [x] 4.5 Implement edit/delete book functionality with confirmation dialog
- [x] 4.6 Add automatic date recording: dateStarted when moving to Reading, dateFinished when moving to Read

## 5. Reading Sessions

- [x] 5.1 Create reading session timer in features/session/presentation/session_screen.dart: live elapsed timer, current page input, speed display (pages/hour)
- [x] 5.2 Implement session start: create session record with startTime, bookId, pagesStart
- [x] 5.3 Implement session end: save endTime, pagesEnd, calculate pagesRead and durationSeconds, update book.currentPage
- [x] 5.4 Add auto-finish logic: when pagesEnd >= totalPages → move book to Read shelf, set dateFinished
- [x] 5.5 Implement auto-save checkpoint every 60 seconds for crash recovery
- [x] 5.6 Show session history list on book detail screen with date, duration, pages, speed
- [x] 5.7 Create Riverpod providers for session state (active session timer, session list)

## 6. Notes & Quotes

- [x] 6.1 Build notes screen in features/notes/presentation/notes_screen.dart: list grouped by type, sort by page
- [x] 6.2 Implement add note/quote with type selector, content field, optional page number
- [x] 6.3 Implement edit and delete note with confirmation
- [x] 6.4 Add full-text search bar filtering notes by content
- [x] 6.5 Create Riverpod providers for notes list by book, filtered notes

## 7. Dashboard

- [x] 7.1 Build home dashboard in features/home/presentation/home_screen.dart: greeting, streak display, currently reading card with progress, daily goal progress, yearly goal progress
- [x] 7.2 Add "Currently Reading" carousel showing books on Reading shelf with cover and progress bar
- [x] 7.3 Add quick-action buttons: "Search Books", "View Stats"
- [x] 7.4 Create Riverpod providers for dashboard data aggregation

## 8. Statistics & Streaks

- [x] 8.1 Build stats screen in features/stats/presentation/stats_screen.dart with fl_chart integration
- [x] 8.2 Implement pages-per-day line chart (current month)
- [x] 8.3 Implement books-per-month chart
- [x] 8.4 Implement reading speed trend line chart (rolling avg of last 20 sessions)
- [x] 8.5 Implement streak calculation logic: query session dates, find consecutive day chains
- [x] 8.6 Implement GitHub-style yearly heatmap calendar (colored squares per day)
- [x] 8.7 Show yearly summary: total books, pages, hours, longest streak

## 9. Reading Goals & Notifications

- [x] 9.1 Build settings screen in features/settings/presentation/settings_screen.dart: daily goal, yearly goal, reminder time, AI API key
- [x] 9.2 Implement daily goal tracking: compare today's session total to target, display progress
- [x] 9.3 Implement yearly goal tracking: count Read books in current year, display progress
- [x] 9.4 Add goal completion in-app notification on session end
- [x] 9.5 Configure flutter_local_notifications for Android notification channel
- [x] 9.6 Implement daily reminder notification at scheduled time (skip if session already recorded today)
- [x] 9.7 Create Riverpod providers for goal settings and progress

## 10. AI Assistant (DeepSeek)

- [x] 10.1 Create AIService in lib/core/api/ai_service.dart: abstraction layer over DeepSeek API with configurable base_url and model
- [x] 10.2 Implement note summarization UI
- [x] 10.3 Implement "What Should I Read Next?" UI
- [x] 10.4 Add AI settings UI: API key input field
- [x] 10.5 Handle loading, error, and empty states for all AI operations

## 11. Testing

- [ ] 11.1 Write unit tests for BookSearchService
- [x] 11.2 Write unit tests for streak calculation logic
- [x] 11.3 Write unit tests for session auto-finish logic
- [ ] 11.4 Write widget tests for library screen
- [ ] 11.5 Write widget tests for session timer UI
- [x] 11.6 Run `flutter analyze` and fix all warnings

## 12. Polish & Release

- [ ] 12.1 Add app icon and splash screen
- [x] 12.2 Configure AndroidManifest.xml for internet permission and notifications
- [ ] 12.3 Test on physical Android device
- [x] 12.4 Run `flutter build apk` to verify release build succeeds
