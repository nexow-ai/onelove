from fastapi.testclient import TestClient

from app.main import app


def test_health():
    response = TestClient(app).get("/health")
    assert (response.status_code, response.json()) == (200, {"status": "ok"})
