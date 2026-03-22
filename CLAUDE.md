# NIS Alumni Platform — План проекта

## Context

НИШ Шымкент Каратау (бывший ХБН) хочет создать платформу для своих ~1100 выпускников — аналог LinkedIn для НИШевцев. Цели: объединить выпускников, дать инструменты для взаимопомощи (карьера, проекты, учёба, адаптация), обеспечить прозрачные donations в школу. В будущем — масштабирование на все НИШ.

**Стек:** FastAPI + MySQL (SQLAlchemy) — единый backend для всего, Flutter (web+app) — user interface, React — admin panel frontend.
**Деплой:** пока локально, позже Docker.
**Разработка:** solo + AI-агенты, задачи будут делиться по агентам.

---

## Фаза 0: Подготовка данных и структуры

### 0.1 Схема базы данных

#### Таблица `users` (основной профиль)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| iin | VARCHAR(12) UNIQUE | ✅ | ИИН (логин) |
| password_hash | VARCHAR(255) | ✅ | Хеш пароля |
| must_change_password | BOOLEAN | ✅ | Нужна смена пароля (первый вход) |
| first_name | VARCHAR(100) | ✅ | Имя |
| last_name | VARCHAR(100) | ✅ | Фамилия |
| middle_name | VARCHAR(100) | ❌ | Отчество |
| graduation_year | INT | ✅ | Год выпуска |
| class_letter | VARCHAR(5) | ❌ | Класс (А, Б, В...) |
| school_id | INT FK | ❌ | ID школы (для будущего расширения на все НИШ) |
| email | VARCHAR(255) | ❌ | Email |
| phone | VARCHAR(20) | ❌ | Телефон |
| whatsapp | VARCHAR(20) | ❌ | WhatsApp номер |
| avatar_url | VARCHAR(500) | ❌ | Фото профиля |
| current_city | VARCHAR(100) | ❌ | Текущий город |
| current_country | VARCHAR(100) | ❌ | Текущая страна |
| bio | TEXT | ❌ | О себе |
| salary_range_min | INT | ❌ | Заработок от (тенге) |
| salary_range_max | INT | ❌ | Заработок до (тенге) |
| linkedin_url | VARCHAR(500) | ❌ | LinkedIn |
| telegram | VARCHAR(100) | ❌ | Telegram username |
| instagram | VARCHAR(100) | ❌ | Instagram |
| qr_token | VARCHAR(255) | ❌ | Текущий QR-токен (для прохода в школу) |
| qr_expires_at | DATETIME | ❌ | Срок действия QR-токена |
| role | ENUM('alumni','admin') | ✅ | Роль |
| is_active | BOOLEAN | ✅ | Активен ли аккаунт |
| created_at | DATETIME | ✅ | Дата создания |
| updated_at | DATETIME | ✅ | Дата обновления |

#### Таблица `educations` (образование — множественные записи)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| user_id | INT FK | ✅ | Пользователь |
| degree | ENUM('bachelor','master','phd','other') | ✅ | Степень |
| university | VARCHAR(255) | ✅ | Университет |
| major | VARCHAR(255) | ❌ | Специальность |
| country | VARCHAR(100) | ❌ | Страна |
| start_year | INT | ❌ | Год начала |
| end_year | INT | ❌ | Год окончания |
| is_current | BOOLEAN | ✅ | Учится сейчас |

#### Таблица `work_experiences` (опыт работы — множественные записи)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| user_id | INT FK | ✅ | Пользователь |
| company | VARCHAR(255) | ✅ | Компания |
| job_title | VARCHAR(255) | ✅ | Должность |
| country | VARCHAR(100) | ❌ | Страна |
| start_date | DATE | ❌ | Дата начала |
| end_date | DATE | ❌ | Дата окончания |
| is_current | BOOLEAN | ✅ | Работает сейчас |

#### Таблица `schools` (для будущего расширения)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| name | VARCHAR(255) | ✅ | Название (НИШ Шымкент Каратау) |
| city | VARCHAR(100) | ✅ | Город |
| code | VARCHAR(20) | ✅ | Короткий код |

