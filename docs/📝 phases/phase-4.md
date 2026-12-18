# Phase 4 — Категории услуг и специализации мастеров

## Цель
Клиент может на `/services` выбрать категорию в табах и листать результат по страницам; на `/specialists` может отфильтровать мастеров по специализации и видеть теги на карточках. Администратор управляет категориями и специализациями как отдельными сущностями.

## Порядок реализации
- **Таск 1 — Категории услуг:** таблица `service_categories` с seed'ами, админ-CRUD `/admin/categories`, селект категорий в форме услуги (замена свободного text-поля), фильтр по категориям в табах + пагинация в публичном `/services`.
- **Таск 2 — Специализации мастеров:** таблица `specializations` + M:N `specialist_specializations`, админ-CRUD `/admin/specializations`, чекбоксы специализаций в форме мастера, чипы-теги на карточках мастера, фильтр по специализациям в табах на `/specialists`.

## Публичная часть
| Маршрут | Описание |
|---------|----------|
| `/services` | **Обновить:** табы с категориями (`Все` + seed'ы), под табами — сетка карточек с пагинацией (12 на страницу). Query-params: `?category={slug}&page={n}`. Сортировка внутри категории — по `sort_order` услуги. |
| `/services/{slug}` | Без изменений (на карточке услуги в hero продолжаем выводить название категории — оно теперь берётся из JOIN). |
| `/specialists` | **Обновить:** табы специализаций (`Все` + seed'ы). Query-param `?specialization={slug}`. На карточках — чипы-теги со специализациями. |
| `/specialists/{slug}` | **Обновить:** в hero над именем выводим чипы специализаций мастера. |

## Админка
| Маршрут | Описание |
|---------|----------|
| `/admin/categories` | Таблица категорий услуг (название, slug, порядок, кол-во услуг, действия). |
| `/admin/categories/create` | Форма создания (name, sort_order). Slug — автогенерация из name. |
| `/admin/categories/{id}/edit` | Редактирование. |
| `/admin/categories/{id}/delete` | Удаление (POST, с `confirm()`). При удалении — у всех услуг этой категории `category_id = NULL` (ON DELETE SET NULL). |
| `/admin/services/create` + `/edit` | Поле «Категория» становится `<select>` со списком категорий из БД (вместо text-поля). Допускается «Без категории» (NULL). |
| `/admin/specializations` | Таблица специализаций (аналогично категориям). |
| `/admin/specializations/create` + `/edit` + `/delete` | CRUD по тому же паттерну. |
| `/admin/specialists/create` + `/edit` | Чекбоксы «Специализации» (по образцу «Кто делает эту услугу» на форме услуги). |
| Дашборд | Без изменений в этой фазе. |
| Сайдбар | Добавляются пункты «Категории» и «Специализации» (можно объединить в один раздел «Справочники» — на усмотрение разработчика). |

## База данных
| Таблица | Поля |
|---------|------|
| `service_categories` | id (PK), name TEXT NOT NULL, slug TEXT NOT NULL UNIQUE, sort_order INTEGER DEFAULT 0, created_at, updated_at |
| `services` | **Миграция:** убрать `category TEXT`, добавить `category_id INTEGER NULL`, `FOREIGN KEY (category_id) REFERENCES service_categories(id) ON DELETE SET NULL` + индекс `idx_services_category_id` |
| `specializations` | id (PK), name TEXT NOT NULL, slug TEXT NOT NULL UNIQUE, sort_order INTEGER DEFAULT 0, created_at, updated_at |
| `specialist_specializations` | specialist_id INTEGER NOT NULL, specialization_id INTEGER NOT NULL, PRIMARY KEY (specialist_id, specialization_id), FK обе стороны ON DELETE CASCADE |

**Миграция через `init.php`:** существующие категории из seeds услуг (`Инъекции`, `Уход за лицом`, `Аппаратная косметология`) станут строками в `service_categories`, у каждой услуги проставится соответствующий `category_id`. Для мастеров — добавить 4–5 специализаций (`Инъекционные методики`, `Аппаратная косметология`, `Уход за кожей`, `Anti-age`, `Пилинги`) + связи с демо-мастерами по смыслу.

## Прототипы

**Страницы:**
- `prototypes/services.html` → разметка `.catalog-filters` с `.tabs--pills` и `.pagination` уже есть
- `prototypes/specialists.html` → табы категорий специализаций уже сверстаны
- `prototypes/ui-design-system.html` → для чипов `.chip .chip--soft` на карточках мастера

Отдельных прототипов для админ-страниц категорий и специализаций нет — собираем по аналогии с `admin/services.html` (таблица + форма-модалка → отдельные страницы list/form). Все нужные CSS-классы (`.tabs--pills`, `.pagination`, `.chip`) уже лежат в `assets/css/` с Phase 1.

Вёрстку брать напрямую из прототипов. CSS и JS **не писать** — для `.tabs__tab` будет обычный `<a href="?category=slug">`, никакого JS не требуется (серверный фильтр через query-string).

## Файлы для создания

### Таск 1 — Категории услуг

**БД:**
- [ ] `database/schema.sql` — **обновить**: таблица `service_categories` + индекс; в `services` заменить `category TEXT` на `category_id INTEGER NULL FK`
- [ ] `database/seeds.sql` — **обновить**: добавить 4 категории (`Инъекции`, `Уход за лицом`, `Аппаратная косметология`, `Эстетика тела` — последняя пригодится), прописать `category_id` у 8 услуг

**Модели:**
- [ ] `app/models/category.php` — `getAllCategories`, `getCategoryById`, `getCategoryBySlug`, `countCategories`, `countServicesInCategory(int $id): int`, `createCategory`, `updateCategory`, `deleteCategory`, `generateCategorySlug`, `makeUniqueCategorySlug`
- [ ] `app/models/service.php` — **обновить**:
  - Все `SELECT` возвращают `category_id` + JOIN с `service_categories` для `category_name`/`category_slug`
  - Новый `getVisibleServicesPaged(?int $categoryId, int $page, int $perPage): array`
  - Новый `countVisibleServices(?int $categoryId): int`
  - `createService`/`updateService` — поле `category_id` вместо `category`

**Валидатор:**
- [ ] `app/validators/category.php` — `validateCategoryData` (name, sort_order)
- [ ] `app/validators/service.php` — **обновить**: валидация `category_id` (число или пусто; если задано — должно существовать)

**Контроллеры:**
- [ ] `app/controllers/admin/categories.php` — list/create/edit/delete
- [ ] `app/controllers/admin/_router.php` — ветка `categories`
- [ ] `app/controllers/admin/services.php` — передавать `allCategories` в форму
- [ ] `app/controllers/services.php` — **обновить**: query-params `category` и `page`, подгружать `allCategories` для табов, использовать `getVisibleServicesPaged`/`countVisibleServices`

**Шаблоны admin:**
- [ ] `templates/pages/admin/categories/list.tpl`
- [ ] `templates/pages/admin/categories/form.tpl`
- [ ] `templates/pages/admin/services/form.tpl` — **обновить**: text-поле «Категория» → `<select>` со списком `allCategories`
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Категории»

**Шаблоны public:**
- [ ] `templates/pages/services/list.tpl` — **обновить**: `.catalog-filters` с табами категорий, пагинация внизу, активная категория подсвечивается
- [ ] `templates/pages/services/show.tpl` — **обновить**: в hero выводить название категории из JOIN (`$service['category_name']` вместо старого `$service['category']`)
- [ ] `templates/pages/home.tpl` — **обновить**: если на карточке услуги где-то выводится категория из `$svc['category']` — заменить на `$svc['category_name']`

### Таск 2 — Специализации мастеров

**БД:**
- [ ] `database/schema.sql` — **обновить**: `specializations` + `specialist_specializations` + индексы
- [ ] `database/seeds.sql` — **обновить**: 5 специализаций + связи с 4 демо-мастерами

**Модели:**
- [ ] `app/models/specialization.php` — `getAllSpecializations`, `getSpecializationById`, `getSpecializationBySlug`, `countSpecializations`, `countSpecialistsInSpecialization(int $id): int`, `createSpecialization`, `updateSpecialization`, `deleteSpecialization`, `generateSpecializationSlug`, `makeUniqueSpecializationSlug`
- [ ] `app/models/specialist.php` — **обновить**:
  - `getSpecializationsBySpecialistId(int $id): array`
  - `getSpecializationIdsBySpecialistId(int $id): array`
  - `setSpecialistSpecializations(int $id, array $specIds): void` (транзакция по образцу `setServiceSpecialists`)
  - `getVisibleSpecialistsBySpecialization(?int $specId): array`

**Валидатор:**
- [ ] `app/validators/specialization.php` — `validateSpecializationData`

**Контроллеры:**
- [ ] `app/controllers/admin/specializations.php` — list/create/edit/delete
- [ ] `app/controllers/admin/_router.php` — ветка `specializations`
- [ ] `app/controllers/admin/specialists.php` — **обновить**: передавать `allSpecializations` и `selectedSpecializationIds` в форму, сохранять связи после `create`/`update`
- [ ] `app/controllers/specialists.php` — **обновить**: query-param `specialization`, подгружать `allSpecializations` для табов, использовать `getVisibleSpecialistsBySpecialization`

**Шаблоны admin:**
- [ ] `templates/pages/admin/specializations/list.tpl`
- [ ] `templates/pages/admin/specializations/form.tpl`
- [ ] `templates/pages/admin/specialists/form.tpl` — **обновить**: fieldset «Специализации» с чекбоксами
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Специализации»

**Шаблоны public:**
- [ ] `templates/pages/specialists/list.tpl` — **обновить**: `.catalog-filters` с табами специализаций, активная подсвечивается, на карточках мастера — чипы `.chip--soft`
- [ ] `templates/pages/specialists/show.tpl` — **обновить**: над именем или под ролью в hero — чипы специализаций
- [ ] `templates/pages/home.tpl` — **обновить (опционально)**: чипы специализаций на карточках блока «Наша команда»
- [ ] `templates/pages/services/show.tpl` — **обновить (опционально)**: чипы на карточках в блоке «Мастера, которые делают эту процедуру»

## Что НЕ входит в фазу

- Акции, отзывы, прайс-лист, страница «О клинике» отдельно — Phase 6+
- Форма обратной связи на «Контактах» — Phase 6
- Cookie-баннер, политика конфиденциальности — Phase 6
- Статусы заявок и действия над ними в админке — Phase 5
- Блок «Похожие услуги» на странице услуги — Phase 5+
- Кастомный стилизованный select в модалке заявки (техдолг) — Phase 6
- Поле «любимый мастер» в форме заявки — Phase 5+
- SEO-мета на каждой странице
- Генерация 2x-версий изображений
- Личный кабинет клиента, SMS/календарь — Премиум тир

## Важные правила

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- SQL **только** в `app/models/`. Логика не в шаблонах.
- Фильтр и пагинация — только через query-string (`?category=slug&page=N`), **никакого** JS. Клик по табу — обычная ссылка.
- Миграция через `init.php` — пересоздание БД. При этом все seed'ы категорий/услуг/мастеров остаются совместимы с остальными фазами.
- `ON DELETE SET NULL` для `services.category_id` — удаление категории не убивает услуги, они просто теряют категорию (аналогично `bookings.service_id`)
- `ON DELETE CASCADE` для `specialist_specializations` — чистый подход, как с `service_specialists`
- Свои CSS-классы **не выдумывать** — всё нужное (`.catalog-filters`, `.tabs--pills`, `.pagination`, `.chip--soft`) уже в `assets/css/`
- Разметку брать строго из `prototypes/services.html` и `prototypes/specialists.html`
- Query-string в ссылках табов строить через `http_build_query`, чтобы не терять другие параметры (`category` + `page` сохраняются раздельно)
- При смене категории сбрасываем страницу на 1
- Если `?page` больше реального кол-ва страниц — показываем последнюю (не 404)
- Если `?category=slug` не существует — показываем «Все» без флеша/404
- `?category=slug` для скрытой категории не предусматриваем (нет флага visibility у категорий в этой фазе — все категории видны)
- Не трогать файлы вне Scope

## Definition of Done

### Таск 1 — Категории услуг
- [ ] `php database/init.php` создаёт обновлённую БД: таблица `service_categories` с 4 записями; у 8 демо-услуг прописаны `category_id`
- [ ] `/admin/categories` — таблица, кол-во услуг в каждой категории, CRUD работает
- [ ] Удаление категории: услуги остаются, у них `category_id = NULL`
- [ ] `/admin/services/{id}/edit` — «Категория» это `<select>` (включая «Без категории»), при сохранении `category_id` обновляется
- [ ] `/services` — над сеткой карточек видны табы `Все | Инъекции | Уход за лицом | Аппаратная косметология | Эстетика тела`; активный подсвечен; клик по табу меняет URL на `?category={slug}`
- [ ] `/services?category=inyekcii` — показаны только услуги этой категории (3–4 штуки)
- [ ] `/services?category=bad-slug` — показаны все услуги (сбрасывается на «Все»)
- [ ] Пагинация: по умолчанию 12 на страницу; при 8 услугах виден только 1 блок пагинации «1»; при `?page=99` — отдаётся последняя страница
- [ ] Ссылки пагинации сохраняют `?category=slug`
- [ ] На `/services/{slug}` в hero видна категория (JOIN отработал)
- [ ] Регрессий нет: `/`, `/specialists`, `/admin/*`, `/booking`

### Таск 2 — Специализации мастеров
- [ ] `php database/init.php` создаёт обновлённую БД: таблица `specializations` с 5 записями; связи в `specialist_specializations` для 4 демо-мастеров
- [ ] `/admin/specializations` — таблица, CRUD работает
- [ ] Удаление специализации: связи в `specialist_specializations` исчезают каскадно
- [ ] `/admin/specialists/{id}/edit` — чекбоксы специализаций предзаполнены, сохранение переписывает связи транзакцией
- [ ] `/specialists` — над сеткой карточек видны табы `Все | Инъекции | Аппаратная | Уход | Anti-age | Пилинги`; активный подсвечен
- [ ] `/specialists?specialization=inyekcionnye-metodiki` — показаны только мастера с этой специализацией
- [ ] На карточках мастеров (в каталоге и в блоке «Наша команда» на главной) — чипы с названиями специализаций
- [ ] На `/specialists/{slug}` над или под ролью — чипы специализаций
- [ ] Регрессий нет: `/`, `/services`, `/services/{slug}`, `/admin/*`, `/booking`
- [ ] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings
- [ ] Адаптив 320/768/1024/1440 — табы и пагинация работают (адаптивную вёрстку этих блоков делал прототип, отдельно не правим)
