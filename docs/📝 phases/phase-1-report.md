# Phase 1 — Услуги и заявки

**Дата:** 2026-12-17

---

## Что сделано

- Создана БД SQLite с таблицами `services` и `bookings` + 8 демо-услуг из прототипа
- Собран core (роутер, рендерер, db, helpers, auth, logger) и подключена инициализация через `index.php`
- Реализована админка: логин/логаут, дашборд (две плитки), CRUD услуг с загрузкой фото, таблица заявок, 404
- Сделана публичная часть: главная с популярными услугами, каталог `/services`, страница `/services/{slug}` с 404 на скрытых/несуществующих
- Реализован приём заявок (POST `/booking`) с валидацией, нормализацией телефона в `+7XXXXXXXXXX`, honeypot-защитой и rate-limit 3/10мин по IP
- Добавлен email-уведомление администратору с fallback-логированием писем в `storage/mail-log/`
- JS-модуль `booking-modal.js` предзаполняет услугу из триггера, валидирует на клиенте и авто-переоткрывает модалку при серверных ошибках

---

## Кратко

После фазы 1 у салона красоты есть работающий сайт, на котором клиент может посмотреть каталог услуг, открыть интересующую процедуру и оставить заявку — она сразу падает в БД и улетает письмом администратору (локально — в лог-файл). Параллельно есть админка: вход по логину `admin`, управление услугами с фото и статусами видимости, и таблица входящих заявок. Всё работает на PHP 8 + SQLite + нативный JS, без фреймворков и внешних UI-библиотек, вёрстка собрана один-в-один из прототипов.

---

## Описание проблемы

До Phase 1 в проекте были только статичные HTML-прототипы в `prototypes/` — ими нельзя было управлять, нельзя было записаться, услуги не хранились в базе. Администратор не мог заводить новые процедуры или видеть кто и когда оставил заявку. Не было ни одного работающего контроллера, модели или БД — только скелет директорий и правила в `docs/`.

---

## Схема решения

Разбили фазу на два последовательных таска:

**Таск 1 — инфраструктура + админка.** Сначала скопировали ассеты прототипа в `assets/`, подняли конфиг (ROOT, HOST, ADMIN_*), подключение к SQLite и роутер по первому сегменту URL. В `database/` положили `schema.sql`, `seeds.sql` и `init.php` для одноразового создания базы. Дальше послойно: модели (`service.php`, `booking.php`) с чистым PDO, валидаторы (`service.php`, `auth.php`), сервис загрузки фото (`image-upload.php` на GD). Админка построена через цепочку диспетчеров: `admin/_router.php` разводит на `login`/`logout` (публичные) и защищённые маршруты через `requireAuth()`, дальше — `dashboard` / `services` (один файл list+create+edit+delete) / `bookings` (только list). Шаблоны `admin-header.tpl`/`admin-footer.tpl` подключаются из каждой страницы.

**Таск 2 — публичка + приём заявок.** Добавили три публичных контроллера: `home.php`, `services.php` (list+show по segments[1]), `booking.php` (POST-only, PRG). Создали partials `header.tpl`/`footer.tpl`/`booking-modal.tpl` — модалка общая для всех публичных страниц, принимает список услуг и опционально текущую услугу для предзаполнения селекта. Валидатор заявки (`validateBookingData`) включает нормализацию телефона до `+7XXXXXXXXXX` (10/11 цифр, проверка префиксов 7/8/9). Антиспам — honeypot-поле `website` в hidden-wrapper'е + rate-limit 3 попытки / 10 минут по IP, хранение в `storage/logs/booking-rate-limit.json`. Mail-сервис использует `mail()`, при неудаче — fallback в существующий `logEmail()` из `app/helpers/mail-logger.php`, запись в `storage/mail-log/*.txt`. JS-модуль `booking-modal.js` добавляет поверх общей модалки предзаполнение из `data-service-id`, клиентскую валидацию и авто-переоткрытие с показом ошибок при редиректе с сервера (через флаг `data-reopen="1"` в разметке).

**Отклонения от первоначального плана:**
- Контроллеры публичной части не дробили на отдельные файлы `list.php`/`show.php` — склеили в один `services.php` по принципу уже существующего `admin/services.php`.
- Mail-logger уже лежал в `app/helpers/mail-logger.php` (не в `app/core/` как планировалось) — переиспользовали как есть.
- Поле `users` из первоначального плана не создавалось — админ хранится в константах `config/app.php` (`ADMIN_LOGIN` + `ADMIN_PASSWORD_HASH`), как и указано в scope Task 1.
- Селект услуг в модалке оставлен native — стилизация выпадашки невозможна, но она рендерится ОС-движком поверх модалки, обрезания нет. Кастомный select вынесен в будущие улучшения.

---

## Затронутые файлы

