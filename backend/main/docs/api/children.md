# Pediatric Profile API

All endpoints require a valid Firebase ID token in the `Authorization` header:

```
Authorization: Bearer <idToken>
```

Base path: `/api/v1/children`

---

## Child object

| Field        | Type       | Description                                          |
|--------------|------------|------------------------------------------------------|
| `id`         | `string`   | UUID, auto-generated                                 |
| `userId`     | `string`   | UUID of the parent User record                       |
| `firstName`  | `string`   | Child's first name                                   |
| `lastName`   | `string`   | Child's last name                                    |
| `birthDate`  | `string`   | ISO 8601 date — used to compute age                  |
| `weight`     | `number`   | Weight in kilograms                                  |
| `height`     | `number`   | Height in centimetres                                |
| `gender`     | `string`   | `"male"` \| `"female"`                               |
| `status`     | `string`   | `"active"` \| `"inactive"`                           |
| `updatedAt`  | `string`   | ISO 8601 datetime                                    |
| `conditions` | `object[]` | Junction rows, each containing a nested `condition` object (see [Conditions catalogue](./conditions.md)) |

---

## Child endpoints

### POST `/api/v1/children`

Creates a new pediatric profile linked to the authenticated tutor. Optionally links one or more of the fixed pre-existing conditions in a single request.

**Request body**

```json
{
  "first_name":    "Sofía",
  "last_name":     "López",
  "birth_date":    "2020-03-15",
  "weight":        14.5,
  "height":        95.0,
  "gender":        "female",
  "status":        "active",
  "condition_ids": ["uuid-of-condition-1", "uuid-of-condition-2"]
}
```

| Field           | Required | Notes                                                     |
|-----------------|----------|-----------------------------------------------------------|
| `first_name`    | ✅       |                                                           |
| `last_name`     | ✅       |                                                           |
| `birth_date`    | ✅       | ISO 8601 (`YYYY-MM-DD`)                                   |
| `weight`        | ✅       | Kilograms, decimal allowed                                |
| `height`        | ✅       | Centimetres, decimal allowed                              |
| `gender`        | ✅       | `"male"` or `"female"`                                    |
| `status`        | ❌       | Defaults to `"active"`                                    |
| `condition_ids` | ❌       | Array of UUIDs from `GET /api/v1/conditions`; omit or send `[]` for no conditions |

**Response `201 Created`**

```json
{
  "child": {
    "id":        "a1b2c3d4-...",
    "userId":    "e5f6...",
    "firstName": "Sofía",
    "lastName":  "López",
    "birthDate": "2020-03-15T00:00:00.000Z",
    "weight":    14.5,
    "height":    95.0,
    "gender":    "female",
    "status":    "active",
    "updatedAt": "2026-06-05T...",
    "conditions": [
      {
        "childId":     "a1b2c3d4-...",
        "conditionId": "uuid-of-condition-1",
        "condition": {
          "id":          "uuid-of-condition-1",
          "name":        "Asma",
          "description": "Enfermedad crónica de las vías respiratorias..."
        }
      }
    ]
  }
}
```

---

### GET `/api/v1/children`

Returns all pediatric profiles belonging to the authenticated tutor, sorted by birth date.

**Response `200 OK`**

```json
{
  "children": [ /* array of Child objects */ ]
}
```

---

### GET `/api/v1/children/:id`

Returns a single pediatric profile. Returns `404` if the profile doesn't exist or doesn't belong to the tutor.

**Response `200 OK`**

```json
{
  "child": { /* Child object */ }
}
```

---

### PATCH `/api/v1/children/:id`

Partially updates a pediatric profile. Only the fields included in the request body are changed.  
If `condition_ids` is provided, it **fully replaces** the linked conditions for that child.

**Request body** _(all fields optional)_

```json
{
  "weight":        15.2,
  "height":        97.0,
  "status":        "inactive",
  "condition_ids": ["uuid-of-condition-2", "uuid-of-condition-3"]
}
```

| Field           | Required | Notes                                                              |
|-----------------|----------|--------------------------------------------------------------------|
| `first_name`    | ❌       |                                                                    |
| `last_name`     | ❌       |                                                                    |
| `birth_date`    | ❌       | ISO 8601 (`YYYY-MM-DD`)                                            |
| `weight`        | ❌       |                                                                    |
| `height`        | ❌       |                                                                    |
| `gender`        | ❌       |                                                                    |
| `status`        | ❌       |                                                                    |
| `condition_ids` | ❌       | Replaces **all** linked conditions; send `[]` to remove all links  |

**Response `200 OK`**

```json
{
  "child": { /* updated Child object */ }
}
```

---

### DELETE `/api/v1/children/:id`

Deletes a pediatric profile and all its related data (cascade). Returns `404` if it doesn't exist or doesn't belong to the tutor.

**Response `204 No Content`** — empty body.

---

## Per-child condition link endpoints

Base path: `/api/v1/children/:childId/conditions`

These endpoints manage which fixed conditions (from the catalogue) are linked to a specific child. All require ownership of the parent child profile.

> To retrieve the full catalogue of available conditions, use [`GET /api/v1/conditions`](./conditions.md).

### GET `/api/v1/children/:childId/conditions`

Returns the full `Condition` objects linked to this child, sorted alphabetically.

**Response `200 OK`**

```json
{
  "conditions": [
    {
      "id":          "uuid-of-condition",
      "name":        "Asma",
      "description": "Enfermedad crónica de las vías respiratorias..."
    }
  ]
}
```

---

### POST `/api/v1/children/:childId/conditions`

Links one or more conditions from the catalogue to the child. Already-linked conditions are silently ignored.

**Request body**

```json
{
  "condition_ids": ["uuid-of-condition-1", "uuid-of-condition-2"]
}
```

| Field           | Required | Notes                              |
|-----------------|----------|------------------------------------|
| `condition_ids` | ✅       | Non-empty array of condition UUIDs |

**Response `200 OK`** — updated list of linked `Condition` objects.

```json
{
  "conditions": [ /* array of Condition objects now linked to the child */ ]
}
```

---

### DELETE `/api/v1/children/:childId/conditions/:conditionId`

Unlinks a condition from the child. Returns `404` if the condition is not currently linked.

**Response `204 No Content`** — empty body.

---

## Error responses

| Status | When                                          |
|--------|-----------------------------------------------|
| `400`  | `condition_ids` missing or not a valid array  |
| `401`  | Missing or invalid Firebase token             |
| `404`  | Child / condition not found or not owned      |
