## ADDED Requirements

### Requirement: Goal progress calculation is in domain service
The system SHALL encapsulate daily and yearly goal progress computation in a domain service.

#### Scenario: Domain service calculates daily progress
- **WHEN** daily goal progress is displayed
- **THEN** the domain service SHALL compute percentage from today's minutes vs daily goal
- **THEN** the domain service SHALL be unit-testable without database dependencies

#### Scenario: Domain service calculates yearly progress
- **WHEN** yearly goal progress is displayed
- **THEN** the domain service SHALL compute percentage from finished books this year vs yearly goal

### Requirement: Goal data is reactive
The system SHALL auto-refresh goal progress on the Dashboard when sessions are ended or goals are updated.

#### Scenario: Goal progress auto-refresh
- **WHEN** user ends a session
- **THEN** the Dashboard's goal progress bars SHALL update automatically
