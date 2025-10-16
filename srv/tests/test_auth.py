import pytest


def test_register_success(client, monkeypatch):
    from services import users
    from auth import security

    monkeypatch.setattr(users, "get_user_by_email", lambda email: None)
    monkeypatch.setattr(users, "create_user", lambda email, pw: "u1")
    monkeypatch.setattr(security, "make_tokens", lambda uid, email: ("a1", "r1"))

    resp = client.post("/auth/register", json={"email": "u@example.com", "password": "pw"})
    assert resp.status_code == 200
    data = resp.json()
    assert data["access_token"] == "a1"
    assert data["refresh_token"] == "r1"
    assert data["token_type"] == "bearer"


def test_register_conflict(client, monkeypatch):
    from services import users

    monkeypatch.setattr(users, "get_user_by_email", lambda email: {"id": "u"})

    resp = client.post("/auth/register", json={"email": "u@example.com", "password": "pw"})
    assert resp.status_code == 409


def test_login_success(client, monkeypatch):
    from services import users
    from auth import security

    monkeypatch.setattr(users, "check_credentials", lambda email, pw: "u1")
    monkeypatch.setattr(security, "make_tokens", lambda uid, email: ("a2", "r2"))

    resp = client.post("/auth/login", json={"email": "u@example.com", "password": "pw"})
    assert resp.status_code == 200
    data = resp.json()
    assert data["access_token"] == "a2"
    assert data["refresh_token"] == "r2"


def test_login_invalid(client, monkeypatch):
    from services import users

    monkeypatch.setattr(users, "check_credentials", lambda email, pw: None)
    resp = client.post("/auth/login", json={"email": "u@example.com", "password": "bad"})
    assert resp.status_code == 401


def test_refresh_success(client, monkeypatch):
    # Current implementation expects query parameter `refresh_token`
    from auth import security

    def fake_decode(token):
        assert token == "good"
        return {"type": "refresh", "sub": "u1"}

    monkeypatch.setattr(security, "decode_token", fake_decode)
    monkeypatch.setattr(security, "make_tokens", lambda uid, email: ("a3", "r3"))

    resp = client.post("/auth/refresh", params={"refresh_token": "good"})
    assert resp.status_code == 200
    assert resp.json()["access_token"] == "a3"


def test_refresh_invalid(client, monkeypatch):
    from auth import security

    def fake_bad(_):
        raise Exception("bad token")

    monkeypatch.setattr(security, "decode_token", fake_bad)
    resp = client.post("/auth/refresh", params={"refresh_token": "bad"})
    assert resp.status_code == 401

