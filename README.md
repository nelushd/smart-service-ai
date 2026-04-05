# NSBM Hackathon 2026 - AI-Powered Smart Service Request Platform

This project is a hackathon-ready full-stack MVP that satisfies the required features:

- Service request management
- Request tracking and filtering
- Lifecycle management: `NEW -> ASSIGNED -> IN_PROGRESS -> COMPLETED`
- Alerts for critical requests and SLA breaches
- AI feature: category + priority prediction + summary generation
- GenAI / Agentic feature: `POST /ai/analyze` agentic workflow and `POST /ai/chat` natural-language issue conversion

## Architecture

- Backend: FastAPI + SQLAlchemy + SQLite
- AI: Local ML models (TF-IDF + Logistic Regression)
- GenAI: Optional OpenAI integration (falls back to heuristic mode if API key is missing)
- Frontend: Static HTML/CSS/JS served by FastAPI

## API Endpoints

- `POST /requests`
- `GET /requests`
- `PUT /requests/{id}/status`
- `PUT /requests/{id}/assign`
- `GET /dashboard`
- `POST /ai/analyze`
- `POST /ai/chat`

## Quick Start

1. Create and activate your Python environment.
2. Install dependencies:

```bash
pip install -r requirements.txt
```

3. (Optional) Enable LLM mode by setting your key:

```bash
copy .env.example .env
# then edit .env and set OPENAI_API_KEY
```

4. Run the app:

```bash
uvicorn app.main:app --reload
```

5. Open:

- App UI: `http://127.0.0.1:8000/`
- Swagger docs: `http://127.0.0.1:8000/docs`

## Suggested Demo Flow (5-7 mins)

1. Submit a request with `category=AUTO` and `priority=AUTO`.
2. Show AI-driven auto classification and summary in request table.
3. Create a critical issue (example: "Server down during exams") and show immediate critical alert on dashboard.
4. Move request through lifecycle statuses.
5. Show filters by status/category/priority.
6. Use `AI Analyze` panel to show agent decisions + suggested actions.
7. Use `AI Chat to Request` to convert free-text issue into structured payload.
8. Mention SLA breach behavior (`SLA_BREACH_MINUTES` in `.env`).

## Example Payload

```json
{
  "title": "Server down",
  "description": "Main exam server is not responding",
  "category": "AUTO",
  "priority": "AUTO",
  "location": "Lab 3",
  "timestamp": "2026-03-27T10:30:00"
}
```

## Notes

- If `OPENAI_API_KEY` is not set, all GenAI endpoints still work in fallback mode for demo reliability.
- Database file is created as `smart_service.db` in project root.
