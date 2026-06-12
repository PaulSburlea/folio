## Context

Currently the session screen uses local `setState` with a 60-second checkpoint timer that calls `endSession()` (setting `endTime` prematurely), no pause/resume, a live page input during reading, and zero persistence across navigation or app restart.

## Goals / Non-Goals

**Goals:**
- 4-state machine: IDLE → READING → PAUSED → END_DIALOG → (back to IDLE or READING)
- Start page editable before session begins (default = book.currentPage)
- During READING / PAUSED: only the timer is shown, no page input
- Pause/Resume: freezes timer, saves checkpoint to DB
- End dialog: modal asking for end page (mandatory), live preview of pages/duration/speed, Save disabled if endPage < startPage
- Active session persistence via Riverpod Notifier + SharedPreferences (survives back-nav and app restart)
- Active session chip: floating above dock with book title, timer, quick-end button, tap to navigate to session
- Remove old 60s checkpoint timer that set endTime
- New DAO method `checkpoint(id, pagesEnd, duration)` that updates pagesEnd + durationSeconds WITHOUT touching endTime

**Non-Goals:**
- Multiple concurrent sessions (only one active session at a time)
- Cloud sync of session state
- Background timer when app is killed by OS (restore on next launch with stale timer)

## Decisions

### 1. State machine managed by Riverpod Notifier (not local setState)
- **Why**: Session state needs to survive navigation (user leaves session → chip shows progress → user taps chip → returns to same session). A Notifier at the app level makes this trivial.
- **Alternatives considered**: Local setState + constructor args — breaks when navigating via chip; InheritedWidget — more boilerplate for same result.

### 2. Persistence via SharedPreferences (not Drift alone)
- **Why**: Drift writes are async and we need to restore state synchronously on app start (or near-sync). SP gives us immediate read on `init`.
- **What we persist**: `sessionId`, `bookId`, `startPage`, `elapsedSeconds`, `isRunning`, `isPaused`, `bookTitle`.
- **DB remains source of truth** for completed sessions. SP is only a cache for the active session.

### 3. End dialog as a full-screen modal, not bottom sheet
- **Why**: Keyboard + bottom sheet on top of dock is messy. A Dialog (AlertDialog or custom dialog) keeps it simple and focused.

### 4. Checkpoint method in DAO (not endSession)
- New: `checkpoint(id, pagesEnd, duration)` → updates `pagesEnd` + `durationSeconds`, leaves `endTime` as NULL.
- Only `finalizeSession(id, pagesEnd, duration)` sets `endTime`.
- This means `getActiveSession(bookId)` now correctly returns the in-progress session.

### 5. ActiveSessionChip in AppShell Stack
- Positioned above dock with `bottom: dockBottomInset + dockHeight + 8`.
- Animated slide-up/slide-down via `AnimatedSlide` or `AnimatedPositioned`.
- Reads from `activeSessionProvider` — auto-shows/hides.
- Two modes: compact (timer only) and expanded (title + timer + X button).

## State Machine

```
         ┌─────────────────────────────────────────────┐
         │                                             │
         ▼                                             │
    ┌─────────┐  tap Start  ┌──────────┐  tap Pause  ┌─────────┐
    │  IDLE   │───────────▶│ READING  │────────────▶│ PAUSED  │
    │         │             │          │◀────────────│         │
    │ p.start │             │ timer ▲  │  tap Resume │ timer   │
    │ editable│             │ running  │             │ frozen  │
    └─────────┘             └────┬─────┘             └────┬────┘
          ▲                     │    tap End              │
          │               ┌─────▼──────────┐              │
          │               │  END_DIALOG    │◀─────────────┘
          │               │                │
          │               │ endPage input  │
          │               │ mandatory      │
          │               │ Save disabled  │
          │               │ if < startPage │
          │               └───────┬────────┘
          │                       │ tap Save
          └───────────────────────┘
```

Transitions:
- IDLE → READING: user taps Start. Timer starts. Session row created in DB. SP updated.
- READING → PAUSED: user taps Pause. Timer freezes. Checkpoint saved to DB + SP.
- PAUSED → READING: user taps Resume. Timer resumes. SP updated.
- READING/PAUSED → END_DIALOG: user taps End. Dialog opens. Timer freezes if running.
- END_DIALOG → IDLE: user enters endPage, taps Save. session finalized in DB, book updated, SP cleared, pop.

## ActiveSessionChip Layout

```
┌──────────────────────────────────────┐
│  📖 Dune (p.30)        ⏱ 15:30  ✕  │
└──────────────────────────────────────┘
```

- `✕` ends session immediately (opens END_DIALOG or skips to save)
- Tap anywhere else → navigate to `/library/:bookId/session`
- Animate in from below, animate out to below

## Risks / Trade-offs

- **Risk: SP gets out of sync with DB** → On app start, if SP says "active session" but DB has no matching row (e.g., DB was reset), clear SP and show IDLE.
- **Risk: User thinks they're in a session but timer is stale from app kill** → Show a banner "Resuming session from earlier — timer may be approximate" and let them discard.
- **Risk: Two books, one active session** → Enforce at Notifier level: starting a new session when one is active either blocks or auto-ends the previous one. We block with a snackbar.
- **Trade-off: SP for persistence adds complexity** — but it's already a dependency, and the alternative (Drift async read on startup + blocking UI) is worse UX.

## Open Questions

- When user taps `✕` on the chip, should it immediately end the session (using current page = start page, 0 pages read) or open the end dialog? Probably open the end dialog — user might have read pages.
