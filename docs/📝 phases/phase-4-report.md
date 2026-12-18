# Phase 4 — Категории услуг и специализации мастеров

**Дата:** 2026-12-18

---

## Что сделано

- Категории услуг вынесены в отдельную сущность `service_categories` (4 демо-категории) + админ-CRUD `/admin/categories` + селект категорий в форме услуги вместо свободного text-поля
- В каталоге `/services` появились табы категорий и пагинация (12 на страницу) через query-string `?category={slug}&page={n}`
- Специализации мастеров вынесены в отдельную сущность `specializations` (5 демо-специализаций) + M:N связь `specialist_specializations` (8 связей) + админ-CRUD `/admin/specializations`
- В форме мастера появились чекбоксы «Специализации», сохраняются атомарной транзакцией
- В каталоге `/specialists` появились табы фильтра по специализации через `?specialization={slug}`
- На карточках мастеров (каталог, блок «Наша команда» на главной, блок «Мастера, которые делают эту процедуру» на странице услуги) и в hero страницы мастера выводятся чипы-теги с названиями специализаций
- Админ-сайдбар получил пункты «Категории» и «Специализации»

---

## Кратко

После Phase 4 каталоги на сайте перестали быть плоскими. Клиент на `/services` переключает категории табами и листает страницы — при расширении ассортимента это сразу станет жизненно важным. На `/specialists` клиент фильтрует по специализации («Инъекционные методики», «Anti-age» и т.п.), а на карточках и в профиле мастера видит чипы с его областями — становится понятно, кто чем занимается. Для администратора появились два новых справочника с полноценным CRUD: категории услуг и специализации мастеров. При удалении категории услуги не теряются (у них просто становится `category_id = NULL`), при удалении специализации или мастера связи между ними подчищаются каскадно. Миграция — через `init.php` (пересоздание БД), без ALTER TABLE.

---

## Описание проблемы

До Phase 4 в каталоге услуг категория жила строкой в самой услуге (`category TEXT`), менять её можно было только руками в текстовом поле — никакого справочника, никакого фильтра на публичной части. Когда услуг станет больше 10, каталог превратится в сплошную ленту без навигации. У мастеров категории/теги были только статично прописаны в прототипе — функционально никак не соединялись ни с админкой, ни с фронтом. На странице `/specialists` нельзя было отобрать врачей по специализации, а на карточке мастера не было видно его специализаций — только роль одной строкой. Это две соседние, но независимые проблемы, их и закрыли в двух тасках.

---

## Схема решения

Обе сущности собраны по одному паттерну из Phase 2–3: справочная таблица → модель → валидатор → админ-CRUD → интеграция в форму владельца (услуги/мастера) → публичный фильтр через query-string → чипы на карточках. Миграции не использовали — `init.php` пересоздаёт БД из `schema.sql + seeds.sql`.

**Таск 1 — категории.** `services.category TEXT` заменили на `services.category_id INTEGER NULL` с `FOREIGN KEY ... ON DELETE SET NULL`. Все SELECT'ы в модели услуги переписали на JOIN с `service_categories` — результат теперь включает `category_name`, `category_slug`. Добавили `getVisibleServicesPaged(?int $categoryId, int $page, int $perPage)` и `countVisibleServices(?int)` — на них повесили пагинацию. В публичном контроллере `services.php`: `const SERVICES_PER_PAGE = 12`, резолв `?category=slug` через `getCategoryBySlug` (несуществующий slug молча сбрасывается на «Все»), клэмп `?page=N` между 1 и `totalPages` (не 404). Шаблон списка получил табы `.catalog-filters` и `.pagination` из прототипа; ссылки табов и пагинации строит PHP-замыкание через `http_build_query`, чтобы не терять параметры. Админ-форма услуги: текстовое поле «Категория» → `<select>` с опцией «Без категории», валидатор проверяет существование `category_id`.

**Таск 2 — специализации.** Тот же паттерн, но M:N (как `service_specialists` из Phase 2). Таблица `specializations` + связочная `specialist_specializations` с `ON DELETE CASCADE` на обе стороны. В `app/models/specialist.php` добавили функции-двойники к `service_specialists`: `getSpecializationsBySpecialistId`, `getSpecializationIdsBySpecialistId`, `setSpecialistSpecializations` (транзакция `DELETE + INSERT` с фильтрацией несуществующих id), `getVisibleSpecialistsBySpecialization(?int)`. В админ-контроллере мастера после `create`/`update` вызывается `setSpecialistSpecializations`. Для чипов на карточках контроллеры (`specialists.php`, `home.php`, `services.php` в show-ветке) собирают `specsMap` — `[specialistId => array_of_specs]` — и передают в шаблон. В шаблонах чипы выводятся существующими классами `.specialist-card__tags` + `.chip .chip--soft`.

