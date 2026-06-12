## MODIFIED Requirements

### Requirement: User can view statistics (was: Stats is a dedicated bottom nav tab)
The system SHALL provide statistics accessible from the Dashboard screen and the floating dock, not as a separate bottom nav tab.

#### Scenario: Access stats from Dashboard
- **WHEN** user is on the Dashboard
- **THEN** they SHALL see a stats section or button to open the full stats view

#### Scenario: Access stats from dock
- **WHEN** user taps the stats action in the dock
- **THEN** the system SHALL navigate to the stats view

### ADDED Requirements

### Requirement: Streak calculation is in domain service
The system SHALL encapsulate streak calculation (current streak, longest streak) in a domain service.

#### Scenario: Domain service calculates streak
- **WHEN** streak is needed
- **THEN** the domain service SHALL compute current streak and longest streak from a set of dates
- **THEN** the domain service SHALL be unit-testable without database dependencies

### Requirement: Statistics data is reactive
The system SHALL auto-refresh statistics when new session data is added.

#### Scenario: Stats auto-refresh
- **WHEN** user ends a reading session
- **THEN** the stats page SHALL automatically reflect the new data
