# Phase 6 — Контакты и юридический блок

## Цель
Клиент может открыть страницу `/contacts` с картой клиники, контактами и формой обратной связи; админ видит сообщения в отдельном разделе `/admin/inquiries`. На всех страницах работает cookie-баннер с согласием, в футере есть ссылки на «Политику конфиденциальности» и «Пользовательское соглашение» — эти страницы доступны и содержат базовые юридические тексты.

## Порядок реализации
- **Таск 1 — Страница контактов + обращения:** таблица `inquiries`, модель, валидатор, публичный контроллер `/contacts` (GET + POST), админ-CRUD `/admin/inquiries` (list + отметить обработанной + удалить), email администратору о новом обращении.
- **Таск 2 — Юридические страницы + cookie-баннер:** статичные страницы `/policy` (политика) и `/terms` (пользовательское соглашение), JS-модуль cookie-баннера с хранением согласия в `localStorage`, ссылки в футере, маленькая CSS-разметка для баннера.

## Публичная часть
| Маршрут | Описание |
|---------|----------|
| `/contacts` | Страница контактов: hero с заголовком, блок с адресом/телефоном/email/соцсетями/часами работы, карта (простой iframe на Яндекс.Карты по координатам), форма обратной связи (имя, email, тема, сообщение, согласие). GET — показывает форму; POST — сохраняет в `inquiries`, email админу, flash-сообщение, redirect обратно. |
| `/policy` | Политика конфиденциальности — статичный HTML-шаблон с базовым юр. текстом (цели обработки ПД, список данных, права субъекта, контакты оператора). |
| `/terms` | Пользовательское соглашение — статичный HTML-шаблон с базовым текстом (условия использования сайта, авторские права, ответственность). |
| Все публичные страницы | Cookie-баннер фиксированный внизу экрана: «Мы используем cookies для улучшения работы сайта. Продолжая просмотр, вы соглашаетесь с [Политикой]». Кнопки «Согласен» + ссылка на `/policy`. После клика «Согласен» — скрывается и больше не показывается (запись в `localStorage`). |

## Админка
| Маршрут | Описание |
|---------|----------|
| `/admin/inquiries` | Таблица обращений (дата, имя, email, тема, статус). Табы-фильтр `Все | Новые | Обработаны` (по аналогии с заявками). |
| `/admin/inquiries/{id}/status` (POST) | Отметить обработанным / вернуть в новые. |
| `/admin/inquiries/{id}/delete` (POST) | Удалить обращение. |
| `/admin` | **Обновить:** добавить 5-ю плитку «Новых обращений» со ссылкой на `/admin/inquiries?status=new`. |

## База данных
| Таблица | Поля |
|---------|------|
| `inquiries` | id (PK), name TEXT NOT NULL, email TEXT NOT NULL, subject TEXT NOT NULL DEFAULT '', message TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'new' (new/handled), created_at TEXT NOT NULL + idx_inquiries_status, idx_inquiries_created_at |

Публичный POST `/contacts` сохраняет со статусом `new`. Нет миграций — `init.php` пересоздаёт БД.

## Прототипы

**Страницы:**
- Отдельных прототипов для `/contacts`, `/policy`, `/terms`, cookie-баннера **нет**. Собираем по дизайн-системе `prototypes/ui-design-system.html`.
- Для карточки контактов и формы — переиспользуем классы `.form-field`, `.input`, `.textarea`, `.btn--primary`, `.checkbox`, `.container`, `.page-intro`, `.card`.
- Для юр. страниц — `.container` + типографика базовая (`<h1>`, `<h2>`, `<p>`, `<ul>`).
- Cookie-баннер — фиксированный блок внизу с темным фоном (`--color-panel-bg`), текстом и кнопкой `.btn--gold` (новый CTA-токен подходит по тональности).

Вёрстку брать из дизайн-системы, не изобретать новые классы. Если нужен новый блок cookie-баннера — он единственный, допустимо создать `assets/css/blocks/cookie-banner.css` + сразу подключить в `main.css`.

## Файлы для создания

### Таск 1 — Страница контактов + обращения

**БД:**
- [ ] `database/schema.sql` — **обновить**: таблица `inquiries` + 2 индекса
- [ ] `database/seeds.sql` — без изменений
- [ ] `database/init.php` — обновить сводку

**Модели:**
- [ ] `app/models/inquiry.php` — `getAllInquiries(?string $status = null)`, `getInquiryById(int $id)`, `countInquiriesByStatus(?string $status = null)`, `countNewInquiries(): int`, `createInquiry(array $data): int`, `updateInquiryStatus(int $id, string $status): void`, `deleteInquiry(int $id): void`

