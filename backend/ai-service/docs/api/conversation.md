# API Reference — Conversation

Single endpoint that advances a triage conversation by one turn.

| | |
|---|---|
| **Method** | `POST` |
| **Path** | `/conversation/message` |
| **Auth** | None (the service is called server-to-server by the main backend) |
| **Content-Type** | `application/json` |

---

## Request body — `ConversationRequest`

| Field | Type | Required | Description |
|---|---|---|---|
| `child` | `Child` | ✅ | The child profile providing clinical context |
| `consultation` | `Consultation` | ✅ | Current consultation state (may be empty for a brand-new chat) |
| `chat_history` | `ChatMessage[]` | | Prior turns, oldest first (default `[]`) |
| `user_message` | `string` | ✅ | The caregiver's new message (min length 1) |

### `Child`

| Field | Type | Required | Description |
|---|---|---|---|
| `name` | `string` | ✅ | Child's name (min length 1) |
| `birth_date` | `string` | ✅ | ISO date, e.g. `"2021-04-12"` |
| `sex` | `enum` | ✅ | `MALE` \| `FEMALE` \| `OTHER` |
| `conditions` | `string[]` | | Pre-existing conditions (default `[]`) |

### `Consultation`

All fields are optional — a freshly opened consultation sends an empty object `{}`.

| Field | Type | Description |
|---|---|---|
| `risk_level` | `enum \| null` | `LOW` \| `MEDIUM` \| `HIGH` |
| `symptoms` | `string[]` | Symptoms gathered so far (default `[]`) |
| `possible_condition` | `string \| null` | Leading hypothesis so far |
| `stage` | `enum \| null` | Current `ConversationStage` (see below) |

### `ChatMessage`

| Field | Type | Description |
|---|---|---|
| `role` | `enum` | `user` \| `assistant` |
| `content` | `string` | Message text (min length 1). Assistant turns are the raw JSON returned by a previous call |

---

## Response body — `ConversationResponse`

`200 OK`

| Field | Type | Description |
|---|---|---|
| `assistant_message` | `string` | The reply to show the caregiver |
| `risk_level` | `enum` | `LOW` \| `MEDIUM` \| `HIGH` |
| `possible_condition` | `string` | Most likely condition in scope |
| `symptoms` | `string[]` | Symptoms detected so far |
| `stage` | `enum` | The `ConversationStage` the conversation is now in |
| `recommendations` | `string[]` | Care / next-step suggestions |

### `ConversationStage`

```
INITIAL · SYMPTOMS · FEVER · BREATHING · HYDRATION · ASSESSMENT · RECOMMENDATIONS · FOLLOW_UP
```

---

## Example

**Request**

```json
POST /conversation/message
{
  "child": {
    "name": "Valeria",
    "birth_date": "2021-04-12",
    "sex": "FEMALE",
    "conditions": ["asma"]
  },
  "consultation": {
    "risk_level": "LOW",
    "symptoms": ["tos"],
    "possible_condition": "Resfriado común",
    "stage": "SYMPTOMS"
  },
  "chat_history": [
    { "role": "user", "content": "Mi hija tiene tos desde ayer." },
    { "role": "assistant", "content": "{\"assistant_message\":\"¿Ha tenido fiebre?\",\"stage\":\"SYMPTOMS\", ...}" }
  ],
  "user_message": "Sí, anoche tuvo 38.2°C."
}
```

**Response** `200 OK`

```json
{
  "assistant_message": "Gracias. ¿La fiebre ha cedido con algún medicamento o sigue alta?",
  "risk_level": "MEDIUM",
  "possible_condition": "Influenza",
  "symptoms": ["tos", "fiebre"],
  "stage": "FEVER",
  "recommendations": [
    "Mantén una buena hidratación.",
    "Controla la temperatura cada pocas horas."
  ]
}
```

---

## Error responses

| Status | Condition | Body |
|---|---|---|
| `422 Unprocessable Entity` | Request body fails validation (e.g. missing `user_message`) | FastAPI validation error detail |
| `502 Bad Gateway` | Gemini call failed, timed out, or returned empty | `{ "detail": "Gemini request failed" }` |
| `502 Bad Gateway` | Model output was not valid JSON / failed schema validation after all retries | `{ "detail": "Invalid JSON response" }` or `{ "detail": "Response schema validation failed" }` |