#### Таблица `posts` (лента)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| user_id | INT FK | ✅ | Автор |
| content | TEXT | ✅ | Текст поста |
| image_url | VARCHAR(500) | ❌ | Изображение |
| scope | ENUM('school','network') | ✅ | Видимость: моя школа / вся сеть |
| created_at | DATETIME | ✅ | Дата |

#### Таблица `follows` (подписки)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| follower_id | INT FK | ✅ | Кто подписался |
| following_id | INT FK | ✅ | На кого |
| created_at | DATETIME | ✅ | Дата |

#### Таблица `contact_requests` (связаться — ключевой feature)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| from_user_id | INT FK | ✅ | От кого |
| to_user_id | INT FK | ❌ | Кому (если конкретному человеку) |
| to_school_id | INT FK | ❌ | Школе (если запрос к школе) |
| category | ENUM('career','project','mentoring','school','investment','other') | ✅ | Категория |
| subject | VARCHAR(255) | ✅ | Тема |
| message | TEXT | ✅ | Сообщение |
| status | ENUM('pending','accepted','declined') | ✅ | Статус |
| created_at | DATETIME | ✅ | Дата |

#### Таблица `donation_campaigns` (кампании сборов)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| type | ENUM('school','startup','project') | ✅ | Тип: школа / стартап / проект |
| author_id | INT FK | ❌ | Автор кампании (выпускник, если стартап/проект) |
| school_id | INT FK | ❌ | Школа (если type=school) |
| title | VARCHAR(255) | ✅ | Название |
| description | TEXT | ✅ | Описание |
| goal_amount | INT | ✅ | Цель (тенге) |
| collected_amount | INT | ✅ | Собрано |
| kaspi_qr_url | VARCHAR(500) | ❌ | Kaspi QR ссылка |
| bank_requisites | TEXT | ❌ | Банковские реквизиты |
| status | ENUM('pending','active','completed','rejected') | ✅ | Статус (стартапы проходят модерацию) |
| created_at | DATETIME | ✅ | Дата |

#### Таблица `donations` (пожертвования)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| user_id | INT FK | ✅ | Кто пожертвовал |
| campaign_id | INT FK | ✅ | Кампания |
| amount | INT | ✅ | Сумма (тенге) |
| receipt_url | VARCHAR(500) | ❌ | Фото квитанции |
| status | ENUM('pending','confirmed','rejected') | ✅ | Статус |
| created_at | DATETIME | ✅ | Дата |

#### Таблица `donation_reports` (отчёты прозрачности)
| Поле | Тип | Обяз. | Описание |
|------|------|-------|----------|
| id | INT PK AUTO | ✅ | ID |
| campaign_id | INT FK | ✅ | Кампания |
| title | VARCHAR(255) | ✅ | Название расхода |
| amount | INT | ✅ | Потрачено |
| description | TEXT | ❌ | Описание |
| receipt_url | VARCHAR(500) | ❌ | Подтверждение |
| created_at | DATETIME | ✅ | Дата |

### 0.2 Нормализация существующих CSV данных
- Скрипт Python для чтения разнородных CSV → единый формат
- Маппинг колонок из разных файлов к единой схеме
- Валидация ИИН (12 цифр)
- Генерация паролей (8 символов, буквы+цифры) для каждого выпускника
- Выходной файл: `credentials.csv` (ИИН, пароль в открытом виде)
- Импорт данных в MySQL с хешированием паролей (bcrypt)

---

## Фаза 1: Backend (FastAPI)

### Структура проекта
```
backend/
├── app/
│   ├── main.py              # FastAPI app, CORS, роутеры
│   ├── config.py             # Настройки (DB URL, JWT secret)
│   ├── database.py           # SQLAlchemy engine, session
│   ├── models/               # SQLAlchemy models
│   │   ├── user.py
│   │   ├── education.py
│   │   ├── work_experience.py
│   │   ├── post.py
│   │   ├── follow.py
│   │   ├── contact_request.py
│   │   ├── donation.py
│   │   └── school.py
│   ├── schemas/              # Pydantic schemas
│   ├── routers/              # API endpoints
│   │   ├── auth.py
│   │   ├── users.py
│   │   ├── educations.py
│   │   ├── work_experiences.py
│   │   ├── posts.py
│   │   ├── contacts.py
│   │   ├── donations.py
│   │   ├── qr.py
│   │   └── admin.py
│   ├── services/             # Business logic
│   └── utils/
│       ├── security.py       # JWT, bcrypt, QR-токен генерация
│       └── csv_import.py
├── scripts/
│   ├── import_alumni.py
│   └── generate_credentials.py
├── requirements.txt
└── alembic/                  # Миграции БД
```

