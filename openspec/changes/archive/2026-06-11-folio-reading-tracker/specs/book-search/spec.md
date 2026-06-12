## ADDED Requirements

### Requirement: User can search for books via Google Books API
The system SHALL query the Google Books API when the user enters a search query.

#### Scenario: Successful search
- **WHEN** user types a query and submits
- **THEN** the system SHALL display a list of matching books with title, author, cover thumbnail, and publication year

#### Scenario: Empty results
- **WHEN** the Google Books API returns no results
- **THEN** the system SHALL fall through to the Open Library API

#### Scenario: Network error
- **WHEN** the API request fails (timeout, no connection)
- **THEN** the system SHALL display an error message and offer retry

### Requirement: User can search for books via Open Library API
The system SHALL also query the Open Library API as a secondary source.

#### Scenario: Open Library fallback
- **WHEN** Google Books returns no results or fails
- **THEN** the system SHALL query Open Library and display results with source indicator

#### Scenario: Parallel query
- **WHEN** user submits a search
- **THEN** the system SHALL query both APIs in parallel and merge results, deduplicating by ISBN and Open Library ID

### Requirement: Book metadata includes cover and page count
The system SHALL fetch and display cover images and page count for search results.

#### Scenario: Cover image display
- **WHEN** a search result has a cover URL
- **THEN** the system SHALL display the cover image via cached_network_image

#### Scenario: Missing cover
- **WHEN** no cover is available from either API
- **THEN** the system SHALL show a placeholder with the book's first letter
