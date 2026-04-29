from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from routers import auth, audits, attachments
import psycopg2.extensions

# Set global psycopg2 encoding to UTF-8
psycopg2.extensions.register_type(psycopg2.extensions.UNICODE)
psycopg2.extensions.register_type(psycopg2.extensions.UNICODEARRAY)


def create_app():
    app = FastAPI(title="Audit API")
    
    # Add CORS middleware with UTF-8 support
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
    
    # Custom JSON response to ensure UTF-8 encoding
    @app.middleware("http")
    async def utf8_response_middleware(request, call_next):
        response = await call_next(request)
        if response.headers.get("content-type", "").startswith("application/json"):
            response.headers["content-type"] = "application/json; charset=utf-8"
        return response
    
    app.include_router(auth.router)
    app.include_router(audits.router)
    app.include_router(attachments.router)
    return app

app = create_app()
