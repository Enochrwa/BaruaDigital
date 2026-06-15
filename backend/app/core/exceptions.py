"""Custom application exceptions and their FastAPI exception handlers.

All API errors are returned in a consistent envelope::

    {"error": {"code": "...", "message": "...", "details": {...}}}
"""

from typing import Any

from fastapi import FastAPI, Request, status
from fastapi.responses import JSONResponse


class AppError(Exception):
    """Base class for application-level errors with an HTTP status code."""

    status_code: int = status.HTTP_400_BAD_REQUEST
    code: str = "APP_ERROR"

    def __init__(self, message: str, details: dict[str, Any] | None = None) -> None:
        self.message = message
        self.details = details or {}
        super().__init__(message)


class NotFoundError(AppError):
    """Raised when a requested resource does not exist."""

    status_code = status.HTTP_404_NOT_FOUND
    code = "NOT_FOUND"


class ValidationError(AppError):
    """Raised when input fails domain-level validation."""

    status_code = status.HTTP_400_BAD_REQUEST
    code = "VALIDATION_ERROR"


class ConflictError(AppError):
    """Raised when a request conflicts with existing state (e.g., duplicate)."""

    status_code = status.HTTP_409_CONFLICT
    code = "CONFLICT"


class UnauthorizedError(AppError):
    """Raised when authentication is missing or invalid."""

    status_code = status.HTTP_401_UNAUTHORIZED
    code = "UNAUTHORIZED"


class ForbiddenError(AppError):
    """Raised when the authenticated user lacks permission for an action."""

    status_code = status.HTTP_403_FORBIDDEN
    code = "FORBIDDEN"


class QuotaExceededError(ForbiddenError):
    """Raised when a free-plan user exceeds their monthly document quota."""

    code = "QUOTA_EXCEEDED"


def register_exception_handlers(app: FastAPI) -> None:
    """Register handlers that translate ``AppError`` subclasses into JSON."""

    @app.exception_handler(AppError)
    async def _handle_app_error(_: Request, exc: AppError) -> JSONResponse:
        return JSONResponse(
            status_code=exc.status_code,
            content={
                "error": {
                    "code": exc.code,
                    "message": exc.message,
                    "details": exc.details,
                }
            },
        )
