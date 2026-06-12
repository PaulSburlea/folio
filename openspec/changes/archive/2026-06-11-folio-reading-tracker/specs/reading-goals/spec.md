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
