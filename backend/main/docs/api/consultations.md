# Consultations API

All endpoints require a valid Firebase ID token:
```
Authorization: Bearer <idToken>
```

Base path: `/api/v1/consultations`

---

## Consultation object

| Field               | Type      | Description                                          |
|---------------------|-----------|------------------------------------------------------|
| `id`                | `string`  | UUID, auto-generated                                 |
| `userId`            | `string`  | UUID of the authenticated tutor                      |
| `childId`           | `string`  | UUID of the child this consultation belongs to       |
| `title`             | `string?` | Short label, e.g. `"Tos con silbidos nocturnos"`     |
| `status`            | `string`  | `"open"` \| `"closed"` (default `"open"`)             |
| `riskLevel`         | `string?` | `"low"` \| `"medium"` \| `"high"` — set by AI        |
| `symptoms`          | `object?` | JSON object with detected symptoms                   |
| `possibleCondition` | `string?` | AI-predicted condition name                          |
| `currentStage`      | `string`  | Current stage of the consultation flow (e.g. `"initial"`, `"followup"`, `"closed"`) |
| `startedAt`         | `string`  | ISO 8601 datetime — auto-set on creation             |
| `closedAt`          | `string?` | ISO 8601 datetime — set when status changes to closed|
| `updatedAt`         | `string`  | ISO 8601 datetime                                    |
| `child`             | `object`  | `{ id, firstName, lastName, birthDate }`             |
| `chat`              | `object?` | Embedded Chat session (if one exists)                |

Risk level UI map:

| Value      | Display label             |
|------------|---------------------------|
| `"low"`    | Leve — Cuidado en casa    |
| `"medium"` | Medio — Consultar médico |
| `"high"`   | Grave — Ir al hospital    |

---

## Endpoints

### POST `/api/v1/consultations`

Opens a new consultation session for a child.

**Request body**

```json
{
  "child_id":          "a1b2c3d4-...",
  "title":             "Tos con silbidos nocturnos",
  "status":            "closed",
  "risk_level":        "medium",
  "symptoms":          { "list": ["tos seca", "sibilancias"] },
  "possible_condition": "Bronquitis",
  "current_stage":      "initial",
  "started_at":         "2026-05-24T09:00:00.000Z"
}
```

| Field               | Required | Notes                                       |
|---------------------|----------|---------------------------------------------|
| `child_id`          | ✅       | Must belong to the authenticated tutor      |
| `title`             | ✅       | Short label for the consultation            |
| `status`            | ✅       | `"open"` or `"closed"`                      |
| `risk_level`        | ✅       | `"low"` \| `"medium"` \| `"high"`            |
| `symptoms`          | ✅       | JSON object with detected symptoms          |
| `possible_condition`| ✅       | AI-predicted condition name                 |
| `current_stage`     | ❌       | Consultation flow stage; defaults to `""`   |
| `started_at`        | ✅       | ISO 8601 datetime when the session began    |

**Response `201 Created`**

```json
{
  "consultation": {
    "id":                "b2c3d4e5-...",
    "userId":            "e5f6g7h8-...",
    "childId":           "a1b2c3d4-...",
    "title":             "Tos con silbidos nocturnos",
    "status":            "closed",
    "riskLevel":         "medium",
    "symptoms":          { "list": ["tos seca", "sibilancias"] },
    "possibleCondition": "Bronquitis",
    "currentStage":      "initial",
    "startedAt":         "2026-05-24T09:00:00.000Z",
    "closedAt":          null,
    "updatedAt":         "2026-05-24T09:00:00.000Z",
    "child": {
      "id":        "a1b2c3d4-...",
      "firstName": "Sofía",
      "lastName":  "López",
      "birthDate": "2020-03-15T00:00:00.000Z"
    },
    "chat": null
  }
}
```

---

### GET `/api/v1/consultations`

Returns the full consultation history for the tutor, newest first.

**Optional query param:** `?childId=<uuid>` — filter to a specific child.

**Response `200 OK`**

```json
{
  "consultations": [ /* array of Consultation objects */ ]
}
```

---

### GET `/api/v1/consultations/:id`

Returns a single consultation with its report (if any).

**Response `200 OK`** — Consultation object.

**Error `404`** — `{ "error": "Consultation not found." }`

---

### PATCH `/api/v1/consultations/:id`

Updates a consultation. Used to close it, set the AI result fields, etc.

**Request body** _(all fields optional)_

```json
{
  "status":             "closed",
  "risk_level":         "medium",
  "symptoms":           { "list": ["tos seca", "sibilancias"] },
  "possible_condition": "Bronquiolitis",
  "current_stage":      "closed",
  "closed_at":          "2026-05-24T10:30:00.000Z",
  "title":              "Tos con silbidos nocturnos"
}
```

**Response `200 OK`** — updated Consultation object.

---

### DELETE `/api/v1/consultations/:id`

Deletes a consultation. Must belong to the tutor.
