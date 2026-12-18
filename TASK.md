# Current Task

## Current phase
Phase 6 — Контакты и юридический блок

## Task
Таск 1 — Страница контактов + обращения: публичная страница `/contacts` с картой, блоком контактов и формой обратной связи; сохранение в таблицу `inquiries`; email администратору; админ-раздел `/admin/inquiries` с таблицей, табами-фильтром по статусу, экшнами «Обработать»/«Удалить», 5-я плитка «Новых обращений» на дашборде.

## Scope

### База данных
- [ ] `database/schema.sql` — **обновить**: добавить таблицу `inquiries (id PK, name TEXT NOT NULL, email TEXT NOT NULL, subject TEXT NOT NULL DEFAULT '', message TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'new', created_at TEXT NOT NULL DEFAULT (datetime('now')))` + `idx_inquiries_status`, `idx_inquiries_created_at`
- [ ] `database/seeds.sql` — изменений нет
- [ ] `database/init.php` — обновить сводку (`inquiries`)

### Модель
- [ ] `app/models/inquiry.php` — создать:
  - `getAllInquiries(?string $status = null): array`
  - `getInquiryById(int $id): array|false`
  - `countInquiriesByStatus(?string $status = null): int`
  - `countNewInquiries(): int`
  - `createInquiry(array $data): int` — сохраняет со `status='new'`
  - `updateInquiryStatus(int $id, string $status): void`
  - `deleteInquiry(int $id): void`

### Валидатор
- [ ] `app/validators/inquiry.php` — создать `validateInquiryData(array $post): array`:
  - `name`: обязательное, 2–100 символов
  - `email`: обязательное, `filter_var($email, FILTER_VALIDATE_EMAIL)`
  - `subject`: опциональное, до 200 символов
  - `message`: обязательное, 5–2000 символов
  - `consent`: обязательный чекбокс

### Сервис
- [ ] `app/services/mail.php` — **обновить**: добавить `sendInquiryNotification(array $inquiry): bool` — формирует письмо админу (имя, email, тема, сообщение, дата), отправка через `mail()` с fallback в `logEmail`; subject: «Новое обращение с сайта LUMINA»

### Контроллеры — публичный
- [ ] `app/controllers/contacts.php` — создать:
  - GET → `renderTemplate('pages/contacts.tpl', [...])` c пустым `$inquiryInput`, `$inquiryErrors`
  - POST → honeypot `website` (если не пусто → тихий flash-успех + redirect); иначе валидация; при ошибках — сессионные `$_SESSION['inquiry_form_errors']` + `$_SESSION['inquiry_form_input']` + flash-error + redirect на `/contacts`; при успехе — `createInquiry`, `sendInquiryNotification`, flash «Спасибо, мы свяжемся с вами в ближайшее время», redirect на `/contacts`
- [ ] `config/routes.php` — **обновить**: добавить `'contacts' => ROOT . 'app/controllers/contacts.php'`

### Контроллеры — админ
- [ ] `app/controllers/admin/inquiries.php` — создать по образцу `admin/bookings.php`:
  - Константы `INQUIRY_STATUSES = ['new', 'handled']` + `INQUIRY_STATUS_LABELS = ['new' => 'Новое', 'handled' => 'Обработано']`
  - list-ветка с резолвом `?status=` (невалидное → сброс на «Все»), подсчёт счётчиков, передача в шаблон
  - POST-ветка `/admin/inquiries/{id}/status` — whitelist, `updateInquiryStatus`, flash, редирект с сохранением фильтра из Referer
  - POST-ветка `/admin/inquiries/{id}/delete` — удаление, flash, redirect на `/admin/inquiries`
- [ ] `app/controllers/admin/_router.php` — **обновить**: добавить ветку `'inquiries' => require ROOT . 'app/controllers/admin/inquiries.php'`
- [ ] `app/controllers/admin/dashboard.php` — **обновить**: подключить `app/models/inquiry.php`, `countNewInquiries()` → `newInquiriesCount` в шаблон

### Шаблоны — admin
- [ ] `templates/pages/admin/inquiries/list.tpl` — создать: табы фильтра `.catalog-filters .tabs--pills` (`Все | Новые | Обработаны`), таблица (Дата, Имя, Email, Тема, Сообщение, Статус, Действия); статус — `.badge--warning/--success`; действия — POST-формы:
  - при `new`: «Обработать» (`.btn--sage`) + «Удалить» (`.btn--ghost`, `confirm()`)
  - при `handled`: «Вернуть в новые» + «Удалить»
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Обращения» в сайдбаре после «Записи»; `$activeNav === 'inquiries'`
- [ ] `templates/pages/admin/dashboard.tpl` — **обновить**: добавить 5-ю `.stat-card` «Новых обращений» со ссылкой на `/admin/inquiries?status=new`, подсветить `color: var(--color-accent-gold)` + бейдж «new» (аналогично плитке «Новых заявок»)

