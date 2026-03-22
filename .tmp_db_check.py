import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv('backend/.env')
engine = create_engine(os.getenv('DATABASE_URL'))
with engine.connect() as c:
    tables = [x[0] for x in c.execute(text("select table_name from information_schema.tables where table_schema='public' order by 1"))]
    print('tables:', tables)
    for t in ['alembic_version','users','schools','educations','work_experiences']:
        try:
            n = c.execute(text(f'select count(*) from {t}')).scalar_one()
            print(f'{t}: {n}')
        except Exception as e:
            print(f'{t}: ERR {e}')
