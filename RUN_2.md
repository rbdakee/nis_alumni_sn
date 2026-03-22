# RUN_2.md

## NIS Alumni — запуск текущего single-domain сетапа (backend + admin + flutter /app + proxy + ngrok)

Документ описывает **фактический рабочий режим** после перехода на единый ngrok-домен.

---

## 0) Целевая схема

Локальные процессы:
- Backend FastAPI: `127.0.0.1:8000`
- Admin (Vite): `127.0.0.1:3010`
- Proxy (единая точка входа): `127.0.0.1:8080`
- Flutter app: **статические файлы** `frontend/build/web` (не отдельный dev server)

Публичный доступ:
- ngrok → `http://127.0.0.1:8080`

Маршруты:
- `/admin` → admin
- `/app/` → Flutter Web release
- `/api/*` → backend

---

## 1) Подготовка (одноразово)

### Backend
```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni\backend
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
```

### Admin
```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni\admin
npm install
```

### Flutter
```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni\frontend
flutter pub get
```

---

## 2) Порядок запуска (рекомендуемый)

Откройте 4 терминала.

### Терминал 1 — Backend
```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni\backend
.\venv\Scripts\activate
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Терминал 2 — Admin (порт 3010)
```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni\admin
$env:VITE_DISABLE_HMR="1"
npm run dev -- --host 0.0.0.0 --port 3010
```

### Терминал 3 — Сборка Flutter release под `/app` (обязательно перед proxy)
```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni\frontend
flutter build web --release --base-href /app/
```

После успешной сборки в этом же терминале запускайте proxy:

```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni
node scripts/dev-proxy.mjs
```

Ожидается лог вида:
- `[dev-proxy] listening on http://127.0.0.1:8080`

### Терминал 4 — ngrok
```powershell
ngrok http http://127.0.0.1:8080
```

Из вывода ngrok берите `https://...ngrok-free.dev` и используйте:
- `https://<domain>/admin`
- `https://<domain>/app/`
- `https://<domain>/api/docs`

---

## 3) Как проверять, что всё живо

### Локальные проверки
```powershell
# backend
Invoke-WebRequest http://127.0.0.1:8000/docs | Select-Object StatusCode

# admin через proxy
Invoke-WebRequest http://127.0.0.1:8080/admin | Select-Object StatusCode

# flutter app через proxy
Invoke-WebRequest http://127.0.0.1:8080/app/ | Select-Object StatusCode

# api через proxy
Invoke-WebRequest http://127.0.0.1:8080/api/docs | Select-Object StatusCode
```

Ожидаемо: `StatusCode = 200`.

### Проверка release-режима Flutter
```powershell
Invoke-WebRequest http://127.0.0.1:8080/app/main.dart.js | Select-Object StatusCode
```
Ожидаемо: `200`.

И контрольный негативный тест (debug-артефакты не должны существовать):
```powershell
Invoke-WebRequest http://127.0.0.1:8080/app/packages/nis_alumni/app/main_shell.dart.lib.js
```
Ожидаемо: `404`.

---

## 4) Как останавливать

Останавливайте в любом порядке `Ctrl+C` в каждом терминале:
1. ngrok
2. proxy
3. admin
4. backend

Если процесс завис:
```powershell
Get-Process node,python,ngrok -ErrorAction SilentlyContinue
Stop-Process -Name node -Force      # аккуратно: убьёт все node-процессы
Stop-Process -Name ngrok -Force
```

---

## 5) Как пересобрать Flutter после изменений

После любых изменений во `frontend/lib`:

```powershell
cd C:\Users\Doszhan\Desktop\pet_projects\nis_alumni\frontend
flutter build web --release --base-href /app/
```

Затем:
- перезапустить proxy (желательно),
- обновить страницу с hard reload (`Ctrl+F5`).

---

## 6) Частые проблемы и решения

### Проблема: Vite блокирует ngrok host (`Blocked request. This host ... is not allowed`)
**Решение:**
- убедиться, что admin запущен с актуальным `admin/vite.config.ts`;
- перезапустить `npm run dev` (после изменения config перезапуск обязателен);
- при необходимости добавить домен в `VITE_ALLOWED_HOSTS`.

---

### Проблема: `/app` грузится со старыми ассетами / белый экран / странные запросы `*.dart.lib.js`
**Причина:** stale browser cache / старый service worker.

**Решение:**
1. Hard reload (`Ctrl+F5`).
2. DevTools → Application → Clear storage / Unregister service workers.
3. Пересобрать Flutter release:
   ```powershell
   flutter build web --release --base-href /app/
   ```
4. Перезапустить proxy.

---

### Проблема: ngrok warning/interstitial
**Решение:**
- открыть URL напрямую и подтвердить warning-страницу;
- использовать финальный `https` URL из активной ngrok-сессии;
- убедиться, что туннель смотрит именно на `127.0.0.1:8080`.

---

### Проблема: `/app` отдаёт 503 `Flutter build not found`
**Решение:**
- отсутствует `frontend/build/web` или неверный путь;
- выполнить сборку:
  ```powershell
  cd frontend
  flutter build web --release --base-href /app/
  ```
- затем снова запустить `node scripts/dev-proxy.mjs`.

---

### Проблема: admin работает локально, но недоступен через `/admin`
**Решение:**
- проверить, что admin реально запущен на `3010`;
- проверить proxy-лог;
- убедиться, что запрос идёт через `http://127.0.0.1:8080/admin` или `https://<ngrok>/admin`.

---

## 7) Короткий daily-checklist

1. Backend up (`:8000`) ✅
2. Admin up (`:3010`) ✅
3. Flutter release build актуален (`frontend/build/web`) ✅
4. Proxy up (`:8080`) ✅
5. ngrok up (туннель на `:8080`) ✅
6. Проверка URL:
   - `/admin`
   - `/app/`
   - `/api/docs`

Если все 6 пунктов зелёные — сетап считается рабочим.
