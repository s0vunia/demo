from datetime import date
from decimal import Decimal, InvalidOperation
from pathlib import Path

from fastapi import APIRouter, Depends, File, Form, HTTPException, Request, UploadFile, status
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy import asc, desc, or_
from sqlalchemy.orm import Session

from .auth import ensure_roles, get_identity, verify_password
from .database import get_db
from .files import delete_product_image, save_product_image, visible_image_path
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


router = APIRouter()
templates = Jinja2Templates(directory=Path(__file__).resolve().parent / "templates")


def redirect(path: str) -> RedirectResponse:
    return RedirectResponse(path, status_code=status.HTTP_303_SEE_OTHER)


def set_flash(request: Request, kind: str, message: str) -> None:
    request.session["flash"] = {"kind": kind, "message": message}


def pop_flash(request: Request) -> dict | None:
    return request.session.pop("flash", None)


def base_context(request: Request, db: Session, title: str) -> dict:
    return {
        "request": request,
        "title": title,
        "identity": get_identity(request, db),
        "flash": pop_flash(request),
        "app_name": "ООО «СтройМатериалы»",
    }


def require_authenticated(request: Request, db: Session) -> dict:
    identity = get_identity(request, db)
    if identity["role"] == "anonymous":
        raise HTTPException(status_code=status.HTTP_307_TEMPORARY_REDIRECT, headers={"Location": "/login"})
    return identity


def parse_decimal(value: str, label: str, minimum: Decimal | None = None, maximum: Decimal | None = None) -> Decimal:
    try:
        number = Decimal(value.replace(",", "."))
    except (InvalidOperation, AttributeError):
        raise ValueError(f"{label}: укажите корректное число")
    if minimum is not None and number < minimum:
        raise ValueError(f"{label}: значение не может быть меньше {minimum}")
    if maximum is not None and number > maximum:
        raise ValueError(f"{label}: значение не может быть больше {maximum}")
    return number.quantize(Decimal("0.01"))


def parse_int(value: str, label: str, minimum: int | None = None) -> int:
    try:
        number = int(value)
    except (TypeError, ValueError):
        raise ValueError(f"{label}: укажите целое число")
    if minimum is not None and number < minimum:
        raise ValueError(f"{label}: значение не может быть меньше {minimum}")
    return number


def parse_date(value: str, label: str, required: bool = True) -> date | None:
    if not value and not required:
        return None
    try:
        return date.fromisoformat(value)
    except (TypeError, ValueError):
        raise ValueError(f"{label}: укажите дату в формате ГГГГ-ММ-ДД")


def product_options(db: Session) -> dict:
    return {
        "categories": db.query(ProductCategory).order_by(ProductCategory.name).all(),
        "manufacturers": db.query(Manufacturer).order_by(Manufacturer.name).all(),
        "suppliers": db.query(Supplier).order_by(Supplier.name).all(),
        "units": db.query(Unit).order_by(Unit.name).all(),
    }


def order_options(db: Session) -> dict:
    return {
        "products": db.query(Product).order_by(Product.sku).all(),
        "statuses": db.query(OrderStatus).order_by(OrderStatus.id).all(),
        "pickup_points": db.query(PickupPoint).order_by(PickupPoint.point_number.asc().nullslast(), PickupPoint.address).all(),
        "clients": db.query(User).join(Role).filter(Role.name == "client").order_by(User.full_name).all(),
    }


def order_items_text(order: Order) -> str:
    return ", ".join(f"{item.product.sku} x {item.quantity}" for item in order.items)


def order_items_form_text(order: Order) -> str:
    parts = []
    for item in order.items:
        parts.extend([item.product.sku, str(item.quantity)])
    return ", ".join(parts)


def product_form_context(request: Request, db: Session, title: str, product: Product | None, values: dict | None = None, error: str | None = None) -> dict:
    context = base_context(request, db, title)
    context.update(product_options(db))
    context.update(
        {
            "product": product,
            "values": values or {},
            "error": error,
            "image_path": visible_image_path(product.image_path if product else None),
        }
    )
    return context


