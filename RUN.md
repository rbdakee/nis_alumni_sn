# NIS Alumni Platform — Инструкция по запуску

## Требования

- Python 3.10+
- MySQL 8.0+
- Flutter SDK 3.11+
- Node.js 18+ (для admin панели, позже)

---

## Первый запуск (настройка)

### 1. Создать базу данных MySQL

```sql
mysql -u root -p
CREATE DATABASE nis_alumni CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
EXIT;
```

### 2. Настроить Backend

```bash
cd backend

# Создать виртуальное окружение (рекомендуется)
python -m venv venv
venv\Scripts\activate  # Windows
# source venv/bin/activate  # Linux/Mac

# Установить зависимости
pip install -r requirements.txt

# Создать .env файл
copy .env.example .env
# Отредактировать .env — указать свои MySQL credentials:
# DATABASE_URL=mysql+pymysql://root:ВАШ_ПАРОЛЬ@localhost:3306/nis_alumni
# SECRET_KEY=ваш-секретный-ключ-минимум-32-символа

# Создать таблицы через Alembic
alembic revision --autogenerate -m "initial"
alembic upgrade head
```

### 3. Импортировать данные выпускников

```bash
cd ..  # вернуться в корень проекта

# Установить зависимости скриптов
pip install -r scripts/requirements.txt

# Нормализовать CSV данные
python scripts/normalize_csv.py

# Сгенерировать пароли
python scripts/generate_credentials.py

# Импортировать в БД (убедитесь что backend/.env настроен)
python scripts/import_alumni.py
```

После импорта файл `data/credentials.csv` содержит ИИН и пароли выпускников.

### 4. Настроить Flutter

```bash
cd frontend
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

---

## Ежедневный запуск

### Backend (терминал 1)

```bash
cd backend
venv\Scripts\activate  # если используете venv
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

API доступен на: http://localhost:8000
Swagger UI: http://localhost:8000/docs

### Flutter Web (терминал 2)

```bash
cd frontend
flutter run -d chrome
```

### Flutter Mobile (терминал 2, альтернатива)

```bash
cd frontend
flutter run  # подключите телефон или запустите эмулятор
```

---

## Полезные команды

```bash
# Пересоздать .g.dart файлы (после изменения моделей)
cd frontend && dart run build_runner build --delete-conflicting-outputs

# Новая миграция БД (после изменения моделей)
cd backend && alembic revision --autogenerate -m "описание изменений"
cd backend && alembic upgrade head

# Откатить миграцию
cd backend && alembic downgrade -1

# Проверить Flutter код
cd frontend && flutter analyze

# Admin panel
cd admin && npm run dev

# Тестовый логин
# Используйте ИИН и пароль из data/credentials.csv
```

---

## Структура проекта

```
nis_alumni/
├── backend/          # FastAPI backend (Python)
│   ├── app/
│   │   ├── main.py
│   │   ├── models/
│   │   ├── routers/
│   │   ├── schemas/
│   │   └── utils/
│   ├── alembic/
│   └── requirements.txt
├── frontend/         # Flutter app (Dart)
│   └── lib/
│       ├── app/
│       ├── core/
│       └── features/
├── scripts/          # Импорт данных
├── data_csv/         # Исходные CSV выпускников
├── data/             # Нормализованные данные + credentials
├── CLAUDE.md         # Спецификация проекта
└── RUN.md            # Эта инструкция
```

---

## Troubleshooting

| Проблема | Решение |
|----------|---------|
| `Access denied for user 'root'` | Проверьте DATABASE_URL в backend/.env |
| `ModuleNotFoundError` | Активируйте venv: `venv\Scripts\activate` |
| `flutter analyze` ошибки | Запустите `dart run build_runner build --delete-conflicting-outputs` |
| Порт 8000 занят | `uvicorn app.main:app --reload --port 8001` |
| 401 Unauthorized | Токен истёк — перелогиньтесь |