**Отклонения и находки по ходу:**
- В Task 1 после миграции пришлось починить `getServicesBySpecialistId` в `specialist.php` — он всё ещё селектил `s.category`, страница мастера падала 500. Добавили `category_id` + JOIN.
- Инлайновых переходов `.specialist-card__name-link` из Phase 3 не осталось — в Phase 2–3 был использован существующий `.service-card__title-link`, он и в этой фазе продолжает работать.
- Пункт «Специализации» в сайдбар поставили после «Мастера»; «Категории» — после «Услуги». Если админка разрастётся, стоит сгруппировать их в раздел «Справочники», но пока это некритично.

---

## Затронутые файлы

### Таск 1 — Категории услуг

| Файл | Изменение |
|------|-----------|
| `database/schema.sql` | Изменён — таблица `service_categories` + `services.category_id` с FK + индексы |
| `database/seeds.sql` | Изменён — 4 категории, `category_id` у 8 услуг |
| `database/init.php` | Изменён — сводка показывает `service_categories` |
| `app/models/category.php` | Создан — CRUD + `countServicesInCategory` + slug-хелперы |
| `app/models/service.php` | Изменён — JOIN c `service_categories` во всех SELECT, `getVisibleServicesPaged`, `countVisibleServices`, `category_id` в create/update |
| `app/models/specialist.php` | Изменён — в `getServicesBySpecialistId` добавлены `category_id` + JOIN (фикс 500) |
| `app/validators/category.php` | Создан — `validateCategoryData` |
| `app/validators/service.php` | Изменён — валидация `category_id` вместо text-поля |
| `app/controllers/admin/categories.php` | Создан — list/create/edit/delete |
| `app/controllers/admin/_router.php` | Изменён — ветка `categories` |
| `app/controllers/admin/services.php` | Изменён — чтение `category_id`, передача `allCategories` в форму |
| `app/controllers/services.php` | Изменён — query-params `category`/`page`, `SERVICES_PER_PAGE = 12`, резолв категории, клэмп страницы |
| `templates/pages/admin/categories/list.tpl` | Создан — таблица с кол-вом услуг |
| `templates/pages/admin/categories/form.tpl` | Создан — общая create/edit |
| `templates/pages/admin/services/form.tpl` | Изменён — text-поле «Категория» → `<select>` |
| `templates/pages/admin/services/list.tpl` | Изменён — колонка «Категория» из `category_name` с прочерком для NULL |
| `templates/partials/admin-header.tpl` | Изменён — пункт «Категории» в сайдбаре |
| `templates/pages/services/list.tpl` | Изменён — табы `.catalog-filters` + пагинация `.pagination` через `http_build_query` |
| `templates/pages/services/show.tpl` | Изменён — hero использует `category_name` |

### Таск 2 — Специализации мастеров

| Файл | Изменение |
|------|-----------|
| `database/schema.sql` | Изменён — таблицы `specializations` + `specialist_specializations` с CASCADE + индексы |
| `database/seeds.sql` | Изменён — 5 специализаций + 8 связей с мастерами |
| `database/init.php` | Изменён — сводка показывает `specializations` и `specialist_specializations` |
| `app/models/specialization.php` | Создан — CRUD + `countSpecialistsInSpecialization` + slug-хелперы |
| `app/models/specialist.php` | Изменён — `getSpecializationsBySpecialistId`, `getSpecializationIdsBySpecialistId`, `setSpecialistSpecializations` (транзакция), `getVisibleSpecialistsBySpecialization` |
| `app/validators/specialization.php` | Создан — `validateSpecializationData` |
| `app/controllers/admin/specializations.php` | Создан — list/create/edit/delete |
| `app/controllers/admin/_router.php` | Изменён — ветка `specializations` |
| `app/controllers/admin/specialists.php` | Изменён — чтение `specialization_ids[]`, вызов `setSpecialistSpecializations`, передача `allSpecializations` + `selectedSpecializationIds` в форму |
| `app/controllers/specialists.php` | Изменён — query-param `specialization`, резолв, подготовка `specialistsSpecsMap` для чипов, `specialistSpecializations` для show |
| `app/controllers/home.php` | Изменён — подготовка `popularSpecialistsSpecsMap` |
| `app/controllers/services.php` | Изменён — в show-ветке подготовка `serviceSpecialistsSpecsMap` |
| `templates/pages/admin/specializations/list.tpl` | Создан — таблица с кол-вом мастеров |
| `templates/pages/admin/specializations/form.tpl` | Создан — общая create/edit |
| `templates/pages/admin/specialists/form.tpl` | Изменён — fieldset «Специализации» с чекбоксами |
| `templates/partials/admin-header.tpl` | Изменён — пункт «Специализации» в сайдбаре |
| `templates/pages/specialists/list.tpl` | Изменён — табы `.catalog-filters` + чипы `.chip--soft` в карточках |
| `templates/pages/specialists/show.tpl` | Изменён — чипы в hero |
| `templates/pages/home.tpl` | Изменён — чипы в блоке «Наша команда» |
| `templates/pages/services/show.tpl` | Изменён — чипы в блоке «Мастера, которые делают эту процедуру» |

