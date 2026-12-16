# Phase 1 — Услуги и заявки

## Цель
Клиент может зайти на сайт, посмотреть каталог услуг, открыть страницу интересующей услуги и оставить заявку на запись. Администратор может войти в админку, заводить/редактировать услуги и видеть входящие заявки.

## Порядок реализации
- **Таск 1 — Инфраструктура, БД и админка:** копирование ассетов, конфиги, core (роутер, рендерер, db, helpers), создание БД SQLite с 3 таблицами, модели, логин администратора, CRUD услуг, таблица заявок.
- **Таск 2 — Публичная часть и приём заявок:** главная, каталог услуг, страница услуги, модалка «Записаться», POST-обработчик заявки с сохранением в БД и отправкой email администратору.

## Публичная часть
| Маршрут | Описание |
|---------|----------|
| `/` | Главная — hero + секция популярных услуг (до 4 с `is_visible=1`, сортировка по `sort_order`) + футер. Остальные секции прототипа (о клинике, процесс, акция, отзывы) — статичная вёрстка из прототипа. |
| `/services` | Каталог услуг — сетка всех `is_visible=1` услуг (без фильтра и пагинации). |
| `/services/{slug}` | Страница конкретной услуги — hero с ценой/длительностью, табы «Описание/Как проходит/Показания/Противопоказания» (пока — одно поле `description`, остальные табы скрыть), CTA «Записаться». Блок «Мастера» и «Похожие услуги» в этой фазе не выводятся. |
| `/booking` (POST) | Обработчик заявки из модалки: валидация, сохранение в `bookings`, email админу, redirect на предыдущую страницу с флэш-сообщением об успехе/ошибке. |

## Админка
| Маршрут | Описание |
|---------|----------|
| `/admin/login` | Форма входа (email + пароль). POST проверяет учётку, стартует сессию, редирект на `/admin`. |
| `/admin/logout` | Разрушает сессию, редирект на `/admin/login`. |
| `/admin` | Дашборд — одна цифра: количество заявок всего + ссылка на таблицу заявок. |
| `/admin/services` | Таблица услуг (миниатюра, название, категория, длительность, цена, статус, действия). |
| `/admin/services/new` | Форма создания услуги (GET + POST). |
| `/admin/services/{id}/edit` | Форма редактирования (GET + POST). |
| `/admin/services/{id}/delete` | Удаление (POST, с подтверждением). |
| `/admin/bookings` | Таблица заявок (дата, имя, телефон, услуга, комментарий), сортировка по дате убыванию. |

## База данных
| Таблица | Поля |
|---------|------|
| `users` | id (PK), email (UNIQUE), password_hash, name, created_at |
| `services` | id (PK), title, slug (UNIQUE), category (TEXT, nullable), price_from (INTEGER), duration_min (INTEGER), description (TEXT), image (TEXT, nullable — имя файла в `assets/img/services/`), is_visible (INTEGER 0/1, default 1), sort_order (INTEGER, default 0), created_at, updated_at |
| `bookings` | id (PK), name, phone, service_id (INTEGER, nullable, FK → services.id ON DELETE SET NULL), comment (TEXT, nullable), created_at |

Начальные данные:
- Один админ в `users` (email/пароль задаются в скрипте инициализации БД)
- 6–8 демо-услуг в `services` (на основе прототипа) для сразу работающего каталога

## Прототипы

**Страницы:**
- `prototypes/home.html` → маршрут `/`
- `prototypes/services.html` → маршрут `/services`
- `prototypes/service.html` → маршрут `/services/{slug}`
- `prototypes/admin/login.html` → маршрут `/admin/login`
- `prototypes/admin/dashboard.html` → маршрут `/admin`
- `prototypes/admin/services.html` → маршрут `/admin/services` + форма создания/редактирования (модалка `service-form` в этом же прототипе → отдельные страницы `new`/`edit`)
- `prototypes/admin/bookings.html` → маршрут `/admin/bookings`

Вёрстку, CSS-классы и структуру разметки брать из прототипов напрямую. Если прототипа нет для какого-то состояния — придерживаться дизайн-системы (`prototypes/ui-design-system.html`).

**Ассеты прототипа (Phase 1 — обязательный шаг):**
Перед реализацией страниц скопировать:
- `prototypes/assets/css/` → `assets/css/`
- `prototypes/assets/js/` → `assets/js/`
- `prototypes/assets/img/` → `assets/img/`
- `prototypes/assets/libs/` → `assets/libs/` (Swiper для слайдера отзывов на главной)

## Файлы для создания

### Таск 1 — Инфраструктура, БД и админка

