import csv
from datetime import date
from decimal import Decimal
from pathlib import Path

from sqlalchemy.orm import Session

from .auth import hash_password
from .models import (
    Manufacturer,
    Order,
    OrderItem,
    OrderStatus,
    PickupPoint,
    Product,
    ProductCategory,
    Role,
    Supplier,
    Unit,
    User,
)


DATA_DIR = Path(__file__).resolve().parent / "data"
PRODUCT_IMAGE_DIR = Path(__file__).resolve().parent / "static" / "img" / "products"


def get_or_create(db: Session, model, defaults: dict | None = None, **filters):
    item = db.query(model).filter_by(**filters).first()
    if item:
        return item
    item = model(**filters, **(defaults or {}))
    db.add(item)
    db.flush()
    return item


def read_csv(name: str) -> list[dict]:
    path = DATA_DIR / name
    if not path.exists():
        return []
    with path.open(encoding="utf-8", newline="") as file:
        return list(csv.DictReader(file))


def decimal_value(value: str) -> Decimal:
    return Decimal((value or "0").replace(",", "."))


def int_value(value: str, default: int = 0) -> int:
    try:
        return int(float(value))
    except (TypeError, ValueError):
        return default


def date_value(value: str) -> date | None:
    if not value:
        return None
    return date.fromisoformat(value)


def product_image_path(file_name: str) -> str | None:
    if not file_name:
        return None
    candidate = PRODUCT_IMAGE_DIR / file_name
    if candidate.exists():
        return f"/static/img/products/{file_name}"
    stem = Path(file_name).stem
    for suffix in (".jpg", ".jpeg", ".png"):
        candidate = PRODUCT_IMAGE_DIR / f"{stem}{suffix}"
        if candidate.exists():
            return f"/static/img/products/{candidate.name}"
    return None


def parse_items(items_text: str) -> list[tuple[str, int]]:
    parts = [part.strip() for part in (items_text or "").replace(";", ",").split(",") if part.strip()]
    result = []
    for index in range(0, len(parts), 2):
        sku = parts[index]
        quantity = int_value(parts[index + 1], 1) if index + 1 < len(parts) else 1
        result.append((sku, max(quantity, 1)))
    return result


def seed_roles(db: Session) -> dict[str, Role]:
    return {
        "client": get_or_create(db, Role, name="client", defaults={"title": "Клиент"}),
        "manager": get_or_create(db, Role, name="manager", defaults={"title": "Менеджер"}),
        "admin": get_or_create(db, Role, name="admin", defaults={"title": "Администратор"}),
    }


def seed_users(db: Session, roles: dict[str, Role]) -> None:
    for row in read_csv("users.csv"):
        role = roles.get(row["role"], roles["client"])
        get_or_create(
            db,
            User,
            login=row["login"],
            defaults={"password_hash": hash_password(row["password"]), "full_name": row["full_name"], "role_id": role.id},
        )

    demo_users = [
        ("client", "client123", "Демо Клиент", roles["client"]),
        ("manager", "manager123", "Демо Менеджер", roles["manager"]),
        ("admin", "admin123", "Демо Администратор", roles["admin"]),
    ]
    for login, password, full_name, role in demo_users:
        get_or_create(
            db,
            User,
            login=login,
            defaults={"password_hash": hash_password(password), "full_name": full_name, "role_id": role.id},
        )


def seed_products(db: Session) -> None:
    rows = read_csv("products.csv")
    if db.query(Product).count() > 0 or not rows:
        return

    for row in rows:
        category = get_or_create(db, ProductCategory, name=row["category"])
        manufacturer = get_or_create(db, Manufacturer, name=row["manufacturer"])
        supplier = get_or_create(db, Supplier, name=row["supplier"])
        unit = get_or_create(db, Unit, name=row["unit"])
        db.add(
            Product(
                sku=row["sku"],
                name=row["name"],
                category_id=category.id,
                description=row["description"],
                manufacturer_id=manufacturer.id,
                supplier_id=supplier.id,
                price=decimal_value(row["price"]),
                unit_id=unit.id,
                stock_quantity=int_value(row["stock_quantity"]),
                discount_percent=decimal_value(row["discount_percent"]),
                image_path=product_image_path(row["image"]),
            )
        )
    db.flush()


def seed_pickup_points(db: Session) -> None:
    for row in read_csv("pickup_points.csv"):
        point_number = int_value(row["point_number"])
        get_or_create(db, PickupPoint, point_number=point_number, defaults={"address": row["address"]})


def seed_statuses(db: Session) -> dict[str, OrderStatus]:
    status_names = ["Новый", "В работе", "Готов к выдаче", "Завершен", "Отменен"]
    for row in read_csv("orders.csv"):
        if row["status"] and row["status"] not in status_names:
            status_names.append(row["status"])
    return {name: get_or_create(db, OrderStatus, name=name) for name in status_names}


def seed_orders(db: Session, statuses: dict[str, OrderStatus]) -> None:
    if db.query(Order).count() > 0:
        return

    products = {product.sku: product for product in db.query(Product).all()}
    clients = {user.full_name: user for user in db.query(User).join(Role).filter(Role.name == "client").all()}
    points = {point.point_number: point for point in db.query(PickupPoint).all()}

    for row in read_csv("orders.csv"):
        point = points.get(int_value(row["pickup_point_number"]))
        status = statuses.get(row["status"]) or statuses["Новый"]
        order_date = date_value(row["order_date"])
        if not point or not order_date:
            continue
        order = Order(
            order_number=row["order_number"],
            status_id=status.id,
            pickup_point_id=point.id,
            client_id=clients.get(row["client_full_name"]).id if clients.get(row["client_full_name"]) else None,
            pickup_code=row["pickup_code"] or None,
            order_date=order_date,
            delivery_date=date_value(row["delivery_date"]),
        )
        db.add(order)
        db.flush()
        for sku, quantity in parse_items(row["items_text"]):
            product = products.get(sku)
            if product:
                db.add(OrderItem(order_id=order.id, product_id=product.id, quantity=quantity))


def seed_database(db: Session) -> None:
    roles = seed_roles(db)
    seed_users(db, roles)
    seed_products(db)
    seed_pickup_points(db)
    statuses = seed_statuses(db)
    seed_orders(db, statuses)
    db.commit()
