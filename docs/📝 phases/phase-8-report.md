# Phase 8 — Закрыть Минимальный тир

**Дата:** 2026-12-19

---

## Что сделано

- Добавлена сущность `reviews` с админ-CRUD `/admin/reviews`; слайдер на главной теперь читает `getVisibleReviews()` вместо статики, а при пустой выборке секция «Отзывы» целиком скрывается.
- Добавлена сущность `promos` с загрузкой фото через `savePromoImage` и админ-CRUD `/admin/promos`; на главной баннер активной акции формируется из `getActivePromo()`, а на новой странице `/promo` рендерятся все активные акции.
- Добавлена таблица `site_settings` (key/value) и админ-страница `/admin/settings` с единой формой: телефон, email, адрес, часы работы, Instagram/Telegram URL.
- `templates/partials/header.tpl`, `footer.tpl` и страница `/contacts` читают контактные данные через `getSetting()`, иконки соцсетей скрываются при пустых URL.
- Создана страница 500: `templates/pages/500.tpl` + `app_render_500()` в `error-logger.php`, которая чистит буферы вывода и рендерит самодостаточный шаблон при любом Throwable или фатальной ошибке.
- Админ-сайдбар пополнился тремя пунктами («Отзывы», «Акции», «Настройки») после существующих «Обращений».

---

## Кратко

После Phase 8 админ может через интерфейс управлять тремя раздельными разделами — отзывами клиентов, акциями с фото и настройками сайта — без необходимости править шаблоны или БД руками. Главная страница и `/contacts` больше не содержат захардкоженного телефона, адреса и часов работы: всё читается из `site_settings` с дефолтами на случай пустой БД. Если в коде прилетит необработанный Throwable, пользователь увидит аккуратную страницу 500 в стилистике 404, а в `storage/logs/errors-YYYY-MM-DD.log` появится запись с trace. Это и есть минимально полный шаблон, готовый к продакшен-запуску.

---

## Описание проблемы

До этой фазы отзывы на главной жили статикой в `home.tpl`, акционный баннер был захардкожен, а контактные данные (телефон, адрес, email, часы работы) дублировались в `header.tpl`, `footer.tpl` и `contacts.tpl`. Любое изменение требовало правки кода, а значит — выката. Отдельная страница `/promo` не существовала. При необработанном исключении пользователь видел голую строку `Internal Server Error`, без брендинга и без понятного объяснения.

---

## Схема решения

Фаза реализована в три независимых таска, каждый проходил по одному шаблону: БД → модель + валидатор → контроллер → шаблоны → публика → ручная проверка.

- **Таск 1 — Отзывы.** Таблица `reviews` (author_name, author_initials, text, service_mention, sort_order, is_visible), модель `app/models/review.php` с методами `getAllReviews`, `getVisibleReviews`, `getReviewById`, `createReview`, `updateReview`, `deleteReview`. Админ-CRUD скопирован по паттерну `admin/categories.php`. В `home.tpl` статические `.testimonial-card` заменены на `foreach ($reviews as $rv)` внутри условия `if (!empty($reviews))` — пустой Swiper никогда не рендерится.
- **Таск 2 — Акции.** Таблица `promos` с полем `image` и флагом `is_active`. Модель отдаёт `getActivePromos()` (массив — для `/promo`) и отдельный `getActivePromo()` (одна по минимальному `sort_order` — для баннера). Загрузка фото через существующий `app/services/image-upload.php`, куда добавлены `PROMO_IMAGE_DIR`, `savePromoImage`, `deletePromoImageFile` по образцу service/specialist. Публичная страница `/promo` — сетка `.card-grid.card-grid--2` с `.promo-card`.
- **Таск 3 — Настройки + 500.** Таблица `site_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL DEFAULT '')`. Модель `app/models/settings.php` подключается глобально в `index.php`, чтобы `getSetting()` был доступен в любом шаблоне без прокидывания через `renderTemplate()`. `getAllSettings()` кэшируется в статической переменной на время запроса. `setSettings()` использует `INSERT OR REPLACE` в транзакции. Для `tel:` href добавлен хелпер `telHref()` в `app/core/helpers.php`. Страница 500 — самодостаточный `templates/pages/500.tpl` без подключения header/footer (там flash, cookies, модалки — всё что может упасть повторно), а `app_render_500()` в error-handler чистит `ob_get_level()` перед рендером.

Отклонения от плана:
- Ссылка «Акции» в футере переведена с якоря `#promo` на отдельный роут `/promo`, т.к. якорь не существует на внутренних страницах (мелкая регрессия исправлена попутно).
- При подключении `settings.php` всплыл конфликт имен: `require` в `admin/settings.php` пытался повторно включить уже глобально подключённую модель — заменил на `require_once` (единственная правка после ручной проверки).

