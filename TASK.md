# Current Task

## Current phase
Phase 1 — Услуги и заявки

## Task
Таск 1 — Инфраструктура, БД и админка: подготовить ассеты и БД, реализовать логин администратора, CRUD услуг и просмотр таблицы заявок.

## Scope

### Копирование ассетов прототипа (обязательный первый шаг Phase 1)
- [ ] Скопировать `prototypes/assets/css/` → `assets/css/`
- [ ] Скопировать `prototypes/assets/js/` → `assets/js/`
- [ ] Скопировать `prototypes/assets/img/` → `assets/img/`
- [ ] Скопировать `prototypes/assets/libs/` → `assets/libs/`

### База данных
- [ ] `database/schema.sql` — таблицы `services` и `bookings`
- [ ] `database/seeds.sql` — 6–8 демо-услуг на основе прототипа (`prototypes/services.html`)
- [ ] `database/init.php` — одноразовый CLI/WEB-скрипт: создаёт `database/database.sqlite`, применяет schema и seeds

### Модели
- [ ] `app/models/service.php` — `getAllServices`, `getVisibleServices`, `getPopularServices(int $limit)`, `getServiceBySlug(string $slug)`, `getServiceById(int $id)`, `createService(array $data): int`, `updateService(int $id, array $data): void`, `deleteService(int $id): void`, `generateServiceSlug(string $title): string`, `makeUniqueServiceSlug(string $base, ?int $excludeId = null): string`
- [ ] `app/models/booking.php` — `getAllBookings(): array`, `countBookings(): int` (пригодится дашборду сейчас, create — в Task 2)

### Валидаторы
- [ ] `app/validators/service.php` — `validateServiceData(array $post): array` (title, price_from, duration_min, description; возвращает массив ошибок)
- [ ] `app/validators/auth.php` — `validateLoginData(array $post): array`

### Сервисы
- [ ] `app/services/image-upload.php` — `validateUploadedImage(array $file): ?string`, `saveServiceImage(array $file, int $serviceId): string|false`, `deleteServiceImageFile(string $filename): void`. Файлы в `uploads/services/`.

### Контроллеры — auth
- [ ] `app/controllers/auth/login.php` — GET (форма) + POST (проверка через `password_verify` c `ADMIN_PASSWORD_HASH`, `$_SESSION['is_admin'] = true`, redirect на `/admin`)
- [ ] `app/controllers/auth/logout.php` — только POST, разрушает сессию, redirect на `/admin/login`

### Контроллеры — admin
- [ ] `app/controllers/admin/_router.php` — **переписать**: диспетчер по `$segments[1]` → `login` | `logout` (без auth), затем `requireAuth()`, после — `dashboard` | `services` | `bookings`. Удалить ссылки на `products`.
- [ ] `app/controllers/admin/dashboard.php` — **переписать**: количество услуг и количество заявок из БД
- [ ] `app/controllers/admin/services.php` — list / create / edit / delete (структура как в текущем `products.php`-примере: ветки `$rawAction = $segments[2] ?? 'list'`, numeric-id в segments[2])
- [ ] `app/controllers/admin/bookings.php` — только list (сортировка по `created_at DESC`)

### Контроллер 404
- [ ] `app/controllers/not-found.php` — простой рендер `pages/404.tpl` с кодом 404

### Шаблоны
- [ ] `templates/partials/admin-header.tpl` — DOCTYPE, head, `<body class="admin">`, `<div class="admin__layout">`, `<aside class="admin-sidebar">` (из прототипа `prototypes/admin/dashboard.html`), `<section class="admin__content">`, `<header class="admin__topbar">`, открыть `<main class="admin__page">`. Читает `$pageTitle`, `$activeNav` (`dashboard` | `services` | `bookings`).
- [ ] `templates/partials/admin-footer.tpl` — закрытие `<main>`, `</section>`, `</div>`, подключение `<script type="module" src="<?= HOST ?>assets/js/main.js">`, закрытие body/html
- [ ] `templates/pages/auth/login.tpl` — на основе `prototypes/admin/login.html` (поле логина — обычный text вместо email, т.к. хранится `ADMIN_LOGIN`)
- [ ] `templates/pages/admin/dashboard.tpl` — на основе `prototypes/admin/dashboard.html`. Выводит 2 `stat-card`: «Услуг» и «Заявок всего», ссылка «Все заявки →». Блок с ближайшими записями и загрузкой мастеров **в Task 1 не делаем** (нет данных).
- [ ] `templates/pages/admin/services/list.tpl` — на основе `prototypes/admin/services.html` (таблица, фильтр-плейсхолдер, кнопка «Добавить услугу» ведёт на `/admin/services/create`, экшны редактировать/удалить через POST-форму с `confirm()`)
- [ ] `templates/pages/admin/services/form.tpl` — на основе модалки `service-form` из того же прототипа: поля title, category, duration_min, price_from, description (textarea), image (file + превью текущего), чекбоксы `is_visible`, число `sort_order`. Общая для создания и редактирования — переменные `$service` (nullable) и `$errors`, `$input`.
- [ ] `templates/pages/admin/bookings/list.tpl` — на основе `prototypes/admin/bookings.html`. В Task 1 оставить только таблицу с колонками Дата/время, Имя, Телефон, Услуга, Комментарий (без фильтров и статус-табов — они на Task 2 не планируются вовсе, они в Phase 2+).
- [ ] `templates/pages/404.tpl` — минимальная 404-страница с подключением `partials/header.tpl`, но т.к. публичного header ещё нет — просто самостоятельный HTML с базовой разметкой и ссылкой на главную

