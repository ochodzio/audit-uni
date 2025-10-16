from datetime import datetime, timezone


def _dt():
    return datetime(2025, 1, 2, 3, 4, 5, tzinfo=timezone.utc)


def test_list_audits(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(
        svc,
        "list_audits_svc",
        lambda user_id, search, date_from, date_to, limit, offset: [
            {
                "id": "a1",
                "title": "T",
                "location": "L",
                "started_at": _dt(),
                "finished_at": _dt(),
                "items_count": 2,
            }
        ],
    )

    r = client.get("/audits")
    assert r.status_code == 200
    body = r.json()
    assert body[0]["id"] == "a1"


def test_get_audit_found(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(
        svc,
        "get_audit_svc",
        lambda audit_id, user_id: {
            "id": audit_id,
            "title": "T",
            "location": None,
            "started_at": _dt(),
            "finished_at": _dt(),
            "notes": None,
        },
    )

    r = client.get("/audits/a1")
    assert r.status_code == 200
    assert r.json()["id"] == "a1"


def test_get_audit_not_found(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(svc, "get_audit_svc", lambda audit_id, user_id: None)
    r = client.get("/audits/missing")
    assert r.status_code == 404


def test_create_audit(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(svc, "create_audit_svc", lambda audit, user_id: "new-a")
    payload = {
        "title": "T",
        "location": None,
        "started_at": _dt().isoformat(),
        "finished_at": _dt().isoformat(),
        "notes": None,
    }
    r = client.post("/audits", json=payload)
    assert r.status_code == 200
    assert r.json() == "new-a"


def test_update_audit_ok(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(
        svc,
        "update_audit_svc",
        lambda audit_id, audit, user_id: {
            "id": audit_id,
            "title": "T2",
            "location": None,
            "started_at": _dt(),
            "finished_at": _dt(),
            "notes": "n",
        },
    )
    r = client.patch("/audits/a1", json={"title": "T2", "notes": "n"})
    assert r.status_code == 200
    assert r.json()["title"] == "T2"


def test_update_audit_404(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(svc, "update_audit_svc", lambda *a, **k: None)
    r = client.patch("/audits/a1", json={"title": "T2"})
    assert r.status_code == 404


def test_list_items(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(
        svc,
        "list_audit_items_svc",
        lambda audit_id, user_id: [
            {
                "id": "i1",
                "audit_id": audit_id,
                "page": 1,
                "room_name": "R",
                "question": "Q",
                "answer": "A",
            }
        ],
    )
    r = client.get("/audits/a1/items")
    assert r.status_code == 200
    assert r.json()[0]["id"] == "i1"


def test_get_item_ok(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(
        svc,
        "get_audit_item_svc",
        lambda audit_id, item_id, user_id: {
            "id": item_id,
            "audit_id": audit_id,
            "page": 2,
            "room_name": None,
            "question": "Q",
            "answer": None,
        },
    )
    r = client.get("/audits/a1/items/i1")
    assert r.status_code == 200
    assert r.json()["id"] == "i1"


def test_get_item_404(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(svc, "get_audit_item_svc", lambda *a, **k: None)
    r = client.get("/audits/a1/items/miss")
    assert r.status_code == 404


def test_create_item(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(svc, "create_audit_item_svc", lambda audit_id, item, user_id: "new-i")
    r = client.post(
        "/audits/a1/items",
        json={"page": 1, "room_name": "R", "question": "Q", "answer": "A"},
    )
    assert r.status_code == 200
    assert r.json() == "new-i"


def test_update_item_ok(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(
        svc,
        "update_audit_item_svc",
        lambda audit_id, item_id, item, user_id: {
            "id": item_id,
            "audit_id": audit_id,
            "page": 1,
            "room_name": "R",
            "question": "Q",
            "answer": "A2",
        },
    )
    r = client.patch("/audits/a1/items/i1", json={"answer": "A2"})
    assert r.status_code == 200
    assert r.json()["answer"] == "A2"


def test_update_item_404(client, monkeypatch):
    from services import audits as svc

    monkeypatch.setattr(svc, "update_audit_item_svc", lambda *a, **k: None)
    r = client.patch("/audits/a1/items/i1", json={"answer": "A2"})
    assert r.status_code == 404


def test_requires_auth_401(client_no_auth_override):
    # No Authorization header and no dependency override
    r = client_no_auth_override.get("/audits")
    assert r.status_code == 401

