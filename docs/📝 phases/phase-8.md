# Phase 8 — Закрыть Минимальный тир

## Цель
После этой фазы администратор может через админку публиковать отзывы клиентов, управлять акциями (баннер на главной + отдельная страница «Акции») и редактировать настройки сайта (телефон, email, адрес, часы работы, соцсети) без правки кода. Плюс появляется страница 500 — продукт готов к продакшен-запуску как «Минимальный тир» шаблона.

## Порядок реализации
- **Таск 1 — Отзывы:** таблица `reviews`, модель, валидатор, админ-CRUD `/admin/reviews`, подгрузка видимых отзывов в слайдер на главной (замена статики).
- **Таск 2 — Акции:** таблица `promos`, модель, валидатор, сервис загрузки фото акции, админ-CRUD `/admin/promos`, баннер активной акции на главной + страница `/promo` со всеми активными.
- **Таск 3 — Настройки сайта + страница 500:** таблица `site_settings` (key/value), модель, админ-страница `/admin/settings` с единой формой, использование настроек в header/footer/contacts; страница 500 + базовый exception-handler в `app/core/error-logger.php`.

## Публичная часть
| Маршрут | Описание |
|---------|----------|
| `/` | **Обновить:** слайдер отзывов читает `getVisibleReviews()`; баннер акции — берёт активную `getActivePromo()` (если нет — блок скрыт). |
| `/promo` | **Новое.** Страница со всеми активными акциями (сетка карточек). Если активных нет — placeholder «Сейчас акций нет». |
| `/contacts` | **Обновить:** адрес, телефон, email, часы работы, Instagram/Telegram ссылки берутся из `site_settings`. |
| `templates/partials/header.tpl`, `footer.tpl` | **Обновить:** номер телефона и часы работы читаются из настроек. |
| Страница 500 | **Новое.** При необработанном Exception в любом контроллере — рендер `templates/pages/500.tpl` с HTTP 500. |

## Админка
| Маршрут | Описание |
|---------|----------|
| `/admin/reviews` | Таблица отзывов (автор, инициалы/аватар, текст-превью, услуга, порядок, статус). |
| `/admin/reviews/create` + `/edit` + `/delete` | Стандартный CRUD. |
| `/admin/promos` | Таблица акций (название, бейдж, статус, порядок, фото). |
| `/admin/promos/create` + `/edit` + `/delete` | Стандартный CRUD с загрузкой фото. |
| `/admin/settings` | Форма с полями: `site_phone`, `site_email`, `site_address`, `site_hours`, `instagram_url`, `telegram_url`. GET — предзаполнено, POST — сохраняет все поля разом, flash. |
| `/admin` | **Обновить:** добавить пункты «Отзывы», «Акции», «Настройки» в сайдбар; плитки на дашборде можно не трогать. |

## База данных
| Таблица | Поля |
|---------|------|
| `reviews` | id (PK), author_name TEXT NOT NULL, author_initials TEXT NOT NULL DEFAULT '', text TEXT NOT NULL, service_mention TEXT NOT NULL DEFAULT '', sort_order INTEGER DEFAULT 0, is_visible INTEGER DEFAULT 1, created_at, updated_at |
| `promos` | id (PK), title TEXT NOT NULL, badge_text TEXT NOT NULL DEFAULT 'Акция', text TEXT NOT NULL, cta_text TEXT NOT NULL DEFAULT 'Записаться', image TEXT NULL, is_active INTEGER DEFAULT 1, sort_order INTEGER DEFAULT 0, created_at, updated_at |
| `site_settings` | key TEXT PRIMARY KEY, value TEXT NOT NULL DEFAULT '' |

**Начальные данные (seeds):**
- 6 отзывов (из статики прототипа)
- 1 акция («Дарим 10% на первую процедуру»)
- 6 настроек: `site_phone`, `site_email`, `site_address`, `site_hours`, `instagram_url`, `telegram_url` — с дефолтными значениями LUMINA

Миграции не используем — `init.php` пересоздаёт БД.

## Прототипы

**Страницы:**
- `prototypes/home.html` строка 280 — блок `.promo-card` для акции, строка 296 — блок `.reviews-slider` для отзывов. Разметку берём оттуда.
- Отдельного прототипа для `/promo` **нет** — используем сетку карточек по дизайн-системе (`.card-grid card-grid--3` с `.promo-card`-подобными ячейками).
- Для админ-страниц CRUD отзывов и акций отдельных прототипов **нет** — собираем по аналогии с `admin/services.html`.
- Для `/admin/settings` прототипа нет — простая форма из `.form-field` + `.input`.
- Для страницы 500 — простая вёрстка по аналогии с `templates/pages/404.tpl`.

