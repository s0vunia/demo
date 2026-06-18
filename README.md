# ООО «СтройМатериалы»

Веб-приложение для демонстрационного экзамена: FastAPI, PostgreSQL, серверный HTML-интерфейс.

## Локальный запуск

1. Установить и запустить локальный PostgreSQL.

2. Создать базу данных:

```powershell
createdb -U postgres materials_demo
```

3. Настроить подключение в `.env`:

```env
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=materials_demo
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
SECRET_KEY=change-this-secret
```

Если удобнее, можно вместо `POSTGRES_*` указать одну строку:

```env
DATABASE_URL=postgresql+psycopg://postgres:postgres@localhost:5432/materials_demo
```

4. Установить зависимости и запустить приложение:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn main:app --reload
```

Приложение будет доступно по адресу `http://127.0.0.1:8000`.

При первом запуске таблицы создаются автоматически, данные импортируются из `app/data/*.csv`.

## Учетные записи

`client / client123`

`manager / manager123`

`admin / admin123`

Также импортированы пользователи из `user_import.xlsx`, например:

`94d5ous@gmail.com / uzWC67` - администратор

`1diph5e@tutanota.com / 8ntwUp` - менеджер

`5d4zbu@tutanota.com / rwVDh9` - клиент

## Файлы

`database/schema.sql` содержит SQL-скрипт создания и заполнения базы.

`database/backup.sql` содержит свежий plain SQL dump из PostgreSQL.

`database/materials_demo.backup` содержит backup в custom-формате PostgreSQL для восстановления через pgAdmin.

`app/data/*.csv` содержит подготовленные import-данные из приложений.

`app/static/uploads` используется для загружаемых изображений товаров.

## Восстановление базы

Plain SQL:

```powershell
psql -h localhost -p 5432 -U postgres -d materials_demo -f database/backup.sql
```

Custom backup через pgAdmin:

1. Создать пустую базу `materials_demo`.
2. Правой кнопкой по базе.
3. `Restore...`.
4. Выбрать файл `database/materials_demo.backup`.
5. Format: `Custom or tar`.
6. Нажать `Restore`.