**Валидатор:**
- [ ] `app/validators/inquiry.php` — `validateInquiryData(array $post): array` (name 2–100, email валидный, subject ≤200, message 5–2000, consent обязателен)

**Сервис:**
- [ ] `app/services/mail.php` — **обновить**: добавить `sendInquiryNotification(array $inquiry): bool` (аналогично `sendBookingNotification` — mail() + fallback в `logEmail`)

**Контроллеры:**
- [ ] `app/controllers/contacts.php` — GET (рендер формы + контакты) + POST (валидация, `createInquiry`, `sendInquiryNotification`, flash, redirect на `/contacts`). URL-параметр `?sent=1` может показать блок благодарности.
- [ ] `config/routes.php` — добавить `contacts`
- [ ] `app/controllers/admin/inquiries.php` — list с фильтром по статусу + POST-экшн смены статуса + POST-экшн удаления (по образцу `admin/bookings.php` и `admin/categories.php`)
- [ ] `app/controllers/admin/_router.php` — **обновить**: ветка `inquiries`
- [ ] `app/controllers/admin/dashboard.php` — **обновить**: `countNewInquiries` → 5-я плитка

**Шаблоны admin:**
- [ ] `templates/pages/admin/inquiries/list.tpl` — таблица (Дата, Имя, Email, Тема, Статус, Действия) + табы-фильтр + пустое состояние
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Обращения» в сайдбаре
- [ ] `templates/pages/admin/dashboard.tpl` — **обновить**: 5-я плитка «Новых обращений»

**Шаблоны public:**
- [ ] `templates/pages/contacts.tpl` — страница контактов: hero `.page-intro`, блок инфо (адрес/телефон/email/часы/соцсети), встроенная карта iframe, форма обратной связи
- [ ] `templates/partials/header.tpl` — **обновить**: в наве подсветка `$activeNav === 'contacts'` на ссылке «Контакты» (сейчас она анкерная `#contacts`, изменим на `/contacts`)
- [ ] `templates/partials/footer.tpl` — **обновить**: «Контакты» ведёт на `/contacts`

### Таск 2 — Юридические страницы + cookie-баннер

**Статичные страницы:**
- [ ] `app/controllers/policy.php` — рендер `pages/policy.tpl`
- [ ] `app/controllers/terms.php` — рендер `pages/terms.tpl`
- [ ] `config/routes.php` — **обновить**: `policy`, `terms`
- [ ] `templates/pages/policy.tpl` — политика конфиденциальности (базовый юр. текст, можно шаблонно: цели обработки, перечень ПД, права субъекта, контакты оператора)
- [ ] `templates/pages/terms.tpl` — пользовательское соглашение (базовый текст: предмет, права/обязанности сторон, ответственность)
- [ ] `templates/partials/footer.tpl` — **обновить**: ссылки «Политика конфиденциальности» → `/policy`, «Пользовательское соглашение» → `/terms`

**Cookie-баннер:**
- [ ] `assets/css/blocks/cookie-banner.css` — создать блок: `.cookie-banner` (fixed bottom, темный фон, padding, flex), `.cookie-banner__text`, `.cookie-banner__actions`
- [ ] `assets/css/main.css` — **обновить**: подключить `./blocks/cookie-banner.css`
- [ ] `templates/partials/footer.tpl` — **обновить**: добавить HTML `.cookie-banner` перед `<script type="module">` с кнопкой `[data-cookie-accept]`
- [ ] `assets/js/modules/cookie-banner.js` — создать: проверяет `localStorage.getItem('cookieConsent')`, при `null` показывает баннер; при клике на `[data-cookie-accept]` — ставит `true` и скрывает
- [ ] `assets/js/main.js` — **обновить**: импорт `initCookieBanner`

## Что НЕ входит в фазу

- Кастомный стилизованный select в модалке заявки — Phase 7 (техдолг Phase 1)
- Поле «любимый мастер» в форме заявки — Phase 7
- Блок «Похожие услуги» на странице услуги — Phase 7
- SEO-мета на каждую страницу — Phase 7 или Средний тир
- Интеграция реальной карты (Яндекс.Карты API с ключом) — используем iframe с публичной ссылкой
- Множественный выбор категорий cookies (аналитика / маркетинг / необходимые) — делаем единое согласие «Ок»
- Admin-правка юр. текстов из админки (CMS для юр. страниц) — Средний тир
- Email-ответ клиенту с подтверждением получения обращения
- Телеграм-уведомления админу
- Экспорт обращений
- Акции, отзывы через админку, прайс-лист — Средний тир (Phase 8+)
- Статусы заявок (уже сделано Phase 5), кнопочная коллекция (уже сделано) — не трогаем
- Rate-limit для `/contacts` — переиспользуем идею, можем задействовать существующий `booking-rate-limit.php` как шаблон, но делать отдельный `inquiry-rate-limit.php` — опц., на усмотрение таска

