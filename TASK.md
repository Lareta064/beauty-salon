# Current Task

## Current phase
Phase 2 — Мастера (специалисты)

## Task
Таск 2 — Публичный каталог мастеров + интеграция: страница `/specialists`, блок команды на главной (до 4 мастеров), блок «Мастера, которые делают эту процедуру» на странице услуги, ссылка «Врачи» в шапке и футере.

## Scope

### Контроллеры
- [ ] `app/controllers/specialists.php` — GET `/specialists`. Подключает `app/models/specialist.php` и `app/models/service.php`. Передаёт в шаблон `$specialists = getVisibleSpecialists()`, `$services = getVisibleServices()` (для модалки). Устанавливает `$activeNav = 'specialists'`, `$pageTitle = 'Врачи и мастера — LUMINA'`, `$pageDescription` из прототипа.
- [ ] `app/controllers/home.php` — **обновить**: `require app/models/specialist.php`; добавить `$popularSpecialists = getPopularSpecialists(4)` в renderTemplate.
- [ ] `app/controllers/services.php` — **обновить**: в show-ветке `require app/models/specialist.php`; добавить `$serviceSpecialists = getSpecialistsByServiceId($service['id'])` в renderTemplate.

### Роутинг
- [ ] `config/routes.php` — **обновить**: добавить `'specialists' => ROOT . 'app/controllers/specialists.php'` в массив маршрутов (между `services` и `booking`).

### Шаблоны — страницы
- [ ] `templates/pages/specialists/list.tpl` — каталог мастеров. Структура: breadcrumbs, `.page-intro` с заголовком «Врачи и мастера», сетка `.card-grid .card-grid--3` с карточками `.specialist-card` (фото из `uploads/specialists/` или плейсхолдер, роль, имя, опыт, CTA «Записаться»). Пустое состояние — `.alert .alert--info` «Скоро здесь появится наша команда».
- [ ] `templates/pages/home.tpl` — **обновить**: добавить `<section class="section our-specialists">` между «Популярными процедурами» и «О клинике». Внутри — `.section__header` с заголовком «Наша команда» и ссылкой «Все врачи →» на `/specialists`; `.card-grid .card-grid--4` с карточками из `$popularSpecialists`. Блок обёрнут в `<?php if (!empty($popularSpecialists)): ?>`.
- [ ] `templates/pages/services/show.tpl` — **обновить**: добавить `<section class="section our-specialists">` после `.service-hero`. Внутри — `.section__header` с заголовком «Мастера, которые делают эту процедуру», `.card-grid .card-grid--3` с карточками из `$serviceSpecialists`. Блок обёрнут в `<?php if (!empty($serviceSpecialists)): ?>`.

### Шаблоны — partials
- [ ] `templates/partials/header.tpl` — **обновить**: добавить `<a href="<?= HOST ?>specialists" class="site-nav__link"...>Врачи</a>` после ссылки «Услуги»; подсвечивать при `$activeNav === 'specialists'`.
- [ ] `templates/partials/footer.tpl` — **обновить**: в колонке «Клиника» добавить ссылку «Врачи» на `/specialists`.

## Out of scope

- Страница одного мастера `/specialists/{slug}` (биография, портфолио, привязанные услуги) — Phase 3
- Фильтр по специализации в каталоге мастеров, теги специализаций как отдельная сущность — Phase 3
- Поле «любимый мастер» в форме заявки (data-master-id на кнопке «Записаться» у карточки мастера) — Phase 3
- Кастомный select в модалке заявки — Phase 3 (техдолг Phase 1)
- Админка — ничего не трогаем (CRUD мастеров закрыт Task 1)
- База данных — ничего не меняется
- CSS/JS прототипа — не править. Класс `.specialist-card` уже в `assets/css/` с Phase 1
- Статусы заявок, категории услуг, акции, отзывы — Средний тир (Phase 4+)
- SEO-мета на каждую страницу — используем общие дефолты
- Генерация 2x-версий фото

