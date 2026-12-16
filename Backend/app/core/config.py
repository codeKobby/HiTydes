"""Application configuration loaded from environment variables."""

from pydantic import Field
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Runtime configuration.

    Values are read from environment variables and an optional ``.env`` file.
    Never commit real credentials to source control; see ``.env.example``.
    """

    app_name: str = Field(default="hitydes", description="Application name")
    app_version: str = Field(default="0.1.0", description="Application version")
    environment: str = Field(
        default="development",
        description="Deployment environment: development, staging, or production",
    )

    # PostgreSQL (async, used by the FastAPI application)
    database_url: str = Field(
        default="postgresql+asyncpg://postgres:postgres@localhost:5432/hitydes",
        description="Async SQLAlchemy database URL (asyncpg driver)",
    )
    # PostgreSQL (sync, used by Alembic migrations)
    database_url_sync: str = Field(
        default="postgresql+psycopg2://postgres:postgres@localhost:5432/hitydes",
        description="Synchronous SQLAlchemy database URL (psycopg2 driver)",
    )

    api_v1_str: str = Field(default="/api/v1", description="API v1 route prefix")

    model_config = {
        "env_file": ".env",
        "env_file_encoding": "utf-8",
        "case_sensitive": False,
        "extra": "ignore",
    }


settings = Settings()