| Файл | Изменение |
|------|-----------|
| `assets/css/`, `assets/js/`, `assets/img/`, `assets/libs/` | Созданы — копия из `prototypes/assets/` |
| `config/app.php` | Создан — константы ROOT, HOST, ADMIN_*, session_start |
| `config/database.php` | Создан — путь к SQLite |
| `config/routes.php` | Создан/обновлён — маршруты `/`, `services`, `booking`, `admin`, `404` |
| `database/schema.sql` | Создан — таблицы `services`, `bookings` + индексы |
| `database/seeds.sql` | Создан — 8 демо-услуг |
| `database/init.php` | Создан — CLI/WEB-инициализатор БД |
| `app/core/router.php` | Создан — `parseRoute()` |
| `app/core/renderer.php` | Создан — `renderTemplate()` |
| `app/core/helpers.php` | Создан — `e()`, `formatPrice()`, `redirectTo()`, `abort404()`, `requireNumericId()`, `requireFound()`, `setFlash()`/`getFlash()`, `isPost()`/`isGet()` |
| `app/core/db.php` | Создан — `getDB()` с PDO |
| `app/core/auth.php` | Создан — `isAdmin()`, `requireAuth()` |
| `app/core/error-logger.php` | Создан — регистрация обработчиков ошибок |
| `app/helpers/mail-logger.php` | Создан — `logEmail()` в файл |
| `app/models/service.php` | Создан — `getAllServices`, `getVisibleServices`, `getPopularServices`, `getServiceBySlug`, `getServiceById`, `createService`, `updateService`, `deleteService`, slug-хелперы |
| `app/models/booking.php` | Создан — `getAllBookings`, `countBookings`, `createBooking` |
| `app/validators/service.php` | Создан — `validateServiceData` |
| `app/validators/auth.php` | Создан — `validateLoginData` |
| `app/validators/booking.php` | Создан — `validateBookingData` + `normalizePhone` |
| `app/services/image-upload.php` | Создан — валидация и сохранение фото услуг через GD |
| `app/services/mail.php` | Создан — `sendBookingNotification` с fallback в лог |
| `app/services/booking-rate-limit.php` | Создан — `checkBookingRateLimit`, `recordBookingAttempt` |
| `app/controllers/auth/login.php` | Создан — GET+POST входа в админку |
| `app/controllers/auth/logout.php` | Создан — POST выхода |
| `app/controllers/admin/_router.php` | Создан — диспетчер секции `/admin/*` |
| `app/controllers/admin/dashboard.php` | Создан — счётчики услуг и заявок |
| `app/controllers/admin/services.php` | Создан — list/create/edit/delete в одном файле |
| `app/controllers/admin/bookings.php` | Создан — таблица заявок |
| `app/controllers/home.php` | Создан — главная |
| `app/controllers/services.php` | Создан — каталог + страница услуги |
| `app/controllers/booking.php` | Создан — POST-обработчик заявок с PRG |
| `app/controllers/not-found.php` | Создан — рендер 404 |
| `templates/partials/admin-header.tpl` | Создан — шапка админки с сайдбаром |
| `templates/partials/admin-footer.tpl` | Создан — подвал админки |
| `templates/partials/header.tpl` | Создан — публичная шапка + flash-блок |
| `templates/partials/footer.tpl` | Создан — публичный футер + include модалки + подключение JS |
| `templates/partials/booking-modal.tpl` | Создан — модалка заявки с honeypot и обработкой ошибок |
| `templates/pages/auth/login.tpl` | Создан — форма входа |
| `templates/pages/admin/dashboard.tpl` | Создан — две плитки (услуги/заявки) |
| `templates/pages/admin/services/list.tpl` | Создан — таблица услуг с экшнами |
| `templates/pages/admin/services/form.tpl` | Создан — общая форма create/edit |
| `templates/pages/admin/bookings/list.tpl` | Создан — таблица заявок с пустым состоянием |
| `templates/pages/home.tpl` | Создан — hero + популярные услуги + статика из прототипа |
| `templates/pages/services/list.tpl` | Создан — каталог с сеткой карточек |
| `templates/pages/services/show.tpl` | Создан — hero услуги + CTA |
| `templates/pages/404.tpl` | Создан — страница ненайденного |
| `assets/js/main.js` | Обновлён — добавлен импорт `booking-modal` |
| `assets/js/modules/booking-modal.js` | Создан — предзаполнение, валидация, авто-переоткрытие |
| `storage/logs/mail/.gitkeep` | Создан — каталог для будущих логов писем |
| `uploads/services/` | Создан — папка для фото услуг |
| `index.php` | Создан — точка входа |

---

## Acceptance criteria

- [x] БД создана, в ней есть 1 админ-пользователь и 6–8 демо-услуг *(админ — через константы, 8 услуг)*
- [x] Можно открыть `/` — видна главная с hero и популярными услугами из БД
- [x] Можно открыть `/services` — виден полный каталог видимых услуг из БД
- [x] Можно открыть `/services/{slug}` любой услуги — виден корректный контент (название, цена, длительность, описание)
- [x] На любой публичной странице кнопка «Записаться» открывает модалку, форма отправляется, появляется флэш-сообщение об успехе
- [x] После отправки заявки на email администратора приходит письмо с данными *(локально — в `storage/mail-log/`, через fallback-logger)*
- [x] Заявка сохраняется в БД и видна в `/admin/bookings`
- [x] По адресу `/admin/login` работает вход; при неверном пароле — ошибка; при верном — редирект на `/admin`
- [x] Из админки можно создать новую услугу с фото, отредактировать её, скрыть (is_visible=0), удалить
- [x] Новая услуга сразу появляется в публичном каталоге `/services`, скрытая — пропадает
- [x] При выходе через `/admin/logout` доступ к `/admin/*` закрывается, `requireAuth` перекидывает на `/admin/login`
- [x] Адаптивность работает: 320px, 768px, 1024px, 1440px — ничего не ломается, мобильное меню открывается
- [x] В браузере в консоли нет JS-ошибок

---

## Вынесено в следующие фазы

- Кастомный стилизованный select для модалки заявки (сейчас — native) — Phase 2
- Мастера, акции (как сущности в БД), отзывы с админки — Phase 2
- Категории услуг как отдельная сущность с фильтром — Phase 2
- Статусы заявок (new/handled/cancelled) — Phase 2+
