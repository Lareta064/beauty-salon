# Current Task

## Current phase
Phase 5 — Коллекция кнопок и статусы заявок

## Task
Таск 2 — Статусы заявок: поле `status` в таблице `bookings` (new/handled/cancelled, default `'new'`) с миграцией через `init.php`; в админке таблица заявок получает колонку статуса с бейджем, табы-фильтр по статусу, POST-экшны «Обработать»/«Отменить» прямо из строки; на дашборде появляется отдельная плитка «Новых заявок».

## Scope

### База данных
- [ ] `database/schema.sql` — **обновить**: в таблице `bookings` добавить `status TEXT NOT NULL DEFAULT 'new'` + `idx_bookings_status`. Допустимые значения: `new`, `handled`, `cancelled` (на уровне приложения, не БД).
- [ ] `database/seeds.sql` — изменений нет.
- [ ] `database/init.php` — сводка не обязательна, можно опционально добавить разбивку по статусам.

### Модель
- [ ] `app/models/booking.php` — **обновить**:
  - `getAllBookings(?string $status = null): array` — опциональный фильтр по статусу; при `null` — все заявки
  - `countBookings()` — уже есть; добавить `countBookingsByStatus(?string $status = null): int`
  - `countNewBookings(): int` — шорткат для дашборда (эквивалент `countBookingsByStatus('new')`)
  - `updateBookingStatus(int $id, string $status): void` — UPDATE по id
  - `createBooking` — явно передавать `status = 'new'` в INSERT (или положиться на DEFAULT, но для надёжности INSERT со статусом)

### Контроллер (админ)
- [ ] `app/controllers/admin/bookings.php` — **обновить**:
  - Константа `BOOKING_STATUSES = ['new', 'handled', 'cancelled']` в начале файла
  - В list-ветке:
    - `$statusParam = $_GET['status'] ?? null; $activeStatus = in_array($statusParam, BOOKING_STATUSES, true) ? $statusParam : null;`
    - Подсчёт счётчиков: `all`, `new`, `handled`, `cancelled` через `countBookingsByStatus`
    - `$bookings = getAllBookings($activeStatus);`
    - В `renderTemplate`: `bookings`, `activeStatus`, `statusCounts`
  - Новая ветка: если `$segments[2]` — numeric id и `$segments[3] === 'status'` и `isPost()`:
    - `$id = requireNumericId($segments[2]);`
    - `$booking = getBookingById($id);` (добавить эту функцию в модель, если её нет)
    - `requireFound($booking);`
    - `$newStatus = $_POST['status'] ?? '';`
    - Если `!in_array($newStatus, BOOKING_STATUSES, true)` → `abort404()`
    - `updateBookingStatus($id, $newStatus);`
    - flash с клиентским именем: `setFlash('success', "Статус заявки «{$booking['name']}» обновлён на «{label}»");` где label — рус. название
    - Редирект на `/admin/bookings` (с сохранением `?status=` если был)
- [ ] `app/controllers/admin/dashboard.php` — **обновить**:
  - Подключить `countNewBookings` (и/или `countBookingsByStatus`)
  - Передать `newBookingsCount` в шаблон

### Шаблоны admin
- [ ] `templates/pages/admin/bookings/list.tpl` — **обновить**:
  - Над таблицей — блок `.catalog-filters .tabs--pills` с 4 табами:
    `Все (N) | Новые (N) | Обработаны (N) | Отменены (N)` — ссылки на `/admin/bookings`, `?status=new`, `?status=handled`, `?status=cancelled`
    Активный таб подсвечен по совпадению с `$activeStatus`
  - В `<thead>` добавить колонку «Статус» и «Действия»
  - В `<tbody>`: для каждой заявки
    - колонка «Статус» — `.badge` в зависимости от статуса:
      - `new` → `.badge .badge--warning` «Новая»
      - `handled` → `.badge .badge--success` «Обработана»
      - `cancelled` → `.badge .badge--error` «Отменена»
    - колонка «Действия» — POST-формы:
      - при `new`: кнопка «Обработать» (POST status=handled) + кнопка «Отменить» (POST status=cancelled, с `confirm('Отменить заявку?')`)
      - при `handled`: только «Отменить»
      - при `cancelled`: кнопка «Вернуть в новые» (POST status=new)
  - Пустое состояние (`$bookings === []`) обработать
- [ ] `templates/pages/admin/dashboard.tpl` — **обновить**:
  - Добавить 4-ю `.stat-card` «Новых заявок» со ссылкой на `/admin/bookings?status=new`
  - Подсветить плитку золотистым акцентом (например, значение `.stat-card__value` со стилем `color: var(--color-accent-gold)` или `.badge--warning` рядом)

## Out of scope

