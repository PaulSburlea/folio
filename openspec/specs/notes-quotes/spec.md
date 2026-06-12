## ADDED Requirements

### Requirement: User can create notes for books
The system SHALL allow users to create notes for any book in their library.

#### Scenario: Create a note
- **WHEN** user navigates to a book's notes section and taps "Add Note"
- **THEN** the system SHALL present a form with note type (general, summary, review), content field, and optional page number
- **THEN** on save, the note SHALL be persisted and displayed in the book's notes list

#### Scenario: Edit a note
- **WHEN** user taps an existing note
- **THEN** the system SHALL open the note for editing

### Requirement: Notes can be added from any screen
The system SHALL allow users to add notes via a quick-note bottom sheet accessible from the floating dock.

#### Scenario: Quick note from dock
- **WHEN** user taps the quick note action in the dock
- **THEN** a bottom sheet SHALL open allowing note creation without navigating away from the current screen

### Requirement: Notes list is reactive
The system SHALL automatically refresh the notes list when notes are added or deleted.

#### Scenario: Notes auto-refresh
- **WHEN** user adds a note via quick note or from the notes screen
- **THEN** the notes screen SHALL automatically show the new note
