"""End-to-end tests for the public API + admin endpoints."""
from __future__ import annotations

import base64

import pytest
from httpx import AsyncClient

from luban_api.models.enums import Tier
from luban_api.services.code_gen import generate_code


def _basic(user: str, pwd: str) -> dict[str, str]:
    token = base64.b64encode(f"{user}:{pwd}".encode()).decode()
    return {"Authorization": f"Basic {token}"}


# ─────────────────────────── /api/plans ───────────────────────────
async def test_plans_endpoint(client: AsyncClient):
    r = await client.get("/api/plans")
    assert r.status_code == 200
    data = r.json()
    assert "plans" in data
    tiers = {p["id"] for p in data["plans"]}
    assert {"FREE", "MONTHLY", "YEARLY", "LIFETIME"} <= tiers
    assert data["free_tier_quota"] == 10


# ─────────────────────────── /api/activate ───────────────────────────
async def test_activate_happy_path(client: AsyncClient):
    # Generate a code via admin, then activate it.
    c = generate_code(Tier.MONTHLY)
    code_obj = {"code": c.code, "tier": "MONTHLY"}
    r = await client.post(
        "/api/admin/codes/generate",
        json={"tier": "MONTHLY", "count": 1},  # this generates 1 fresh
        auth=(c["code"], "") if False else ("admin", "testpass"),
    )
    assert r.status_code == 200, r.text
    plain_codes = r.json()["codes"]
    code = plain_codes[0]

    r = await client.post(
        "/api/activate", json={"code": code, "device_id": "dev-1"}
    )
    assert r.status_code == 200, r.text
    data = r.json()
    assert data["tier"] == "MONTHLY"
    assert data["expires_at"] is not None
    assert len(data["signature"]) == 64


async def test_activate_invalid_code(client: AsyncClient):
    r = await client.post(
        "/api/activate",
        json={"code": "LL-LIF-AAAAAAAA", "device_id": "dev-1"},
    )
    assert r.status_code == 400


async def test_activate_consumed_code_rejected(client: AsyncClient):
    # Generate + activate twice with same code
    r = await client.post(
        "/api/admin/codes/generate",
        json={"tier": "YEARLY", "count": 1},
        auth=("admin", "testpass"),
    )
    code = r.json()["codes"][0]

    r1 = await client.post(
        "/api/activate", json={"code": code, "device_id": "dev-A"}
    )
    assert r1.status_code == 200

    r2 = await client.post(
        "/api/activate", json={"code": code, "device_id": "dev-B"}
    )
    # 401 because BIND_CODE_TO_DEVICE=True in test config
    assert r2.status_code == 401


# ─────────────────────────── /api/heartbeat ───────────────────────────
async def test_heartbeat_round_trip(client: AsyncClient):
    r = await client.post(
        "/api/admin/codes/generate",
        json={"tier": "LIFETIME", "count": 1},
        auth=("admin", "testpass"),
    )
    code = r.json()["codes"][0]
    a = await client.post(
        "/api/activate", json={"code": code, "device_id": "dev-X"}
    )
    activation = a.json()

    h = await client.post(
        "/api/heartbeat",
        json={
            "device_id": "dev-X",
            "tier": activation["tier"],
            "expires_at": activation["expires_at"],
            "signature": activation["signature"],
        },
    )
    assert h.status_code == 200
    assert h.json()["valid"] is True


async def test_heartbeat_bad_signature(client: AsyncClient):
    r = await client.post(
        "/api/admin/codes/generate",
        json={"tier": "LIFETIME", "count": 1},
        auth=("admin", "testpass"),
    )
    code = r.json()["codes"][0]
    a = await client.post(
        "/api/activate", json={"code": code, "device_id": "dev-Y"}
    )
    activation = a.json()

    h = await client.post(
        "/api/heartbeat",
        json={
            "device_id": "dev-Y",
            "tier": activation["tier"],
            "expires_at": activation["expires_at"],
            "signature": "0" * 64,
        },
    )
    assert h.status_code == 200
    assert h.json()["valid"] is False


# ─────────────────────────── /admin/* ───────────────────────────
async def test_admin_requires_auth(client: AsyncClient):
    r = await client.get("/admin/")
    assert r.status_code == 401


async def test_admin_home_ok_with_auth(client: AsyncClient):
    r = await client.get("/admin/", auth=("admin", "testpass"))
    assert r.status_code == 200
    assert "鲁班锁" in r.text


async def test_admin_generate_codes_flow(client: AsyncClient):
    r = await client.post(
        "/api/admin/codes/generate",
        json={"tier": "LIFETIME", "count": 3, "batch": "test"},
        auth=("admin", "testpass"),
    )
    assert r.status_code == 200
    data = r.json()
    assert data["count"] == 3
    assert len(data["codes"]) == 3
    for code in data["codes"]:
        assert code.startswith("LL-LIF-")


async def test_admin_revoke(client: AsyncClient):
    # Generate
    r = await client.post(
        "/api/admin/codes/generate",
        json={"tier": "MONTHLY", "count": 1},
        auth=("admin", "testpass"),
    )
    code = r.json()["codes"][0]

    # Revoke via api
    from luban_api.security import hash_code
    code_hash = hash_code(code)
    r = await client.post(
        f"/api/admin/codes/{code_hash}/revoke",
        auth=("admin", "testpass"),
    )
    assert r.status_code == 200

    # Activate should fail
    a = await client.post(
        "/api/activate", json={"code": code, "device_id": "dev-1"}
    )
    assert a.status_code == 401


async def test_admin_list_codes(client: AsyncClient):
    await client.post(
        "/api/admin/codes/generate",
        json={"tier": "LIFETIME", "count": 2},
        auth=("admin", "testpass"),
    )
    r = await client.get(
        "/api/admin/codes?tier=LIFETIME", auth=("admin", "testpass")
    )
    assert r.status_code == 200
    data = r.json()
    assert data["count"] >= 2
    assert all(c["tier"] == "LIFETIME" for c in data["codes"])
