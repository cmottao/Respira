# Respira — AI Service

Stateless **FastAPI** microservice that powers Respira's symptom‑triage chatbot. It receives a child's profile, the current consultation state and the chat history, calls **Google Gemini** with a guided clinical prompt, and returns a single structured JSON turn (assistant reply + risk level + detected symptoms + recommendations + conversation stage).

The service holds **no database and no session state** — the [main backend](../main/readme.md) owns persistence and calls this service once per chat message.

---

## Documentation

| Document | Description |
|---|---|
| [Getting Started](docs/setup/getting-started.md) | Prerequisites, installation, configuration, and running the service |
| [Architecture](docs/architecture/architecture.md) | Request pipeline, prompt assembly, Gemini integration, and folder layout |
| [API Reference — Conversation](docs/api/conversation.md) | The `POST /conversation/message` endpoint with full request/response examples |

---

## Quick start

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env               # then set AI_SERVICE_GEMINI_API_KEY
uvicorn main:app --reload --port 8000
```

Interactive API docs are then available at `http://localhost:8000/docs`.

---

## How it fits in

```
Flutter app ──▶ Main backend (Express) ──▶ AI service (FastAPI) ──▶ Google Gemini
                     │                            │
                     └── persists messages,       └── stateless: builds the prompt,
                         consultation & child         validates the JSON, returns one turn
```

The main backend reaches this service at the URL in its `AI_SERVICE_URL` env var (default `http://localhost:8000`) and calls `POST /conversation/message`.

---

## Commands

| Command | Description |
|---|---|
| `uvicorn main:app --reload` | Start in development with hot reload |
| `uvicorn main:app --host 0.0.0.0 --port 8000` | Start for production / container use |
| `pip install -r requirements.txt` | Install dependencies |