### 1.1 Auth API
- `POST /auth/login` — ИИН + пароль → JWT access (15min) + refresh (7d)
- `POST /auth/refresh` — обновление токена
- `POST /auth/change-password` — смена пароля (обязательно при первом входе)
- JWT с ролями: `alumni`, `admin`

### 1.2 Profile API
- `GET /users/me` — мой профиль (включая educations, work_experiences)
- `PATCH /users/me` — обновить базовые поля профиля
- `GET /users/{id}` — профиль другого выпускника
- `GET /users/search?year=&city=&company=&university=` — поиск с фильтрами

### 1.3 Education API
- `POST /users/me/educations` — добавить образование (bachelor/master/phd)
- `PATCH /users/me/educations/{id}` — обновить
- `DELETE /users/me/educations/{id}` — удалить

### 1.4 Work Experience API
- `POST /users/me/work-experiences` — добавить опыт работы
- `PATCH /users/me/work-experiences/{id}` — обновить
- `DELETE /users/me/work-experiences/{id}` — удалить

### 1.5 Feed API
- `POST /posts` — создать пост (scope: school/network)
- `GET /posts?feed=subscriptions|school|network` — лента с фильтрами:
  - `subscriptions` — посты моих подписок
  - `school` — посты из моей школы
  - `network` — все посты сети НИШ
- `DELETE /posts/{id}` — удалить свой пост

### 1.6 Follow API
- `POST /users/{id}/follow` — подписаться
- `DELETE /users/{id}/follow` — отписаться
- `GET /users/{id}/followers` — подписчики
- `GET /users/{id}/following` — подписки

### 1.7 Contact API (ключевой feature — "Связаться")
- `POST /contacts` — создать запрос (к человеку или к школе)
- `GET /contacts/inbox` — входящие запросы
- `GET /contacts/sent` — отправленные запросы
- `PATCH /contacts/{id}` — принять/отклонить
- Категории: карьера, проект, менторство, школа, инвестиции, другое

### 1.8 QR API (пропуск в школу)
- `GET /qr/my` — получить текущий QR-код (генерация токена, срок 5 мин)
- `POST /qr/verify` — проверка QR-кода на охране (для школьного приложения)

### 1.9 Donations API
- `GET /donations/campaigns?type=school|startup|project` — кампании с фильтром по типу
- `POST /donations/campaigns` — создать кампанию (выпускник может создать для стартапа/проекта → на модерацию)
- `POST /donations` — зарегистрировать пожертвование + загрузить фото квитанции
- `GET /donations/campaigns/{id}/stats` — статистика и отчёты прозрачности
- `GET /donations/my` — мои пожертвования

### 1.10 Admin API
- `GET /admin/users` — все пользователи
- `POST /admin/import-csv` — импорт выпускников
- CRUD для donation campaigns и отчётов
- Модерация постов, подтверждение donations

---

## Фаза 2: User Interface (Flutter Web + Mobile)

### Структура
```
frontend/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── routes.dart
│   │   └── theme.dart          # НИШ брендбук (#6DBF25 зелёный, #895B3B коричневый)
│   ├── features/
│   │   ├── auth/               # Login, смена пароля
│   │   ├── profile/            # Мой профиль, редактирование, QR-код
│   │   ├── search/             # Поиск выпускников
│   │   ├── feed/               # Лента (подписки/школа/сеть)
│   │   ├── contacts/           # "Связаться" — запросы помощи
│   │   └── donations/          # Пожертвования
│   ├── core/
│   │   ├── api/                # Dio HTTP client, interceptors
│   │   ├── models/
│   │   └── providers/          # Riverpod
│   └── shared/widgets/
```