def order_form_context(request: Request, db: Session, title: str, order: Order | None, values: dict | None = None, error: str | None = None) -> dict:
    context = base_context(request, db, title)
    context.update(order_options(db))
    if order and not values:
        values = {
            "order_number": order.order_number,
            "items_text": order_items_form_text(order),
            "status_id": order.status_id,
            "pickup_address": order.pickup_point.address,
            "order_date": order.order_date.isoformat(),
            "delivery_date": order.delivery_date.isoformat() if order.delivery_date else "",
            "pickup_code": order.pickup_code or "",
            "client_id": order.client_id or "",
        }
    context.update({"order": order, "values": values or {}, "error": error})
    return context


@router.get("/", include_in_schema=False)
def index(request: Request, db: Session = Depends(get_db)):
    identity = get_identity(request, db)
    if identity["role"] == "anonymous":
        return redirect("/login")
    return redirect("/products")


@router.get("/login", response_class=HTMLResponse)
def login_page(request: Request, db: Session = Depends(get_db)):
    context = base_context(request, db, "Вход")
    return templates.TemplateResponse("login.html", context)


@router.post("/login", response_class=HTMLResponse)
def login(request: Request, login: str = Form(...), password: str = Form(...), db: Session = Depends(get_db)):
    user = db.query(User).filter(User.login == login.strip()).first()
    if not user or not verify_password(password, user.password_hash):
        context = base_context(request, db, "Вход")
        context.update({"error": "Неверный логин или пароль", "login_value": login})
        return templates.TemplateResponse("login.html", context, status_code=status.HTTP_401_UNAUTHORIZED)

    request.session.clear()
    request.session["user_id"] = user.id
    return redirect("/products")


@router.post("/guest")
def guest_login(request: Request):
    request.session.clear()
    request.session["guest"] = True
    return redirect("/products")


@router.post("/logout")
def logout(request: Request):
    request.session.clear()
    return redirect("/login")


@router.get("/products", response_class=HTMLResponse)
def products_page(
    request: Request,
    search: str = "",
    manufacturer_id: int = 0,
    sort: str = "",
    direction: str = "asc",
    db: Session = Depends(get_db),
):
    identity = require_authenticated(request, db)
    can_filter = identity["role"] in {"manager", "admin"}
    query = db.query(Product).join(Product.category).join(Product.manufacturer).join(Product.supplier).join(Product.unit)

    if can_filter:
        search_terms = [part.strip() for part in search.split() if part.strip()]
        fields = [Product.sku, Product.name, Product.description, ProductCategory.name, Manufacturer.name, Supplier.name, Unit.name]
        for term in search_terms:
            like = f"%{term}%"
            query = query.filter(or_(*[field.ilike(like) for field in fields]))

        if manufacturer_id:
            query = query.filter(Product.manufacturer_id == manufacturer_id)

        sort_map = {"stock": Product.stock_quantity, "price": Product.price, "discount": Product.discount_percent}
        sort_column = sort_map.get(sort)
        if sort_column is not None:
            query = query.order_by(desc(sort_column) if direction == "desc" else asc(sort_column), Product.name.asc())
        else:
            query = query.order_by(Product.name.asc())
    else:
        search = ""
        manufacturer_id = 0
        sort = ""
        direction = "asc"
        query = query.order_by(Product.name.asc())

    context = base_context(request, db, "Товары")
    context.update(
        {
            "products": query.all(),
            "manufacturers": db.query(Manufacturer).order_by(Manufacturer.name).all(),
            "search": search,
            "manufacturer_id": manufacturer_id,
            "sort": sort,
            "direction": direction,
            "can_filter": can_filter,
            "can_edit": identity["role"] == "admin",
            "image": visible_image_path,
        }
    )
    return templates.TemplateResponse("products.html", context)


@router.get("/products/edit-cancel")
def product_edit_cancel(request: Request):
    request.session.pop("product_edit_lock", None)
    return redirect("/products")


@router.get("/products/new", response_class=HTMLResponse)
def product_create_page(request: Request, db: Session = Depends(get_db)):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    current_lock = request.session.get("product_edit_lock")
    if current_lock and current_lock != "new":
        set_flash(request, "error", "Сначала завершите редактирование открытого товара")
        return redirect("/products")
    request.session["product_edit_lock"] = "new"
    return templates.TemplateResponse("product_form.html", product_form_context(request, db, "Добавление товара", None))


