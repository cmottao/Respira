# Conditions Catalogue API

Returns the fixed set of pre-existing conditions available in the system. These are seeded at deployment and are not editable via the API. Clients should fetch this list to show the user a selection when creating or editing a child profile.

All endpoints require a valid Firebase ID token in the `Authorization` header:

```
Authorization: Bearer <idToken>
```

Base path: `/api/v1/conditions`

---

## Condition object

| Field         | Type     | Description                              |
|---------------|----------|------------------------------------------|
| `id`          | `string` | UUID — use this as `condition_ids` value |
| `name`        | `string` | Condition name                           |
| `description` | `string` | Clinical description                     |

---

## Endpoints

### GET `/api/v1/conditions`

Returns the full catalogue of fixed pre-existing conditions, sorted alphabetically.

**Response `200 OK`**

```json
{
  "conditions": [
    {
      "id":          "uuid-1",
      "name":        "Alergias respiratorias",
      "description": "Respuesta inmunitaria exagerada ante alérgenos inhalados..."
    },
    {
      "id":          "uuid-2",
      "name":        "Asma",
      "description": "Enfermedad crónica de las vías respiratorias..."
    },
    {
      "id":          "uuid-3",
      "name":        "Broncodisplasia pulmonar",
      "description": "Enfermedad pulmonar crónica que se desarrolla principalmente en prematuros..."
    },
    {
      "id":          "uuid-4",
      "name":        "Cardiopatía congénita",
      "description": "Malformación estructural del corazón o de los grandes vasos..."
    },
    {
      "id":          "uuid-5",
      "name":        "Inmunodeficiencia",
      "description": "Estado en que el sistema inmunitario no funciona adecuadamente..."
    },
    {
      "id":          "uuid-6",
      "name":        "Prematuridad",
      "description": "Condición de los recién nacidos antes de las 37 semanas de gestación..."
    }
  ]
}
```

---

## Usage

The UUIDs returned here are used as `condition_ids` values when creating or updating a child profile:

- [`POST /api/v1/children`](./children.md#post-apiv1children) — link conditions at creation time
- [`PATCH /api/v1/children/:id`](./children.md#patch-apiv1childrenid) — replace linked conditions
- [`POST /api/v1/children/:childId/conditions`](./children.md#post-apiv1childrenchildidconditions) — link additional conditions

---

## Error responses

| Status | When                              |
|--------|-----------------------------------|
| `401`  | Missing or invalid Firebase token |
