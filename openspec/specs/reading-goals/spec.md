## ADDED Requirements

### Requirement: User can set daily reading goals
The system SHALL allow users to set a daily target of pages to read or minutes to read.

#### Scenario: Set daily goal
- **WHEN** user goes to Settings and sets a daily goal (pages or minutes)
- **THEN** the system SHALL save the goal and display progress on the Dashboard

#### Scenario: Daily progress display
- **WHEN** user views the Dashboard
- **THEN** they SHALL see today's progress toward their daily goal (e.g., "25/30 min" or "15/20 pages")

#### Scenario: Goal completion notification
- **WHEN** user completes their daily goal during a reading session
- **THEN** the system SHALL show a congratulatory in-app notification

### Requirement: User can set yearly book goals
The system SHALL allow users to set a target number of books to read per year.

#### Scenario: Set yearly goal
- **WHEN** user sets a yearly goal in Settings
- **THEN** the system SHALL save the goal and display progress (e.g., "12/20 📚")

#### Scenario: Auto-progress from finished books
- **WHEN** a book is moved to the "Read" shelf
- **THEN** the yearly goal progress SHALL increment

### Requirement: User receives reading reminders
The system SHALL send push notifications to remind users to read.

#### Scenario: Daily reminder
- **WHEN** the user has configured a reminder time in Settings
- **THEN** the system SHALL send a notification at that time each day, showing current streak and daily goal progress

#### Scenario: Reminder respects no-session days
- **WHEN** the user has already completed a session today
- **THEN** the system SHALL NOT send a reminder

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