Вёрстку и классы брать из прототипов. CSS прямо под Phase 8 не создаём — все нужные блоки (`.service-card`, `.promo-card`, `.reviews-slider`, `.form-field`) уже в `assets/css/`.

## Файлы для создания

### Таск 1 — Отзывы

**БД:**
- [ ] `database/schema.sql` — **обновить**: таблица `reviews` + индекс `idx_reviews_sort_order`
- [ ] `database/seeds.sql` — **обновить**: 6 демо-отзывов из прототипа
- [ ] `database/init.php` — обновить сводку

**Модель и валидатор:**
- [ ] `app/models/review.php` — `getAllReviews`, `getVisibleReviews`, `getReviewById`, `countReviews`, `createReview`, `updateReview`, `deleteReview`
- [ ] `app/validators/review.php` — `validateReviewData` (author_name 2–100, text 10–1000, service_mention до 100, sort_order число)

**Контроллеры:**
- [ ] `app/controllers/admin/reviews.php` — list/create/edit/delete (по образцу `admin/categories.php`)
- [ ] `app/controllers/admin/_router.php` — **обновить**: ветка `reviews`
- [ ] `app/controllers/home.php` — **обновить**: подключить `app/models/review.php`, передавать `$reviews = getVisibleReviews()` в шаблон

**Шаблоны:**
- [ ] `templates/pages/admin/reviews/list.tpl` — таблица отзывов
- [ ] `templates/pages/admin/reviews/form.tpl` — общая create/edit
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Отзывы»
- [ ] `templates/pages/home.tpl` — **обновить**: блок отзывов рендерит `$reviews` в цикле (если пусто — секция скрыта)

### Таск 2 — Акции

**БД:**
- [ ] `database/schema.sql` — **обновить**: таблица `promos` + `idx_promos_is_active`, `idx_promos_sort_order`
- [ ] `database/seeds.sql` — **обновить**: 1 демо-акция
- [ ] `database/init.php` — обновить сводку

**Модель и валидатор:**
- [ ] `app/models/promo.php` — `getAllPromos`, `getActivePromos`, `getActivePromo` (одна — для баннера), `getPromoById`, `countPromos`, `createPromo`, `updatePromo`, `deletePromo`
- [ ] `app/validators/promo.php` — `validatePromoData` (title 2–200, badge_text до 50, text 5–1000, cta_text до 100, sort_order число)

**Сервис:**
- [ ] `app/services/image-upload.php` — **обновить**: `savePromoImage`, `deletePromoImageFile` по образцу service/specialist
- [ ] `uploads/promos/.gitkeep` — создать

**Контроллеры:**
- [ ] `app/controllers/admin/promos.php` — list/create/edit/delete с загрузкой фото
- [ ] `app/controllers/admin/_router.php` — **обновить**: ветка `promos`
- [ ] `app/controllers/promo.php` — публичный — `/promo`, рендерит все активные акции
- [ ] `config/routes.php` — **обновить**: маршрут `promo`
- [ ] `app/controllers/home.php` — **обновить**: `getActivePromo()` → `$activePromo` в шаблон

**Шаблоны:**
- [ ] `templates/pages/admin/promos/list.tpl` — таблица
- [ ] `templates/pages/admin/promos/form.tpl` — create/edit с загрузкой фото
- [ ] `templates/pages/promo.tpl` — публичная страница со всеми акциями
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Акции»
- [ ] `templates/pages/home.tpl` — **обновить**: блок акции берёт `$activePromo` (title, badge, text, image, cta_text)

### Таск 3 — Настройки сайта + страница 500

**БД:**
- [ ] `database/schema.sql` — **обновить**: таблица `site_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL DEFAULT '')`
- [ ] `database/seeds.sql` — **обновить**: 6 записей с дефолтами LUMINA
- [ ] `database/init.php` — обновить сводку

**Модель:**
- [ ] `app/models/settings.php` — `getAllSettings(): array` (ключ→значение), `getSetting(string $key, string $default = ''): string`, `setSetting(string $key, string $value): void`, `setSettings(array $pairs): void` (транзакция)

**Валидатор:**
- [ ] `app/validators/settings.php` — `validateSettingsData` (phone до 50, email валидный, address до 200, hours до 100, URL-поля — basic check)

**Контроллеры:**
- [ ] `app/controllers/admin/settings.php` — GET (форма с текущими значениями) + POST (валидация, `setSettings`, flash)
- [ ] `app/controllers/admin/_router.php` — **обновить**: ветка `settings`

**Шаблоны:**
- [ ] `templates/pages/admin/settings/form.tpl` — форма
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Настройки»

