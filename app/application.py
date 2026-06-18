from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from starlette.middleware.sessions import SessionMiddleware

from .config import settings
from .database import Base, SessionLocal, engine
from .files import STATIC_DIR, ensure_static_assets
from .routes import router
from .seed import seed_database


def create_app() -> FastAPI:
    app = FastAPI(title=settings.app_name)
    app.add_middleware(SessionMiddleware, secret_key=settings.secret_key, same_site="lax")
    ensure_static_assets()
    app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")
    app.include_router(router)

    @app.on_event("startup")
    async def startup() -> None:
        ensure_static_assets()
        Base.metadata.create_all(bind=engine)
        db = SessionLocal()
        try:
            seed_database(db)
        finally:
            db.close()

    return app
