from io import BytesIO
from pathlib import Path
from uuid import uuid4

from fastapi import UploadFile
from PIL import Image, ImageDraw, ImageFont, ImageOps


BASE_DIR = Path(__file__).resolve().parent
STATIC_DIR = BASE_DIR / "static"
UPLOAD_DIR = STATIC_DIR / "uploads"
IMG_DIR = STATIC_DIR / "img"
PLACEHOLDER_PATH = IMG_DIR / "picture.png"
PLACEHOLDER_URL = "/static/img/picture.png"


def ensure_static_assets() -> None:
    IMG_DIR.mkdir(parents=True, exist_ok=True)
    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    if not PLACEHOLDER_PATH.exists():
        image = Image.new("RGB", (300, 200), "#e9eef2")
        draw = ImageDraw.Draw(image)
        draw.rectangle((0, 0, 299, 199), outline="#9aa9b5", width=3)
        draw.line((40, 145, 115, 85, 175, 132, 220, 95, 265, 145), fill="#7b8d9b", width=7)
        draw.ellipse((72, 38, 118, 84), fill="#c6d2db")
        font = ImageFont.load_default()
        draw.text((104, 164), "no image", fill="#61717d", font=font)
        image.save(PLACEHOLDER_PATH, "PNG")


def visible_image_path(path: str | None) -> str:
    return path or PLACEHOLDER_URL


async def save_product_image(upload: UploadFile | None) -> str | None:
    if not upload or not upload.filename:
        return None

    raw = await upload.read()
    if not raw:
        return None

    image = Image.open(BytesIO(raw))
    image = ImageOps.exif_transpose(image).convert("RGB")
    image.thumbnail((300, 200))

    file_name = f"{uuid4().hex}.jpg"
    file_path = UPLOAD_DIR / file_name
    image.save(file_path, "JPEG", quality=88)
    return f"/static/uploads/{file_name}"


def delete_product_image(path: str | None) -> None:
    if not path or not path.startswith("/static/uploads/"):
        return

    file_path = STATIC_DIR / path.replace("/static/", "", 1)
    if file_path.exists():
        file_path.unlink()
