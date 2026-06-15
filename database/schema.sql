-- ============================================================================
-- BaruaDigital — PostgreSQL schema reference
--
-- This file is a human-readable reference for the database schema.
-- The source of truth at runtime is the set of Alembic migrations in
-- backend/alembic/versions/, generated from backend/app/models/.
--
-- Compatible with PostgreSQL 14+ (Neon / Supabase free tiers).
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";  -- for gen_random_uuid()

-- ============================================================================
-- languages
-- ============================================================================
CREATE TABLE IF NOT EXISTS languages (
    code         VARCHAR(5)   PRIMARY KEY,            -- 'en', 'fr', 'rw'
    name         VARCHAR(50)  NOT NULL,
    native_name  VARCHAR(50)  NOT NULL,
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- ============================================================================
-- categories
-- ============================================================================
CREATE TABLE IF NOT EXISTS categories (
    id           UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    slug         VARCHAR(80)  NOT NULL UNIQUE,
    name         VARCHAR(120) NOT NULL,
    description  TEXT,
    sort_order   INTEGER      NOT NULL DEFAULT 0,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- ============================================================================
-- users
-- ============================================================================
CREATE TABLE IF NOT EXISTS users (
    id              UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    full_name       VARCHAR(150) NOT NULL,
    phone           VARCHAR(30),
    role            VARCHAR(20)  NOT NULL DEFAULT 'user'
                        CHECK (role IN ('user', 'admin')),
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    email_verified  BOOLEAN      NOT NULL DEFAULT FALSE,
    preferred_language VARCHAR(5) NOT NULL DEFAULT 'en'
                        REFERENCES languages(code) ON UPDATE CASCADE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_users_email ON users (email);

-- ============================================================================
-- templates
-- ============================================================================
CREATE TABLE IF NOT EXISTS templates (
    id           UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    slug         VARCHAR(100) NOT NULL UNIQUE,
    category_id  UUID         NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    name         VARCHAR(150) NOT NULL,
    description  TEXT,
    keywords     TEXT[]       NOT NULL DEFAULT '{}',  -- for smart template matching
    is_premium   BOOLEAN      NOT NULL DEFAULT FALSE,
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE,
    version      INTEGER      NOT NULL DEFAULT 1,
    created_by   UUID         REFERENCES users(id) ON DELETE SET NULL,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_templates_category ON templates (category_id);
CREATE INDEX IF NOT EXISTS idx_templates_active   ON templates (is_active);
CREATE INDEX IF NOT EXISTS idx_templates_keywords ON templates USING GIN (keywords);

-- ============================================================================
-- template_fields
-- ============================================================================
CREATE TABLE IF NOT EXISTS template_fields (
    id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    template_id   UUID         NOT NULL REFERENCES templates(id) ON DELETE CASCADE,
    name          VARCHAR(100) NOT NULL,   -- placeholder key used in {{name}}
    label         VARCHAR(150) NOT NULL,
    field_type    VARCHAR(20)  NOT NULL
                      CHECK (field_type IN
                        ('text','textarea','date','number','select','checkbox','email','phone')),
    is_required   BOOLEAN      NOT NULL DEFAULT TRUE,
    sort_order    INTEGER      NOT NULL DEFAULT 0,
    options       JSONB,                   -- choices for select/checkbox
    validation    JSONB,                   -- min/max length, regex, etc.
    placeholder   VARCHAR(255),
    default_value TEXT,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),

    UNIQUE (template_id, name)
);

CREATE INDEX IF NOT EXISTS idx_template_fields_template
    ON template_fields (template_id, sort_order);

-- ============================================================================
-- template_translations
-- ============================================================================
CREATE TABLE IF NOT EXISTS template_translations (
    id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    template_id   UUID         NOT NULL REFERENCES templates(id) ON DELETE CASCADE,
    language_code VARCHAR(5)   NOT NULL REFERENCES languages(code) ON UPDATE CASCADE,
    name          VARCHAR(150) NOT NULL,
    body          TEXT         NOT NULL,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),

    UNIQUE (template_id, language_code)
);

CREATE INDEX IF NOT EXISTS idx_template_translations_lookup
    ON template_translations (template_id, language_code);

-- ============================================================================
-- generated_documents
-- ============================================================================
CREATE TABLE IF NOT EXISTS generated_documents (
    id            UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id       UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    template_id   UUID         NOT NULL REFERENCES templates(id) ON DELETE RESTRICT,
    language_code VARCHAR(5)   NOT NULL REFERENCES languages(code) ON UPDATE CASCADE,
    title         VARCHAR(200) NOT NULL,
    field_values  JSONB        NOT NULL,
    rendered_body TEXT         NOT NULL,
    status        VARCHAR(20)  NOT NULL DEFAULT 'final'
                      CHECK (status IN ('draft','final')),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_generated_documents_user
    ON generated_documents (user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_generated_documents_template
    ON generated_documents (template_id);

-- ============================================================================
-- document_versions
-- ============================================================================
CREATE TABLE IF NOT EXISTS document_versions (
    id              UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    document_id     UUID         NOT NULL REFERENCES generated_documents(id) ON DELETE CASCADE,
    version_number  INTEGER      NOT NULL,
    field_values    JSONB        NOT NULL,
    rendered_body   TEXT         NOT NULL,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT now(),

    UNIQUE (document_id, version_number)
);

CREATE INDEX IF NOT EXISTS idx_document_versions_document
    ON document_versions (document_id, version_number);

-- ============================================================================
-- subscriptions
-- ============================================================================
CREATE TABLE IF NOT EXISTS subscriptions (
    id                  UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id             UUID         NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    plan                VARCHAR(20)  NOT NULL DEFAULT 'free'
                            CHECK (plan IN ('free','premium')),
    status              VARCHAR(20)  NOT NULL DEFAULT 'active'
                            CHECK (status IN ('active','cancelled','expired')),
    started_at          TIMESTAMPTZ  NOT NULL DEFAULT now(),
    current_period_end  TIMESTAMPTZ,
    created_at          TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_subscriptions_user ON subscriptions (user_id);

-- ============================================================================
-- usage_logs
-- ============================================================================
CREATE TABLE IF NOT EXISTS usage_logs (
    id           UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    template_id  UUID         REFERENCES templates(id) ON DELETE SET NULL,
    action       VARCHAR(20)  NOT NULL
                     CHECK (action IN ('generate','download','duplicate','edit','delete')),
    metadata     JSONB        NOT NULL DEFAULT '{}',
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_usage_logs_user    ON usage_logs (user_id, created_at);
CREATE INDEX IF NOT EXISTS idx_usage_logs_template ON usage_logs (template_id, created_at);
CREATE INDEX IF NOT EXISTS idx_usage_logs_action   ON usage_logs (action);

-- ============================================================================
-- Seed reference data
-- ============================================================================
INSERT INTO languages (code, name, native_name) VALUES
    ('en', 'English', 'English'),
    ('fr', 'French', 'Français'),
    ('rw', 'Kinyarwanda', 'Ikinyarwanda')
ON CONFLICT (code) DO NOTHING;
