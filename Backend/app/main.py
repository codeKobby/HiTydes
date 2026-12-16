"""FastAPI application entry point.

Wires together configuration, logging, error handling, routes, and database
infrastructure. Keeps route handlers thin; business logic lives in services.
"""

from fastapi import FastAPI

from app.api.v1 import health
from app.core.database import engine
from app.core.exceptions import (
    HitydesError,
    http_exception_handler,
    hitydes_error_handler,
)
from app.core.logging import configure_logging

configure_logging()

app = FastAPI(
    title="Hitydes",
    description="Personal systems management platform",
    version="0.1.0",
)

# Standardized error responses.
app.add_exception_handler(HitydesError, hitydes_error_handler)
app.add_exception_handler(Exception, http_exception_handler)

# Routes.
app.include_router(health.router)


@app.on_event("shutdown")
async def shutdown() -> None:
    """Dispose of the database engine on application shutdown."""
    await engine.dispose()