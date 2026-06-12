## ADDED Requirements

### Requirement: User can start a reading session
The system SHALL allow users to start a timer-based reading session for a book on the "Reading" shelf.

#### Scenario: Start session
- **WHEN** user taps "Start Session" on a book
- **THEN** the system SHALL create a new session with startTime = now, pagesStart = currentPage of the book

#### Scenario: Session in progress state
- **WHEN** a session is active
- **THEN** the system SHALL display a live timer (elapsed time) and the current reading speed (pages/hour)

#### Scenario: Auto-save checkpoint
- **WHEN** 60 seconds have passed since last checkpoint
- **THEN** the system SHALL save current pages and elapsed time to prevent data loss

### Requirement: User can end a reading session
The system SHALL stop the session when the user ends it and record the results.

#### Scenario: End session with page input
- **WHEN** user taps "End Session" and enters the current page number
- **THEN** the system SHALL save endTime = now, pagesEnd = input, calculate pagesRead = pagesEnd - pagesStart, durationSeconds = elapsed, and readingSpeed = pagesRead / (durationSeconds / 3600)

#### Scenario: Update book progress
- **WHEN** a session ends
- **THEN** the system SHALL update the book's currentPage to pagesEnd

#### Scenario: Auto-finish book
- **WHEN** pagesEnd >= totalPages
- **THEN** the system SHALL automatically move the book to "Read" shelf and set dateFinished = now

### Requirement: User can view session history
The system SHALL display past reading sessions for each book.

#### Scenario: Session list
- **WHEN** user views a book's detail
- **THEN** they SHALL see a chronological list of past sessions with date, duration, pages read, and speed