- Публичка не меняется — `/booking` (POST) продолжает работать, добавится только дефолтный статус при сохранении
- Валидатор формы заявки (`app/validators/booking.php`) не трогаем — статус задаёт сервер, не клиент
- Email-уведомления клиенту о смене статуса — не делаем
- Email-уведомления администратору (уже работают из Phase 1) — остаются как есть, без изменений
- История изменений статуса (audit log, кто и когда поменял) — не делаем
- Страница редактирования одной заявки — не нужна, статус меняется только из таблицы
- Экспорт заявок в CSV/Excel — не делаем
- Любые публичные страницы и роуты, кроме того что status попадает в `createBooking` при POST `/booking` — не трогаем
- Кастомный select в модалке, cookie-баннер, страница контактов, форма обратной связи — Phase 6
- Таск 1 (кнопки) — не трогаем, он закрыт
- CSS и JS — не правим, вся разметка через существующие `.badge`, `.catalog-filters`, `.tabs--pills`, `.stat-card`

## Acceptance criteria

### БД и миграция
- [ ] `php database/init.php` создаёт обновлённую БД: `PRAGMA table_info(bookings)` показывает поле `status` с default `'new'`
- [ ] Отправка заявки через публичную форму `/booking` сохраняет её со статусом `new` (проверить через SQLite)

### Админка — таблица заявок
- [ ] `/admin/bookings` открывается, таблица содержит колонки «Дата / время», «Имя», «Телефон», «Услуга», «Комментарий», «Статус», «Действия»
- [ ] У новой заявки виден бейдж `.badge--warning` «Новая»
- [ ] Над таблицей видны табы `Все (N) | Новые (N) | Обработаны (N) | Отменены (N)`, активный подсвечен
- [ ] Счётчики в табах совпадают с реальным кол-вом заявок по статусам
- [ ] Клик по табу меняет URL на `?status={slug}` и показывает только эти заявки
- [ ] `?status=bad` или некорректное значение → показывает все заявки, активный «Все» (не 404)

### Админка — экшны
- [ ] В строке с `new` есть кнопки «Обработать» и «Отменить»
- [ ] POST `/admin/bookings/{id}/status` со `status=handled` — заявка переходит в `handled`, бейдж меняется на `.badge--success` «Обработана», flash «Статус заявки «Иван» обновлён на «Обработана»», редирект сохраняет фильтр (например, оставался на `?status=new`)
- [ ] POST со `status=cancelled` — заявка переходит в `cancelled`, бейдж `.badge--error`
- [ ] В строке с `cancelled` видна только кнопка «Вернуть в новые»
- [ ] POST с `status=bad` или несуществующим id → 404
- [ ] Кнопка «Отменить» показывает `confirm()` перед POST

### Админка — дашборд
- [ ] `/admin` показывает 4 плитки: Услуг, Мастеров, Заявок всего, Новых заявок
- [ ] «Новых заявок» корректно считает только заявки со статусом `new`
- [ ] Ссылка в плитке ведёт на `/admin/bookings?status=new`
- [ ] Плитка визуально выделена (золотистый акцент)

### Регрессии
- [ ] `/`, `/services`, `/services?category=*`, `/services/{slug}`, `/specialists`, `/specialists?specialization=*`, `/specialists/{slug}`, `/booking` (POST) — работают как в Таск 1
- [ ] `/admin`, `/admin/services`, `/admin/categories`, `/admin/specialists`, `/admin/specializations` — работают
- [ ] В консоли браузера нет JS-ошибок, в логах PHP нет warnings
- [ ] Адаптив 320/768/1024/1440 — табы и кнопки действий не ломаются

## Important rules

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md` (слои, PRG-паттерн)
- Следовать `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- Следовать `docs/security-rules.md`: `e()` для строк, `(int)` для чисел, `requireNumericId()` для URL-id, whitelist для статуса
- SQL **только** в `app/models/`. Логика не в шаблонах.
- Константа `BOOKING_STATUSES = ['new', 'handled', 'cancelled']` — единая точка истины для whitelist (в контроллере `admin/bookings.php`)
- Все мутирующие действия — только POST (PRG), с `confirm()` для «Отменить»
- Query-string в ссылках табов — через `http_build_query`
- URL-паттерн действия: `POST /admin/bookings/{id}/status` с телом `status=handled|cancelled|new`
- Невалидный `?status=` в list — сброс на «Все», не 404
- Невалидный `status` в POST — `abort404()`
- Миграция через `init.php` — пересоздание БД
- Разметка табов — реюзаем `.catalog-filters .tabs--pills` (как на `/services`)
- Разметка бейджей — реюзаем `.badge .badge--warning/--success/--error` (уже в `assets/css/blocks/badge.css`)
- Разметка плитки на дашборде — реюзаем `.stat-card` (как для остальных плиток)
- CSS и JS **не писать**
- Таск 1 (кнопки) и файлы вне Scope — не трогать
- `getBookingById(int $id): array|false` — добавить в модель, если её ещё нет