- [ ] Скопировать `prototypes/assets/css/` → `assets/css/`
- [ ] Скопировать `prototypes/assets/js/` → `assets/js/`
- [ ] Скопировать `prototypes/assets/img/` → `assets/img/`
- [ ] Скопировать `prototypes/assets/libs/` → `assets/libs/`
- [ ] `config/app.php` — определить `ROOT`, `HOST`, настройки сессии
- [ ] `config/database.php` — подключение SQLite через PDO
- [ ] `config/routes.php` — карта маршрутов
- [ ] `config/mail.php` — настройки SMTP/email администратора
- [ ] `database/init.sql` — схема таблиц + демо-данные
- [ ] `database/init.php` — скрипт инициализации БД из init.sql (одноразовый запуск)
- [ ] `app/core/db.php` — функция `db()` для получения PDO-инстанса
- [ ] `app/core/router.php` — простой диспетчер по URL
- [ ] `app/core/renderer.php` — `renderTemplate()`, `e()`, `formatPrice()`
- [ ] `app/core/helpers.php` — `redirectTo()`, `requireAuth()`, `requireNumericId()`, `requireFound()`, flash-сообщения
- [ ] `app/core/logger.php` — минимальное логирование ошибок в файл
- [ ] `app/models/users.php` — `findUserByEmail`, `verifyPassword`
- [ ] `app/models/services.php` — `getAll`, `getVisible`, `getPopular`, `getBySlug`, `getById`, `create`, `update`, `delete`
- [ ] `app/models/bookings.php` — `getAll`, `getCount`, `create`
- [ ] `app/validators/service.php` — валидация данных услуги (title, slug, цена, длительность)
- [ ] `app/validators/auth.php` — валидация email/пароля
- [ ] `app/services/image-upload.php` — загрузка и сохранение фото услуги
- [ ] `app/controllers/admin/index.php` — диспетчер админки (проверка авторизации)
- [ ] `app/controllers/admin/auth/login.php` — GET + POST логина
- [ ] `app/controllers/admin/auth/logout.php` — POST выхода
- [ ] `app/controllers/admin/dashboard.php` — главная админки
- [ ] `app/controllers/admin/services/list.php` — таблица услуг
- [ ] `app/controllers/admin/services/create.php` — форма создания (GET + POST)
- [ ] `app/controllers/admin/services/edit.php` — форма редактирования (GET + POST)
- [ ] `app/controllers/admin/services/delete.php` — удаление (POST)
- [ ] `app/controllers/admin/bookings/list.php` — таблица заявок
- [ ] `templates/partials/admin-header.tpl` — header админки (sidebar + topbar)
- [ ] `templates/partials/admin-footer.tpl`
- [ ] `templates/pages/admin/login.tpl`
- [ ] `templates/pages/admin/dashboard.tpl`
- [ ] `templates/pages/admin/services/list.tpl`
- [ ] `templates/pages/admin/services/form.tpl` — переиспользуется для new и edit
- [ ] `templates/pages/admin/bookings/list.tpl`
- [ ] `index.php` — точка входа (загружает config, вызывает router)

### Таск 2 — Публичная часть и приём заявок

- [ ] `app/controllers/public/home.php` — главная
- [ ] `app/controllers/public/services/list.php` — каталог
- [ ] `app/controllers/public/services/show.php` — страница услуги
- [ ] `app/controllers/public/booking/create.php` — POST обработчик заявки
- [ ] `app/validators/booking.php` — валидация имени, телефона, согласия
- [ ] `app/services/mail.php` — отправка email админу через PHP mail() или SMTP
- [ ] `templates/partials/header.tpl` — шапка публичной части
- [ ] `templates/partials/footer.tpl` — футер
- [ ] `templates/partials/booking-modal.tpl` — модалка записи (включается во все публичные шаблоны)
- [ ] `templates/pages/public/home.tpl`
- [ ] `templates/pages/public/services/list.tpl`
- [ ] `templates/pages/public/services/show.tpl`
- [ ] `config/routes.php` — добавить публичные маршруты

## Что НЕ входит в фазу

- Мастера (отдельная сущность, страница, привязка услуга↔мастер) — Phase 2
- Категории услуг как отдельная сущность с фильтром — Phase 2 (пока категория — свободный `text`-поле)
- Фильтры и пагинация в каталоге услуг
- Акции, отзывы, прайс-лист отдельной страницей
- Статусы заявок (new/handled/cancelled) и действия над ними в админке
- Editor.js (достаточно обычного `<textarea>`)
- SEO-мета для каждой страницы (одни общие `title`/`description` в header.tpl)
- Страницы ошибок 404 и 500 (хватит простого текстового ответа от router)
- Cookie-баннер, политика конфиденциальности, карта на контактах
- Личный кабинет клиента, SMS-уведомления, онлайн-запись с календарём

## Важные правила

- Следовать `docs/architecture-rules.md`
- Следовать `docs/app/ARCHITECTURE.md` для разбиения контроллеров и роутинга
- Следовать `docs/specs/` для PHP, JS, CSS, HTML
- SQL **только** в `app/models/`, логика — не в шаблонах
- Все строки из БД и `$_POST`/`$_GET` в шаблонах — через `e()`
- Числовые ID из URL — через `requireNumericId()`
- POST-действия всегда заканчиваются `redirectTo()` (PRG-паттерн)
- `/admin/*` маршруты защищаются `requireAuth()` в начале контроллера
- Пароли — только `password_hash()` / `password_verify()`, никакого plain-text
- Не трогать файлы вне раздела «Файлы для создания»

## Definition of Done

- [ ] БД создана, в ней есть 1 админ-пользователь и 6–8 демо-услуг
- [ ] Можно открыть `/` — видна главная с hero и популярными услугами из БД
- [ ] Можно открыть `/services` — виден полный каталог видимых услуг из БД
- [ ] Можно открыть `/services/{slug}` любой услуги — виден корректный контент (название, цена, длительность, описание)
- [ ] На любой публичной странице кнопка «Записаться» открывает модалку, форма отправляется, появляется флэш-сообщение об успехе
- [ ] После отправки заявки на email администратора приходит письмо с данными
- [ ] Заявка сохраняется в БД и видна в `/admin/bookings`
- [ ] По адресу `/admin/login` работает вход; при неверном пароле — ошибка; при верном — редирект на `/admin`
- [ ] Из админки можно создать новую услугу с фото, отредактировать её, скрыть (is_visible=0), удалить
- [ ] Новая услуга сразу появляется в публичном каталоге `/services`, скрытая — пропадает
- [ ] При выходе через `/admin/logout` доступ к `/admin/*` закрывается, `requireAuth` перекидывает на `/admin/login`
- [ ] Адаптивность работает: 320px, 768px, 1024px, 1440px — ничего не ломается, мобильное меню открывается
- [ ] В браузере в консоли нет JS-ошибок
