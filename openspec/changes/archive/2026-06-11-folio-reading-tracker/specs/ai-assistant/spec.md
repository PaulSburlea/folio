## ADDED Requirements

### Requirement: User can configure AI provider
The system SHALL allow users to enable AI features by providing their own API key.

#### Scenario: Enter API key
- **WHEN** user navigates to AI Settings and enters a DeepSeek API key
- **THEN** the system SHALL validate the key by making a test request
- **THEN** once validated, AI features SHALL become available throughout the app

#### Scenario: Disable AI
- **WHEN** user removes the API key
- **THEN** the system SHALL disable AI features and hide AI-related UI elements

### Requirement: User can get an AI summary of their notes for a book
The system SHALL send the user's notes and quotes for a book to the AI and return a concise summary.

#### Scenario: Summarize notes
- **WHEN** user taps "Summarize Notes" on a book detail screen and has at least one note
- **THEN** the system SHALL send all notes and quotes for that book to DeepSeek API with a summarization prompt
- **THEN** the system SHALL display the AI-generated summary

#### Scenario: No notes to summarize
- **WHEN** user taps "Summarize Notes" but the book has no notes
- **THEN** the system SHALL show a message: "Add some notes first, then I can summarize them"

### Requirement: User can get AI book recommendations
The system SHALL analyze the user's reading history to suggest the next book.

#### Scenario: Get recommendation
- **WHEN** user taps "What Should I Read Next?" on the Dashboard
- **THEN** the system SHALL send the user's recent books (titles, authors, genres) to DeepSeek API
- **THEN** the system SHALL display 3 AI-generated book recommendations with brief reasoning

#### Scenario: Insufficient reading history
- **WHEN** user taps "What Should I Read Next?" but has fewer than 3 finished books
- **THEN** the system SHALL show a message: "Finish at least 3 books for personalized recommendations"

### Requirement: AI requests show loading and error states
The system SHALL handle async AI operations gracefully.

#### Scenario: Loading state
- **WHEN** an AI request is in progress
- **THEN** the system SHALL show a loading indicator and disable the trigger button

#### Scenario: API error
- **WHEN** the DeepSeek API returns an error or times out
- **THEN** the system SHALL display an error message with retry option
