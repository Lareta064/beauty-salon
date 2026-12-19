# Current Task

## Current phase
Phase 8 — Закрыть Минимальный тир

## Task
Таск 1 — Отзывы: сущность `reviews` с 6 демо-отзывами из прототипа, модель + валидатор, админ-CRUD `/admin/reviews`, подгрузка `is_visible=1` отзывов в существующий слайдер на главной (замена статики).

## Scope

### База данных
- [ ] `database/schema.sql` — **обновить**: таблица `reviews (id PK, author_name TEXT NOT NULL, author_initials TEXT NOT NULL DEFAULT '', text TEXT NOT NULL, service_mention TEXT NOT NULL DEFAULT '', sort_order INTEGER DEFAULT 0, is_visible INTEGER DEFAULT 1, created_at, updated_at)` + `idx_reviews_sort_order`, `idx_reviews_is_visible`
- [ ] `database/seeds.sql` — **обновить**: 6 демо-отзывов (авторы/инициалы/тексты/услуги из статики в `home.tpl` — Анна П./АП, Мария К./МК, Екатерина В./ЕВ, Ольга С./ОС, Ирина Л./ИЛ, Татьяна К./ТК)
- [ ] `database/init.php` — обновить сводку (добавить `reviews`)

### Модель
- [ ] `app/models/review.php` — создать:
  - `getAllReviews(): array` — ORDER BY sort_order ASC, id ASC
  - `getVisibleReviews(): array` — WHERE is_visible = 1, ORDER BY sort_order ASC, id ASC
  - `getReviewById(int $id): array|false`
  - `countReviews(): int`
  - `createReview(array $data): int`
  - `updateReview(int $id, array $data): void`
  - `deleteReview(int $id): void`

### Валидатор
- [ ] `app/validators/review.php` — `validateReviewData(array $post): array`:
  - `author_name`: обязательно, 2–100 символов
  - `author_initials`: обязательно, 1–4 символа
  - `text`: обязательно, 10–1000 символов
  - `service_mention`: опционально, до 100 символов
  - `sort_order`: число

### Контроллеры
- [ ] `app/controllers/admin/reviews.php` — list/create/edit/delete в одном файле (по образцу `admin/categories.php` — простая сущность без фото)
- [ ] `app/controllers/admin/_router.php` — **обновить**: добавить ветку `'reviews' => require ROOT . 'app/controllers/admin/reviews.php'`
- [ ] `app/controllers/home.php` — **обновить**: подключить `require ROOT . 'app/models/review.php'`, добавить `$reviews = getVisibleReviews()` в renderTemplate

### Шаблоны admin
- [ ] `templates/pages/admin/reviews/list.tpl` — таблица: Автор, Инициалы, Текст (обрезка до 80 символов + `title`), Услуга, Порядок, Статус-бейдж, Действия. Пустое состояние.
- [ ] `templates/pages/admin/reviews/form.tpl` — общая create/edit: author_name, author_initials (maxlength=4), text (textarea), service_mention, sort_order, is_visible (toggle)
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Отзывы» в сайдбаре после «Обращения»; `$activeNav === 'reviews'`

### Шаблоны public
- [ ] `templates/pages/home.tpl` — **обновить**: секцию `.section.reviews` обернуть в `<?php if (!empty($reviews)): ?>`; внутри `.swiper-wrapper` заменить статичные `<article class="swiper-slide testimonial-card">` на `<?php foreach ($reviews as $rv): ?>` цикл с полями `$rv['text']`, `$rv['author_initials']`, `$rv['author_name']`, `$rv['service_mention']`

## Out of scope

- Акции — **Таск 2** этой фазы
- Настройки сайта + страница 500 — **Таск 3** этой фазы
- Фронт-форма оставления отзыва клиентом — отложено; публикация только через админку (как скриншоты с карт)
- Модерация отзывов (одобрить/отклонить) — только флаг `is_visible`
- Ответы админа на отзывы — не делаем
- Загрузка фото/аватара клиента — используем инициалы (как в прототипе)
- Рейтинг-звёзды — не делаем, прототип их не содержит
- Дата отзыва публично — не показываем (внутри БД `created_at` есть, наружу не выводим)
- Админка услуг/мастеров/категорий/специализаций/заявок/обращений — не трогаем
- Публичка кроме `home.tpl` — не трогаем
- CSS и JS — не создаём и не правим; все нужные классы (`.reviews-slider`, `.testimonial-card`, `.avatar--md`) уже в `assets/css/`
- Swiper-инициализация — остаётся как есть

## Acceptance criteria

### БД и миграция
- [ ] `php database/init.php` создаёт обновлённую БД: `reviews` — 6 записей со `is_visible=1`
- [ ] Сводка в `init.php` показывает `reviews: 6 записей`

### Админка — таблица
- [ ] `/admin/reviews` открывается, таблица с 6 демо-отзывами
- [ ] Колонки: Автор, Инициалы, Текст (превью с обрезкой + `title` на полный), Услуга, Порядок, Статус-бейдж, Действия
- [ ] В сайдбаре появился пункт «Отзывы», подсветка активного
- [ ] Клик «Добавить отзыв» → переход на `/admin/reviews/create`

### Админка — Create
- [ ] GET `/admin/reviews/create` — пустая форма со всеми полями
- [ ] POST с валидными данными → запись создана, flash «Отзыв от «Имя» добавлен», редирект на `/admin/reviews`
- [ ] POST с пустым `author_name` → форма с подсветкой ошибки, данные сохранены в полях
- [ ] POST с текстом короче 10 символов → ошибка `text`, запись не создана
- [ ] POST с инициалами длиннее 4 → ошибка `author_initials`, запись не создана

### Админка — Edit
- [ ] `/admin/reviews/{id}/edit` → предзаполненная форма
- [ ] POST с валидными данными → обновление, flash «Отзыв от «Имя» обновлён»
- [ ] `/admin/reviews/9999/edit` → 404

### Админка — Delete
- [ ] POST `/admin/reviews/{id}/delete` → удаление, flash «Отзыв удалён»
- [ ] GET на delete → 404 (только POST)
- [ ] POST на несуществующий id → 404

### Публика — главная
- [ ] На `/` в блоке «Что говорят клиенты» видны отзывы из БД (не статика)
- [ ] Отзыв с `is_visible=0` НЕ отображается
- [ ] Если все отзывы скрыты или таблица пуста — секция «Отзывы» целиком скрыта (нет пустого слайдера)
- [ ] Swiper корректно инициализируется на динамических данных

### Регрессии
- [ ] Все роуты Phase 1–7 работают
- [ ] В консоли браузера нет JS-ошибок
- [ ] В логах PHP нет warnings/notices
- [ ] Адаптив 320/768/1024/1440 — слайдер и админ-таблица не ломаются

## Important rules

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- SQL **только** в `app/models/`
- Все строки из БД в шаблонах — через `e()`, числа — через `(int)`
- Миграция через `init.php` — пересоздание БД
- Структура таблицы `reviews` — аналогична `specializations`/`categories` (id + name-like поля + sort_order + timestamps), slug не нужен (отзывы без публичного URL)
- `author_initials` — отдельное поле, не генерируется автоматически; в форме `maxlength="4"`
- Разметка `.testimonial-card` в слайдере берётся из существующей статики в `home.tpl`
- Если `$reviews` пуст — секция `.section.reviews` полностью скрыта (не оставлять пустой Swiper)
- CSS и JS **не писать**
- Таск 2 (акции) и Таск 3 (настройки, 500) — не трогаем
- Пункт сайдбара «Отзывы» — после «Обращения»
