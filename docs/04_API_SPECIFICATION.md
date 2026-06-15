# 4. API Specification (v1)

Base URL: `/api/v1`. All request/response bodies are JSON. Authenticated endpoints
require `Authorization: Bearer <access_token>`. This is a contract reference;
the executable source of truth is the FastAPI app (OpenAPI docs at `/docs`).

## 4.1 Conventions

- Timestamps: ISO 8601 UTC (`2026-06-14T12:00:00Z`).
- IDs: UUID v4 strings.
- Pagination: `?page=1&page_size=20` query params, response includes
  `{ "items": [...], "page": 1, "page_size": 20, "total": 123 }`.
- Errors: consistent envelope
  ```json
  { "error": { "code": "VALIDATION_ERROR", "message": "...", "details": {...} } }
  ```
- Rate limiting: returns `429 Too Many Requests` with `Retry-After` header.

## 4.2 Authentication

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/auth/register` | none | Create a new user account |
| POST | `/auth/login` | none | Exchange email/password for access + refresh tokens |
| POST | `/auth/refresh` | refresh token | Exchange a valid refresh token for a new access token |
| POST | `/auth/logout` | access token | Revoke the current refresh token |
| GET | `/auth/me` | access token | Return the current user's profile |

**POST `/auth/register`**
```json
// request
{ "email": "user@example.com", "password": "string", "full_name": "Jane Doe" }
// response 201
{ "id": "uuid", "email": "user@example.com", "full_name": "Jane Doe", "role": "user" }
```

**POST `/auth/login`**
```json
// request
{ "email": "user@example.com", "password": "string" }
// response 200
{ "access_token": "jwt", "refresh_token": "jwt", "token_type": "bearer" }
```

## 4.3 Languages and categories

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/languages` | none | List supported languages |
| GET | `/categories` | none | List document categories (with template counts) |

## 4.4 Templates

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/templates` | none | List active templates (filter by `category`, `language`, `is_premium`) |
| GET | `/templates/{slug}` | none | Get a single template (fields + translated body for `?lang=`) |
| POST | `/templates/match` | optional | Smart template matching from free-text input |
| POST | `/templates` | admin | Create a template |
| PUT | `/templates/{id}` | admin | Update a template (metadata + fields) |
| PUT | `/templates/{id}/translations/{lang}` | admin | Create/update a translation |
| PATCH | `/templates/{id}/status` | admin | Enable/disable a template |
| DELETE | `/templates/{id}` | admin | Soft-delete (sets `is_active = false`) |

**GET `/templates/{slug}?lang=en`**
```json
{
  "id": "uuid",
  "slug": "job_application",
  "name": "Job Application Letter",
  "category": "Employment",
  "is_premium": false,
  "fields": [
    { "name": "full_name", "label": "Full Name", "type": "text", "required": true },
    { "name": "position", "label": "Position", "type": "text", "required": true },
    { "name": "reason", "label": "Why are you a good fit?", "type": "textarea", "required": false }
  ],
  "body": "Dear {{recipient}},\n\nI am writing to apply for the position of {{position}}..."
}
```

**POST `/templates/match`**
```json
// request
{ "text": "I need to complain about my landlord", "language": "en" }
// response
{
  "suggestions": [
    { "slug": "landlord_complaint", "name": "Landlord Complaint Letter", "score": 0.92 },
    { "slug": "legal_notice", "name": "Legal Notice", "score": 0.41 }
  ]
}
```

## 4.5 Documents

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/documents` | user | Generate a new document from a template + field values |
| GET | `/documents` | user | List the current user's documents (paginated) |
| GET | `/documents/{id}` | user | Get a single document |
| PUT | `/documents/{id}` | user | Edit a document (creates a new `document_versions` row) |
| POST | `/documents/{id}/duplicate` | user | Duplicate a document |
| DELETE | `/documents/{id}` | user | Delete a document |
| GET | `/documents/{id}/versions` | user | List version history |
| GET | `/documents/{id}/pdf` | user | Render and download the document as PDF |

**POST `/documents`**
```json
// request
{
  "template_id": "uuid",
  "language": "en",
  "title": "Application to Bank of Kigali",
  "field_values": { "full_name": "Jane Doe", "position": "Software Engineer", "reason": "..." }
}
// response 201
{ "id": "uuid", "title": "...", "status": "final", "rendered_body": "Dear ...", "created_at": "..." }
```

Returns `403 QUOTA_EXCEEDED` if a free-plan user has reached 5 generations in the
current calendar month.

## 4.6 Voice input

Voice input is implemented entirely client-side via the Web Speech API
(`SpeechRecognition`). No backend endpoint is required; this is documented here
for completeness because it is part of the form-filling flow described in the PRD.

## 4.7 Admin / analytics

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/admin/analytics/overview` | admin | Totals: users, documents generated, active templates |
| GET | `/admin/analytics/popular-templates` | admin | Most-used templates (from `usage_logs`) |
| GET | `/admin/analytics/usage` | admin | Time-series usage (daily/weekly/monthly) |
| GET | `/admin/users` | admin | List users (paginated, searchable) |
| PATCH | `/admin/users/{id}` | admin | Update role/active status |

## 4.8 Subscriptions

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/subscriptions/me` | user | Current plan, status, quota usage this month |
| PATCH | `/subscriptions/me` | admin | Change a user's plan (manual upgrade, no payment gateway in v1) |

## 4.9 HTTP status codes used

| Code | Meaning |
|---|---|
| 200 | OK |
| 201 | Created |
| 204 | No Content (delete) |
| 400 | Validation error |
| 401 | Missing/invalid/expired token |
| 403 | Forbidden (role or quota) |
| 404 | Not found |
| 409 | Conflict (e.g., duplicate email) |
| 422 | Unprocessable entity (Pydantic validation) |
| 429 | Rate limited |
| 500 | Internal server error |
