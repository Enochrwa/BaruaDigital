# BaruaDigital

**BaruaDigital** is a zero-cost, structured document and letter generation
platform built for Rwanda — and designed to scale across Africa. It helps
ordinary citizens, students, job seekers, and small business owners generate
professional documents (job applications, rental agreements, complaint
letters, contracts, and more) in minutes using guided, dynamic forms — **no
chatbot, no paid AI APIs**.

## Why BaruaDigital?

- 20 ready-made document templates across employment, housing, education,
  legal, business, and government categories.
- Multi-language: English, Kinyarwanda, and French, with an architecture that
  supports adding more languages as data.
- Professional, print-ready PDFs via WeasyPrint/ReportLab.
- Voice input via the browser's Web Speech API.
- Rule-based "smart" template matching — no LLMs, no per-request AI costs.
- Runs entirely on free-tier infrastructure (Vercel, Render/Railway,
  Neon/Supabase).

## Documentation

The full product and engineering documentation lives in [`docs/`](./docs):

- [Product Requirements Document](./docs/01_PRD.md)
- [System Architecture](./docs/02_ARCHITECTURE.md)
- [Database Schema & ERD](./docs/03_DATABASE_SCHEMA.md)
- [API Specification](./docs/04_API_SPECIFICATION.md)
- [Authentication Flow](./docs/05_AUTHENTICATION_FLOW.md)
- [PDF Generation Strategy](./docs/06_PDF_GENERATION_STRATEGY.md)
- [Deployment Guide](./docs/07_DEPLOYMENT_GUIDE.md)
- [Docker Setup](./docs/08_DOCKER_SETUP.md)
- [Development Roadmap](./docs/09_DEVELOPMENT_ROADMAP.md)
- [MVP Scope](./docs/10_MVP_SCOPE.md)
- [Post-MVP Features](./docs/11_POST_MVP_FEATURES.md)
- [Scaling Strategy](./docs/12_SCALING_STRATEGY.md)

## Project structure

```
.
├── backend/      # FastAPI + SQLAlchemy + Alembic (Python 3.11)
├── frontend/      # React + TypeScript + Vite + Tailwind + Shadcn UI
├── database/       # Reference SQL schema
├── docs/             # Product & engineering documentation
└── .github/workflows # CI pipelines
```

## Getting started (local development)

Requirements: Docker + Docker Compose (recommended), or Python 3.11 + Node 20
for running each stack natively.

```bash
# Clone
git clone https://github.com/Enochrwa/BaruaDigital.git
cd BaruaDigital

# Copy environment templates
cp backend/.env.example backend/.env
cp frontend/.env.example frontend/.env

# Start everything with Docker Compose
docker compose up
```

- Backend API: http://localhost:8000 (interactive docs at `/docs`)
- Frontend: http://localhost:5173

See [Docker Setup](./docs/08_DOCKER_SETUP.md) for details, and the
[Deployment Guide](./docs/07_DEPLOYMENT_GUIDE.md) for shipping to production on
free-tier infrastructure.

## Development workflow

This repo uses:

- **Backend**: Ruff (lint + format), mypy (type checking), pytest (tests)
- **Frontend**: ESLint, Prettier, TypeScript (`tsc --noEmit`)
- **pre-commit** hooks to run the above automatically before each commit
- **GitHub Actions** CI to enforce the same checks on every push/PR

```bash
# Install pre-commit hooks (once)
pip install pre-commit
pre-commit install
```

## Status

The project is at the scaffolding stage — structure, tooling, CI/CD, and
documentation are complete. Feature implementation proceeds module by module
per the [Development Roadmap](./docs/09_DEVELOPMENT_ROADMAP.md).

## License

[MIT](./LICENSE)