### Экраны MVP:
1. **Login** — ИИН + пароль, смена пароля при первом входе
2. **Home/Feed** — табы: Мои подписки / Моя школа / Вся сеть НИШ
3. **Profile** — мой профиль + QR-код (обновляется каждые 5 мин) для прохода в школу
4. **Edit Profile** — базовые данные + добавление education/work experience (множественные)
5. **Search** — поиск с фильтрами (год, город, универ, компания)
6. **Alumni Profile** — профиль другого выпускника + кнопка "Связаться"
7. **Contacts** — "Связаться" (inbox/sent, категории: карьера/проект/менторство/школа/инвестиции)
8. **Donations** — кампании, Kaspi QR, история, отчёты прозрачности

### Bottom Navigation:
- Лента (главная)
- Поиск
- Связаться
- Donations
- Профиль

---

## Фаза 3: Admin Panel (React + FastAPI)

### Структура
```
admin/
├── src/
│   ├── App.tsx
│   ├── pages/
│   │   ├── Dashboard.tsx       # Статистика
│   │   ├── Users.tsx           # CRUD выпускников
│   │   ├── Posts.tsx            # Модерация постов
│   │   ├── Donations.tsx       # Управление кампаниями + отчёты
│   │   ├── Contacts.tsx        # Просмотр запросов
│   │   └── Import.tsx          # Импорт CSV
│   ├── components/
│   ├── api/
│   └── hooks/
├── package.json
└── vite.config.ts
```

Админка подключается к тому же FastAPI backend через роуты `/admin/*`.

---

## Операционный план (дирижёр-модель)

Я (главный агент) выступаю дирижёром: запускаю агентов параллельно, даю каждому полный контекст, после завершения — проверяю результат, интегрирую, тестирую, и запускаю следующую волну.

### Принципы:
- Максимум 3 агента параллельно (ограничение системы)
- Каждый агент получает: контекст проекта, точную структуру файлов, схему БД, и чёткое ТЗ
- После каждого этапа я (дирижёр) делаю промежуточное тестирование
- Агенты работают в изолированных worktrees где возможно

---

### Этап 1 — Фундамент
**Запуск: 3 агента параллельно**

**Agent 1: Backend Foundation**
- Создать `backend/` структуру проекта
- `requirements.txt`: fastapi, uvicorn, sqlalchemy, alembic, pymysql, python-jose, passlib[bcrypt], python-multipart, pydantic-settings
- `app/config.py`, `app/database.py` (SQLAlchemy async engine + session)
- Все модели из схемы (users, educations, work_experiences, schools, posts, follows, contact_requests, donation_campaigns, donations, donation_reports)
- Alembic init + первая миграция
- `app/main.py` с CORS и базовым health check

**Agent 2: Data Scripts**
- `scripts/generate_credentials.py` — читает CSV с ИИН выпускников, генерит пароли (8 символов: буквы+цифры), сохраняет `credentials.csv`
- `scripts/import_alumni.py` — читает CSV данные + credentials.csv, хеширует пароли bcrypt, заливает в MySQL
- `scripts/normalize_csv.py` — скрипт для нормализации разнородных CSV в единый формат
- Создать `data/` папку с примером CSV и README по формату

