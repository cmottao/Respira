# Getting Started

## Prerequisites

| Tool | Minimum version | Check |
|---|---|---|
| Node.js | 20 | `node -v` |
| npm | 10 | `npm -v` |
| PostgreSQL | 14 | `psql --version` |

---

## 1. Install dependencies

```bash
npm install
```

---

## 2. Configure environment variables

Edit `.env` in the project root. All variables are required.

```env
# Server
PORT=3000

# PostgreSQL
DATABASE_URL="postgresql://postgres:yourpassword@localhost:5432/pediatric_health_db"

# Firebase Admin SDK
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_CLIENT_EMAIL=firebase-adminsdk-xxxxx@your-project.iam.gserviceaccount.com
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"

# CORS — comma-separated list of allowed frontend origins
ALLOWED_ORIGINS=http://localhost:3000,http://localhost:8081
```

### Getting Firebase credentials

1. Open [Firebase Console](https://console.firebase.google.com) → your project
2. Gear icon → **Project Settings** → **Service accounts** tab
3. Click **Generate new private key** → download the `.json` file
4. From that JSON file copy:
   - `project_id` → `FIREBASE_PROJECT_ID`
   - `client_email` → `FIREBASE_CLIENT_EMAIL` *(format: `firebase-adminsdk-xxxxx@project.iam.gserviceaccount.com`)*
   - `private_key` → `FIREBASE_PRIVATE_KEY` *(paste the full key including the `BEGIN`/`END` lines)*

> `FIREBASE_CLIENT_EMAIL` must be the `client_email` field from the JSON — **not** a numeric UID.

### Setting up PostgreSQL locally

Install PostgreSQL if not already installed:
```bash
sudo apt install -y postgresql postgresql-client
sudo systemctl start postgresql
sudo systemctl enable postgresql
```

Set a password for the default user and create the database:
```bash
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'postgres';"
sudo -u postgres psql -c "CREATE DATABASE pediatric_health_db;"
```

---

## 3. Run the database migration

Creates all tables defined in `prisma/schema.prisma`:

```bash
npm run db:migrate
```

Name the migration `init` when prompted. This only needs to be done once (or whenever the schema changes).

---

## 4. Start the server

**Development** (auto-restarts on file save):
```bash
npm run dev
```

**Production:**
```bash
npm start
```

The server listens at `http://localhost:3000`.

Verify it's running:
```bash
curl http://localhost:3000/health
# → {"status":"ok","timestamp":"..."}
```

---

## 5. Get a Firebase ID Token for testing

### Option A — from your Flutter app
```dart
final token = await FirebaseAuth.instance.currentUser?.getIdToken();
print(token); // paste this as the Bearer token
```

### Option B — Firebase REST API (email/password sign-in)

Replace `YOUR_WEB_API_KEY` with the value from Firebase Console → Project Settings → General → **Web API Key**.

```bash
curl -X POST \
  "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=YOUR_WEB_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"yourpassword","returnSecureToken":true}'
```

Copy the `idToken` from the response and use it as the `Authorization: Bearer` value in any protected endpoint.

---

*For endpoint details see [API Reference — Auth](../api/auth.md).*
