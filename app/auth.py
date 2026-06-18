import hashlib

from fastapi import HTTPException, Request, status
from sqlalchemy.orm import Session

from .models import User


def hash_password(password: str) -> str:
    return hashlib.sha256(password.encode("utf-8")).hexdigest()


def verify_password(password: str, password_hash: str) -> bool:
    return hash_password(password) == password_hash


def get_identity(request: Request, db: Session) -> dict:
    if request.session.get("guest"):
        return {"kind": "guest", "role": "guest", "full_name": "Гость", "user": None}

    user_id = request.session.get("user_id")
    if not user_id:
        return {"kind": "anonymous", "role": "anonymous", "full_name": "", "user": None}

    user = db.get(User, user_id)
    if not user:
        request.session.clear()
        return {"kind": "anonymous", "role": "anonymous", "full_name": "", "user": None}

    return {"kind": "user", "role": user.role.name, "full_name": user.full_name, "user": user}


def ensure_roles(identity: dict, roles: set[str], allow_guest: bool = False) -> None:
    if allow_guest and identity["role"] == "guest":
        return
    if identity["role"] not in roles:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Доступ запрещен")