@router.post("/products/new", response_class=HTMLResponse)
async def product_create(
    request: Request,
    sku: str = Form(...),
    name: str = Form(...),
    category_id: int = Form(...),
    description: str = Form(...),
    manufacturer_id: int = Form(...),
    supplier_id: int = Form(...),
    price: str = Form(...),
    unit_id: int = Form(...),
    stock_quantity: str = Form(...),
    discount_percent: str = Form("0"),
    image: UploadFile | None = File(None),
    db: Session = Depends(get_db),
):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    values = dict(
        sku=sku,
        name=name,
        category_id=category_id,
        description=description,
        manufacturer_id=manufacturer_id,
        supplier_id=supplier_id,
        price=price,
        unit_id=unit_id,
        stock_quantity=stock_quantity,
        discount_percent=discount_percent,
    )

    try:
        product_data = validate_product_data(db, values)
        if db.query(Product).filter(Product.sku == product_data["sku"]).first():
            raise ValueError("Артикул уже используется другим товаром")
        product_data["image_path"] = await save_product_image(image)
        db.add(Product(**product_data))
        db.commit()
    except ValueError as exc:
        return templates.TemplateResponse("product_form.html", product_form_context(request, db, "Добавление товара", None, values, str(exc)), status_code=400)

    request.session.pop("product_edit_lock", None)
    set_flash(request, "success", "Товар добавлен")
    return redirect("/products")


@router.get("/products/{product_id}/edit", response_class=HTMLResponse)
def product_edit_page(product_id: int, request: Request, db: Session = Depends(get_db)):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    product = db.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Товар не найден")

    lock_key = str(product_id)
    current_lock = request.session.get("product_edit_lock")
    if current_lock and current_lock != lock_key:
        set_flash(request, "error", "Сначала завершите редактирование открытого товара")
        return redirect("/products")

    request.session["product_edit_lock"] = lock_key
    return templates.TemplateResponse("product_form.html", product_form_context(request, db, "Редактирование товара", product))


@router.post("/products/{product_id}/edit", response_class=HTMLResponse)
async def product_edit(
    product_id: int,
    request: Request,
    sku: str = Form(...),
    name: str = Form(...),
    category_id: int = Form(...),
    description: str = Form(...),
    manufacturer_id: int = Form(...),
    supplier_id: int = Form(...),
    price: str = Form(...),
    unit_id: int = Form(...),
    stock_quantity: str = Form(...),
    discount_percent: str = Form("0"),
    image: UploadFile | None = File(None),
    db: Session = Depends(get_db),
):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    product = db.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Товар не найден")

    values = dict(
        sku=sku,
        name=name,
        category_id=category_id,
        description=description,
        manufacturer_id=manufacturer_id,
        supplier_id=supplier_id,
        price=price,
        unit_id=unit_id,
        stock_quantity=stock_quantity,
        discount_percent=discount_percent,
    )

    try:
        product_data = validate_product_data(db, values)
        duplicate = db.query(Product).filter(Product.sku == product_data["sku"], Product.id != product.id).first()
        if duplicate:
            raise ValueError("Артикул уже используется другим товаром")

        new_image_path = await save_product_image(image)
        old_image_path = product.image_path
        for field, value in product_data.items():
            setattr(product, field, value)
        if new_image_path:
            product.image_path = new_image_path
        db.commit()
        if new_image_path:
            delete_product_image(old_image_path)
    except ValueError as exc:
        return templates.TemplateResponse("product_form.html", product_form_context(request, db, "Редактирование товара", product, values, str(exc)), status_code=400)

    request.session.pop("product_edit_lock", None)
    set_flash(request, "success", "Товар обновлен")
    return redirect("/products")


@router.post("/products/{product_id}/delete")
def product_delete(product_id: int, request: Request, db: Session = Depends(get_db)):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    product = db.get(Product, product_id)
    if not product:
        raise HTTPException(status_code=404, detail="Товар не найден")
    if db.query(OrderItem).filter(OrderItem.product_id == product.id).first():
        set_flash(request, "error", "Нельзя удалить товар, который присутствует в заказе")
        return redirect("/products")

    image_path = product.image_path
    db.delete(product)
    db.commit()
    delete_product_image(image_path)
    request.session.pop("product_edit_lock", None)
    set_flash(request, "success", "Товар удален")
    return redirect("/products")