### Шаблоны — public
- [ ] `templates/pages/contacts.tpl` — создать:
  - `partials/header.tpl` + crumbs (Главная / Контакты)
  - `.page-intro` с заголовком «Контакты»
  - Блок контактов (адрес, телефон, email, часы работы, иконки соцсетей) — реюз существующих классов (`.container`, `.card`, `.row`)
  - Карта `<iframe src="https://yandex.ru/map-widget/v1/?..." width="100%" height="400">` по адресу г. Москва, ул. Тверская, 12 (использовать публичный виджет Яндекс.Карт)
  - Форма обратной связи — реюз `.form-field`, `.input`, `.textarea`, `.checkbox`, honeypot `website` (инлайн-стиль `position:absolute;left:-10000px;`), submit `.btn--primary`
  - `partials/footer.tpl` подключается обычным образом
- [ ] `templates/partials/header.tpl` — **обновить**: ссылка «Контакты» ведёт на `<?= HOST ?>contacts` (вместо `#contacts`), подсветка при `$activeNav === 'contacts'`
- [ ] `templates/partials/footer.tpl` — **обновить**: ссылка «Контакты» (если есть) и адресный блок — на `/contacts`

## Out of scope

- Юридические страницы `/policy`, `/terms` и cookie-баннер — **Таск 2** этой же фазы
- Кастомный select в модалке заявки, поле «любимый мастер», блок «Похожие услуги» — Phase 7
- Email-подтверждение клиенту, SMS/Telegram-уведомления админу — не делаем
- Rate-limit для `/contacts` — не делаем в этом таске, только honeypot (можно добавить отдельно через `inquiry-rate-limit.php` в Phase 7+, если пойдёт спам)
- Admin-правка юр. текстов или контактов из админки — Средний тир
- Экспорт обращений в CSV/Excel — не делаем
- Карта с реальным Яндекс.Карты API (ключ, маркер, маршрут) — используем публичный iframe виджета
- Валидация формата телефона в обращениях — поля «телефон» нет вовсе, только email
- Статусы обращений кроме `new` и `handled` — нет `cancelled` (только удаление или ручной откат)
- Любые публичные страницы и роуты, кроме `/contacts`, header, footer — не трогаем
- Админка кроме указанных файлов (услуги, мастера, заявки, категории, специализации) — не трогаем
- CSS и JS — не создаём и не правим, вся вёрстка через существующие классы
- `prototypes/` — не правим, прототипов для `/contacts` нет

## Acceptance criteria

### БД и миграция
- [ ] `php database/init.php` создаёт обновлённую БД: `SELECT name FROM sqlite_master WHERE type='table' AND name='inquiries'` возвращает строку; поле `status` имеет DEFAULT `'new'`
- [ ] Сводка в `init.php` показывает `inquiries: 0 записей`

### Публичная страница `/contacts`
- [ ] `/contacts` открывается, HTTP 200
- [ ] Видна карта iframe (можно заглушка на пустую Яндекс.Карту с центром на Москве)
- [ ] Виден блок контактов: адрес «г. Москва, ул. Тверская, 12», телефон, email, часы работы, соцсети
- [ ] Видна форма с полями name, email, subject (опционально), message (textarea), consent (checkbox); submit-кнопка `.btn--primary` «Отправить»
- [ ] В шапке подсвечен пункт «Контакты»

### Публичный POST `/contacts`
- [ ] POST с валидными данными → запись в `inquiries` со `status='new'`, flash «Спасибо, мы свяжемся с вами в ближайшее время», редирект на `/contacts`
- [ ] POST с пустым `name` → редирект на `/contacts`, flash «Проверьте данные формы», запись не создана, ошибка поля `name` подсвечена при повторном открытии
- [ ] POST с невалидным `email` (напр. «foo») → ошибка `email`, запись не создана
- [ ] POST с пустым `message` → ошибка `message`, запись не создана
- [ ] POST без `consent` → ошибка `consent`, запись не создана
- [ ] POST с заполненным `website` (honeypot) → тихий «успех», запись не создана
- [ ] Email администратору отправлен (или записан в `storage/mail-log/`)

