# Respira — Backend

Main REST API for **Respira**, a pediatric respiratory health assistant. Handles identity via **Firebase Authentication**, stores application data in **PostgreSQL** via **Prisma ORM**, and proxies chat requests to the [AI service](../ai-service/README.md).

---

## Documentation

| Document | Description |
|---|---|
| [Getting Started](docs/setup/getting-started.md) | Prerequisites, installation, configuration, and running the server |
| [Architecture](docs/architecture/architecture.md) | System design, auth flow, folder structure, and technology decisions |
| [API Reference — Auth](docs/api/auth.md) | Authentication endpoints with full request/response examples |
| [API Reference — Children](docs/api/children.md) | Pediatric profile & pre-existing conditions endpoints |
| [API Reference — Consultations](docs/api/consultations.md) | Consultation history endpoints |
| [API Reference — Weather](docs/api/weather.md) | Live weather & alerts for Bogotá |
| [Requirements](docs/requirements/requirements.md) | Project requirements |

---

## Quick start

```bash
npm install
# configure .env  →  see docs/setup/getting-started.md
npm run db:migrate
npm run dev
```

Server runs at `http://localhost:3000`.

---

## Commands

| Command | Description |
|---|---|
| `npm run dev` | Start with hot reload (nodemon) |
| `npm start` | Start in production mode |
| `npm run db:migrate` | Apply schema changes to the database |
| `npm run db:generate` | Regenerate Prisma client after schema changes |
| `npm run db:studio` | Open Prisma Studio — visual database browser |
