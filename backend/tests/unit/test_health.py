"""Tests for the health check endpoint."""

from httpx import AsyncClient


async def test_health_check(client: AsyncClient) -> None:
    """The /api/v1/health endpoint returns a 200 status with app metadata."""
    response = await client.get("/api/v1/health")

    assert response.status_code == 200
    body = response.json()
    assert body["status"] == "ok"
    assert body["app_name"] == "BaruaDigital"


async def test_root(client: AsyncClient) -> None:
    """The root endpoint returns a welcome message and links to docs."""
    response = await client.get("/")

    assert response.status_code == 200
    body = response.json()
    assert "BaruaDigital" in body["message"]
    assert body["docs"] == "/docs"
