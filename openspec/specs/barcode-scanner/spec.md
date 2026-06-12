## ADDED Requirements

### Requirement: User can scan an ISBN barcode to add a book
The system SHALL use the device camera to detect ISBN barcodes and look up the book.

#### Scenario: Open scanner
- **WHEN** user taps the scan action in the dock
- **THEN** the system SHALL request camera permission and show a live camera preview with a focus frame

#### Scenario: Successful scan
- **WHEN** the camera detects a valid ISBN barcode
- **THEN** the system SHALL query Google Books API and Open Library API using the ISBN
- **THEN** the system SHALL display a preview card with the book's title, author, cover, and page count

#### Scenario: Add scanned book
- **WHEN** user confirms the previewed book
- **THEN** the system SHALL add the book to the "Want to Read" shelf
- **THEN** the system SHALL dismiss the scanner and navigate to the book's detail screen

#### Scenario: Duplicate detection
- **WHEN** the scanned ISBN matches a book already in the library
- **THEN** the system SHALL show "Already in library" with a link to the existing book

#### Scenario: No match
- **WHEN** neither API returns a result for the scanned ISBN
- **THEN** the system SHALL display "Book not found" and offer manual entry

#### Scenario: Camera permission denied
- **WHEN** user denies camera permission
- **THEN** the system SHALL show an error message and fall back to manual ISBN entry
