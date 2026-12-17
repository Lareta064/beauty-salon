# Phase 3 — Страница одного мастера

**Дата:** 2026-12-18

---

## Что сделано

- Добавлено поле `slug TEXT NOT NULL UNIQUE` в таблицу `specialists` + индекс, у 4 демо-мастеров прописаны slug'и (`elena-voroncova`, `mariya-krylova`, `olga-snegireva`, `anna-petrova`)
- В модели мастеров добавлены `getSpecialistBySlug`, `getServicesBySpecialistId`, `generateSpecialistSlug`, `makeUniqueSpecialistSlug`; `createSpecialist`/`updateSpecialist` получили поле slug
- Админский контроллер при create/update автоматически генерирует slug из имени (с защитой уникальности и исключением текущего мастера при edit)
- Публичный контроллер `app/controllers/specialists.php` расширен веткой `/specialists/{slug}` с 404 на несуществующих, скрытых и подсегментах
- Создан шаблон страницы мастера `templates/pages/specialists/show.tpl` (hero + биография + блок услуг)
- В каталоге мастеров, в блоке «Наша команда» на главной и в блоке «Мастера, которые делают эту процедуру» фото и имя мастера стали ссылками на его страницу (использован существующий класс `.service-card__title-link`)

---

## Кратко

После Phase 3 у каждого мастера появилась своя страница. Кликаешь по фото или имени мастера где угодно на сайте — попадаешь в его профиль с биографией, опытом и списком услуг, которые он проводит. Отсюда можно сразу записаться — CTA открывает ту же модалку заявки. URL человекочитаемый (`/specialists/elena-voroncova`), генерируется автоматически из имени через транслит кириллицы. Админу ничего нового делать не надо — slug создаётся и обновляется автоматически вместе с именем. Скрытый мастер (`is_visible=0`) по прямому URL отдаёт 404 — приватность сохраняется.

---

## Описание проблемы

До Phase 3 у мастеров не было индивидуальных страниц. Клиент видел команду в каталоге, в блоке на главной, в блоке «кто делает эту услугу» — но клик по карточке вёл только на открытие модалки записи, а не на профиль врача. Нельзя было прочитать биографию мастера, увидеть полный список его процедур или оценить опыт в отрыве от общего списка. Для салона это ограничение: доверие строится на знакомстве с конкретным специалистом, а не на абстрактной команде.

---

## Схема решения

Всю фазу уместили в один таск — каркас мастеров был заложен Phase 2, нужно было только «раскрыть» его в отдельную страницу.

**БД и модель.** В `specialists` добавили `slug` с UNIQUE-индексом — миграции не используем, `init.php` пересоздаёт БД. В `seeds.sql` руками прописали slug'и для 4 демо-мастеров. В модели — пара функций-близнецов услуг: `generateSpecialistSlug()` транслитерирует кириллицу через словарь букв, `makeUniqueSpecialistSlug()` разруливает коллизии суффиксом `-2`/`-3`. `getSpecialistBySlug()` фильтрует по `is_visible=1`, поэтому скрытые мастера по URL недоступны. `getServicesBySpecialistId()` — JOIN через `service_specialists` с фильтром видимости услуг (скрытые услуги не всплывают в карточке мастера).

**Контроллеры.** Публичный `specialists.php` теперь разводит по `$segments[1]`: пусто → каталог, slug → `getSpecialistBySlug` → `requireFound` → показ. Защита от «мусорных» подсегментов (`$segments[2]`) — `abort404()`. Админский `admin/specialists.php` в `create` и `edit` вызывает `generateSpecialistSlug(...) → makeUniqueSpecialistSlug(...)` и передаёт slug в модель. В форме мастера отдельного поля slug нет — решение зеркально услугам Phase 1, админ его не видит.

**Шаблоны.** Страница мастера `templates/pages/specialists/show.tpl` собрана по аналогии с `services/show.tpl`: breadcrumbs, hero с `.about-block` (фото или цветной плейсхолдер + роль + имя + `.service-info-card` с опытом и счётчиком услуг + CTA), блок биографии (если есть), сетка `.card-grid--3` с `.service-card` из `getServicesBySpecialistId`. Карточки везде (`specialists/list.tpl`, `home.tpl`, `services/show.tpl`) обёрнуты в ссылки: фото становится `<a class="specialist-card__photo">` (а не `<div>`), имя оборачивается в `<a class="service-card__title-link">`.

