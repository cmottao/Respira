# Getting Started

## Prerequisites

| Tool | Minimum version | Check |
|---|---|---|
| Python | 3.11 | `python --version` |
| pip | 23 | `pip --version` |
| Google Gemini API key | — | [Google AI Studio](https://aistudio.google.com/app/apikey) |

---

## 1. Create a virtual environment & install dependencies

```bash
cd backend/ai-service
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

---

## 2. Configure environment variables

Copy the template and fill in your Gemini API key. All variables use the `AI_SERVICE_` prefix.

```bash
cp .env.example .env
```

```env
# AI Service settings
AI_SERVICE_GEMINI_API_KEY=your-gemini-api-key
AI_SERVICE_GEMINI_MODEL=gemini-3.1-flash-lite
AI_SERVICE_GEMINI_TEMPERATURE=0.3
AI_SERVICE_GEMINI_TIMEOUT_SECONDS=20
AI_SERVICE_MAX_RETRIES=2
```

| Variable | Required | Default | Description |
|---|---|---|---|
| `AI_SERVICE_GEMINI_API_KEY` | ✅ | — | Google Gemini API key |
| `AI_SERVICE_GEMINI_MODEL` | | `gemini-3.1-flash-lite` | Gemini model id |
| `AI_SERVICE_GEMINI_TEMPERATURE` | | `0.3` | Sampling temperature (lower = more deterministic) |
| `AI_SERVICE_GEMINI_TIMEOUT_SECONDS` | | `20` | Per-request timeout to Gemini |
| `AI_SERVICE_MAX_RETRIES` | | `2` | Extra attempts when the model returns invalid JSON |

> `.env` must never be committed — it contains your API key.

---

## 3. Run the service

**Development** (auto-reloads on file save):

```bash
uvicorn main:app --reload --port 8000
```

**Production / container:**

```bash
uvicorn main:app --host 0.0.0.0 --port 8000
```

The service listens at `http://localhost:8000`. Interactive Swagger docs are at `http://localhost:8000/docs`.

---

## 4. Smoke test

```bash
curl -X POST http://localhost:8000/conversation/message \
  -H "Content-Type: application/json" \
  -d '{
        "child": {
          "name": "Valeria",
          "birth_date": "2021-04-12",
          "sex": "FEMALE",
          "conditions": ["asma"]
        },
        "consultation": {},
        "chat_history": [],
        "user_message": "Mi hija tiene tos y un poco de fiebre desde ayer."
      }'
```

A successful call returns a `ConversationResponse` JSON object (assistant reply, risk level, symptoms, stage, recommendations). See [API Reference — Conversation](../api/conversation.md) for the full contract.

---

## 5. Connect it to the main backend

The [main backend](../../../main/readme.md) calls this service through its `AI_SERVICE_URL` variable:

```env
# in the main backend's .env
AI_SERVICE_URL=http://localhost:8000
```

Start both services and the Flutter chat will route messages through the main backend to this service.
