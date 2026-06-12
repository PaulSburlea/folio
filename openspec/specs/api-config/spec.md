## ADDED Requirements

### Requirement: AI API key is configured in source code
The system SHALL read the DeepSeek API key from a config file rather than requiring user input in the UI.

#### Scenario: Config file contains API key
- **WHEN** the app starts
- **THEN** the system SHALL read `ApiConfig.deepseekApiKey` from `lib/core/api/api_config.dart`

#### Scenario: Config file is excluded from git
- **WHEN** the repository is cloned or pushed
- **THEN** `api_config.dart` SHALL be listed in `.gitignore` to prevent accidental commits

#### Scenario: API key available via environment variable
- **WHEN** `DEEPSEEK_KEY` environment variable is set
- **THEN** `String.fromEnvironment('DEEPSEEK_KEY')` SHALL override the hardcoded default

#### Scenario: AI features enabled automatically
- **WHEN** `apiConfig.deepseekApiKey` is non-empty
- **THEN** AI features (summarize notes, recommendations) SHALL be available without additional setup
