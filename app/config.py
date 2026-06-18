import os
from pathlib import Path

from dotenv import load_dotenv


BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")


def build_database_url() -> str:
    direct_url = os.getenv("DATABASE_URL")
    if direct_url:
        return direct_url

    user = os.getenv("POSTGRES_USER", "postgres")
    password = os.getenv("POSTGRES_PASSWORD", "")
    host = os.getenv("POSTGRES_HOST", "localhost")
    port = os.getenv("POSTGRES_PORT", "5432")
    db_name = os.getenv("POSTGRES_DB", "materials_demo")
    auth = user if not password else f"{user}:{password}"
    return f"postgresql+psycopg://{auth}@{host}:{port}/{db_name}"


class Settings:
    database_url = build_database_url()
    secret_key = os.getenv("SECRET_KEY", "dev-secret-key")
    app_name = "ООО «СтройМатериалы»"


settings = Settings()
