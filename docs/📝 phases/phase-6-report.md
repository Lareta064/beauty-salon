# Phase 6 — Контакты и юридический блок

**Дата:** 2026-12-18

---

## Что сделано

- Создана публичная страница `/contacts` с картой Яндекс-виджета, блоком контактов и формой обратной связи
- Добавлена таблица `inquiries` (имя, email, тема, сообщение, статус) + email администратору при отправке сообщения
- Админ-раздел `/admin/inquiries` получил таблицу, табы-фильтр по статусу, inline-экшны «Обработать»/«Вернуть в новые»/«Удалить» и 5-ю плитку «Новых обращений» на дашборде с ярким янтарным акцентом
- Собраны статичные юр. страницы `/policy` (политика конфиденциальности) и `/terms` (пользовательское соглашение) с шаблонными текстами и плейсхолдерами `{{название салона}}`, `{{email}}` и т.п.
- Реализован cookie-баннер: фиксированная тёмная плашка снизу, текст со ссылкой на политику, кнопка «Согласен» — согласие хранится в `localStorage` и при повторных визитах баннер не показывается
- В футере добавлен блок `footer-legal` с ссылками «Политика конфиденциальности» → `/policy` и «Пользовательское соглашение» → `/terms`; ссылка «Контакты» в шапке и футере теперь ведёт на новую страницу `/contacts`

---

## Кратко

После Phase 6 продукт стал законченным не только функционально, но и юридически. Клиент может открыть страницу «Контакты», увидеть, где находится клиника, и написать сообщение — оно сохранится в базу и улетит админу на email. Админ управляет обращениями как заявками: смотрит в таблице, фильтрует по статусам, одним кликом помечает обработанным или удаляет. Юридический блок закрыт: политика конфиденциальности и пользовательское соглашение доступны по прямым URL с ссылками в футере, cookie-баннер показывает согласие при первом визите и больше не мешает после подтверждения. На админку баннер не распространяется — админу он не нужен. Все плейсхолдеры в юр. текстах оформлены в двойных фигурных скобках, чтобы клиент мог быстро заменить их на свои реквизиты поиском.

---

## Описание проблемы

До Phase 6 сайт выглядел «обрезанным»: ссылки «Контакты» в навигации вели на якорь `#contacts` в футере, у клиники не было ни карты, ни отдельной формы обратной связи (кроме модалки «Записаться»). Юридический раздел отсутствовал — без политики конфиденциальности сайт нельзя было запустить в коммерческий оборот в РФ, так как для обработки персональных данных закон требует публично доступной политики. Cookie-баннер тоже не было — при желании собрать аналитику или просто «дать знать о cookies» клиенту пришлось бы добавить его отдельным проектом. Для админа не было канала «текстовых обращений» — заявки в `bookings` рассчитаны на запись с телефоном и выбором услуги, не на «задайте вопрос».

---

## Схема решения

Фаза разбита на два таска строго по тематике.

**Таск 1 — Контакты + обращения.** Добавили таблицу `inquiries (id, name, email, subject, message, status default 'new', created_at)` с индексами по `status` и `created_at`. Миграция через `init.php`. Модель `app/models/inquiry.php` строится по уже знакомому паттерну: `getAllInquiries(?string)`, `getInquiryById`, `countInquiriesByStatus`, `countNewInquiries`, `createInquiry`, `updateInquiryStatus`, `deleteInquiry`. Валидатор `app/validators/inquiry.php` — `name` 2–100, `email` через `filter_var(..., FILTER_VALIDATE_EMAIL)`, `message` 5–2000, `consent` обязателен. В `app/services/mail.php` добавлена `sendInquiryNotification()` по образцу `sendBookingNotification` — через `mail()` с fallback-записью в `storage/mail-log/`. Публичный контроллер `app/controllers/contacts.php` обрабатывает GET (рендер страницы) и POST (honeypot → валидация → сохранение + email → flash + redirect; при ошибках — сессионные `inquiry_form_errors` + `inquiry_form_input` с показом в шаблоне после редиректа). Админ-контроллер `app/controllers/admin/inquiries.php` повторяет паттерн `admin/bookings.php` из Phase 5: whitelist статусов `['new', 'handled']` + `BOOKING_STATUS_LABELS`, фильтр через `?status=slug`, POST-экшны `/admin/inquiries/{id}/status` и `/admin/inquiries/{id}/delete`, редирект с сохранением фильтра из Referer.

Шаблон `templates/pages/contacts.tpl` — breadcrumbs, hero с заголовком, inline-блок с инфо (адрес/телефон/email/часы/соцсети) + iframe Яндекс-виджета, секция формы (имя, email, сообщение, consent, honeypot `website`). Админ-шаблон `templates/pages/admin/inquiries/list.tpl` — табы `.catalog-filters .tabs--pills`, колонка «Статус» с `.badge--warning/success`, inline-формы POST с condition по статусу, обрезка длинных сообщений до 80 символов с `title`-атрибутом на всё сообщение. Дашборд получил 5-ю плитку «Новых обращений» с цветом `var(--color-accent-gold)` и бейджем «new». Сайдбар пополнился пунктом «Обращения».

