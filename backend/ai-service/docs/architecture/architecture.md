# AI Service Architecture

## Overview

A small **FastAPI** application whose single job is to turn one chat message into one validated clinical‑triage response. It is **stateless**: every request carries all the context the model needs (child profile, consultation state, prior messages), so the service can be scaled horizontally and restarted freely.

### Technology Stack

| Layer | Technology |
|---|---|
| Runtime | Python 3.11+ |
| HTTP framework | FastAPI |
| ASGI server | Uvicorn |
| Validation | Pydantic v2 + pydantic‑settings |
| LLM | Google Gemini via `google-genai` |
| Config | `.env` file, `AI_SERVICE_`‑prefixed variables |

---

## Request Pipeline

```
POST /conversation/message
        │
        ▼
┌───────────────────────────────────────────────────────────────┐
│ routes/conversation.py                                        │
│  1. Load system_prompt.txt                                    │
│  2. Resolve the conversation stage                            │
│       consultation.stage  ──or──  infer from last assistant   │
│       message in history  ──or──  INITIAL                     │
│  3. Build the context payload (child + consultation + stage)  │
│  4. Assemble the message list                                 │
└───────────────────────────┬───────────────────────────────────┘
                            ▼
┌───────────────────────────────────────────────────────────────┐
│ services/prompt_builder.py                                    │
│  messages = [                                                 │
│    system  → system_prompt.txt,                               │
│    system  → "Context JSON: { child, consultation, stage }",  │
│    ...chat_history (user / assistant turns),                  │
│    user    → user_message,                                    │
│  ]                                                            │
└───────────────────────────┬───────────────────────────────────┘
                            ▼
┌───────────────────────────────────────────────────────────────┐
│ services/gemini_client.py                                     │
│  • sanitize the JSON schema ($ref/$defs flattened, titles      │
│    stripped) so Gemini accepts it as a response_schema        │
│  • call Gemini with response_mime_type = application/json      │
│  • validate the reply (services/response_validator.py)        │
│  • on invalid JSON, append a correction note and retry         │
│    up to AI_SERVICE_MAX_RETRIES times                         │
└───────────────────────────┬───────────────────────────────────┘
                            ▼
              ConversationResponse (validated JSON)
```

---

## Conversation Stages

The chatbot walks the caregiver through a guided, single‑question‑per‑turn flow. The stage is part of every response so the next request can continue where the last one left off.

```
INITIAL → SYMPTOMS → FEVER → BREATHING → HYDRATION → ASSESSMENT → RECOMMENDATIONS → FOLLOW_UP
```

Stage resolution order (`_resolve_stage`):

1. Use `consultation.stage` if the caller supplied one.
2. Otherwise infer it from the most recent **assistant** message in `chat_history` (its embedded `stage` field).
3. Otherwise default to `INITIAL`.

---

## Clinical Scope

The behaviour is governed entirely by `prompts/system_prompt.txt`. The prompt constrains the model to:

- **Population:** children under 8 years old, respiratory symptoms.
- **Conditions in scope:** common cold, influenza, bronchitis, bronchiolitis, sinusitis, pneumonia.
- **Risk levels:**
  - `LOW` — mild symptoms (congestion, mucus, light cough).
  - `MEDIUM` — persistent fever, moderate malaise, progressive worsening.
  - `HIGH` — respiratory distress, chest retractions, bluish colour, seizures, severe dehydration, lethargy.
- **Output:** strictly a JSON object matching `ConversationResponse` — no prose outside the JSON.

> The service provides **preliminary orientation only** and is not a medical diagnosis. `HIGH` risk responses are meant to prompt the caregiver to seek immediate care.

---

## Folder Structure

```
ai-service/
├── main.py                       # create_app(): builds the FastAPI app, mounts the router
├── requirements.txt              # Python dependencies
├── .env.example                  # Configuration template (AI_SERVICE_* variables)
├── prompts/
│   └── system_prompt.txt         # Clinical triage system prompt (Spanish)
├── core/
│   ├── config.py                 # Pydantic Settings (env-driven configuration)
│   ├── logging.py                # Root logging configuration
│   └── errors.py                 # GeminiServiceError / GeminiResponseError
├── schemas/                      # Pydantic request/response models
│   ├── conversation.py           # ConversationRequest / ConversationResponse
│   ├── child.py                  # Child
│   ├── consultation.py           # Consultation
│   ├── chat.py                   # ChatMessage
│   └── enums.py                  # Sex, ConsultationStatus, RiskLevel, ConversationStage
├── routes/
│   └── conversation.py           # POST /conversation/message
└── services/
    ├── prompt_builder.py         # Stage inference + message/context assembly
    ├── gemini_client.py          # Gemini call, schema sanitization, retry loop
    └── response_validator.py     # Parse + Pydantic-validate the model output
```

---

## Error Handling

| Failure | Internal error | HTTP status |
|---|---|---|
| Gemini call fails or returns empty | `GeminiServiceError` | `502 Bad Gateway` |
| Model output is not valid JSON / fails schema validation (after retries) | `GeminiResponseError` | `502 Bad Gateway` |
| Request body fails validation | (FastAPI/Pydantic) | `422 Unprocessable Entity` |

On a malformed model reply the client appends a system message — *"Your last response was invalid. Return only valid JSON that matches the schema."* — and retries, up to `AI_SERVICE_MAX_RETRIES` additional attempts before surfacing a `502`.

---

*For configuration and running the service see [Getting Started](../setup/getting-started.md).*
*For the endpoint contract see [API Reference — Conversation](../api/conversation.md).*
