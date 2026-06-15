# 12. Scaling Strategy

BaruaDigital is designed to start at **$0/month** and scale incrementally, only
paying for what's necessary as usage grows.

## 12.1 Stage 0 — Free tier (0–1,000 MAU)

- Vercel free (frontend), Render/Railway free (backend), Neon/Supabase free
  (database).
- Single backend instance; cold starts acceptable.
- PDFs generated on demand, not cached.

## 12.2 Stage 1 — Light paid tier (1,000–10,000 MAU)

Trigger: free-tier cold starts or database connection limits start affecting
user experience.

- Upgrade backend hosting to a low-cost "always on" tier (Render
  Starter/Railway Hobby) — typically a few dollars/month — to eliminate cold
  starts.
- Add a connection pool (PgBouncer, often included with Neon/Supabase) to
  handle more concurrent requests within the same free/low-cost database tier.
- Introduce response caching for read-heavy, rarely-changing endpoints
  (`/templates`, `/categories`, `/languages`) using in-memory caching
  (e.g., `fastapi-cache` with an in-process backend) — no Redis required yet.

## 12.3 Stage 2 — Growth (10,000–100,000 MAU)

- Move to a managed Postgres tier with higher storage/connection limits
  (Neon Pro / Supabase Pro, or equivalent).
- Add Redis (free tier from a provider like Upstash) for: rate limiting state,
  caching template catalogue, session/refresh-token blacklist.
- Horizontal scaling of the backend (multiple Uvicorn workers / multiple
  instances behind the platform's load balancer — most PaaS support this
  natively).
- Move PDF generation to a background worker/queue (e.g., a lightweight task
  queue) if generation volume causes request latency spikes — keeps the API
  responsive.
- CDN-cache static template metadata at the edge (Vercel Edge Config or
  similar) for global low-latency reads.

## 12.4 Stage 3 — Regional expansion (Africa-wide)

- Add languages/categories as data, not code (already supported by the schema).
- Consider read replicas in additional regions if database latency becomes a
  bottleneck for users far from the primary region.
- Multi-currency considerations only become relevant once payments
  (Post-MVP §11.1) are introduced — the document-generation core remains
  currency-agnostic.

## 12.5 What never needs to change

Because the template engine, dynamic form builder, multi-language schema, and
PDF layout system are all **data-driven**, the following scale without code
changes:

- Adding new document templates and categories.
- Adding new languages/translations.
- Adding new keyword rules for smart matching.

## 12.6 Cost discipline principles

- Every new dependency is evaluated against: "does this have a free tier
  sufficient for the current stage, and a clear, predictable upgrade path?"
- Avoid vendor lock-in: the backend is a standard FastAPI/Docker app deployable
  to any container host; the database is standard PostgreSQL; the frontend is a
  static SPA deployable to any static host/CDN. Switching providers between
  stages is a configuration change, not a rewrite.