## Acceptance criteria

### `/specialists`
- [ ] HTTP 200, страница открывается
- [ ] Отображены все мастера с `is_visible=1` (после init — 4 штуки)
- [ ] У каждого видно фото (или цветной плейсхолдер), роль, имя, опыт, CTA «Записаться»
- [ ] Клик по «Записаться» открывает ту же модалку заявки, что и везде
- [ ] Скрытый мастер (`is_visible=0`) НЕ отображается
- [ ] Breadcrumbs: Главная / Врачи
- [ ] В шапке подсвечен пункт «Врачи»
- [ ] При пустой БД мастеров — виден алерт «Скоро здесь появится…»

### Главная `/`
- [ ] Между «Популярными процедурами» и «О клинике» появился блок «Наша команда»
- [ ] Выведены до 4 мастеров с `is_visible=1` (сортировка по `sort_order`)
- [ ] Есть ссылка «Все врачи →» на `/specialists`
- [ ] Если в БД нет видимых мастеров — блок скрыт полностью

### Страница услуги `/services/{slug}`
- [ ] На `/services/biorevitalizaciya` (и других) под `.service-hero` виден блок «Мастера, которые делают эту процедуру»
- [ ] Выведены только привязанные мастера (из `service_specialists`), причём только `is_visible=1`
- [ ] Если к услуге нет привязок (или все привязанные скрыты) — блок скрыт полностью
- [ ] Клик по «Записаться» на карточке мастера открывает модалку заявки с предзаполненной услугой (из существующей логики `data-service-id` на хедер-CTA — модалка откроется с текущей услугой)

### Навигация
- [ ] В шапке между «Услуги» и «О клинике» появилась ссылка «Врачи» на `/specialists`
- [ ] На `/specialists` пункт «Врачи» имеет `aria-current="page"`
- [ ] В футере в колонке «Клиника» появилась ссылка «Врачи»

### Ничего не сломано
- [ ] `/`, `/services`, `/services/biorevitalizaciya`, `/booking` (POST) — работают как в Phase 1
- [ ] Админка: `/admin`, `/admin/services`, `/admin/specialists`, `/admin/bookings`, вход/выход — без регрессий
- [ ] Адаптив 320/768/1024/1440 — ничего не ломается
- [ ] В браузере в консоли нет JS-ошибок
- [ ] В логах PHP нет warnings/notices

## Important rules

- Следовать `docs/project-structure.md` и `docs/app/ARCHITECTURE.md` (слои, PRG-паттерн)
- Следовать `docs/app/router.md`, `docs/app/templates.md`
- Следовать `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- Следовать `docs/security-rules.md`: все строки из БД и `$_POST`/`$_GET` в шаблонах — через `e()`, числа — через `(int)`
- SQL **только** в `app/models/`. Логика не в шаблонах.
- Разметку, классы и структуру брать **напрямую из прототипов** `prototypes/specialists.html` (каталог) и `prototypes/service.html` (блок `.our-specialists`)
- CSS и JS **не править** — всё необходимое уже в `assets/` с Phase 1 (`.specialist-card`, `.our-specialists`, `.chip` — все классы готовы)
- Фото мастера в `.specialist-card__photo` подставляется через `style="background-image:url(<?= HOST ?>uploads/specialists/<?= e($sp['photo']) ?>);background-size:cover;background-position:center;"` (как сделано для услуг в Phase 1); если `photo` пуст — fallback на `placeholder--sand` (или `placeholder--wheat`, `placeholder--cream` по индексу — на вкус)
- У карточки мастера кнопка «Записаться» открывает общую модалку заявки — **без** `data-service-id` и **без** `data-master-id` (привязка мастера — Phase 3)
- Блок команды на главной и блок на странице услуги — внутри `<?php if (!empty(...)): ?>`, пустых секций не оставляем
- Не трогать файлы вне Scope (особенно админку и формы Phase 1)
- Не менять БД, схему, модели — модели добавляет Task 1, здесь только читаем