**Публичка — читать из настроек:**
- [ ] `templates/partials/header.tpl` — **обновить**: телефон + часы из `getSetting('site_phone')`, `getSetting('site_hours')`
- [ ] `templates/partials/footer.tpl` — **обновить**: адрес, телефон, email, соцсети
- [ ] `templates/pages/contacts.tpl` — **обновить**: блок инфо + iframe-карта (адрес из настроек, координаты пока хардкод)
- [ ] `app/controllers/home.php`, `services.php`, `specialists.php`, `contacts.php`, `policy.php`, `terms.php`, `promo.php` — **обновить**: подключать `app/models/settings.php` и передавать `$siteSettings = getAllSettings()` в шаблон

### Страница 500

- [ ] `templates/pages/500.tpl` — создать (по образцу 404, текст «Что-то пошло не так, попробуйте позже»)
- [ ] `app/core/error-logger.php` — **обновить**: при необработанном Throwable → `http_response_code(500)` + `require ROOT . 'app/controllers/not-found.php'` **или** отдельный рендерер; текущий error-handler уже ловит, но не рендерит красивую страницу — нужно добавить
- [ ] Можно: `app/controllers/server-error.php` — отдельный контроллер (`renderTemplate('pages/500.tpl', ...)`) чтобы error-handler вызывал его

## Что НЕ входит в фазу

- Фронт-форма оставления отзыва клиентом (через модалку) — отложено, пока используем админ-публикацию (как скриншоты с карт)
- Модерация отзывов (одобрить/отклонить) — у отзывов только `is_visible`
- Ответы на отзывы от админа — не делаем
- Загрузка аватара клиента для отзыва — используем инициалы (как в прототипе)
- Автоматическое проставление даты обновления цен из акций в каталоге услуг — не делаем
- Срок действия акции (даты начала/окончания) — только ручной флаг `is_active`
- Push-уведомления об активной акции при входе — не делаем
- SEO-мета (title/description) редактируемые — следующая фаза, если понадобится
- Генерация 2x-версий изображений и ресайз — следующая фаза
- Админ-правка юр. текстов `/policy`, `/terms` — не делаем, остаются в шаблонах
- Страница «О клинике» отдельная — не делаем (блок остаётся на главной)
- Прайс-лист одной страницей — не делаем
- Личный кабинет клиента, SMS, онлайн-оплата, календарь — Премиум тир

## Важные правила

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- SQL **только** в `app/models/`
- Константа `allVisibleSpecialists` в публичных контроллерах — продолжаем прокидывать (нужна модалке заявки)
- Миграции через `init.php` — пересоздание БД
- `site_settings` обновляется транзакцией в `setSettings` (DELETE + INSERT, или UPSERT через `INSERT OR REPLACE`)
- Загрузка фото акции — только JPG/PNG, валидация через `validateUploadedImage()`
- В футере и шапке телефон читается как `e(getSetting('site_phone', '+7 (495) 123-45-67'))` — с дефолтом на случай пустой БД
- Пункты «Отзывы», «Акции», «Настройки» в сайдбаре админки группируются после существующих или в отдельном блоке — на усмотрение
- Страница 500 — простая, не трогает ни БД, ни model'и, рендерит только HTML с базовым header/footer (или без них, если footer сам может упасть)
- Не создавать новые CSS-блоки; вся вёрстка через существующие классы
- Не трогать файлы вне Scope

## Definition of Done

### Таск 1 — Отзывы
- [ ] `/admin/reviews` — таблица с 6 демо-отзывами
- [ ] CRUD работает: create, edit, delete
- [ ] На главной слайдер отзывов отображает `is_visible=1` отзывы
- [ ] Скрытый отзыв (`is_visible=0`) не отображается
- [ ] Если отзывов нет — секция «Отзывы» на главной скрыта

### Таск 2 — Акции
- [ ] `/admin/promos` — таблица, CRUD с загрузкой фото работает
- [ ] На главной виден баннер активной акции (одна, по минимальному `sort_order`)
- [ ] Если активных акций нет — баннер на главной скрыт
- [ ] `/promo` открывается, видны все активные акции сеткой
- [ ] Если активных нет — текст-плейсхолдер

### Таск 3 — Настройки + 500
- [ ] `/admin/settings` открывается, форма предзаполнена из БД
- [ ] POST сохраняет значения, flash «Настройки обновлены», редирект на `/admin/settings`
- [ ] Шапка показывает телефон и часы из настроек
- [ ] Футер показывает адрес, телефон, email, иконки соцсетей
- [ ] `/contacts` показывает всё то же из настроек
- [ ] Если в настройках пусто — используются дефолты
- [ ] Страница 500: ввести `throw new \Exception('test')` в любой контроллер → HTTP 500, рендер `pages/500.tpl`

### Регрессии
- [ ] Все роуты Phase 1–7 работают
- [ ] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings
- [ ] Адаптив 320/768/1024/1440 — ничего не ломается
- [ ] Все изменённые страницы (home, contacts, header, footer) используют новые настройки корректно