## Важные правила

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`, `docs/specs/js.md`
- SQL **только** в `app/models/`. Логика не в шаблонах.
- Все строки из БД и `$_POST` в шаблонах — через `e()`
- Email на `/contacts` валидировать через `filter_var($email, FILTER_VALIDATE_EMAIL)`
- Миграция через `init.php` — пересоздание БД
- Статусы обращений: whitelist `['new', 'handled']` — константа в `admin/inquiries.php`
- Cookie-баннер — одно согласие, `localStorage.setItem('cookieConsent', 'true')`, скрытие через `hidden` или `display:none`
- Карта на `/contacts` — простой `<iframe>` с Яндекс.Картами (без API-ключа, публичная ссылка типа `https://yandex.ru/map-widget/v1/?...`)
- Honeypot в форме `/contacts` — по аналогии с booking (скрытое поле `website`)
- POST `/contacts` всегда заканчивается `redirectTo(...)` (PRG)
- Юр. тексты в `pages/policy.tpl` и `pages/terms.tpl` — шаблонные болванки с плейсхолдерами `{{название салона}}`, `{{адрес}}`, `{{email}}` и т.п., чтобы клиент мог быстро заменить
- Не трогать файлы вне раздела «Файлы для создания»
- CSS — только `cookie-banner.css` новый блок, остальная вёрстка через существующие классы
- JS — только `cookie-banner.js` новый модуль, остальная логика переиспользует общие функции

## Definition of Done

### Таск 1 — Контакты
- [ ] `php database/init.php` создаёт обновлённую БД: таблица `inquiries` существует
- [ ] `/contacts` открывается, видна карта (iframe), блок контактов (адрес/телефон/email/часы), форма (name, email, subject, message, consent)
- [ ] POST `/contacts` с валидными данными — сохраняет в `inquiries`, отправляет email админу (или пишет в `storage/mail-log/`), flash «Спасибо, мы свяжемся с вами», redirect на `/contacts`
- [ ] POST с невалидными данными (пустое имя / невалидный email / пустое сообщение / без consent) — редирект обратно с flash-ошибкой, запись не создана
- [ ] POST с заполненным honeypot — тихо отклоняется (flash-успех, записи нет)
- [ ] `/admin/inquiries` — таблица с 0 обращений показывает пустое состояние; после отправки с публички — видит запись
- [ ] Табы `Все | Новые | Обработаны` работают, счётчики корректны
- [ ] POST `/admin/inquiries/{id}/status` с `status=handled` — обращение переходит в handled, flash
- [ ] POST `/admin/inquiries/{id}/delete` — удаление с `confirm()`
- [ ] `/admin` — 5-я плитка «Новых обращений» со ссылкой на `/admin/inquiries?status=new`
- [ ] Пункт «Обращения» в сайдбаре админки
- [ ] Ссылка «Контакты» в шапке и футере теперь ведёт на `/contacts` (не на `#contacts`)

### Таск 2 — Юр. страницы + cookie
- [ ] `/policy` — открывается, видна политика конфиденциальности с плейсхолдерами
- [ ] `/terms` — открывается, видно пользовательское соглашение с плейсхолдерами
- [ ] В футере ссылки «Политика конфиденциальности» и «Пользовательское соглашение» работают
- [ ] При первом заходе на любую публичную страницу виден cookie-баннер внизу экрана
- [ ] Клик «Согласен» — баннер скрывается
- [ ] После перезагрузки баннер больше не показывается
- [ ] Очистка `localStorage` → баннер снова виден
- [ ] Ссылка «Политика» в баннере ведёт на `/policy`
- [ ] Баннер не мешает контенту (фиксирован снизу, контент снизу padding не ломается)

### Регрессии
- [ ] Все роуты, добавленные в Phase 1–5, работают
- [ ] Адаптив 320/768/1024/1440 — форма контактов, карта, баннер не ломаются
- [ ] В консоли браузера нет JS-ошибок, в логах PHP нет warnings
