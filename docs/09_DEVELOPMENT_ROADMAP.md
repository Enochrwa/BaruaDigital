# 9. Development Roadmap

Implementation proceeds module by module. Each phase produces working,
tested, lint-clean code merged to `main` via CI.

## Phase 0 — Foundations (this commit)

- Repository structure (backend, frontend, docs, database).
- Tooling: Ruff, mypy, ESLint, Prettier, pre-commit, EditorConfig.
- CI/CD: GitHub Actions for lint/type-check/test on both stacks.
- Docker Compose for local development.
- Documentation set (this `docs/` folder).
- Empty FastAPI app skeleton (health check endpoint) and empty Vite/React app
  skeleton.

## Phase 1 — Core data layer

- SQLAlchemy models for all 9 tables.
- Alembic migration: initial schema.
- Repository layer (`repositories/`) with basic CRUD.
- Seed script: languages, categories, and the 20 template definitions
  (English first) loaded from `app/templates/definitions/*.json`.

## Phase 2 — Authentication

- `auth/` module: password hashing, JWT issuing/verification, refresh token
  rotation.
- Endpoints: register, login, refresh, logout, `/auth/me`.
- Frontend: auth pages (login/register), `store/auth`, protected routes.

## Phase 3 — Template engine and dynamic forms

- `services/template_service.py`: load templates, validate field values
  (dynamic Pydantic model generation), placeholder substitution.
- Endpoints: `GET /templates`, `GET /templates/{slug}`.
- Frontend: template catalogue page, dynamic form renderer
  (`forms/DynamicForm.tsx`) driven entirely by field metadata.

## Phase 4 — Document generation and PDF

- `services/document_service.py`: create/update/duplicate/delete documents,
  enforce free-plan quota via `usage_logs`.
- `pdf/generator.py` with WeasyPrint layouts (`letter`, `contract`,
  `formal_notice`).
- Endpoints: documents CRUD, `/documents/{id}/pdf`.
- Frontend: document editor with live preview, PDF download/print.

## Phase 5 — Document history and versions

- `document_versions` write-on-edit.
- Endpoints: list versions, restore a version (creates a new version, doesn't
  overwrite).
- Frontend: "My Documents" page with duplicate/edit/delete, version history
  viewer.

## Phase 6 — Multi-language

- `template_translations` for `fr` and `rw` for all 20 templates.
- Language switcher in the UI; `locales/{en,fr,rw}` for interface strings.
- Locale-aware date/number formatting in rendered documents.

## Phase 7 — Voice input

- `hooks/useVoiceInput.ts` wrapping the Web Speech API.
- Microphone icon on text/textarea fields in the dynamic form renderer, with
  graceful fallback when the browser doesn't support `SpeechRecognition`.

## Phase 8 — Smart template matching

- `services/matching_service.py`: keyword/category scoring engine, unit tests
  with fixed input/output fixtures for `en`/`fr`/`rw`.
- "Describe what you need" search box on the landing page, calling
  `POST /templates/match`.

## Phase 9 — Premium model and admin panel

- `subscriptions` wiring: `/subscriptions/me`, quota display in the UI.
- Admin panel: template CRUD + translations UI, analytics dashboards
  (`/admin/analytics/*`).
- Role-based route guards on the frontend (`admin` layout).

## Phase 10 — Hardening and deployment

- Rate limiting (`slowapi`), security headers, CORS finalization.
- Full test suite (unit + integration) green in CI.
- Deploy to Vercel + Render/Railway + Neon per
  [Deployment Guide](./07_DEPLOYMENT_GUIDE.md).
- Smoke tests against the deployed environment.

## Working agreement

- Each phase = one or more PRs, each passing CI (ruff, mypy, eslint, tsc,
  tests) before merge.
- Template content (body text, translations) can be iterated independently of
  application code, since templates are data, not code.
