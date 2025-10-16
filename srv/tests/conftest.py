import sys
from pathlib import Path
import pytest
from fastapi.testclient import TestClient


# Ensure `srv/` is importable for modules that use top-level imports like `from routers import ...`
ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


@pytest.fixture()
def app():
    from main import create_app  # srv/main.py
    return create_app()


@pytest.fixture()
def client(app):
    # Default client with auth dependency overridden to simulate an authenticated user
    from auth.deps import get_current_user

    def _fake_user():
        return "user-123"

    app.dependency_overrides[get_current_user] = _fake_user
    try:
        yield TestClient(app)
    finally:
        app.dependency_overrides.clear()


@pytest.fixture()
def client_no_auth_override(app):
    # Client without overriding auth to test 401 cases
    return TestClient(app)

