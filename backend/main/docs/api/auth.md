# API Reference — Authentication

Base URL: `/api/v1/auth`

All endpoints require a valid Firebase ID Token in the `Authorization` header:
```
Authorization: Bearer <firebase-id-token>
```

---

## Endpoints summary

| Method | Path | Description |
|--------|------|-------------|
| `GET`  | `/health` | Server health check (no auth) |
| `POST` | `/api/v1/auth/signup` | Register user in DB after Firebase sign-up |
| `POST` | `/api/v1/auth/signin` | Validate session after Firebase sign-in |
| `GET`  | `/api/v1/auth/me`    | Get current user profile |

---

## Flutter flow

```
Sign-up:   firebase.createUserWithEmailAndPassword()  →  POST /auth/signup
Sign-in:   firebase.signInWithEmailAndPassword()       →  POST /auth/signin
On start:  (token already stored)                     →  GET  /auth/me
```

---

## `GET /health`

Server liveness check. No authentication required.

**Response `200 OK`:**
```json
{ "status": "ok", "timestamp": "2026-05-21T10:00:00.000Z" }
```

---

## `POST /api/v1/auth/signup`

Called after a successful Firebase sign-up. Registers the user's profile in
PostgreSQL using the identity data inside the Firebase token.

- **201** on first registration
- **200** if the record already exists (idempotent — safe to retry after a network failure)

**Request body:** 

```json
{
  "first_name": "María",
  "last_name":  "García"
}
```

**Response `201 Created`:**
```json
{
  "user": {
    "id": "a1b2c3d4-e5f6-...",
    "firebaseUid": "SPgHzWopRsUyAY71MPw8Piz9gfI3",
    "email": "parent@example.com",
    "firstName": "María",
    "lastName": "García",
    "createdAt": "2026-05-21T10:00:00.000Z"
  }
}
```

**Response `200 OK`:** same body (user was already registered).

**Error responses:**

| Status | Cause |
|--------|-------|
| `401`  | Missing, malformed, expired, or invalid Firebase ID Token |
| `500`  | Database error |

```bash
curl -X POST http://localhost:3000/api/v1/auth/signup \
  -H "Authorization: Bearer <FIREBASE_ID_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{"first_name":"María","last_name":"García"}'
```

---

## `POST /api/v1/auth/signin`

Called after a successful Firebase sign-in. The middleware validates the token;
this endpoint only looks up the user's profile in PostgreSQL — **no writes**.

Returns `404` if the Firebase account exists but the user never completed sign-up
through this backend (e.g. they were created directly in the Firebase console).

**Request body:** none.

**Response `200 OK`:**
```json
{
  "user": {
    "id": "a1b2c3d4-e5f6-...",
    "firebaseUid": "SPgHzWopRsUyAY71MPw8Piz9gfI3",
    "email": "parent@example.com",
    "firstName": "María",
    "lastName": "García",
    "createdAt": "2026-05-21T10:00:00.000Z"
  }
}
```

**Error responses:**

| Status | Cause |
|--------|-------|
| `401`  | Missing, malformed, expired, or invalid Firebase ID Token |
| `404`  | Authenticated user not registered in this backend |
| `500`  | Database error |

```bash
curl -X POST http://localhost:3000/api/v1/auth/signin \
  -H "Authorization: Bearer <FIREBASE_ID_TOKEN>"
```

---

## `GET /api/v1/auth/me`

Returns the authenticated user's profile from the database.
Use this on app startup when the client already holds a stored token.

**Response `200 OK`:** same body as `/signin`.

**Error responses:**

| Status | Cause |
|--------|-------|
| `401`  | Invalid or expired token |
| `404`  | User not registered in this backend |

```bash
curl http://localhost:3000/api/v1/auth/me \
  -H "Authorization: Bearer <FIREBASE_ID_TOKEN>"
```

---

## User model reference

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID string | Internal database identifier — use this as FK in all other tables |
| `firebaseUid` | string | Firebase UID — unique per user across all providers |
| `email` | string | User email address |
| `displayName` | string \| null | Display name synced from Firebase profile |
| `photoUrl` | string \| null | Profile photo URL synced from Firebase profile |
| `provider` | string | Auth provider: `password`, `google.com`, `apple.com`, etc. |
| `createdAt` | ISO 8601 | Timestamp when the user first signed up |
| `updatedAt` | ISO 8601 | Timestamp of the last profile sync |

---

*For setup and token acquisition see [Getting Started](../setup/getting-started.md).*
