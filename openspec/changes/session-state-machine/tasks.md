## 1. Session DAO — checkpoint method

- [x] 1.1 Add `checkpoint(int sessionId, int pagesEnd, int durationSeconds)` to `SessionDao` — updates `pagesEnd` + `durationSeconds` without touching `endTime`
- [x] 1.2 `endSession` already sets `endTime` — behavior is correct as-is

## 2. Active Session Notifier (Riverpod)

- [x] 2.1 Create `ActiveSessionState` data class: `sessionId`, `bookId`, `bookTitle`, `startPage`, `endPage`, `elapsedSeconds`, `isRunning`, `isPaused`
- [x] 2.2 Create `ActiveSessionNotifier` extending `Notifier<ActiveSessionState?>` with methods: `start(bookId, bookTitle, startPage)`, `pause()`, `resume()`, `checkpoint()`, `end(endPage)` — clears state, `discard()` — clears without saving
- [x] 2.3 Integrate `SharedPreferences` persistence: save/restore state on every mutation
- [x] 2.4 Create `activeSessionProvider` (NotifierProvider)

## 3. Session screen — state machine rewrite

- [x] 3.1 Replace local `setState` with reads from `activeSessionProvider`
- [x] 3.2 IDLE state: show start page input (editable, default = book.currentPage) + Start button
- [x] 3.3 READING state: show animated timer + Pause button + End button. No page input.
- [x] 3.4 PAUSED state: show frozen timer + Resume button + End button
- [x] 3.5 Connect start/pause/resume to `activeSessionProvider` methods
- [x] 3.6 Remove old `_timer`, `_checkpointTimer`, `_elapsedSeconds`, `_sessionStartPage`, `_sessionId`, `_isRunning` fields
- [x] 3.7 Add lifecycle hook: save checkpoint when app goes to background
- [x] 3.8 On screen init: if `activeSessionProvider` has a session for this book, restore state; if for another book, show warning

## 4. End dialog

- [x] 4.1 Create `EndSessionDialog` widget: modal dialog with end page text field, live preview (pages read, duration, speed), validation (endPage < startPage disables Save)
- [x] 4.2 Wire Save to `activeSessionProvider.end(endPage)` + `context.pop()`
- [x] 4.3 Wire Cancel to just dismiss dialog (session stays in previous state)

## 5. Active Session Chip

- [x] 5.1 Create `ActiveSessionChip` widget: reads from `activeSessionProvider`, shows book title + timer + X button
- [x] 5.2 Add slide-up/slide-down animation using `AnimatedSlide` or `AnimatedPositioned`
- [x] 5.3 Wire tap (non-X) to navigate to session: `context.go('/library/$bookId/session')`
- [x] 5.4 Wire X to open `EndSessionDialog`
- [x] 5.5 Hide chip when currently on the session screen for the active book

## 6. AppShell integration

- [x] 6.1 Add `ActiveSessionChip` to the `Stack` in `AppShell`, positioned above the dock
- [x] 6.2 Ensure chip respects `dockBottomInset` for proper positioning

## 7. Cleanup

- [x] 7.1 Remove old checkpoint timer logic from session screen
- [x] 7.2 Remove old `_formatDuration` if duplicated (use domain service)
- [x] 7.3 Run `flutter analyze` — 0 issues (1 info, pre-existing)
- [x] 7.4 Run `flutter test` — all existing tests pass
- [x] 7.5 Update `openspec/specs/reading-sessions/spec.md` (the main specs, not just delta) to reflect new behavior