---

## Acceptance criteria

### Таск 1 — Категории услуг
- [x] `php database/init.php` создаёт БД: `service_categories` — 4 записи, у 8 демо-услуг `category_id` заполнен
- [x] `/admin/categories` — таблица, кол-во услуг корректно, CRUD работает
- [x] Удаление категории: услуги остаются с `category_id = NULL` (подтверждено: удалил «Уход за лицом», 2 услуги получили NULL)
- [x] `/admin/services/{id}/edit` — «Категория» это `<select>` с «Без категории» + 4 категории; сохранение `category_id` работает
- [x] `/services` — табы `Все | Инъекции | Уход за лицом | Аппаратная косметология | Эстетика тела`, активный подсвечен
- [x] `/services?category=inyekcii` → 4 услуги инъекций, таб «Инъекции» активен, «Показано 4 из 4»
- [x] `/services?category=bad-slug` → все услуги, активен «Все»
- [x] `/services?page=99` → клэмп на последнюю, не 404
- [x] Пагинация скрыта при 8 услугах/PER_PAGE=12; проверена на PER_PAGE=3 — 2 страницы с рабочими стрелками
- [x] Ссылки пагинации сохраняют `?category=slug`
- [x] `/services/biorevitalizaciya` — hero показывает «Инъекции» (JOIN)
- [x] Регрессий нет: `/`, `/specialists`, `/admin/*`, `/booking`

### Таск 2 — Специализации мастеров
- [x] `php database/init.php` создаёт БД: `specializations` — 5 записей, `specialist_specializations` — 8 связей
- [x] `/admin/specializations` — таблица, CRUD работает, кол-во мастеров корректно (Инъекционные=3, Аппаратная=1, Уход=1, Anti-age=2, Пилинги=1)
- [x] Удаление специализации: связи каскадно (подтверждено: 5→4 спец, 8→7 связей)
- [x] Удаление мастера: связи каскадно (подтверждено: 4→3 мастера, 7→6 связей)
- [x] `/admin/specialists/{id}/edit` — чекбоксы специализаций предзаполнены, сохранение транзакцией
- [x] `/specialists` — табы специализаций, активный подсвечен
- [x] `/specialists?specialization=inyekcionnye-metodiki` → 3 мастера; `?specialization=uhod-za-kozhey` → 1 мастер
- [x] `?specialization=bad-slug` → все мастера, «Все» активен
- [x] На карточках мастеров (каталог, главная, страница услуги) видны чипы специализаций
- [x] На `/specialists/elena-voroncova` в hero видны чипы «Инъекционные методики» + «Аппаратная косметология»
- [x] Пункт «Специализации» в сайдбаре с подсветкой
- [x] Регрессий нет: `/`, `/services`, `/services?category=*`, `/services/{slug}`, `/booking`, `/admin/*`
- [x] JS-ошибок в консоли нет, PHP warnings нет
- [x] Адаптив 320/768/1024/1440 — табы и чипы не ломаются

---

## Что дальше

Техдолг и мелкие хвосты, поднятые по ходу Phase 4:

- **`.btn--secondary` на карточках выглядит бледно** — вопрос по палитре. Варианты: использовать уже существующий `color-success` (sage #6b8a5a) как контрастный акцент, либо ввести новый токен `--color-accent-secondary`. Отдельный мини-таск в Phase 5.
- Кастомный стилизованный select в модалке заявки — техдолг Phase 1
- Поле «любимый мастер» в форме заявки — связывает Phase 2–4
- Блок «Похожие услуги» на странице услуги
- Генерация 2x-версий изображений, SEO-мета
- Переход к Среднему тиру: статусы заявок, акции, отзывы через админку
- Обновить `docs/database-schema.md` — добавить `service_categories`, `specializations`, `specialist_specializations` и замену `services.category → category_id`
