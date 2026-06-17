# Respira

**Respira** is my final project for the *Software Engineering II* course.

Made by: [Cristian Motta](https://github.com/cmottao), [Sebastian Andrade](https://github.com/Sgewux), [Esteban Barrera](https://github.com/esbarrerass), [Sebastian Olarte](https://github.com/MSOR03)

---

## What is Respira?

**Respira** is a **mobile application that gives parents and caregivers preliminary guidance on common respiratory illnesses in children under eight** — a population that is especially vulnerable to the cold, humid and changeable climate of Bogotá.

Through a **conversational AI assistant**, Respira guides the caregiver with one guided question at a time about the child's symptoms, history and current condition, and then returns **possible initial conditions, home‑care recommendations, and alerts when warning signs require immediate medical attention**.

Alongside the chat, the app shows **live air‑quality and weather data** for Bogotá, maps the **nearest hospitals and clinics**, and keeps a **history of past consultations** for each of the caregiver's children.

> ⚠️ Respira offers preliminary orientation only. It does **not** replace a professional medical diagnosis.

---

## Why Respira?

The climate of Bogotá — low temperatures, high humidity, sudden rain and sharp temperature swings — drives a high incidence of respiratory disease in young children, whose immune systems are still developing. In that context, caregivers often need a quick, reliable first step before deciding whether to seek care.

Respira aims to be that **accessible, fast and trustworthy first step**: it helps caregivers make better initial decisions, recognise danger signs early, and find the closest health centre when it matters.

---

## Features

- **AI symptom‑triage chat** — a guided, one‑question‑at‑a‑time conversation that gathers symptoms and returns possible conditions and care recommendations.
- **Risk alerts** — every turn is classified as `LOW`, `MEDIUM` or `HIGH` risk, with an immediate prompt to seek urgent care when warning signs appear.
- **Multiple child profiles** — manage several children (age, weight, pre‑existing conditions) under a single account so the AI can tailor its answers.
- **Consultation history** — every chat is saved as a chronological report for follow‑up.
- **Air quality & weather** — live AQI, PM2.5, PM10, CO and O₃ readings for Bogotá, plus automatic cold/rain protection alerts.
- **Nearby health centers** — geolocates and maps the closest hospitals, clinics and pharmacies.
- **Secure authentication** — Firebase email/password sign‑in, validated by the backend on every session.

---

## Screenshots

<table>
  <tr>
    <td align="center" width="33%"><img src="screenshots/landing.png" width="220"><br><sub><b>Landing page</b></sub></td>
    <td align="center" width="33%"><img src="screenshots/weather.png" width="220"><br><sub><b>Air quality</b></sub></td>
    <td align="center" width="33%"><img src="screenshots/map.png" width="220"><br><sub><b>Map</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="screenshots/chat.png" width="220"><br><sub><b>AI chat</b></sub></td>
    <td align="center" width="33%"><img src="screenshots/consultations.png" width="220"><br><sub><b>Consultation history</b></sub></td>
    <td align="center" width="33%"><img src="screenshots/profile.png" width="220"><br><sub><b>Profiles</b></sub></td>
  </tr>
</table>

---

## Architecture

Respira is built from three independent components:

| Component | Role | Stack |
|---|---|---|
| **[Frontend](frontend/README.md)** | Mobile app (UI, maps, chat) | Flutter / Dart |
| **[Main backend](backend/main/readme.md)** | REST API, auth, persistence | Node.js / Express, PostgreSQL (Prisma) |
| **[AI service](backend/ai-service/README.md)** | Stateless triage chatbot | FastAPI / Python, Google Gemini |

```
Flutter app ──▶ Main backend (Express) ──▶ AI service (FastAPI) ──▶ Google Gemini
                     │
                     ▼
                PostgreSQL
```

The Flutter app talks only to the main backend; the main backend owns identity and data and forwards each chat message to the AI service.

---

## Technologies

#### Programming Languages

![Dart](https://img.icons8.com/color/50/dart.png)
![JavaScript](https://img.icons8.com/color/50/javascript--v1.png)
![Python](https://img.icons8.com/color/50/python--v1.png)

#### Frameworks and Libraries

![Flutter](https://img.icons8.com/color/50/flutter.png)
![Express](https://img.icons8.com/officel/50/express-js.png)
![Firebase](https://img.icons8.com/color/50/firebase.png)

Also: **FastAPI** + **Pydantic** (AI service), **Prisma ORM** (database access), and **Google Gemini** (LLM).

#### Databases

![PostgreSQL](https://img.icons8.com/color/50/postgreesql.png)

---

## Installation

Each component has its own setup guide:

| Component | Setup guide |
|---|---|
| Frontend (Flutter) | [frontend/docs/setup/getting-started.md](frontend/docs/setup/getting-started.md) |
| Main backend (Express) | [backend/main/docs/setup/getting-started.md](backend/main/docs/setup/getting-started.md) |
| AI service (FastAPI) | [backend/ai-service/docs/setup/getting-started.md](backend/ai-service/docs/setup/getting-started.md) |

For local development, start the AI service first, then the main backend, then run the Flutter app.

---
