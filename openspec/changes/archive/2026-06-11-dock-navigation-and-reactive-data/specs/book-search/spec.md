## MODIFIED Requirements

### Requirement: User can search for books (was: Search is a full screen route)
The system SHALL provide book search as an overlay/dialog instead of a dedicated bottom nav tab.

#### Scenario: Search from dock
- **WHEN** user taps the search action in the dock
- **THEN** the search interface SHALL open as a full-screen dialog overlay over the current screen, not as a route navigation

#### Scenario: Dismiss search
- **WHEN** user taps back or submits a search
- **THEN** the overlay SHALL dismiss and return to the previous screen

### ADDED Requirements

### Requirement: Search supports ISBN input
The system SHALL provide a text field for manual ISBN entry alongside the title/author search.

#### Scenario: Search by ISBN
- **WHEN** user types an ISBN and submits
- **THEN** the system SHALL query both APIs with the ISBN and display the matching book
