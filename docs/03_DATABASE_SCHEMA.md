# 3. Database Schema & ERD

Full executable DDL lives in [`database/schema.sql`](../database/schema.sql) and is
also expressed as SQLAlchemy models in `backend/app/models/`. Alembic migrations
(`backend/alembic/versions/`) are the source of truth at runtime; `schema.sql` is a
human-readable reference and a quick way to bootstrap a fresh database.

## 3.1 Entity Relationship Diagram

```mermaid
erDiagram
    LANGUAGES {
        varchar code PK
        varchar name
        varchar native_name
        boolean is_active
    }

    CATEGORIES {
        uuid id PK
        varchar slug
        varchar name
        text description
        int sort_order
    }

    USERS {
        uuid id PK
        varchar email
        varchar password_hash
        varchar full_name
        varchar phone
        varchar role
        boolean is_active
        boolean email_verified
        timestamptz created_at
        timestamptz updated_at
    }

    TEMPLATES {
        uuid id PK
        varchar slug
        uuid category_id FK
        varchar name
        text description
        boolean is_premium
        boolean is_active
        int version
        uuid created_by FK
        timestamptz created_at
        timestamptz updated_at
    }

    TEMPLATE_FIELDS {
        uuid id PK
        uuid template_id FK
        varchar name
        varchar label
        varchar field_type
        boolean is_required
        int sort_order
        jsonb options
        jsonb validation
        varchar placeholder
        text default_value
    }

    TEMPLATE_TRANSLATIONS {
        uuid id PK
        uuid template_id FK
        varchar language_code FK
        varchar name
        text body
    }

    GENERATED_DOCUMENTS {
        uuid id PK
        uuid user_id FK
        uuid template_id FK
        varchar language_code FK
        varchar title
        jsonb field_values
        text rendered_body
        varchar status
        timestamptz created_at
        timestamptz updated_at
    }

    DOCUMENT_VERSIONS {
        uuid id PK
        uuid document_id FK
        int version_number
        jsonb field_values
        text rendered_body
        timestamptz created_at
    }

    SUBSCRIPTIONS {
        uuid id PK
        uuid user_id FK
        varchar plan
        varchar status
        timestamptz started_at
        timestamptz current_period_end
        timestamptz created_at
        timestamptz updated_at
    }

    USAGE_LOGS {
        uuid id PK
        uuid user_id FK
        uuid template_id FK
        varchar action
        jsonb metadata
        timestamptz created_at
    }

    CATEGORIES ||--o{ TEMPLATES : groups
    USERS ||--o{ TEMPLATES : "authored (admin)"
    TEMPLATES ||--o{ TEMPLATE_FIELDS : defines
    TEMPLATES ||--o{ TEMPLATE_TRANSLATIONS : "translated as"
    LANGUAGES ||--o{ TEMPLATE_TRANSLATIONS : "language of"
    LANGUAGES ||--o{ GENERATED_DOCUMENTS : "language of"
    USERS ||--o{ GENERATED_DOCUMENTS : owns
    TEMPLATES ||--o{ GENERATED_DOCUMENTS : "generated from"
    GENERATED_DOCUMENTS ||--o{ DOCUMENT_VERSIONS : "has history"
    USERS ||--o| SUBSCRIPTIONS : subscribes
    USERS ||--o{ USAGE_LOGS : performs
    TEMPLATES ||--o{ USAGE_LOGS : "target of"
```

## 3.2 Table notes

### `languages`
Reference table for `en`, `fr`, `rw`. New languages are added by inserting a row —
no schema change required.

### `categories`
Groups templates (Employment, Housing, Education, Legal, Business, Government,
Community, ...). Drives navigation/filtering in the template catalogue UI.

### `users`
`role` is `user` or `admin` (CHECK constraint). Passwords are stored as bcrypt/argon2
hashes only — never plaintext. `email` is unique and indexed.

### `templates`
Language-agnostic metadata: slug, category, premium flag, active flag, version
number (incremented when fields/body change, so existing `generated_documents`
remain valid against the version they were created with).

### `template_fields`
Normalized field definitions (one row per field per template), ordered by
`sort_order`. `field_type` is one of `text | textarea | date | number | select |
checkbox | email | phone`. `options` (JSONB) holds choices for `select`/`checkbox`
fields. `validation` (JSONB) holds Zod/Pydantic-compatible rules (min/max length,
regex pattern, etc.).

### `template_translations`
One row per `(template_id, language_code)`. Holds the translated display `name`
and the placeholder `body` text used for rendering. `UNIQUE(template_id,
language_code)`.

### `generated_documents`
A user's generated document instance: the field values they submitted
(`field_values` JSONB), the fully rendered text (`rendered_body`), and a
`status` (`draft | final`). PDFs are generated on demand from `rendered_body` +
the template's PDF layout — not stored as binaries by default, to respect free-tier
storage limits.

### `document_versions`
Append-only history of edits to a `generated_documents` row, enabling "view
previous versions" without bloating the primary row.

### `subscriptions`
One-to-one with `users`. `plan` is `free | premium`; `status` is `active |
cancelled | expired`. No payment provider integration in v1 — rows are managed
manually/by an admin job, but the schema is subscription-ready.

### `usage_logs`
Append-only audit/analytics trail: every `generate | download | duplicate | edit |
delete` action, with optional `template_id` and free-form `metadata` JSONB. Powers
the admin analytics dashboard (popular documents, usage over time) and the free
quota check (count `generate` actions for the current user in the current month).

## 3.3 Indexing strategy

| Table | Index | Purpose |
|---|---|---|
| `users` | UNIQUE `(email)` | Login lookup, uniqueness |
| `templates` | UNIQUE `(slug)`, INDEX `(category_id)`, INDEX `(is_active)` | Catalogue browsing/filtering |
| `template_fields` | INDEX `(template_id, sort_order)` | Ordered field retrieval |
| `template_translations` | UNIQUE `(template_id, language_code)` | Translation lookup |
| `generated_documents` | INDEX `(user_id, created_at DESC)`, INDEX `(template_id)` | "My documents" history, analytics |
| `document_versions` | INDEX `(document_id, version_number)` | Version history retrieval |
| `subscriptions` | UNIQUE `(user_id)` | One subscription per user |
| `usage_logs` | INDEX `(user_id, created_at)`, INDEX `(template_id, created_at)`, INDEX `(action)` | Quota checks, analytics queries |

## 3.4 Quota enforcement (free plan)

The free quota (5 documents/month) is enforced by counting
`usage_logs` rows where `action = 'generate'`, `user_id = :current_user`, and
`created_at` falls within the current calendar month — compared against the
user's `subscriptions.plan`. This avoids a separate counters table and gives a
free audit trail.
