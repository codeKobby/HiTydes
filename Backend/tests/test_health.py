"""Tests for health and readiness endpoints."""

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_returns_ok() -> None:
    """``/health`` reports liveness without infrastructure dependencies."""
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "ok"
    assert body["service"] == "hitydes"
    assert body["version"] == "0.1.0"
    assert body["environment"] == "development"


def test_ready_returns_error_without_database() -> None:
    """``/ready`` fails gracefully when PostgreSQL is unreachable.

    In a real dev environment a database would be running and this would
    return 200. Without one, the error handler should produce a standard
    error envelope rather than an unhandled exception.
    """
    response = client.get("/api/v1/ready")
    assert response.status_code != 200
    body = response.json()
    assert "error" in body
    assert "message" in body
    assert "status_code" in body