@router.get("/orders", response_class=HTMLResponse)
def orders_page(request: Request, db: Session = Depends(get_db)):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"manager", "admin"})
    orders = db.query(Order).join(Order.status).join(Order.pickup_point).order_by(Order.order_date.desc(), Order.id.desc()).all()
    context = base_context(request, db, "Заказы")
    context.update({"orders": orders, "can_edit": identity["role"] == "admin", "order_items_text": order_items_text})
    return templates.TemplateResponse("orders.html", context)


@router.get("/orders/new", response_class=HTMLResponse)
def order_create_page(request: Request, db: Session = Depends(get_db)):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    return templates.TemplateResponse("order_form.html", order_form_context(request, db, "Добавление заказа", None))


@router.post("/orders/new", response_class=HTMLResponse)
def order_create(
    request: Request,
    order_number: str = Form(...),
    items_text: str = Form(...),
    status_id: int = Form(...),
    pickup_address: str = Form(...),
    order_date: str = Form(...),
    delivery_date: str = Form(""),
    pickup_code: str = Form(""),
    client_id: str = Form(""),
    db: Session = Depends(get_db),
):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    values = dict(
        order_number=order_number,
        items_text=items_text,
        status_id=status_id,
        pickup_address=pickup_address,
        order_date=order_date,
        delivery_date=delivery_date,
        pickup_code=pickup_code,
        client_id=client_id,
    )

    try:
        data = validate_order_data(db, values)
        if db.query(Order).filter(Order.order_number == data["order_number"]).first():
            raise ValueError("Номер заказа уже используется")
        order = Order(**{key: value for key, value in data.items() if key != "items"})
        db.add(order)
        db.flush()
        save_order_items(db, order, data["items"])
        db.commit()
    except ValueError as exc:
        db.rollback()
        return templates.TemplateResponse("order_form.html", order_form_context(request, db, "Добавление заказа", None, values, str(exc)), status_code=400)

    set_flash(request, "success", "Заказ добавлен")
    return redirect("/orders")


