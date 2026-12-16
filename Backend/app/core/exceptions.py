"""Centralized application exceptions and error responses."""

from fastapi import HTTPException
from fastapi.responses import JSONResponse
from pydantic import BaseModel


class ErrorResponse(BaseModel):
    """Standard error envelope returned by all API endpoints."""

    error: str
    message: str
    status_code: int


class HitydesError(HTTPException):
    """Base application error with a stable error code."""

    def __init__(self, status_code: int, error_code: str, message: str):
        super().__init__(status_code=status_code, detail=message)
        self.error_code = error_code


class NotFoundError(HitydesError):
    """Requested record does not exist."""

    def __init__(self, message: str = "Resource not found"):
        super().__init__(
            status_code=404,
            error_code="not_found",
            message=message,
        )


class ConflictError(HitydesError):
    """Request conflicts with current state (e.g. duplicate record)."""

    def __init__(self, message: str = "Resource conflict"):
        super().__init__(
            status_code=409,
            error_code="conflict",
            message=message,
        )


class ValidationError(HitydesError):
    """Application-level validation failure (distinct from HTTP 422)."""

    def __init__(self, message: str = "Validation failed"):
        super().__init__(
            status_code=400,
            error_code="validation_error",
            message=message,
        )


async def hitydes_error_handler(request, exc: HitydesError) -> JSONResponse:
    """Render HitydesError as the standard error envelope."""
    return JSONResponse(
        status_code=exc.status_code,
        content=ErrorResponse(
            error=exc.error_code,
            message=exc.detail,
            status_code=exc.status_code,
        ).model_dump(),
    )


async def http_exception_handler(request, exc: Exception) -> JSONResponse:
    """Render exceptions as the standard error envelope.

    Handles both FastAPI ``HTTPException`` and unexpected application errors.
    """
    if isinstance(exc, HTTPException):
        status_code = exc.status_code
        message = str(exc.detail)
        error_code = "http_error"
    else:
        status_code = 500
        message = "Internal server error"
        error_code = "internal_error"

    return JSONResponse(
        status_code=status_code,
        content=ErrorResponse(
            error=error_code,
            message=message,
            status_code=status_code,
        ).model_dump(),
    )