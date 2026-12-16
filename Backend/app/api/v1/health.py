"""Health and readiness endpoints.

``/health`` reports basic application liveness.
``/ready`` additionally verifies the configured PostgreSQL database is
reachable, which is the signal used before exposing protected endpoints.
"""

from fastapi import APIRouter, Depends
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.database import get_db
from app.core.exceptions import HitydesError

router = APIRouter(prefix=settings.api_v1_str)


@router.get("/health", tags=["health"])
async def health() -> dict[str, str]:
    """Application liveness check. No infrastructure dependency."""
    return {
        "status": "ok",
        "service": settings.app_name,
        "version": settings.app_version,
        "environment": settings.environment,
    }


@router.get("/ready", tags=["health"])
async def ready(db: AsyncSession = Depends(get_db)) -> dict[str, str]:
    """Readiness check. Verifies PostgreSQL connectivity."""
    try:
        await db.execute(text("SELECT 1"))
    except Exception as exc:
        raise HitydesError(
            status_code=503,
            error_code="database_unavailable",
            message=f"Database connection failed: {exc}",
        ) from exc
    return {
        "status": "ready",
        "service": settings.app_name,
        "database": "connected",
    }