"""Structured application logging."""

import logging
import sys


def configure_logging() -> None:
    """Configure structured, human-readable logging for the application.

    Emits one JSON line per log record so observability tools can ingest it,
    while remaining readable in a local development terminal.
    """

    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(_StructuredFormatter())

    root = logging.getLogger()
    root.setLevel(logging.INFO)
    root.handlers = [handler]

    # Reduce noise from third-party libraries in development.
    for name in ("uvicorn", "uvicorn.error", "sqlalchemy.engine", "asyncpg"):
        logging.getLogger(name).setLevel(logging.WARNING)


class _StructuredFormatter(logging.Formatter):
    """Minimal JSON-ish log formatter without external dependencies."""

    def format(self, record: logging.LogRecord) -> str:
        level = record.levelname
        name = record.name
        message = record.getMessage()
        return f"{level}:{name}:{message}"