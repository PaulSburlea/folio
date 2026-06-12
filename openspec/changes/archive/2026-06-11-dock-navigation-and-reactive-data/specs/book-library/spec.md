## ADDED Requirements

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
