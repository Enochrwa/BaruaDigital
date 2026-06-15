# 2. System Architecture

## 2.1 Architectural style

BaruaDigital follows a **clean architecture / layered backend** with a decoupled
SPA frontend, communicating over a versioned REST API.

```
┌──────────────────────────────────────────────────────────────────────┐
│                              Client (Browser)                          │
│  React + TypeScript + Vite + Tailwind + Shadcn UI                      │
│  - Template catalogue / dynamic form builder                           │
│  - Web Speech API (voice input)                                        │
│  - PDF preview (iframe) and download                                    │
└───────────────────────────────┬────────────────────────────────────────┘
                                  │ HTTPS (JSON over REST, JWT bearer)
                                  ▼
┌──────────────────────────────────────────────────────────────────────┐
│                           FastAPI Backend (Python 3.11)                │
│ ┌──────────────┐  ┌────────────────┐  ┌────────────────────────────┐  │
│ │  api/v1       │→│   services      │→│   repositories             │  │
│ │ (HTTP layer,  │  │ (business logic,│  │ (SQLAlchemy queries,       │  │
│ │  routers,     │  │  template engine,│  │  persistence boundary)    │  │
│ │  validation)  │  │  matching, PDF)  │  └─────────────┬──────────────┘  │
│ └──────────────┘  └────────────────┘                  │                │
│         │                   │                          ▼                │
│         │            ┌──────────────┐          ┌──────────────────┐    │
│         │            │ pdf/          │          │   models/         │   │
│         │            │ (WeasyPrint / │          │ (SQLAlchemy ORM)  │   │
│         │            │  ReportLab)   │          └─────────┬─────────┘   │
│         │            └──────────────┘                    │             │
│         ▼                                                  ▼             │
│   auth/ (JWT, refresh tokens, password hashing)     PostgreSQL          │
└──────────────────────────────────────────────────────────────────────┘
                                  │
                                  ▼
                     PostgreSQL (Neon / Supabase free tier)
                     - users, templates, generated_documents,
                       subscriptions, usage_logs, languages, categories
```

## 2.2 Layers (backend)

| Layer | Responsibility | Depends on |
|---|---|---|
| `api/` | HTTP routing, request/response schemas, auth guards, rate limiting | `services/` |
| `services/` | Business rules: template rendering, document generation, quota checks, smart matching | `repositories/`, `pdf/`, `templates/` |
| `repositories/` | Database access via SQLAlchemy, isolates ORM details from services | `models/` |
| `models/` | SQLAlchemy ORM models mapped to PostgreSQL tables | `core/database` |
| `schemas/` | Pydantic request/response/validation models | — |
| `templates/` | JSON template definitions + loader/registry | — |
| `pdf/` | Rendering engine (WeasyPrint primary, ReportLab fallback) | `templates/` |
| `auth/` | JWT issuing/verification, refresh token rotation, password hashing | `core/security` |
| `core/` | App configuration, DB session management, custom exceptions, middleware | — |
| `utils/` | Shared helpers (slugify, date formatting, text utilities) | — |

This mirrors the directory layout mandated by the project brief and keeps each
concern testable in isolation.

## 2.3 Frontend architecture

```
src/
├── components/   # Reusable UI building blocks (Shadcn-based)
├── pages/         # Route-level views (TemplateCatalogue, DocumentEditor, History, ...)
├── layouts/        # App shell, auth layout, admin layout
├── hooks/           # useAuth, useTemplates, useVoiceInput, useDebounce, ...
├── services/         # API client (Axios/fetch wrappers), one module per resource
├── store/             # Global state (Zustand) — auth session, UI preferences
├── routes/             # React Router route definitions + guards
├── forms/               # Dynamic form renderer driven by template field metadata
├── templates/            # Client-side template preview helpers/types
├── locales/                # i18n resource files (en, fr, rw)
└── types/                   # Shared TypeScript types/interfaces
```

Key principle: **the dynamic form renderer (`forms/`) is the single source of
truth for turning template field metadata into UI** — no document type ever gets
a hand-written form component. Adding a new document type means adding a new JSON
template on the backend; the frontend adapts automatically.

## 2.4 Template engine design

A template is a JSON document with:

- `id`, `name`, `category`, `description`
- `languages`: list of supported language codes for this template
- `fields[]`: ordered list of `{ name, label, type, required, options?, validation? }`
- `body`: a Mustache-style string with `{{field_name}}` placeholders, per language

Rendering pipeline:

1. Load template definition (from DB, seeded from `app/templates/definitions/*.json`).
2. Validate submitted field values against the field schema (Pydantic, generated
   dynamically from the template's field list).
3. Substitute placeholders in the `body` for the requested language, with
   sensible fallbacks (e.g., date formatting, capitalization helpers).
4. Pass the rendered text + a per-template HTML/CSS layout into the PDF service.

## 2.5 Smart template matching (no LLM)

A lightweight rule engine:

1. Each template defines a `keywords[]` list and `category`.
2. User free-text input is normalized (lowercased, stripped of accents, tokenized).
3. A weighted keyword/category overlap score is computed per template
   (simple TF-style scoring, optionally with stemming for `en`/`fr`/`rw`).
4. Top-N templates are returned as suggestions.

This lives entirely in `services/matching_service.py` and is unit-testable with
fixed input/output pairs — no external API calls.

## 2.6 Multi-language strategy

- `languages` table: `code` (en/fr/rw), `name`, `is_active`.
- `templates` table holds language-agnostic metadata (id, category, fields schema).
- Template **bodies** are stored per language (either as a JSON map
  `{ "en": "...", "fr": "...", "rw": "..." }` on the template row, or in a
  `template_translations` table — see [Database Schema](./03_DATABASE_SCHEMA.md)).
- Frontend UI strings live in `frontend/src/locales/{en,fr,rw}`.
- Adding a language = inserting a row in `languages` + providing translations;
  no code changes to the rendering engine.

## 2.7 Deployment topology (free tier)

| Component | Service | Notes |
|---|---|---|
| Frontend (static SPA) | Vercel Free | Vite build output, CDN-hosted |
| Backend API | Render Free (or Railway Free) | FastAPI + Uvicorn in Docker |
| Database | Neon Free (or Supabase Free) | PostgreSQL, pooled connections |
| CI/CD | GitHub Actions | Lint, type-check, test on every PR |

Details and trade-offs in [Deployment Guide](./07_DEPLOYMENT_GUIDE.md).

## 2.8 Cross-cutting concerns

- **Security**: JWT access + refresh tokens, bcrypt/argon2 password hashing,
  per-route rate limiting (e.g., `slowapi`), CORS allow-list, Pydantic validation
  everywhere, parameterized queries via SQLAlchemy (no raw SQL string concatenation).
- **Observability**: structured logging (JSON logs), request IDs, `usage_logs`
  table for product analytics (which templates are generated, by whom, when).
- **Extensibility**: every "v1" assumption (single currency-free model, 3
  languages, 20 templates) is data-driven so it scales without redeploys for
  content changes.
