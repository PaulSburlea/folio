## ADDED Requirements

### Requirement: User can view statistics
The system SHALL provide statistics accessible from the Dashboard screen and the floating dock, not as a separate bottom nav tab.

#### Scenario: Access stats from Dashboard
- **WHEN** user is on the Dashboard
- **THEN** they SHALL see a stats section or button to open the full stats view

#### Scenario: Access stats from dock
- **WHEN** user taps the stats action in the dock
- **THEN** the system SHALL navigate to the stats view

#### Scenario: Pages per day chart
- **WHEN** user views the Stats screen
- **THEN** they SHALL see a bar chart showing pages read for each day of the current week/month, calculated from reading sessions

#### Scenario: Reading streak display
- **WHEN** user views the Stats screen or Dashboard
- **THEN** they SHALL see their current streak (consecutive days with at least one session) and longest streak

#### Scenario: Weekly heatmap
- **WHEN** user views the Stats screen
- **THEN** they SHALL see a GitHub-style contribution heatmap showing reading activity (any session) for the past year

### Requirement: User can view monthly and yearly statistics
The system SHALL aggregate data by month and year.

#### Scenario: Books per month
- **WHEN** user views monthly stats
- **THEN** they SHALL see a chart of books finished per month

#### Scenario: Reading speed trend
- **WHEN** user views stats
- **THEN** they SHALL see an average reading speed (pages/hour) trend over time, calculated as a rolling average of the last 20 sessions

#### Scenario: Yearly summary
- **WHEN** user views yearly stats
- **THEN** they SHALL see total books read, total pages read, total reading hours, and longest streak for the selected year

### Requirement: Streak is calculated from sessions
The system SHALL determine streaks based on reading session dates.

#### Scenario: Streak calculation
- **WHEN** calculating streaks
- **THEN** a day SHALL count toward the streak if it has at least one completed reading session
- **THEN** the current streak SHALL be consecutive days ending today (or yesterday if no session today yet)
- **THEN** the longest streak SHALL be the maximum consecutive days in the data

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
