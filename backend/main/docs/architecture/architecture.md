# Backend Architecture

## Overview

This is the **Node.js / Express** REST API for **Respira**, a pediatric respiratory health assistant. It follows a **modular monolith** pattern — code is separated into self-contained feature modules under `src/modules/`, but deployed as a single process.

### Technology Stack

| Layer | Technology |
|---|---|
| Runtime | Node.js |
| HTTP Framework | Express.js v5 |
| Authentication | Firebase Authentication (Admin SDK) |
| Database | PostgreSQL |
| ORM | Prisma |
| Security | Helmet (HTTP headers) |

---

## Authentication Architecture (Hybrid System)

The system uses a **hybrid authentication** model:

- **Firebase** owns the identity (passwords, OAuth tokens, email verification).
- **PostgreSQL** owns the application data (user profiles, children, consultations).

### Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT (Flutter/Web)                    │
│                                                                 │
│  1. User enters email/password  OR  taps "Sign in with Google"  │
│  2. Firebase SDK authenticates directly with Firebase servers   │
│  3. Firebase SDK returns an ID Token (JWT, ~1 hour expiry)      │
│  4. Client calls our backend with:                              │
│       POST /api/v1/auth/session                                 │
│       Authorization: Bearer <firebase-id-token>                 │
└──────────────────────────────┬──────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                     BACKEND (Express.js)                        │
│                                                                 │
│  verifyFirebaseToken middleware                                  │
│    └── firebase-admin.auth().verifyIdToken(token)               │
│         ├── Valid  → attaches decoded payload to req.firebaseUser│
│         └── Invalid / Expired → 401 Unauthorized                │
│                                                                 │
│  auth.service.findOrCreateUser()                                │
│    └── prisma.user.upsert({ where: { firebaseUid } })           │
│         ├── User exists → update display name / photo           │
│         └── User not found → INSERT new row                     │
└──────────────────────────────┬──────────────────────────────────┘
                               │
                               ▼
                     PostgreSQL (users table)
```

**Key principle**: The backend never handles passwords or OAuth flows — Firebase does. The backend only verifies that a token is genuine by calling Firebase Admin SDK (which contacts Google's servers).

---

## Folder Structure

```
backend/
├── server.js                        # Entry point: loads .env, starts HTTP server
├── src/
│   ├── app.js                       # Express app: middleware, routes, error handler
│   ├── config/
│   │   ├── firebase.js              # Firebase Admin SDK singleton
│   │   └── prisma.js                # PrismaClient singleton
│   ├── middlewares/
│   │   └── auth.middleware.js       # verifyFirebaseToken — reused across all modules
│   └── modules/
│       ├── auth/                    # Registration & Login
│       │   ├── auth.routes.js
│       │   ├── auth.controller.js
│       │   └── auth.service.js
│       └── users/
│           ├── children/            # Pediatric profiles
│           ├── chatbot/             # Symptom evaluation chatbot
│           ├── consultations/       # Reports & history
│           ├── ai/                  # AI analysis
│           ├── weather/             # Climate monitoring
│           ├── hospitals/           # Nearby health centers
│           └── reports/             # PDF/summary generation
├── prisma/
│   └── schema.prisma                # Database models
└── docs/
    ├── architecture/
    │   └── architecture.md          # This file
    └── requirements/
        └── requirements.md
```

---

## Security Considerations

- **Token verification** happens server-side on every request via Firebase Admin SDK — tokens cannot be forged.
- **Helmet** sets security-relevant HTTP response headers (X-Content-Type-Options, CSP, etc.).
- **CORS** is restricted to the origins listed in `ALLOWED_ORIGINS`.
- The backend **never stores passwords** — Firebase handles all credential storage.
- `.env` must never be committed to version control.

---

## Future Modules

| Module | Description |
|---|---|
| `users/children` | Pediatric profile management |
| `users/chatbot` | Interactive symptom evaluation |
| `users/ai` | NLP-based diagnosis and alerts |
| `users/consultations` | Consultation history and reports |
| `users/weather` | Bogotá climate monitoring and alerts |
| `users/hospitals` | Nearest pediatric health centers map |

---

*For endpoint details see [API Reference — Auth](../api/auth.md).*  
*For setup instructions see [Getting Started](../setup/getting-started.md).*
