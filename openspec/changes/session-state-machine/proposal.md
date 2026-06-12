## Why

The reading session screen has fundamental logic issues — it uses a checkpoint timer that corrupts session data (sets `endTime` prematurely), has no pause/resume, offers no way to persist an active session across navigation, and forces the user to update page count during reading rather than as a final step.

## What Changes

- Replace ad‑hoc session state (local `setState`) with a formal 4‑state machine: **IDLE → READING → PAUSED → END_DIALOG**
- **Pause / Resume** — user can pause the timer mid‑session and resume later
- **End dialog** — when ending a session, a modal dialog appears asking for the **end page** (mandatory). System calculates pages read, duration, and speed live in the dialog. Button is disabled if `endPage < startPage`.
- **Active session persistence** — session state (id, elapsed seconds, start page, running/paused) lives in a Riverpod `Notifier` persisted to `SharedPreferences`, survives back‑navigation and app restart
- **Active session chip** — a floating chip above the dock shows when a session is in progress (book title + timer + quick‑end button). Tap navigates back to the session.
- Remove the 60‑second checkpoint timer that was setting `endTime` prematurely
- Remove the live page input during reading (page is only set at the end)
- **BREAKING**: `getActiveSession(bookId)` in the DAO will now work correctly since `endTime` stays `null` until the user explicitly finishes

## Capabilities

### New Capabilities
- `active-session-indicator`: Floating chip above the dock showing active session info (book title, elapsed time, quick-end button), tap navigates to session screen

### Modified Capabilities
- `reading-sessions`: Complete rework of session lifecycle — start page editable before start, pause/resume, mandatory end page via dialog, state machine with persistence

## Impact

- `lib/features/session/` — major refactor of `session_screen.dart`, new `active_session_provider.dart` (Notifier), new `session_screen_end_dialog.dart`
- `lib/app/app_shell.dart` — add `ActiveSessionChip` to the `Stack` above the dock
- `lib/features/session/data/session_dao.dart` — add `checkpoint(id, pagesEnd, duration)` method (no `endTime`)
- `lib/features/session/data/session_providers.dart` — may add `activeSessionProvider`
- `pubspec.yaml` — no new dependencies needed (SharedPreferences already used)
