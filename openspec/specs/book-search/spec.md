## ADDED Requirements

### Requirement: User can search for books via overlay
The system SHALL provide book search as an overlay/dialog instead of a dedicated bottom nav tab.

#### Scenario: Search from dock
- **WHEN** user taps the search action in the dock
- **THEN** the search interface SHALL open as a full-screen dialog overlay over the current screen, not as a route navigation

#### Scenario: Dismiss search
- **WHEN** user taps back or submits a search
- **THEN** the overlay SHALL dismiss and return to the previous screen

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

### Requirement: Search supports ISBN input
The system SHALL provide a text field for manual ISBN entry alongside the title/author search.

#### Scenario: Search by ISBN
- **WHEN** user types an ISBN and submits
- **THEN** the system SHALL query both APIs with the ISBN and display the matching book
