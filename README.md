# Hitydes

Hitydes is a personal systems management platform that helps people improve areas of their lives by understanding their circumstances, identifying what influences outcomes, building supportive systems, and adapting those systems over time.

## Product principles
- Personal development is the purpose; productivity is a means.
- Tasks are useful independently of goals and systems.
- Missed commitments are information about the system, not automatic personal failure.
- AI proposes and interprets; application logic validates and controls changes.
- User context must retain provenance, confidence, permissions, and history.
- Goals, systems, projects, tasks, and cues are distinct concepts.
- No chat-first interface in the initial product.

## Current technical direction
- Client: Flutter + Riverpod
- Backend: Python + FastAPI
- AI orchestration: Google ADK
- Models: Gemini
- Data: Supabase PostgreSQL
- Cache: Redis
- Background processing: Python workers
- Semantic retrieval: pgvector selectively

The Flutter application lives in `Frontend/`; repository-wide documentation and configuration stay at the root. The Home and responsive navigation shell are the first implemented slice. The FastAPI backend has not started yet. See `docs/ROADMAP.md`.

## Repository layout

```text
Frontend/  Flutter app, including its platform folders
Backend/   FastAPI app, to be added in a later slice
docs/      Product, design, and engineering specifications
```

## Run the Flutter app

```bash
cd Frontend
flutter pub get
flutter run -d chrome
```

See `docs/` for the working product and engineering specifications. `chat.txt` is the design conversation those documents were reconciled with.
