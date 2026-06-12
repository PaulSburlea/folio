## ADDED Requirements

### Requirement: User can add a book to library
The system SHALL allow users to add books to their personal library, either by searching an external API or by entering details manually.

#### Scenario: Add book via search
- **WHEN** user searches for a book title and selects a result
- **THEN** the book is added to the "Want to Read" shelf with title, author, cover, total pages, ISBN, and description from the API

#### Scenario: Add book manually
- **WHEN** user taps "Add Manually" and fills in title, author, total pages
- **THEN** the book is saved with provided fields and added to "Want to Read" shelf

#### Scenario: Duplicate detection
- **WHEN** user adds a book with an ISBN that already exists in the library
- **THEN** the system SHALL notify the user and skip the duplicate

### Requirement: User can organize books on shelves
The system SHALL provide 5 shelves: Reading, Read, Want to Read, On Hold, Did Not Finish.

#### Scenario: Move book between shelves
- **WHEN** user changes a book's shelf
- **THEN** the system SHALL update the shelf field and record the date:
  - Moving to "Reading" SHALL set `dateStarted` to now (if null)
  - Moving to "Read" SHALL set `dateFinished` to now (if null)

#### Scenario: Library displays shelf tabs
- **WHEN** user opens the Library screen
- **THEN** they SHALL see 5 tabs, each showing books on that shelf, sorted by most recently added

### Requirement: User can edit and delete books
The system SHALL allow users to update book metadata or remove books from their library.

#### Scenario: Edit book details
- **WHEN** user edits a book's title, author, or totalPages
- **THEN** the system SHALL save the changes

#### Scenario: Delete book
- **WHEN** user confirms deletion of a book
- **THEN** the system SHALL remove the book and all associated sessions, notes, and quotes

### Requirement: Book library data is reactive
The system SHALL automatically refresh the library UI when books are added, moved, or deleted, without requiring manual pull-to-refresh.

#### Scenario: Library auto-refreshes
- **WHEN** user adds a book from search
- **THEN** the library screen SHALL automatically show the new book in the "Want to Read" tab

#### Scenario: Shelf change propagates
- **WHEN** user moves a book from one shelf to another
- **THEN** both the old and new shelf views SHALL update automatically

### Requirement: Shelf transition rules are in domain service
The system SHALL encapsulate shelf transition logic (date recording, auto-move on finish) in a domain service.

#### Scenario: Domain service handles date recording
- **WHEN** shelf transition logic is needed
- **THEN** it SHALL be in `features/library/domain/library_service.dart`
