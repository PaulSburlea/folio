## Context

Folio is currently an empty Dart CLI scaffold with OpenSpec configured. This change transforms it into a full Flutter Android application — a personal reading tracker. The existing OpenSpec infrastructure remains to manage future iterations.

The user has prior experience with Drift, Riverpod, Firebase (from Krono and HydroSync projects), and has built streak systems before.

## Goals / Non-Goals

**Goals:**
- Feature-based Flutter architecture with clear separation of concerns
- Local-first data storage via Drift (SQLite) — fast, offline-capable
- Dual book search (Google Books API + Open Library API) with merge/fallback
- Reading sessions with timer, page tracking, and speed calculation
- Per-book notes and quotes with full-text search
- Rich statistics with fl_chart (streak heatmap, pages/day, books/month)
- Optional DeepSeek AI assistant (user provides own API key)
- Streak notifications reminding user to read daily

**Non-Goals:**
- Social features (friends, sharing, public profiles)
- eBook reader / PDF viewer
- Web or iOS support in initial version (Android-only MVP)
- Cloud sync (Firebase sync is post-MVP)
- Multi-user / accounts

## Decisions

### D1: Feature-based architecture over layer-based
Every feature is self-contained with its own UI, service, and data layer. This keeps features decoupled and makes it easy to add/remove capabilities.

```
lib/
└── features/
    └── book-library/
        ├── presentation/    ← UI + Riverpod providers
        ├── domain/          ← use cases, models
        └── data/            ← DAOs, repos
```

**Alternative considered**: Layer-based (all UI in one folder, all data in another) — rejected because features grow independently and cross-cutting concerns make layer-based hard to maintain.

### D2: Drift with DAO pattern
Each feature owns its DAO. Shared tables (books) are accessed via a central `AppDatabase` but each feature only exposes its relevant DAO.

**Why**: Drift is already known from Krono. DAO pattern avoids raw SQL everywhere.

### D3: Dual API strategy for book search
Query both Google Books API and Open Library API in parallel, merge results with deduplication via ISBN/OLID.

```
┌──────────┐   GET /volumes?q=     ┌─────────────┐
│  Google  │──────────────────────▶│             │
│  Books   │◀──────────────────────│  BookSearch │
│   API    │   JSON response       │   Service   │
└──────────┘                       │             │
                                   │  Merge &    │
┌──────────┐   GET /search.json?   │  Deduplicate│
│  Open    │──────────────────────▶│             │
│  Library │◀──────────────────────│             │
│   API    │   JSON response       └─────────────┘
└──────────┘
```

**Why**: Open Library has better coverage for obscure/older books. Google Books has better metadata quality. Dual gives best of both.

### D4: DeepSeek via OpenAI-compatible HTTP
DeepSeek API is OpenAI-compatible. Use `package:dart_openai` with `base_url: https://api.deepseek.com`. This means zero extra integration work vs OpenAI, at 1/10th the cost.

**Alternative considered**: Direct HTTP calls — rejected because `dart_openai` handles streaming, error handling, retries.

### D5: Riverpod with code generation
Use `riverpod_generator` for type-safe providers. Each feature exposes its own providers.

**Why**: Pattern already known. Code generation eliminates boilerplate. Good testability via provider overrides.

### D6: go_router for navigation
Declarative routing with type-safe paths. Bottom navigation shell with nested routes per tab.

```
/                    → Home (dashboard)
/library             → Library (shelf view)
/library/:bookId     → Book Detail
/library/:bookId/session  → Reading Session
/library/:bookId/notes    → Notes & Quotes
/search              → Search Books
/stats               → Statistics
/settings            → Settings
```

**Why**: go_router supports deep linking, nested navigation, and is the most maintained Flutter routing package.

### D7: Shelves as enum, not separate table
The 5 shelves (Reading, Read, Want to Read, On Hold, Did Not Finish) are stored as a field on the Book table, not a separate shelf entity.

**Why**: A book is on exactly one shelf at a time. No M:N relationship needed. Simpler queries, no join.

### D8: Streak calculation from reading sessions, not check-ins
Streak = consecutive calendar days with at least one reading session recorded. Uses the same pattern as Krono: query session dates, group by day, find longest consecutive chain.

**Why**: No separate "check-in" table needed. Session data is the source of truth.

## Risks / Trade-offs

| Risk | Mitigation |
|------|-----------|
| Google Books API rate limits (1000 req/day free tier) | Cache book metadata locally after first fetch. Use Open Library as fallback. |
| Open Library API reliability (community-maintained) | Google Books is primary, Open Library is secondary fallback. Show union of results. |
| DeepSeek API availability changes | Abstraction layer (`AIService`) makes it trivial to swap to another provider (Claude, OpenAI). |
| Drift migrations complex after launch | Use `migrations` callback with `onUpgrade`. Test migrations before each release. |
| Timer-based session loses progress if app killed | Save session checkpoint every 60 seconds (current pages + time elapsed). Restore on app reopen. |
| No cloud sync = data loss on device failure | Clearly communicate local-first nature in onboarding. Offer Firebase sync as optional upgrade (post-MVP). |

## Open Questions

1. Should reading speed be calculated per-session (pages/hour) or as a rolling average across all sessions?
2. AI features: should summaries be generated from notes only, or also from book description + metadata?
3. Cover image caching: store locally via `cached_network_image` or also save a thumbnail in Drift BLOB?