**Таск 2 — Юридические страницы + cookie-баннер.** Два лёгких контроллера `app/controllers/policy.php` и `app/controllers/terms.php` — только `renderTemplate()` с подгрузкой `services` для модалки. Маршруты добавлены в `config/routes.php`. Шаблоны `templates/pages/policy.tpl` и `terms.tpl` — 6 разделов каждый, с болванками юр. текста и плейсхолдерами в двойных фигурных скобках для быстрой замены. Cookie-баннер — отдельный новый CSS-блок `assets/css/blocks/cookie-banner.css` (fixed bottom, темная подложка `--color-panel-bg`, flex-layout, адаптив на 480px) + JS-модуль `assets/js/modules/cookie-banner.js` с логикой: проверка `localStorage.getItem('cookieConsent')` → при `null` снятие `hidden`; клик по `[data-cookie-accept]` → `localStorage.setItem('cookieConsent', 'true')` + возврат `hidden`. В `main.js` подключён. HTML баннера в `partials/footer.tpl` перед `<script type="module">`.

**Отклонения и находки по ходу:**
- На странице контактов textarea изначально имел инлайн-стиль `height:80px`. По правилам CLAUDE.md инлайн-стили запрещены — правило унесли в `assets/css/blocks/input.css` новым селектором `textarea.input { height: auto; min-height: 80px; padding: var(--space-3) var(--space-4); resize: vertical; }`. Попутно модалка заявки получила такой же вид — её textarea тоже использует `.input`.
- Cookie-баннер «не скрывался» после клика — атрибут `hidden` добавлялся, но `.cookie-banner { display: flex; ... }` перебивал user-agent стиль `[hidden] { display: none }`. Добавлено явное правило `.cookie-banner[hidden] { display: none; }`.
- Текст баннера оказался тёмным на тёмном фоне — `<p>` в `base.css` имеет свой `color`, который перебил `color` родителя. Добавлен явный `.cookie-banner__text { color: var(--color-panel-text); }`. Ссылка на политику перекрашена в `--color-accent-gold` для контраста.
- JS cookie-баннера переделан на делегирование через `document.addEventListener('click', ...)` — стало устойчивее, работает даже если initCookieBanner отрабатывает рано, а баннер появляется позже.
- Футер в `site-footer__bottom` добавлен новый подблок `footer-legal` с ссылками.

---

## Затронутые файлы

### Таск 1 — Контакты + обращения

| Файл | Изменение |
|------|-----------|
| `database/schema.sql` | Изменён — таблица `inquiries` + индексы `status`, `created_at` |
| `database/init.php` | Изменён — сводка показывает `inquiries` |
| `app/models/inquiry.php` | Создан — CRUD, фильтр по статусу, `countNewInquiries` |
| `app/validators/inquiry.php` | Создан — `validateInquiryData` с `FILTER_VALIDATE_EMAIL` |
| `app/services/mail.php` | Изменён — `sendInquiryNotification` с fallback в `logEmail` |
| `app/controllers/contacts.php` | Создан — GET-форма + POST (honeypot, валидация, сохранение, email) |
| `config/routes.php` | Изменён — маршруты `contacts`, `policy`, `terms` |
| `app/controllers/admin/inquiries.php` | Создан — list с фильтром + POST status + POST delete |
| `app/controllers/admin/_router.php` | Изменён — ветка `inquiries` |
| `app/controllers/admin/dashboard.php` | Изменён — `countNewInquiries` → `newInquiriesCount` |
| `templates/pages/contacts.tpl` | Создан — hero, инфо, карта iframe, форма |
| `templates/pages/admin/inquiries/list.tpl` | Создан — табы, таблица, бейджи, inline POST-экшны |
| `templates/partials/admin-header.tpl` | Изменён — пункт «Обращения» в сайдбаре |
| `templates/pages/admin/dashboard.tpl` | Изменён — 5-я плитка «Новых обращений» |
| `templates/partials/header.tpl` | Изменён — ссылка «Контакты» → `/contacts` |
| `assets/css/blocks/input.css` | Изменён — `textarea.input` переопределяет высоту/паддинги |
| `prototypes/assets/css/blocks/input.css` | Изменён — синхронизирован |

### Таск 2 — Юридические страницы + cookie-баннер