**Agent 3: Flutter Foundation**
- Создать `frontend/` Flutter проект (web + mobile)
- Настроить тему НИШ по брендбуку (primary: #6DBF25 зелёный, secondary: #895B3B коричневый, accent: оранжевый)
- Bottom Navigation: Лента / Поиск / Связаться / Donations / Профиль
- GoRouter навигация со всеми роутами (пока заглушки)
- Riverpod setup
- Dio HTTP client с interceptors для JWT (auth_interceptor)
- Core models (User, Education, WorkExperience, Post, etc.)

**Мои действия после:** запускаю backend, проверяю миграции, запускаю Flutter — убеждаюсь что скелеты работают.

---

### Этап 2 — Авторизация
**Запуск: 2 агента параллельно**

**Agent 1: Auth Backend**
- `routers/auth.py`: POST /auth/login (ИИН+пароль → JWT), POST /auth/refresh, POST /auth/change-password
- `utils/security.py`: create_access_token, create_refresh_token, verify_password, hash_password
- JWT middleware (dependency) для защиты роутов
- Логика must_change_password (флаг, принудительная смена при первом входе)
- Контекст: использовать модели из этапа 1, python-jose для JWT, passlib для bcrypt

**Agent 2: Auth Flutter**
- `features/auth/`: LoginScreen, ChangePasswordScreen
- Поле ИИН (12 цифр, маска ввода) + пароль
- AuthProvider (Riverpod): login, logout, refreshToken, changePassword
- SecureStorage для хранения токенов
- Dio interceptor: автоматический refresh при 401
- Редирект на change-password если must_change_password=true

**Мои действия после:** импортирую тестового пользователя → логинюсь через Flutter → проверяю JWT flow.

---

### Этап 3 — Профили + Поиск + QR
**Запуск: 3 агента параллельно**

**Agent 1: Profile Backend**
- `routers/users.py`: GET /users/me, PATCH /users/me, GET /users/{id}, GET /users/search
- `routers/educations.py`: CRUD /users/me/educations
- `routers/work_experiences.py`: CRUD /users/me/work-experiences
- `routers/qr.py`: GET /qr/my (генерация QR-токена TTL 5min), POST /qr/verify
- Поиск: фильтры по graduation_year, current_city, company, university (JOIN с educations/work_experiences)
- Все ответы включают вложенные educations и work_experiences

**Agent 2: Profile Flutter**
- `features/profile/`: ProfileScreen, EditProfileScreen, AlumniProfileScreen
- Отображение: аватар, ФИО, год выпуска, bio, контакты, education list, work list
- Редактирование: базовые поля + динамическое добавление/удаление education и work entries
- QR-код в профиле: таймер обратного отсчёта 5 мин, auto-refresh
- salary_range (от-до, слайдер)

**Agent 3: Search Flutter**
- `features/search/`: SearchScreen, SearchResultCard
- Фильтры: год выпуска, город, страна, университет, компания
- Результаты: карточки с аватаром, ФИО, текущее место (работа/учёба)
- Нажатие → AlumniProfileScreen

**Мои действия после:** тестирую CRUD профиля, добавляю education/work, проверяю поиск, сканирую QR.

---

### Этап 4 — Лента + Подписки
**Запуск: 2 агента параллельно**

**Agent 1: Feed Backend**
- `routers/posts.py`: POST /posts, GET /posts?feed=subscriptions|school|network, DELETE /posts/{id}
- `routers/follows.py`: POST/DELETE /users/{id}/follow, GET followers/following
- Пагинация cursor-based для ленты
- scope поста: school (видно только своей школе) или network (всем)
- feed=subscriptions фильтрует по follows таблице

**Agent 2: Feed Flutter**
- `features/feed/`: FeedScreen (3 таба: Подписки/Школа/Сеть), CreatePostScreen, PostCard
- TabBar + TabBarView
- Pull-to-refresh + infinite scroll
- Создание поста: текст + опционально фото
- На карточке поста: аватар автора, имя, текст, дата, кнопка подписки

**Мои действия после:** создаю посты от разных пользователей, проверяю все 3 таба, тестирую подписки.

---

### Этап 5 — Связаться + Donations
**Запуск: 3 агента параллельно**

**Agent 1: Contacts + Donations Backend**
- `routers/contacts.py`: POST /contacts, GET inbox/sent, PATCH accept/decline
- `routers/donations.py`: GET/POST campaigns, POST donations (с upload квитанции), GET stats, GET my
- Категории контактов: career, project, mentoring, school, investment, other
- Donations: кампании типа school/startup/project, стартапы проходят модерацию

**Agent 2: Contacts Flutter**
- `features/contacts/`: ContactsScreen (inbox/sent tabs), CreateContactScreen
- Категории с иконками: карьера, проект, менторство, школа, инвестиции
- Кнопка "Связаться" на профиле другого выпускника → CreateContactScreen
- Статусы: ожидает / принят / отклонён

**Agent 3: Donations Flutter**
- `features/donations/`: DonationsScreen, CampaignDetailScreen, CreateCampaignScreen
- Список кампаний (фильтр: школа / стартапы / проекты)
- Детали: прогресс-бар, Kaspi QR, реквизиты, отчёты расходов
- Выпускник может создать кампанию для стартапа → на модерацию
- История моих пожертвований

**Мои действия после:** тестирую полный flow контактов и donations.

---

### Этап 6 — Admin Panel
**Запуск: 2 агента параллельно**

**Agent 1: Admin Backend + React Setup**
- `routers/admin.py`: все admin endpoints (users CRUD, import CSV, campaign CRUD, donation reports CRUD)
- `admin/` React проект: Vite + React + TypeScript + Ant Design
- Страницы: Login, Dashboard (статистика: кол-во выпускников, активные, посты, donations)
- Users page: таблица, поиск, фильтры, редактирование

**Agent 2: Admin Features**
- Posts модерация: список постов, удаление
- Donations: управление кампаниями, подтверждение/отклонение пожертвований, добавление отчётов расходов
- CSV Import: загрузка файла, preview, импорт
- Contacts: просмотр запросов к школе

**Мои действия после:** тестирую полный admin workflow.

---

### Финальная интеграция (я делаю сам)
- Прогоняю полный E2E flow
- Фиксирую баги, правлю стили
- Готовлю docker-compose.yml (FastAPI + MySQL + Nginx)

---

## Verification

### Промежуточные (делаю я после каждого этапа):
- Backend: `uvicorn app.main:app --reload` → Swagger UI `/docs`
- Flutter: `flutter run -d chrome`
- Проверка конкретных API через curl/Swagger

### Финальное (делает пользователь):
1. CSV импорт → проверить credentials.csv
2. Логин по ИИН → смена пароля → профиль
3. Добавить education (bachelor, master) + work experience
4. Создать пост → проверить в ленте (3 таба)
5. Найти другого выпускника → "Связаться"
6. Посмотреть QR-код в профиле
7. Donations: создать кампанию стартапа, сделать донат в школу
8. Admin: модерация, dashboard, импорт CSV

---

## Ключевые технические решения

- **Auth:** JWT (access 15min + refresh 7d), bcrypt для паролей
- **QR-код:** JWT-подобный токен с TTL 5 минут, генерируется на лету
- **State management (Flutter):** Riverpod
- **API client (Flutter):** Dio с interceptors для JWT
- **Admin frontend:** React + Vite + Ant Design (быстрый UI для админки)
- **Файлы/изображения:** локальное хранение (позже S3)
- **Donations:** Kaspi QR + фото квитанции + ручное подтверждение админом
- **Миграции:** Alembic

---

## Брендбук НИШ

Весь дизайн приложения должен соответствовать фирменному стилю сети НИШ.

### Цвета (из официального логотипа НИШ)
| Роль | Цвет | HEX | Использование |
|------|------|-----|---------------|
| Primary | Зелёный НИШ | `#6DBF25` | Основной акцент, кнопки, навигация, CTA |
| Primary Dark | Тёмно-зелёный | `#5AA01E` | Hover states, AppBar |
| Primary Light | Светло-зелёный | `#EFF8E6` | Фоны карточек, выделение |
| Secondary | Коричневый НИШ | `#895B3B` | Заголовки, акценты, иконки |
| Accent | Оранжевый | `#E8882D` | Кнопки secondary, badges, уведомления |
| Background | Белый | `#FFFFFF` | Основной фон |
| Text Primary | Тёмно-коричневый | `#3D2B1F` | Основной текст |
| Text Secondary | Серый | `#6B7280` | Вспомогательный текст |
| Error | Красный | `#EF4444` | Ошибки |
| Surface | Светло-серый | `#F5F3F0` | Фоны экранов (тёплый оттенок) |

### Логотип
- Использовать официальный логотип НИШ (предоставляется школой)
- Формат: SVG для web, PNG для мобильных
- Расположение: экран логина, AppBar (уменьшенный)

### Типографика
- Заголовки: bold, тёмно-серый
- Основной текст: regular, тёмно-серый
- Flutter: использовать Google Fonts (Inter или Roboto)

### Принципы дизайна
- Чистый, профессиональный стиль (образовательное учреждение)
- Много белого пространства
- Скруглённые углы (borderRadius: 12)
- Тени мягкие (elevation: 2-4)
- Иконки: outlined style

> **Важно:** Если у пользователя есть официальный брендбук НИШ в PDF — предоставить его для точной калибровки цветов и шрифтов.
