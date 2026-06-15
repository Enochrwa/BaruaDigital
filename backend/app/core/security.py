"""Password hashing and JWT token helpers.

This module contains only generic cryptographic primitives. Higher-level
authentication flows (issuing/refreshing token pairs, FastAPI dependencies for
the current user, etc.) live in ``app/auth/``.
"""

from datetime import UTC, datetime, timedelta
from typing import Any

from jose import jwt
from passlib.context import CryptContext

from app.core.config import get_settings

settings = get_settings()

_pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def hash_password(password: str) -> str:
    """Hash a plaintext password for storage."""
    return _pwd_context.hash(password)


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Check a plaintext password against a stored hash."""
    return _pwd_context.verify(plain_password, hashed_password)


def create_access_token(subject: str, role: str) -> str:
    """Create a short-lived JWT access token for the given user."""
    expire = datetime.now(UTC) + timedelta(minutes=settings.jwt_access_token_expire_minutes)
    return _encode_token(subject=subject, role=role, expire=expire, token_type="access")


def create_refresh_token(subject: str, role: str) -> str:
    """Create a longer-lived JWT refresh token for the given user."""
    expire = datetime.now(UTC) + timedelta(days=settings.jwt_refresh_token_expire_days)
    return _encode_token(subject=subject, role=role, expire=expire, token_type="refresh")


def decode_token(token: str) -> dict[str, Any]:
    """Decode and verify a JWT, returning its claims.

    Raises:
        jose.JWTError: if the token is invalid, expired, or has a bad signature.
    """
    return dict(jwt.decode(token, settings.jwt_secret_key, algorithms=[settings.jwt_algorithm]))


def _encode_token(*, subject: str, role: str, expire: datetime, token_type: str) -> str:
    payload: dict[str, Any] = {
        "sub": subject,
        "role": role,
        "type": token_type,
        "iat": datetime.now(UTC),
        "exp": expire,
    }
    return str(jwt.encode(payload, settings.jwt_secret_key, algorithm=settings.jwt_algorithm))
