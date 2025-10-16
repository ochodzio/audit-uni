from datetime import datetime, timezone


def test_upload_attachment(client, monkeypatch):
    from services import attachments as svc

    monkeypatch.setattr(
        svc,
        "save_attachment_for_item",
        lambda item_id, file, user_id: {
            "id": "att1",
            "mime_type": "image/png",
            "size_bytes": 3,
            "sha256_hex": "abc" * 21 + "a",  # 64 chars total
            "created_at": datetime(2025, 1, 1, tzinfo=timezone.utc),
        },
    )

    files = {"file": ("photo.png", b"xyz", "image/png")}
    r = client.post("/items/123/attachments", files=files)
    assert r.status_code == 200
    body = r.json()
    assert body["id"] == "att1"
    assert body["mime_type"] == "image/png"


def test_update_attachment(client, monkeypatch):
    from services import attachments as svc

    monkeypatch.setattr(
        svc,
        "update_attachment_svc",
        lambda attachment_id, patch, user_id: {
            "id": attachment_id,
            "mime_type": "application/pdf",
            "size_bytes": 100,
            "sha256_hex": "f" * 64,
            "created_at": datetime(2025, 1, 1, tzinfo=timezone.utc),
        },
    )

    r = client.patch("/items/attachments/att1", json={"mime_type": "application/pdf"})
    assert r.status_code == 200
    assert r.json()["mime_type"] == "application/pdf"