@router.get("/orders/{order_id}/edit", response_class=HTMLResponse)
def order_edit_page(order_id: int, request: Request, db: Session = Depends(get_db)):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    order = db.get(Order, order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Заказ не найден")
    return templates.TemplateResponse("order_form.html", order_form_context(request, db, "Редактирование заказа", order))


@router.post("/orders/{order_id}/edit", response_class=HTMLResponse)
def order_edit(
    order_id: int,
    request: Request,
    order_number: str = Form(...),
    items_text: str = Form(...),
    status_id: int = Form(...),
    pickup_address: str = Form(...),
    order_date: str = Form(...),
    delivery_date: str = Form(""),
    pickup_code: str = Form(""),
    client_id: str = Form(""),
    db: Session = Depends(get_db),
):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    order = db.get(Order, order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Заказ не найден")

    values = dict(
        order_number=order_number,
        items_text=items_text,
        status_id=status_id,
        pickup_address=pickup_address,
        order_date=order_date,
        delivery_date=delivery_date,
        pickup_code=pickup_code,
        client_id=client_id,
    )

    try:
        data = validate_order_data(db, values)
        duplicate = db.query(Order).filter(Order.order_number == data["order_number"], Order.id != order.id).first()
        if duplicate:
            raise ValueError("Номер заказа уже используется")
        for field, value in data.items():
            if field != "items":
                setattr(order, field, value)
        save_order_items(db, order, data["items"])
        db.commit()
    except ValueError as exc:
        db.rollback()
        return templates.TemplateResponse("order_form.html", order_form_context(request, db, "Редактирование заказа", order, values, str(exc)), status_code=400)

    set_flash(request, "success", "Заказ обновлен")
    return redirect("/orders")


@router.post("/orders/{order_id}/delete")
def order_delete(order_id: int, request: Request, db: Session = Depends(get_db)):
    identity = require_authenticated(request, db)
    ensure_roles(identity, {"admin"})
    order = db.get(Order, order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Заказ не найден")
    db.delete(order)
    db.commit()
    set_flash(request, "success", "Заказ удален")
    return redirect("/orders")


def validate_product_data(db: Session, values: dict) -> dict:
    sku = values["sku"].strip()
    name = values["name"].strip()
    description = values["description"].strip()

    if not sku:
        raise ValueError("Артикул обязателен")
    if not name:
        raise ValueError("Наименование товара обязательно")
    if not description:
        raise ValueError("Описание товара обязательно")

    category = db.get(ProductCategory, values["category_id"])
    manufacturer = db.get(Manufacturer, values["manufacturer_id"])
    supplier = db.get(Supplier, values["supplier_id"])
    unit = db.get(Unit, values["unit_id"])
    if not category:
        raise ValueError("Выберите существующую категорию")
    if not manufacturer:
        raise ValueError("Выберите существующего производителя")
    if not supplier:
        raise ValueError("Выберите существующего поставщика")
    if not unit:
        raise ValueError("Выберите существующую единицу измерения")

    return {
        "sku": sku,
        "name": name,
        "category_id": category.id,
        "description": description,
        "manufacturer_id": manufacturer.id,
        "supplier_id": supplier.id,
        "price": parse_decimal(values["price"], "Цена", Decimal("0")),
        "unit_id": unit.id,
        "stock_quantity": parse_int(values["stock_quantity"], "Количество на складе", 0),
        "discount_percent": parse_decimal(values["discount_percent"], "Скидка", Decimal("0"), Decimal("100")),
    }


def parse_order_items(db: Session, items_text: str) -> list[dict]:
    parts = [part.strip() for part in items_text.replace(";", ",").replace("\n", ",").split(",") if part.strip()]
    if not parts:
        raise ValueError("Укажите хотя бы один артикул заказа")
    if len(parts) % 2 != 0:
        raise ValueError("Артикулы заказа указываются парами: артикул, количество")

    items: dict[int, dict] = {}
    for index in range(0, len(parts), 2):
        sku = parts[index]
        quantity = parse_int(parts[index + 1], f"Количество для {sku}", 1)
        product = db.query(Product).filter(Product.sku == sku).first()
        if not product:
            raise ValueError(f"Товар с артикулом {sku} не найден")
        if product.id not in items:
            items[product.id] = {"product_id": product.id, "quantity": 0}
        items[product.id]["quantity"] += quantity
    return list(items.values())


def validate_order_data(db: Session, values: dict) -> dict:
    order_number = values["order_number"].strip()
    pickup_address = values["pickup_address"].strip()
    if not order_number:
        raise ValueError("Номер заказа обязателен")
    if not pickup_address:
        raise ValueError("Адрес пункта выдачи обязателен")

    status_item = db.get(OrderStatus, values["status_id"])
    if not status_item:
        raise ValueError("Выберите существующий статус")

    client = None
    if values.get("client_id"):
        client = db.get(User, parse_int(values["client_id"], "Клиент", 1))
        if not client:
            raise ValueError("Выберите существующего клиента")

    order_date_value = parse_date(values["order_date"], "Дата заказа")
    delivery_date_value = parse_date(values["delivery_date"], "Дата выдачи", required=False)
    if delivery_date_value and delivery_date_value < order_date_value:
        raise ValueError("Дата выдачи не может быть раньше даты заказа")

    pickup_point = db.query(PickupPoint).filter(PickupPoint.address == pickup_address).first()
    if not pickup_point:
        pickup_point = PickupPoint(address=pickup_address)
        db.add(pickup_point)
        db.flush()

    return {
        "order_number": order_number,
        "status_id": status_item.id,
        "pickup_point_id": pickup_point.id,
        "client_id": client.id if client else None,
        "pickup_code": values.get("pickup_code", "").strip() or None,
        "order_date": order_date_value,
        "delivery_date": delivery_date_value,
        "items": parse_order_items(db, values["items_text"]),
    }


def save_order_items(db: Session, order: Order, items: list[dict]) -> None:
    order.items.clear()
    db.flush()
    for item in items:
        order.items.append(OrderItem(product_id=item["product_id"], quantity=item["quantity"]))
