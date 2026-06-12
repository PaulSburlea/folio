## ADDED Requirements

### Requirement: Session data is reactive
The system SHALL automatically refresh session lists and book progress when sessions are created or ended.

#### Scenario: Session list auto-refreshes
- **WHEN** user ends a session
- **THEN** the book detail screen SHALL automatically show the new session in history without manual refresh

### Requirement: Finish detection is in domain service
The system SHALL encapsulate auto-finish logic (detecting when pagesEnd >= totalPages) in a domain service.

#### Scenario: Domain service detects finish
- **WHEN** a session ends with pages >= total pages
- **THEN** the domain service SHALL determine that the book should move to Read shelf
- **THEN** the domain service SHALL be unit-testable without database dependencies

### Requirement: Speed calculation is in domain service
The system SHALL calculate reading speed (pages/hour) in a domain service.

#### Scenario: Speed from session data
- **WHEN** speed is needed
- **THEN** the domain service SHALL compute it from pagesRead and durationSeconds
- **THEN** the domain service SHALL handle edge cases (zero duration, zero pages)
