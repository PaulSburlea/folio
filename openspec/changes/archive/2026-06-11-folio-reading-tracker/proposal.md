## Why

Reading is one of the most rewarding hobbies, but without tracking it's easy to lose momentum, forget what you've read, and miss the satisfaction of seeing your progress. Most existing apps (Goodreads, etc.) are social-first and lack deep personal tracking, reading session analytics, and AI-powered insights. Folio aims to be the personal reading companion that helps you read more, understand your habits, and preserve your thoughts about every book.

## What Changes

- **Project transformation**: Convert the empty Dart CLI scaffold into a full Flutter Android application
- **Book library management**: Personal catalog with 5 shelves (Reading, Read, Want to Read, On Hold, Did Not Finish)
- **Dual book search**: Search via Google Books API + Open Library API with fallback and merge
- **Reading sessions**: Timer-based sessions tracking pages read, duration, and speed
- **Notes & quotes**: Save thoughts, highlights, and quotes per book with page numbers
- **Statistics & streaks**: Charts, daily streaks (weekly heatmap), pages/day, books/month, reading speed trends
- **Reading goals**: Daily page/minute goals, yearly book goals (like Goodreads challenge)
- **AI assistant**: DeepSeek-powered features — summarize notes from a book, recommend next read, analyze reading patterns
- **Local-first storage**: All data in SQLite via Drift, optional Firebase sync for backup
- **Streak notifications**: Daily reminders to read (like Krono's streak system)

## Capabilities

### New Capabilities
- `book-library`: Personal book catalog with CRUD, shelf management (5 shelves), cover images via APIs, manual entry fallback
- `book-search`: Search books via Google Books API and Open Library API with unified results, deduplication, and metadata fetch
- `reading-sessions`: Timed reading sessions tracking pages read, start/end time, duration, and calculated reading speed
- `notes-quotes`: Per-book notes and quotes with page numbers, type classification (note/quote/thought), full-text search
- `reading-statistics`: Charts and stats — pages/day, books/month, reading speed trends, streak calendar, yearly progress
- `reading-goals`: Daily (pages or minutes) and yearly (books) goals with progress tracking and notifications
- `ai-assistant`: DeepSeek API integration for note summarization, book recommendations, and reading pattern insights

### Modified Capabilities
- *(None — this is a new project with no existing capabilities)*

## Impact

- **New dependencies**: Flutter SDK, Drift, Riverpod, go_router, fl_chart, http, dart_openai, cached_network_image, flutter_local_notifications, firebase (optional)
- **New APIs**: Google Books API (REST), Open Library API (REST), DeepSeek API (OpenAI-compatible)
- **New platform**: Android app (Flutter)
- **Project structure**: Complete transformation from CLI scaffold to Flutter app with feature-based architecture