---

## Затронутые файлы

| Файл | Изменение |
|------|-----------|
| `database/schema.sql` | Изменён — добавлены таблицы `reviews`, `promos`, `site_settings` с индексами |
| `database/seeds.sql` | Изменён — 6 отзывов, 1 акция, 6 дефолтов настроек |
| `database/init.php` | Изменён — сводка по новым таблицам |
| `app/models/review.php` | Создан — CRUD + `getVisibleReviews` |
| `app/models/promo.php` | Создан — CRUD + `getActivePromo`/`getActivePromos` |
| `app/models/settings.php` | Создан — `getAllSettings` с кэшем, `getSetting`, `setSetting`, `setSettings` |
| `app/validators/review.php` | Создан — `validateReviewData` |
| `app/validators/promo.php` | Создан — `validatePromoData` |
| `app/validators/settings.php` | Создан — `validateSettingsData` (email, URL) |
| `app/services/image-upload.php` | Изменён — `PROMO_IMAGE_DIR`, `savePromoImage`, `deletePromoImageFile` |
| `app/controllers/admin/reviews.php` | Создан — list/create/edit/delete |
| `app/controllers/admin/promos.php` | Создан — list/create/edit/delete с фото |
| `app/controllers/admin/settings.php` | Создан — GET/POST |
| `app/controllers/admin/_router.php` | Изменён — ветки `reviews`, `promos`, `settings` |
| `app/controllers/promo.php` | Создан — публичная страница `/promo` |
| `app/controllers/home.php` | Изменён — передаёт `$reviews` и `$activePromo` |
| `app/core/helpers.php` | Изменён — хелпер `telHref()` |
| `app/core/error-logger.php` | Изменён — `app_render_500()` вместо `echo 'Internal Server Error'` |
| `config/routes.php` | Изменён — маршрут `promo` |
| `index.php` | Изменён — глобальное подключение `app/models/settings.php` |
| `templates/pages/admin/reviews/list.tpl` | Создан |
| `templates/pages/admin/reviews/form.tpl` | Создан |
| `templates/pages/admin/promos/list.tpl` | Создан |
| `templates/pages/admin/promos/form.tpl` | Создан — с загрузкой фото и чекбоксом `remove_image` |
| `templates/pages/admin/settings/form.tpl` | Создан |
| `templates/partials/admin-header.tpl` | Изменён — пункты «Отзывы», «Акции», «Настройки» |
| `templates/pages/home.tpl` | Изменён — цикл `$reviews`, динамический баннер `$activePromo` с условиями |
| `templates/pages/promo.tpl` | Создан — сетка активных акций + placeholder |
| `templates/partials/header.tpl` | Изменён — телефон и часы из `getSetting()` |
| `templates/partials/footer.tpl` | Изменён — адрес, телефон, email, иконки соцсетей из настроек |
| `templates/pages/contacts.tpl` | Изменён — блок «Салон LUMINA» из настроек |
| `templates/pages/500.tpl` | Создан — самодостаточный шаблон |
| `uploads/promos/.gitkeep` | Создан |

---

## Acceptance criteria

### Таск 1 — Отзывы
- [x] `/admin/reviews` — таблица с 6 демо-отзывами
- [x] CRUD работает: create, edit, delete
- [x] На главной слайдер отзывов отображает `is_visible=1` отзывы
- [x] Скрытый отзыв (`is_visible=0`) не отображается
- [x] Если отзывов нет — секция «Отзывы» на главной скрыта

### Таск 2 — Акции
- [x] `/admin/promos` — таблица, CRUD с загрузкой фото работает
- [x] На главной виден баннер активной акции (одна, по минимальному `sort_order`)
- [x] Если активных акций нет — баннер на главной скрыт
- [x] `/promo` открывается, видны все активные акции сеткой
- [x] Если активных нет — текст-плейсхолдер

### Таск 3 — Настройки + 500
- [x] `/admin/settings` открывается, форма предзаполнена из БД
- [x] POST сохраняет значения, flash «Настройки обновлены», редирект на `/admin/settings`
- [x] Шапка показывает телефон и часы из настроек
- [x] Футер показывает адрес, телефон, email, иконки соцсетей
- [x] `/contacts` показывает всё то же из настроек
- [x] Если в настройках пусто — используются дефолты
- [x] Страница 500: ввести `throw new \Exception('test')` в любой контроллер → HTTP 500, рендер `pages/500.tpl`

### Регрессии
- [x] Все роуты Phase 1–7 работают
- [x] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings
- [x] Адаптив 320/768/1024/1440 — ничего не ломается
- [x] Все изменённые страницы (home, contacts, header, footer) используют новые настройки корректно
