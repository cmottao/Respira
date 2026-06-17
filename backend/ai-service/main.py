from fastapi import FastAPI

from core.logging import configure_logging
from routes.conversation import router as conversation_router


def create_app() -> FastAPI:
    configure_logging()
    app = FastAPI(title="AI Health Service", version="1.0.0")
    app.include_router(conversation_router)
    return app


app = create_app()
