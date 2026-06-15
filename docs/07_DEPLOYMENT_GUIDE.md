# 7. Deployment Guide (Free Tier)

This guide describes how to deploy BaruaDigital using only free tiers of Vercel,
Render/Railway, and Neon/Supabase.

## 7.1 Overview

| Component | Provider | Free tier notes |
|---|---|---|
| Frontend (Vite SPA) | **Vercel** | Generous free tier, automatic deploys from `main`, custom domains |
| Backend (FastAPI) | **Render** (or Railway) | Free web service spins down after inactivity; cold start ~30–60s |
| Database | **Neon** (or Supabase) | Free Postgres, serverless, connection pooling via PgBouncer |
| CI/CD | **GitHub Actions** | Free for public repos and generous minutes for private repos |

## 7.2 Database (Neon)

1. Create a free Neon project. Note the pooled connection string
   (`postgresql://user:pass@host/dbname?sslmode=require`).
2. Run migrations against it: `alembic upgrade head`.
3. Load seed data (categories, languages, templates):
   `psql "$DATABASE_URL" -f database/schema.sql` followed by template seed
   scripts (see [Development Roadmap](./09_DEVELOPMENT_ROADMAP.md)).
4. Store the connection string as `DATABASE_URL` secret in both the backend
   host (Render/Railway) and GitHub Actions (for migration jobs, if automated).

> Supabase is a drop-in alternative — use its connection string the same way;
> its additional features (storage, auth) are **not** used here to keep the
> architecture portable.

## 7.3 Backend (Render)

1. Push the `backend/` directory's `Dockerfile` to the repository (already
   present at `backend/Dockerfile`).
2. Create a new **Web Service** on Render, connect the GitHub repo, set:
   - Root directory: `backend`
   - Environment: Docker
   - Plan: Free
3. Set environment variables (see `backend/.env.example`):
   - `DATABASE_URL`
   - `JWT_SECRET_KEY`
   - `JWT_ACCESS_TOKEN_EXPIRE_MINUTES=15`
   - `JWT_REFRESH_TOKEN_EXPIRE_DAYS=7`
   - `CORS_ORIGINS=https://<your-vercel-app>.vercel.app`
   - `PDF_ENGINE=weasyprint`
   - `ENVIRONMENT=production`
4. Render builds the Docker image and exposes the service over HTTPS at
   `https://<service-name>.onrender.com`.
5. Run `alembic upgrade head` as a one-off job (Render "Shell" or a release
   command) after the first deploy and after each migration-bearing release.

**Cold starts**: Render's free web services sleep after ~15 minutes of
inactivity and take tens of seconds to wake on the next request. Mitigations:
- Keep the Docker image small (slim Python base, no unused system packages).
- Document the expected delay in the frontend ("waking up the server...") for
  the first request of a session.
- Post-MVP: an external uptime ping (e.g., a free cron from a service like
  cron-job.org) can keep the instance warm if needed — optional, not required
  for correctness.

> Railway free tier is a viable alternative with similar Docker-based deploys;
> the same Dockerfile and environment variables apply.

## 7.4 Frontend (Vercel)

1. Import the GitHub repo into Vercel.
2. Project settings:
   - Root directory: `frontend`
   - Framework preset: Vite
   - Build command: `npm run build`
   - Output directory: `dist`
3. Environment variables:
   - `VITE_API_BASE_URL=https://<service-name>.onrender.com/api/v1`
4. Every push to `main` triggers an automatic production deploy; PRs get
   preview deployments.

## 7.5 Environment variable summary

| Variable | Used by | Example |
|---|---|---|
| `DATABASE_URL` | backend | `postgresql://...neon.tech/baruadigital?sslmode=require` |
| `JWT_SECRET_KEY` | backend | random 64-char secret |
| `JWT_ACCESS_TOKEN_EXPIRE_MINUTES` | backend | `15` |
| `JWT_REFRESH_TOKEN_EXPIRE_DAYS` | backend | `7` |
| `CORS_ORIGINS` | backend | `https://baruadigital.vercel.app` |
| `PDF_ENGINE` | backend | `weasyprint` |
| `VITE_API_BASE_URL` | frontend | `https://baruadigital-api.onrender.com/api/v1` |

All examples live in `backend/.env.example` and `frontend/.env.example` — never
commit real `.env` files (enforced by `.gitignore`).

## 7.6 Release checklist

1. CI passes on `main` (lint, type-check, tests for both backend and frontend).
2. Alembic migrations applied to the production database.
3. Template seed data up to date (`database/schema.sql` + template JSON seeds).
4. Smoke test: register a user, generate one document of each major category,
   download a PDF, confirm quota enforcement at 5 documents for a free user.