**Отклонения от плана.**
- Изначально был выдуман класс `.specialist-card__name-link`. Правила проекта запрещают выдумывать новые CSS-классы, поэтому переиспользован существующий `.service-card__title-link` (у него `color:inherit; text-decoration:none` — семантически про «ссылку внутри заголовка карточки», подходит и мастеру).
- По ходу найден пропущенный `slug` в `SELECT`-ах модели: `getVisibleSpecialists`, `getPopularSpecialists`, `getSpecialistsByServiceId` раньше не выбирали slug, из-за чего `e($sp['slug'])` в шаблонах падал. Добавлен в три запроса.
- В `app/controllers/specialists.php` блок защиты от лишних сегментов (`$segments[2]`) уже стоял с Phase 2 — остался, просто теперь он работает «после» разбора `$slug`.

---

## Затронутые файлы

| Файл | Изменение |
|------|-----------|
| `database/schema.sql` | Изменён — `slug TEXT NOT NULL UNIQUE` в `specialists` + индекс `idx_specialists_slug` |
| `database/seeds.sql` | Изменён — slug для 4 демо-мастеров |
| `app/models/specialist.php` | Изменён — slug в `create`/`update`, новые функции `getSpecialistBySlug`, `getServicesBySpecialistId`, `generateSpecialistSlug`, `makeUniqueSpecialistSlug`; добавлен `slug` в `SELECT` у `getVisibleSpecialists`/`getPopularSpecialists`/`getSpecialistsByServiceId` |
| `app/controllers/specialists.php` | Изменён — показ `/specialists/{slug}` через `getSpecialistBySlug` + подгрузка `specialistServices` |
| `app/controllers/admin/specialists.php` | Изменён — автогенерация slug в create (`makeUniqueSpecialistSlug`) и edit (`excludeId` = текущий id) |
| `templates/pages/specialists/show.tpl` | Создан — страница мастера (hero + биография + услуги) |
| `templates/pages/specialists/list.tpl` | Изменён — фото и имя мастера обёрнуты в ссылки |
| `templates/pages/home.tpl` | Изменён — то же в блоке «Наша команда» |
| `templates/pages/services/show.tpl` | Изменён — то же в блоке «Мастера, которые делают эту процедуру» |

---

## Acceptance criteria

- [x] `php database/init.php` создаёт БД, у 4 демо-мастеров заполнены slug'и (`elena-voroncova` и т.д.)
- [x] `/specialists/elena-voroncova` открывается, виден hero с фото/ролью/опытом, биография, CTA «Записаться», блок «Услуги мастера» с привязанными услугами (у Елены — 5 карточек: Биоревитализация, Ботулинотерапия, Мезотерапия, Лазерная шлифовка, Контурная пластика)
- [x] `/specialists/{bad-slug}` → 404
- [x] Клик по фото или имени мастера на `/specialists` ведёт на его страницу
- [x] Клик по фото или имени мастера в блоке «Наша команда» на `/` ведёт на его страницу
- [x] Клик по фото или имени мастера в блоке «Мастера, которые делают эту процедуру» на `/services/{slug}` ведёт на его страницу
- [x] CTA «Записаться» на странице мастера открывает модалку заявки
- [x] В админке `/admin/specialists/create` новый мастер получает slug автоматически (проверено: «Виктор Сидоров» → `viktor-sidorov`)
- [x] При переименовании мастера slug перегенерируется из нового имени и остаётся уникальным (`makeUniqueSpecialistSlug` c `excludeId`)
- [x] Скрытый мастер (`is_visible=0`) по прямому URL `/specialists/{slug}` → 404
- [x] Скрытая услуга у мастера не выводится в блоке «Услуги мастера» (`getServicesBySpecialistId` фильтрует `is_visible=1`)
- [x] В шапке и футере ничего не сломалось, навигация работает
- [x] Админка не сломана: CRUD услуг и мастеров, дашборд, заявки
- [x] В консоли браузера нет JS-ошибок, в логах PHP нет warnings
- [x] Адаптив 320/768/1024/1440 — ничего не ломается

---

## Что дальше

Минимальный тир по описанию `product-overview.md` закрыт полностью, плюс добавлена страница одного мастера из Расширенного функционала. На повестке ещё остаются:

- Фильтр по категориям услуг и пагинация в `/services` (обещано в features.md «Базовый функционал»)
- Фильтр по специализации в каталоге мастеров (features.md «Базовый функционал»)
- Поле «любимый мастер» в форме заявки
- Кастомный стилизованный select в модалке (техдолг Phase 1)
- Блок «Похожие услуги» на странице услуги
- Переход к Среднему тиру: статусы заявок, категории, акции, отзывы через админку

Также стоит обновить `docs/database-schema.md` — добавить колонку `slug` в описание таблицы `specialists`.