### Конфиг и роутинг
- [ ] `config/routes.php` — проверить, что `admin` уже замаплен на `app/controllers/admin/_router.php` (если это так — оставить как есть; публичные маршруты не добавлять, они в Task 2)

### Удаление устаревших файлов (из предыдущего проекта)
- [ ] `app/controllers/admin/products.php` — удалить
- [ ] Любые упоминания `products` / `ProductModel` / `addProductImage` / `getProductImages` в скелете — удалить/заменить

### Создание служебных каталогов
- [ ] `uploads/services/` — папка для фото услуг (с `.gitkeep`)

## Out of scope

- Публичная часть сайта: главная (`/`), каталог услуг (`/services`), страница услуги (`/services/{slug}`), модалка записи, POST `/booking` — **Task 2**
- `templates/partials/header.tpl`, `footer.tpl`, `booking-modal.tpl` — **Task 2**
- `app/models/booking.php` — функция `createBooking` — **Task 2** (в Task 1 только чтение)
- `app/validators/booking.php` — **Task 2**
- `app/services/mail.php` (email администратору о новой заявке) — **Task 2**
- Таблица `users` — админ хранится в константах `config/app.php`, отдельная таблица не создаётся
- Мастера, акции, отзывы, прайс-лист, Editor.js, карта, cookie-баннер
- Статусы заявок (new/handled/cancelled) и действия в админке над заявками
- Фильтры/пагинация в админ-таблицах
- Фильтры/пагинация в публичных каталогах (их пока нет)
- Генерация 2x-версий изображений
- SEO-мета в админке

## Acceptance criteria

- [ ] В `assets/` есть все файлы из `prototypes/assets/` (css, js, img, libs), главная страница админки корректно подгружает стили и JS
- [ ] Выполнение `php database/init.php` создаёт `database/database.sqlite`, применяет schema и seeds; при повторном запуске не падает (можно просто пересоздавать файл)
- [ ] В БД после инициализации: 2 таблицы (`services`, `bookings`) и 6–8 демо-услуг с заполненными `title`, `slug`, `category`, `price_from`, `duration_min`, `description`, `is_visible=1`
- [ ] Прямой заход на `/admin` без сессии → редирект на `/admin/login`
- [ ] На `/admin/login`: при вводе `admin/admin` (дефолт из `config/app.php`) — редирект на `/admin`; при неверном пароле — остаёмся на форме + flash-ошибка
- [ ] `/admin` показывает дашборд с 2 цифрами: количество услуг и количество заявок
- [ ] `/admin/services` — таблица всех услуг (видимых и скрытых), с миниатюрой, названием, категорией, длительностью, ценой, статусом-бейджем и экшнами
- [ ] `/admin/services/create` (GET) — отрисовывает пустую форму; (POST) — при валидных данных создаёт запись, загружает фото в `uploads/services/`, редирект на `/admin/services` с flash «Услуга добавлена»; при ошибках — форма с подсветкой полей
- [ ] `/admin/services/{id}/edit` — предзаполненная форма, обновление работает, можно заменить фото
- [ ] `/admin/services/{id}/delete` — только POST, удаляет запись и файл фото, flash «Услуга удалена», редирект на список. Удаление с несуществующим id → 404
- [ ] `/admin/bookings` — таблица заявок, в Task 1 она пустая (данных пока нет), пустое состояние обработано текстом «Заявок пока нет»
- [ ] `/admin/logout` (POST) — разрушает сессию, редирект на `/admin/login`
- [ ] Любой несуществующий URL (`/foobar`, `/admin/foobar`) — возвращает HTTP 404 и рендерит `pages/404.tpl`
- [ ] В браузере нет PHP-warning'ов и JS-ошибок в консоли
- [ ] Загрузка фото: валидация типа (jpg/png) и размера (≤5 МБ), имя файла санитизируется

## Important rules

- Следовать `docs/project-structure.md` и `docs/app/ARCHITECTURE.md` (разделение по слоям, PRG-паттерн)
- Следовать `docs/app/router.md` (безопасная работа с `$segments`, обязательный `return;` после include, `requireAuth()` до защищённых маршрутов)
- Следовать `docs/app/templates.md` (вызов `renderTemplate()`, `e()` для всех строк, `(int)` для чисел, `formatPrice()` для цен, `HOST` для ссылок, `ROOT` для `require`/`include`)
- Следовать `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- Следовать `docs/security-rules.md`: валидация в `app/validators/`, экранирование в шаблонах, пароли только через `password_hash`/`password_verify`, файлы загружаются только после `validateUploadedImage()`
- SQL только в `app/models/`. Логика не в шаблонах. Редиректов/сервисных вызовов в шаблонах нет.
- POST-действия всегда заканчиваются `redirectTo(...)` (PRG)
- Все мутирующие действия (create/update/delete/logout) — только POST
- Все строки из БД и `$_POST` в шаблонах — через `e()`
- Числовые ID из URL — через `requireNumericId()`; проверка существования записи — через `requireFound()`
- Шаблоны admin берут разметку, классы и структуру **напрямую из прототипов** `prototypes/admin/*.html` — свои классы не выдумывать
- CSS и JS **не править** в этой задаче — они приходят из прототипа копированием; любые правки стилей/скриптов — отдельным таском
- Не трогать файлы вне Scope
