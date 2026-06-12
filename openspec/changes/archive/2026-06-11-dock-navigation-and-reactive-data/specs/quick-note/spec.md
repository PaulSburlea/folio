## ADDED Requirements

### Requirement: User can add a note from any screen
The system SHALL provide a quick-note bottom sheet accessible from the floating dock.

#### Scenario: Open quick note
- **WHEN** user taps the quick note action in the dock
- **THEN** a modal bottom sheet SHALL open with a book dropdown, note type selector, content field, and optional page number

#### Scenario: Select book
- **WHEN** user taps the book dropdown
- **THEN** the system SHALL show books from the "Reading" and "Read" shelves

#### Scenario: Save quick note
- **WHEN** user fills in content and taps save
- **THEN** the system SHALL insert the note via NoteDao and dismiss the sheet
- **THEN** the system SHALL show a confirmation snackbar

#### Scenario: Cancel quick note
- **WHEN** user taps outside the bottom sheet or swipes down
- **THEN** the sheet SHALL dismiss without saving
