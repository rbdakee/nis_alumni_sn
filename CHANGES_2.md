# CHANGES_2.md

## NIS Alumni — итоговые изменения под единый ngrok-домен

Дата фиксации: 2026-03-22  
Проект: `C:\Users\Doszhan\Desktop\pet_projects\nis_alumni`

---

## 1) Что было целью

Собрать доступ к системе через **один публичный домен ngrok** вместо разрозненных адресов, чтобы:
- открыть admin, Flutter app и backend API через единый вход;
- убрать проблемы с host allowlist и нестабильным web debug bootstrap Flutter под прокси/ngrok;
- сделать демо-режим воспроизводимым и предсказуемым.

---

## 2) Какая архитектура стала целевой

Введена схема с локальным reverse proxy на `127.0.0.1:8080`, который становится единственной точкой входа для ngrok.

### Текущее роутинг-распределение
- `/admin` → admin dev server (`127.0.0.1:3010`)
- `/api` → backend FastAPI (`127.0.0.1:8000`)
- `/app` → **статическая release-сборка Flutter Web** из `frontend/build/web` (без flutter dev server)

### Внешний контур
- ngrok туннелирует на proxy (`http://127.0.0.1:8080`)
- публичные URL:
  - `https://charolette-faddier-arturo.ngrok-free.dev/admin`
  - `https://charolette-faddier-arturo.ngrok-free.dev/app/`
  - `https://charolette-faddier-arturo.ngrok-free.dev/api/docs`

> Важно: ngrok-домен может меняться при новом запуске/сессии (если не закреплён paid static domain).

---

## 3) Что именно изменилось в коде

### 3.1 Admin: корректная работа под префиксом `/admin`
**Файл:** `admin/src/main.tsx`
- `BrowserRouter` переведён на динамический `basename`:
  - `'/admin'` при открытии через прокси-путь;
  - `'/'` для прямого локального запуска.

**Зачем:** убрать ситуацию, когда при заходе на `/admin` роутер интерпретирует путь как корневой и даёт `No routes matched location '/admin'`.

---

### 3.2 Admin (Vite): доступ через ngrok-хост + контроль HMR
**Файл:** `admin/vite.config.ts`
- Добавлены/расширены `allowedHosts` (в т.ч. `charolette-faddier-arturo.ngrok-free.dev`, `.ngrok-free.dev`, `localhost`, `127.0.0.1`).
- Добавлен флаг отключения HMR:
  - `disableHmr = (VITE_DISABLE_HMR ?? '1') === '1'`
  - `server.hmr = false` при включённом флаге.

**Зачем:**
- исправить блокировку host allowlist на публичном ngrok-адресе;
- убрать шум/нестабильность HMR websocket в проксированном демо-сценарии.

---

### 3.3 Local reverse proxy: единый вход и статическая раздача Flutter
**Файл:** `scripts/dev-proxy.mjs`

Ключевые изменения:
1. Введён единый роутинг `/admin`, `/api`, `/app`.
2. `/app` переведён с проксирования flutter dev server на **раздачу статики** из `frontend/build/web`.
3. Добавлены:
   - MIME-типы для web-ассетов;
   - SPA fallback на `index.html` только для route-like путей (без расширения);
   - корректные `404` для реально отсутствующих файлов;
   - разделённая cache-policy:
     - `no-cache, no-store, must-revalidate` для runtime-критичных файлов (`index.html`, `main.dart.js`, `flutter_bootstrap.js`, и т.д.);
     - `public, max-age=31536000, immutable` для неизменяемых статических ассетов.
4. Для `/admin` сохранён redirect rewrite, чтобы браузер оставался в том же домене.

**Зачем:**
- обеспечить один домен для всех частей системы;
- убрать зависимость от debug-транспорта Flutter (`dwds/client.js`) в публичном доступе;
- стабилизировать загрузку при повторных открытиях и обновлениях.

---

### 3.4 Flutter web runtime: фиксы против stale cache/SW
**Файлы:**
- `frontend/build/web/index.html`
- `frontend/build/web/flutter_bootstrap.js`

Сделано:
- В `index.html` добавлен defensive cleanup:
  - unregister Service Workers;
  - очистка Cache Storage.
- В `flutter_bootstrap.js` отключена регистрация service worker:
  - `_flutter.loader.load({ serviceWorkerSettings: null })`

**Зачем:**
После миграции с dev-режима на release static браузер мог держать старый debug bootstrap, который запрашивал несуществующие `...dart.lib.js` артефакты. Эти меры снижают риск залипания на старом кеше.

---

## 4) Какие файлы изменены/добавлены

### Изменены
- `admin/src/main.tsx`
- `admin/vite.config.ts`
- `scripts/dev-proxy.mjs`
- `frontend/build/web/index.html`
- `frontend/build/web/flutter_bootstrap.js`

### Сгенерированы/обновлены сборкой Flutter release
- директория `frontend/build/web/*` (артефакты `flutter build web --release --base-href /app/`)

### Добавлены документы
- `CHANGES_2.md` (этот файл, полная фиксация итогового состояния)
- `RUN_2.md` (практический runbook)

---

## 5) Runtime/process изменения

Было (проблемный путь для публичного `/app`):
- backend + admin + flutter dev server + ngrok (несколько нестабильностей из-за debug web bootstrap/HMR).

Стало (текущий рабочий сетап):
1. Backend на `:8000`
2. Admin (Vite) на `:3010`
3. Flutter собирается в release static (`frontend/build/web`)
4. Proxy на `:8080` раздаёт `/app` статику и проксирует `/admin`, `/api`
5. ngrok смотрит только на `:8080`

Итог: единый домен и предсказуемое поведение `/app` в публичном доступе.

---

## 6) Какие проблемы были и как решены

1. **Vite host blocked (allowlist) через ngrok**  
   Решение: обновлён `allowedHosts` в `admin/vite.config.ts`.

2. **React Router mismatch на `/admin`**  
   Решение: динамический `basename` в `admin/src/main.tsx`.

3. **Flutter debug websocket/dwds-зависимость под прокси/ngrok**  
   Решение: переход `/app` на release static раздачу (без flutter dev server).

4. **Stale cache/service worker после переключения dev → release**  
   Решение: жёсткая cache-policy в proxy + очистка SW/Cache Storage + отключение SW в bootstrap.

5. **Ложный SPA fallback на отсутствующие asset-пути**  
   Решение: fallback только для route-like URL, для файлов — честный `404`.

---

## 7) Проверки (smoke) и результат

Проверено локально через proxy (`http://127.0.0.1:8080`):
- `/admin` → 200
- `/app/` → 200
- `/api/docs` → 200
- `/app/main.dart.js` → 200
- `/app/packages/...dart.lib.js` → 404 (корректно для release)

Проверено публично через ngrok:
- `/admin` → 200
- `/app/` → 200
- `/api/docs` → 200

---

## 8) Известные ограничения

1. `/app` теперь в release static режиме:
   - нет hot reload/hot restart;
   - после изменений Flutter-кода требуется новая сборка.

2. Домены ngrok в free-режиме нестабильны (могут меняться).

3. Если браузер держит агрессивный локальный кеш, может понадобиться hard reload/очистка site data.

4. Admin остаётся dev-server процессом (не production build), что нормально для текущего demo setup.

---

## 9) Команда сборки, которая является обязательной для `/app`

```bash
cd frontend
flutter build web --release --base-href /app/
```

Без актуальной сборки proxy не сможет корректно отдать новую версию Flutter-приложения.
