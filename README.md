# Vineet Agrawal — Multi-Role Portfolio (Flutter + FastAPI)

A responsive, cross-platform portfolio built with **Flutter** (Web & Android) and a **FastAPI** backend, designed to showcase work across three distinct tracks: **SDE / Flutter**, **ECE**, and **3D Design**.

🔗 **Live Demo:** https://vineetagrawal2005.github.io/VineetPortfolio/

## Key Features
- **Multi-Role Switching (`SDE` / `ECE` / `3D`):** Dynamic `/:role` routing with role-specific accent themes, projects, skills, experience, and certificates.
- **Responsive & Cross-Platform:** Adapts across desktop, tablet, and mobile screens (Web + Android APK), with light/dark mode support.
- **Contact Form with Draft Persistence:** Saves form drafts locally with Hive (`hive_ce`) and submits queries to a FastAPI backend.
- **Built-in QR Sharing:** Generates a shareable QR code (`qr_flutter`) for quick portfolio access.
- **Backend Protection:** FastAPI service with Pydantic validation, honeypot spam filtering, SlowAPI rate limiting, CORS restrictions, and Google Sheets integration for storing queries.

## Tech Stack
- **Frontend:** Flutter, Dart, `go_router`, `flutter_riverpod`, `hive_ce`, `http`, `qr_flutter`, `url_launcher`
- **Backend:** Python, FastAPI, Pydantic, SlowAPI, Google Sheets API (`gspread` / service account)
- **Hosting:** GitHub Pages (Frontend) & Render (Backend)

## Running Locally

### Frontend
```bash
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8000
```

Build for Web / Android:
```bash
flutter build web --dart-define=API_URL=https://vineetportfolio.onrender.com
flutter build apk --dart-define=API_URL=https://vineetportfolio.onrender.com
```

### Backend
```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload --port 8000
```

### Environment Variables (`backend/.env`)
- `GOOGLE_SHEETS_SPREADSHEET_ID` — Target Google Sheet ID
- `GOOGLE_SHEETS_WORKSHEET` — Worksheet tab name (default: `Queries`)
- `GOOGLE_SERVICE_ACCOUNT_JSON` — Service account JSON credentials
- `ALLOWED_ORIGINS` — Comma-separated allowed frontend origins
- `RATE_LIMIT` — Request rate limit (e.g., `5/minute`)