| Файл | Изменение |
|------|-----------|
| `app/controllers/policy.php` | Создан — рендер `pages/policy.tpl` |
| `app/controllers/terms.php` | Создан — рендер `pages/terms.tpl` |
| `templates/pages/policy.tpl` | Создан — политика конфиденциальности с 6 разделами и плейсхолдерами |
| `templates/pages/terms.tpl` | Создан — пользовательское соглашение с 6 разделами и плейсхолдерами |
| `assets/css/blocks/cookie-banner.css` | Создан — `.cookie-banner`, `.cookie-banner__text`, `.cookie-banner__actions` + `[hidden]` сброс + адаптив ≤480px |
| `assets/css/main.css` | Изменён — `@import './blocks/cookie-banner.css'` |
| `prototypes/assets/css/blocks/cookie-banner.css` | Создан — синхронизирован |
| `prototypes/assets/css/main.css` | Изменён — `@import` синхронизирован |
| `assets/js/modules/cookie-banner.js` | Создан — делегированный обработчик клика, проверка `localStorage`, отсечка `/admin/*` |
| `assets/js/main.js` | Изменён — импорт `initCookieBanner` |
| `templates/partials/footer.tpl` | Изменён — блок `footer-legal` с ссылками на `/policy` и `/terms` + HTML `<div id="cookie-banner">` с кнопкой `[data-cookie-accept]` |

---

## Acceptance criteria

### Таск 1 — Контакты

- [x] `php database/init.php` создаёт обновлённую БД: таблица `inquiries` существует с default `'new'`
- [x] `/contacts` открывается, видна карта iframe, блок контактов (адрес/телефон/email/часы/соцсети), форма (name, email, message, consent)
- [x] Шапка подсвечивает «Контакты»
- [x] POST с валидными данными → запись в `inquiries` со `status='new'`, flash «Спасибо, мы свяжемся с вами…», redirect на `/contacts`, email админу (через mail-logger в `storage/mail-log/`)
- [x] POST без имени/с невалидным email/без сообщения/без consent → остаёмся на `/contacts`, flash-ошибка, запись не создана, ошибки полей показываются при перерендере
- [x] POST с заполненным honeypot `website` → тихий «успех», запись не создана
- [x] `/admin/inquiries` — таблица с пустым состоянием; после отправки с публички — видна строка
- [x] Табы `Все (N) | Новые (N) | Обработаны (N)` работают, счётчики корректны
- [x] `?status=new` / `?status=handled` фильтруют; `?status=bad` → сброс на «Все»
- [x] POST `/admin/inquiries/{id}/status` с `status=handled` → переход, flash, редирект с сохранением фильтра
- [x] POST с `status=bad` или несуществующим id → 404
- [x] POST `/admin/inquiries/{id}/delete` → удаление с `confirm()`, несуществующий id → 404
- [x] `/admin` — 5-я плитка «Новых обращений» с янтарным цветом + бейджем «new», ссылка на `/admin/inquiries?status=new`
- [x] Пункт «Обращения» в сайдбаре админки с подсветкой активного

### Таск 2 — Юридические страницы + cookie

- [x] `/policy` → 200, breadcrumbs «Главная / Политика конфиденциальности», 6 разделов с плейсхолдерами `{{...}}`
- [x] `/terms` → 200, breadcrumbs, 6 разделов (предмет, права/обязанности, интеллектуальная собственность, ответственность, разрешение споров, заключительные положения)
- [x] В футере в блоке `footer-legal` обе ссылки работают: `/policy`, `/terms`
- [x] При первом заходе на `/`, `/services`, `/specialists`, `/contacts`, `/policy`, `/terms` виден cookie-баннер внизу
- [x] Текст баннера содержит ссылку «Политика конфиденциальности» → `/policy` (янтарный цвет на тёмном фоне)
- [x] Клик «Согласен» — баннер исчезает (атрибут `hidden` + CSS `.cookie-banner[hidden] { display:none }`)
- [x] Перезагрузка страницы → баннер не появляется
- [x] Очистка `localStorage.cookieConsent` в DevTools → баннер снова виден на следующем визите
- [x] На `/admin/*` баннер не появляется (физически отсутствует в DOM из-за `admin-footer.tpl` + JS-отсечка по pathname)
- [x] Баннер не ломает контент
- [x] Адаптив 320/768/1024/1440 — баннер и юр. страницы работают, на мобильном баннер вертикальный

### Регрессии
- [x] Все роуты Phase 1–5 работают: `/`, `/services`, `/services?category=*`, `/services/{slug}`, `/specialists`, `/specialists?specialization=*`, `/specialists/{slug}`, `/booking` (POST), `/admin/*`
- [x] В консоли браузера нет JS-ошибок
- [x] В логах PHP нет warnings/notices

---

## Что дальше

- Phase 7 (техдолг UX) — кастомный стилизованный select в модалке заявки (техдолг Phase 1), поле «любимый мастер» в форме заявки, блок «Похожие услуги» на странице услуги, SEO-мета на каждую страницу
- Phase 8+ — переход к Среднему тиру: админ-правка юр. текстов, акции, отзывы, прайс-лист одной страницей, расширенные email-уведомления (Telegram/SMS)
- Перед публичным запуском — обновить `docs/database-schema.md`: добавить таблицу `inquiries` и поле `bookings.status` (появилось в Phase 5)
- Клиенту — заполнить плейсхолдеры `{{название салона}}`, `{{адрес}}`, `{{email}}`, `{{телефон}}`, `{{срок хранения}}`, `{{срок рассмотрения претензии}}`, `{{дата обновления}}` в `policy.tpl` и `terms.tpl` реальными данными
