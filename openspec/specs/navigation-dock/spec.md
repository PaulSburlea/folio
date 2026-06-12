## ADDED Requirements

### Requirement: User navigates via floating dock
The system SHALL display a floating dock at the bottom of the screen with primary navigation tabs and contextual action buttons.

#### Scenario: Dock is always visible
- **WHEN** user is on any screen within the main app shell
- **THEN** the dock SHALL be visible at the bottom with a glassmorphism style (blur + transparency)

#### Scenario: Dock has 3 primary navigation tabs
- **WHEN** user views the dock
- **THEN** it SHALL show tabs for Library, Dashboard, and Settings
- **THEN** tapping a tab SHALL navigate to that section, highlighting the active tab

#### Scenario: Dock actions change by context
- **WHEN** user is on a Library screen
- **THEN** dock actions SHALL include Search, Scan Barcode, and Add Book
- **WHEN** user is viewing a Book Detail
- **THEN** dock actions SHALL include Start Session, Notes, and Stats
- **WHEN** user is on Dashboard
- **THEN** dock actions SHALL include Search, Stats, and Quick Note

### Requirement: Dock supports quick note entry
The system SHALL provide a quick note button in the dock that opens a bottom sheet from any screen.

#### Scenario: Quick note from any screen
- **WHEN** user taps the quick note action in the dock
- **THEN** a modal bottom sheet SHALL appear with book selector, note type, and content field
- **THEN** on save, the note SHALL be persisted and a confirmation snackbar shown
