# 8. Docker Setup

## 8.1 Goals

- One-command local development: `docker compose up`.
- Parity between local development and the Render/Railway production image.
- Fast iteration: hot-reload for both backend (Uvicorn `--reload`) and frontend
  (Vite dev server).

## 8.2 Services

`docker-compose.yml` (repo root) defines:

| Service | Image / build | Port | Notes |
|---|---|---|---|
| `db` | `postgres:16-alpine` | `5432` | Local PostgreSQL, volume-persisted |
| `backend` | `backend/Dockerfile` (target: `dev`) | `8000` | FastAPI + Uvicorn, mounts `backend/` for hot reload |
| `frontend` | `frontend/Dockerfile` (target: `dev`) | `5173` | Vite dev server, mounts `frontend/` for HMR |

## 8.3 Backend Dockerfile

Multi-stage:

- **`base`**: slim Python 3.11 image, system deps for WeasyPrint (Pango, Cairo,
  fonts), installs Python deps from `requirements.txt`.
- **`dev`**: adds dev dependencies (ruff, mypy, pytest), runs
  `uvicorn app.main:app --reload --host 0.0.0.0`.
- **`production`**: copies only application code, runs
  `uvicorn app.main:app --host 0.0.0.0 --port 8000` with multiple workers via
  `--workers`, no dev dependencies — this is the image deployed to Render/Railway.

## 8.4 Frontend Dockerfile

Multi-stage:

- **`dev`**: `node:20-alpine`, installs deps, runs `npm run dev -- --host`.
- **`build`**: runs `npm run build` to produce `dist/`.
- **`production`**: not typically used because Vercel builds the static site
  directly from the repo; the Dockerfile's production stage (an `nginx:alpine`
  serving `dist/`) exists mainly for fully self-hosted deployments or local
  "production-like" testing.

## 8.5 Local development workflow

```bash
# Start everything (db + backend + frontend)
docker compose up

# Backend available at http://localhost:8000 (docs at /docs)
# Frontend available at http://localhost:5173

# Run migrations
docker compose exec backend alembic upgrade head

# Seed reference data + templates
docker compose exec backend python -m app.scripts.seed

# Run backend tests / lint / type-check
docker compose exec backend pytest
docker compose exec backend ruff check .
docker compose exec backend mypy app

# Run frontend lint / type-check / tests
docker compose exec frontend npm run lint
docker compose exec frontend npm run type-check
```

## 8.6 Environment files

- `backend/.env.example` and `frontend/.env.example` document required
  variables. Copy to `.env` (and `.env.local` for the frontend, per Vite
  conventions) for local development; both are git-ignored.
- `docker-compose.yml` sets sane defaults for local Postgres so a working
  `.env` is not strictly required to get started.
