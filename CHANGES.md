# CHANGES.md

## 2026-03-22 — PostgreSQL migration prep

### Summary
Backend configuration was updated from MySQL to PostgreSQL.

### Applied changes

#### 1. Database driver
File: `backend/requirements.txt`
- Removed: `pymysql==1.1.1`
- Added: `psycopg[binary]==3.2.1`

#### 2. Default database connection
File: `backend/app/config.py`
- Changed default `DATABASE_URL` from:
  - `mysql+pymysql://root:password@localhost:3306/nis_alumni`
- To:
  - `postgresql+psycopg://postgres:password@localhost:5432/nis_alumni`

#### 3. Environment example
File: `backend/.env.example`
- Updated `DATABASE_URL` to PostgreSQL format:
  - `postgresql+psycopg://postgres:password@localhost:5432/nis_alumni`

#### 4. SQLAlchemy Enum compatibility
Updated all SQLAlchemy `Enum(...)` columns to use `native_enum=False` for smoother PostgreSQL migrations.

Files changed:
- `backend/app/models/contact_request.py`
- `backend/app/models/donation.py`
- `backend/app/models/education.py`
- `backend/app/models/post.py`
- `backend/app/models/user.py`

### Resulting connection string format
```env
DATABASE_URL=postgresql+psycopg://postgres:YOUR_PASSWORD@localhost:5432/nis_alumni
```

## 2026-03-22 — PostgreSQL import completion (phase 2)

### What was completed
1. Finalized `scripts/import_alumni.py` for PostgreSQL-based import flow.
2. Fixed `scripts/requirements.txt` to use PostgreSQL driver (`psycopg[binary]`) instead of MySQL driver (`pymysql`).
3. Applied schema via Alembic (`python -m alembic upgrade head`).
4. Executed CSV import into DB from `backend/.env` connection.
5. Validated row counts and backend ORM query by sample IIN.

### Files changed
- `scripts/import_alumni.py`
- `scripts/requirements.txt`
- `CHANGES.md`

### Import script improvements
- PostgreSQL default fallback URL (`postgresql+psycopg://...`) instead of MySQL.
- More robust value normalization/parsing:
  - `_normalize_phone`
  - `_to_int`
  - `_to_bool`
  - `_normalize_degree`
- Idempotent behavior:
  - users: upsert by `iin` (create or update)
  - educations/work_experiences: duplicate checks before insert
- Better import stats output (created/updated/skipped/duplicates).

### Commands executed
```powershell
python -m pip install -r backend/requirements.txt -r scripts/requirements.txt
cd backend
python -m alembic upgrade head
cd ..
python scripts/import_alumni.py
```

### Results (actual DB counts)
- schools: **1**
- users: **875**
- educations: **974**
- work_experiences: **91**

### Minimal backend verification
From `backend/` (so `.env` is loaded by app settings):
- ORM query for sample IIN `980810400508` returned a user successfully (`backend_query_ok True`).

### Notes / warnings
- Running backend code outside `backend/` may miss `.env` because `app/config.py` uses `env_file = ".env"` (relative path).
- Import shows Python 3.13 deprecation warning for `datetime.utcnow()`; functional now, but can be updated to timezone-aware datetime later.

## 2026-03-22 — Demo social/donations seed data

### What was completed
- Added an idempotent seed script for realistic demo data in PostgreSQL for social and donations flows.
- Seed covers: posts, follows, contact_requests, donation_campaigns, donations, donation_reports.
- Data generation is deterministic and safe to rerun (seed markers + uniqueness checks).
- Script recalculates `donation_campaigns.collected_amount` from confirmed donations for seeded campaigns.

### Files changed
- `scripts/seed_demo_data.py`
- `CHANGES.md`

### Notes
- Script loads `backend/.env`, imports project SQLAlchemy models, and writes directly to current PostgreSQL DB.
- Seeded records are marked with prefix `[DEMO-SEED-2026-03]` for traceability.

## 2026-03-22 — Contact data repair for invalid `/users/me` email serialization

### What was completed
- Fixed CSV normalization pipeline to safely split merged contact values (phone + email in one field), especially for 2023 format.
- Added import-side safety parsing so invalid emails are not written to DB even if source CSV is dirty.
- Added idempotent DB repair script for already-imported rows with invalid `users.email` values.
- Re-imported normalized data and verified strict email validity in DB.

### Files changed
- `scripts/normalize_csv.py`
- `scripts/import_alumni.py`
- `scripts/repair_dirty_user_contacts.py`
- `CHANGES.md`

### Validation highlights
- Dirty pattern identified: 2023 rows where contact column contained combined values like `87772270088 dakee088@gmail.com` (and some with multiple emails).
- After normalization: `data/normalized_users.csv` invalid emails = **0**.
- DB repair run: dirty email rows found **50**, repaired **50**, remaining invalid emails **0**.
- Example previously failing user (`iin=041206500875`) now has valid email (`dakee088@gmail.com`) and passes `EmailStr` validation.
