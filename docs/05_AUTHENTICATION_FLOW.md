# 5. Authentication Flow

## 5.1 Overview

BaruaDigital uses **stateless JWT access tokens** with **rotating refresh tokens**
persisted server-side, giving a balance of statelessness (fast auth checks) and
revocability (logout actually works).

- **Access token**: short-lived (15 minutes), signed JWT (`HS256`), contains
  `sub` (user id), `role`, `exp`, `iat`, `jti`.
- **Refresh token**: longer-lived (7–30 days), signed JWT, stored hashed in a
  `refresh_tokens` table (or as a column on `users` for v1 simplicity) so it can
  be revoked on logout or password change.
- **Password hashing**: `bcrypt` via `passlib` (or `argon2` if available on the
  target platform).

## 5.2 Registration

```mermaid
sequenceDiagram
    participant C as Client
    participant A as API (/auth/register)
    participant D as Database

    C->>A: POST /auth/register {email, password, full_name}
    A->>A: Validate input (Pydantic), hash password
    A->>D: INSERT INTO users (...)
    A->>D: INSERT INTO subscriptions (user_id, plan='free')
    A-->>C: 201 {id, email, full_name, role}
```

## 5.3 Login

```mermaid
sequenceDiagram
    participant C as Client
    participant A as API (/auth/login)
    participant D as Database

    C->>A: POST /auth/login {email, password}
    A->>D: SELECT user WHERE email = ?
    A->>A: verify_password(password, user.password_hash)
    A->>A: issue access_token (15m) + refresh_token (7d)
    A->>D: store hashed refresh_token
    A-->>C: 200 {access_token, refresh_token, token_type: "bearer"}
```

## 5.4 Authenticated requests

```mermaid
sequenceDiagram
    participant C as Client
    participant A as API
    C->>A: GET /documents (Authorization: Bearer <access_token>)
    A->>A: verify JWT signature + exp
    A->>A: load user (sub claim) via dependency
    A-->>C: 200 {...}
```

If the access token is expired (`401`), the client calls `/auth/refresh`.

## 5.5 Refresh flow (rotation)

```mermaid
sequenceDiagram
    participant C as Client
    participant A as API (/auth/refresh)
    participant D as Database

    C->>A: POST /auth/refresh {refresh_token}
    A->>D: lookup stored hash of refresh_token, check not revoked/expired
    A->>A: issue new access_token + new refresh_token
    A->>D: replace stored refresh_token hash (rotation)
    A-->>C: 200 {access_token, refresh_token}
```

Rotation means each refresh token can be used once; reuse of an old token
(detected because the stored hash no longer matches) revokes the whole session —
a defense against stolen refresh tokens.

## 5.6 Logout

`POST /auth/logout` (with access token) deletes/invalidates the user's stored
refresh token hash. The access token itself remains valid until it naturally
expires (15 minutes), which is an acceptable trade-off for statelessness; if
immediate revocation is required post-MVP, a short-lived denylist (e.g., Redis or
a `revoked_jti` table) can be added.

## 5.7 Role-based access control

- `role` is either `user` or `admin`, stored on `users` and embedded in the JWT.
- FastAPI dependencies: `get_current_user` (any authenticated user) and
  `require_admin` (raises `403` unless `role == "admin"`).
- Admin-only routes live under `/api/v1/admin/*` and template-mutation endpoints.

## 5.8 Security hardening checklist

- Passwords hashed with `bcrypt` (cost factor 12) — never logged, never returned
  in API responses.
- JWT secret loaded from environment (`JWT_SECRET_KEY`), never committed.
- Refresh tokens stored as a hash (e.g., SHA-256), not plaintext.
- Rate limiting on `/auth/login` and `/auth/register` (e.g., 5 requests/minute/IP)
  via `slowapi` to mitigate brute-force and credential stuffing.
- CORS allow-list restricted to the deployed frontend origin(s).
- All inputs validated via Pydantic schemas; SQLAlchemy ORM avoids raw SQL,
  mitigating SQL injection.
- Generic error messages on login failure (`"invalid credentials"`), not
  "email not found" vs "wrong password", to avoid user enumeration.
