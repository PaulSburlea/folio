## MODIFIED Requirements

### Requirement: User can start a reading session
The system SHALL allow users to start a timer-based reading session for any book in their library.

#### Scenario: Set start page before session
- **WHEN** user opens the session screen for a book
- **THEN** the system SHALL display the book's currentPage as the default start page
- **THEN** the user SHALL be able to edit the start page before tapping Start

#### Scenario: Start session
- **WHEN** user taps "Start Reading" on the session screen
- **THEN** the system SHALL create a new session with startTime = now, pagesStart = user's start page input
- **THEN** the system SHALL start the timer and enter READING state

### Requirement: User can pause and resume a reading session
The system SHALL allow users to pause the timer and resume it later without ending the session.

#### Scenario: Pause session
- **WHEN** user taps "Pause" during a session
- **THEN** the system SHALL freeze the timer
- **THEN** the system SHALL save a checkpoint (current elapsed seconds) to the database
- **THEN** the system SHALL enter PAUSED state
- **THEN** the button SHALL change to "Resume"

#### Scenario: Resume session
- **WHEN** user taps "Resume" while paused
- **THEN** the system SHALL restart the timer from where it stopped
- **THEN** the system SHALL enter READING state

#### Scenario: Pause/Resume preserves elapsed time
- **WHEN** user pauses and resumes multiple times
- **THEN** the total elapsed time SHALL be the sum of all reading periods

### Requirement: User can end a reading session
The system SHALL stop the session when the user ends it via a mandatory end-page dialog.

#### Scenario: End dialog opens
- **WHEN** user taps "End Session"
- **THEN** the system SHALL open a dialog asking for the end page
- **THEN** the timer SHALL freeze

#### Scenario: Live preview in end dialog
- **WHEN** user types an end page in the dialog
- **THEN** the system SHALL display a live preview of pagesRead = endPage - startPage, total duration, and speed (pages/hour)

#### Scenario: Validate end page
- **WHEN** user enters an end page less than the start page
- **THEN** the "Save" button SHALL be disabled
- **THEN** the system SHALL show a validation message

#### Scenario: Save session
- **WHEN** user enters a valid end page and taps "Save"
- **THEN** the system SHALL set endTime = now, pagesEnd = input, durationSeconds = elapsed
- **THEN** the system SHALL update the book's currentPage to pagesEnd
- **THEN** the system SHALL clear the active session from persistence

#### Scenario: Auto-finish book
- **WHEN** pagesEnd >= totalPages
- **THEN** the system SHALL automatically move the book to "Read" shelf

### Requirement: Session state survives navigation
The system SHALL preserve the active session when the user navigates away from the session screen.

#### Scenario: Session persists on back navigation
- **WHEN** user is in a READING or PAUSED session and navigates back
- **THEN** the system SHALL keep the session active in the background
- **THEN** the timer SHALL continue running (if READING state)

#### Scenario: Resume after navigation
- **WHEN** user returns to the session screen for the same book
- **THEN** the system SHALL restore the elapsed time, state (READING or PAUSED), and start page

#### Scenario: Session survives app restart
- **WHEN** the app is killed and restarted with an active session
- **THEN** the system SHALL prompt the user to continue or discard the session
- **THEN** if continued, the system SHALL restore the session with the saved elapsed time and start page

### Requirement: Session data is reactive
The system SHALL automatically refresh session lists and book progress when sessions are created or ended.

#### Scenario: Session list auto-refreshes
- **WHEN** user ends a session
- **THEN** the book detail screen SHALL automatically show the new session in history without manual refresh

### Requirement: Speed calculation is in domain service
The system SHALL calculate reading speed (pages/hour) in a domain service.

#### Scenario: Speed from session data
- **WHEN** speed is needed
- **THEN** the domain service SHALL compute it from pagesRead and durationSeconds
- **THEN** the domain service SHALL handle edge cases (zero duration, zero pages)

## REMOVED Requirements

### Requirement: Session in progress state
**Reason**: Behavior split into the 4-state machine (READING, PAUSED). The live speed display is moved to the end dialog.

### Requirement: Auto-save checkpoint
**Reason**: Checkpoint timer removed. Session is now saved via explicit pause/resume and the new DAO checkpoint method (without setting endTime).

### Requirement: End session with page input
**Reason**: Page input is now mandatory in the end dialog, not optional during reading.

### Requirement: Finish detection is in domain service
**Reason**: Merged into the save session flow — finish check happens at save time, not in a separate domain service call.
