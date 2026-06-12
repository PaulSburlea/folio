## ADDED Requirements

### Requirement: User can add notes and quotes to a book
The system SHALL allow users to save text entries associated with a specific book, classified as note, quote, or personal thought.

#### Scenario: Add a note
- **WHEN** user taps "Add Note" on a book detail screen and enters text
- **THEN** the system SHALL save the note with type "note", content, optional page number, and current timestamp

#### Scenario: Add a quote
- **WHEN** user taps "Add Quote" and enters quoted text with optional page number
- **THEN** the system SHALL save the entry with type "quote"

#### Scenario: Empty content validation
- **WHEN** user tries to save an entry with empty content
- **THEN** the system SHALL show a validation error and not save

### Requirement: User can browse and search notes
The system SHALL display all notes and quotes for a book, with full-text search across all entries.

#### Scenario: Browse notes per book
- **WHEN** user views a book's notes screen
- **THEN** they SHALL see a list of all notes and quotes, grouped by type, sorted by page number then newest first

#### Scenario: Full-text search
- **WHEN** user types in the search field on the notes screen
- **THEN** the system SHALL filter notes whose content contains the search term (case-insensitive)

### Requirement: User can edit and delete notes
The system SHALL allow users to modify or remove their notes and quotes.

#### Scenario: Edit a note
- **WHEN** user edits an existing note's content or page number
- **THEN** the system SHALL update the entry

#### Scenario: Delete a note
- **WHEN** user deletes a note
- **THEN** the system SHALL remove it permanently
