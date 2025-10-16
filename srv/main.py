from fastapi import FastAPI
from routers import auth, audits, attachments


def create_app():
    app = FastAPI(title="Audit API")
    app.include_router(auth.router)
    app.include_router(audits.router)
    app.include_router(attachments.router)
    return app

app = create_app()
