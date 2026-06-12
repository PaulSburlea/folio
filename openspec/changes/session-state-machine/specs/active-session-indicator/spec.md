## ADDED Requirements

### Requirement: User can see active session from anywhere
The system SHALL display a floating chip above the dock when a reading session is in progress.

#### Scenario: Chip appears on session start
- **WHEN** user starts a reading session
- **THEN** a floating chip SHALL appear above the dock with a slide-up animation
- **THEN** the chip SHALL display the book title (truncated), elapsed time, and a quick-end button

#### Scenario: Chip updates timer live
- **WHEN** the session timer ticks
- **THEN** the chip SHALL display the updated elapsed time

#### Scenario: Chip hides on session end
- **WHEN** user ends the session
- **THEN** the chip SHALL slide down and disappear

#### Scenario: Chip hides when on session screen
- **WHEN** user is on the session screen for the active book
- **THEN** the chip SHALL be hidden (user is already there)

### Requirement: User can navigate back to session via chip
The system SHALL navigate to the active session when the user taps the chip.

#### Scenario: Tap navigates to session
- **WHEN** user taps anywhere on the chip (except the quick-end button)
- **THEN** the system SHALL navigate to the session screen for the active book
- **THEN** if the session was READING, the timer SHALL still be running

### Requirement: User can quick-end session from chip
The system SHALL allow ending the session directly from the chip.

#### Scenario: Quick-end opens dialog
- **WHEN** user taps the X button on the chip
- **THEN** the system SHALL open the end session dialog (same as tapping End on the session screen)
