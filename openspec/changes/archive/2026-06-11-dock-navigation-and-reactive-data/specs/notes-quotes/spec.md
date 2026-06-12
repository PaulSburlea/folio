## ADDED Requirements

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