### Админка — таблица
- [ ] `/admin/inquiries` открывается, пустое состояние «Обращений пока нет» при 0 записей
- [ ] После отправки с публички появляется строка
- [ ] Табы `Все (N) | Новые (N) | Обработаны (N)` отображаются со счётчиками
- [ ] `?status=new` → только новые; `?status=handled` → только обработанные; `?status=bad` → сброс на «Все»
- [ ] Колонка «Статус» — `.badge--warning` «Новое» или `.badge--success` «Обработано»
- [ ] В строке с `new`: кнопки «Обработать» (`.btn--sage`) и «Удалить» (`.btn--ghost` с `confirm()`)
- [ ] В строке с `handled`: кнопки «Вернуть в новые» и «Удалить»

### Админка — экшны
- [ ] POST `/admin/inquiries/{id}/status` со `status=handled` → обращение переходит, flash «Обращение «...» помечено как «Обработано»», редирект сохраняет фильтр
- [ ] POST `/admin/inquiries/{id}/status` со `status=new` на `handled`-записи → возврат в «Новое»
- [ ] POST `/admin/inquiries/{id}/status` со `status=bad` → 404
- [ ] POST `/admin/inquiries/{id}/delete` → удаление, flash, редирект
- [ ] POST на несуществующий id → 404

### Админка — дашборд и навигация
- [ ] `/admin` показывает 5 плиток: Услуг, Мастеров, Заявок всего, Новых заявок, Новых обращений
- [ ] Плитка «Новых обращений» — янтарный цвет значения + бейдж «new», ссылка на `/admin/inquiries?status=new`, число корректно
- [ ] В сайдбаре появился пункт «Обращения», подсветка при `$activeNav === 'inquiries'`

### Навигация
- [ ] В шапке ссылка «Контакты» ведёт на `/contacts` (не на `#contacts`)
- [ ] В футере ссылка «Контакты» (или блок с адресом) ведёт на `/contacts`
- [ ] На `/contacts` пункт «Контакты» подсвечен

### Регрессии
- [ ] Все роуты Phase 1–5 работают: `/`, `/services`, `/services?category=*`, `/services/{slug}`, `/specialists`, `/specialists?specialization=*`, `/specialists/{slug}`, `/booking` (POST), `/admin/services`, `/admin/categories`, `/admin/specialists`, `/admin/specializations`, `/admin/bookings`, `/admin`
- [ ] В браузере в консоли нет JS-ошибок
- [ ] В логах PHP нет warnings/notices
- [ ] Адаптив 320/768/1024/1440 — форма контактов, карта iframe, кнопки не ломаются

## Important rules

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- Следовать `docs/security-rules.md`: `e()` для строк, `(int)` для чисел, `requireNumericId()` для URL-id, `requireFound()` для записей
- SQL **только** в `app/models/`. Логика не в шаблонах.
- Email валидация — `filter_var($email, FILTER_VALIDATE_EMAIL)`, не regex
- Константы статусов `INQUIRY_STATUSES`, `INQUIRY_STATUS_LABELS` — в контроллере `admin/inquiries.php`; whitelist для POST-экшна; невалидное в GET-фильтре → сброс на «Все»; невалидное в POST → 404
- POST на `/contacts` всегда заканчивается `redirectTo(...)` (PRG)
- Honeypot в форме `/contacts` — скрытое поле `website` с инлайн-стилем `position:absolute;left:-10000px;top:auto;width:1px;height:1px;overflow:hidden;` (как в `booking-modal.tpl`)
- Сессионный pattern для ошибок: `$_SESSION['inquiry_form_errors']` + `$_SESSION['inquiry_form_input']`; в шаблоне `pages/contacts.tpl` вычитать и `unset()` — аналогично `booking-modal.tpl`
- Query-string в ссылках табов — через `http_build_query`
- Миграция через `init.php` — пересоздание БД
- Разметка табов — реюз `.catalog-filters .tabs--pills` (как `/admin/bookings`)
- Бейджи — `.badge .badge--warning/--success` (уже в CSS)
- Карта — простой `<iframe>` виджета Яндекс.Карт по адресу Тверская 12, Москва (без API-ключа)
- Форма — только существующие классы `.form-field`, `.input`, `.textarea`, `.checkbox`, `.btn--primary`
- CSS и JS **не писать**
- Таск 2 (политика, пользовательское соглашение, cookie-баннер) и файлы вне Scope — не трогать
