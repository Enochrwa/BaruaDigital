"""Application configuration loaded from environment variables."""

from functools import lru_cache
from typing import Literal

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Centralized application settings.

    All values are loaded from environment variables (or a local ``.env``
    file during development). See ``backend/.env.example`` for the full list
    of supported variables and their defaults.
    """

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    # Application
    app_name: str = "BaruaDigital"
    environment: Literal["development", "staging", "production"] = "development"
    debug: bool = True
    api_v1_prefix: str = "/api/v1"

    # Database (async driver — asyncpg)
    database_url: str = "postgresql+asyncpg://baruadigital:baruadigital@db:5432/baruadigital"

    # Synchronous database URL used by Alembic migrations (psycopg)
    alembic_database_url: str = (
        "postgresql+psycopg://baruadigital:baruadigital@db:5432/baruadigital"
    )

    # JWT auth
    jwt_secret_key: str = "change-me-to-a-random-64-character-secret"
    jwt_algorithm: str = "HS256"
    jwt_access_token_expire_minutes: int = 15
    jwt_refresh_token_expire_days: int = 7

    # CORS
    cors_origins: str = "http://localhost:5173"

    # PDF generation
    pdf_engine: Literal["weasyprint", "reportlab"] = "weasyprint"

    # Rate limiting
    rate_limit_default: str = "100/minute"
    rate_limit_auth: str = "5/minute"

    # Free plan quota
    free_plan_monthly_quota: int = Field(default=5, ge=0)

    @property
    def cors_origins_list(self) -> list[str]:
        """Return CORS_ORIGINS as a list of trimmed origin strings."""
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]


@lru_cache
def get_settings() -> Settings:
    """Return a cached ``Settings`` instance.

    Cached so environment parsing happens once per process; tests can call
    ``get_settings.cache_clear()`` if they need to reload with different
    environment variables.
    """
    return Settings()
