"""Standalone test runner using Python's unittest (no pytest required)."""

import json
import sys
import unittest
from pathlib import Path

# Ensure the Backend directory (parent of tests/) is on sys.path so `app`
# and `app.core` packages are importable.
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


class TestHealth(unittest.TestCase):
    def test_health_returns_ok(self):
        response = client.get("/api/v1/health")
        self.assertEqual(response.status_code, 200)
        body = response.json()
        self.assertEqual(body["status"], "ok")
        self.assertEqual(body["service"], "hitydes")
        self.assertEqual(body["version"], "0.1.0")
        self.assertEqual(body["environment"], "development")

    def test_ready_returns_error_without_database(self):
        response = client.get("/api/v1/ready")
        self.assertNotEqual(response.status_code, 200)
        body = response.json()
        self.assertIn("error", body)
        self.assertIn("message", body)
        self.assertIn("status_code", body)


if __name__ == "__main__":
    # Suppress httpx/uvicorn logging noise during tests.
    import logging

    logging.disable(logging.CRITICAL)

    runner = unittest.TextTestRunner(verbosity=2)
    result = runner.run(unittest.TestLoader().loadTestsFromTestCase(TestHealth))
    sys.exit(0 if result.wasSuccessful() else 1)