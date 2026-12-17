# Current Task

## Current phase
Phase 2 — Мастера (специалисты)

## Task
Таск 1 — БД + админка мастеров + привязка к услугам: таблицы `specialists` и `service_specialists` с демо-данными, модель и валидатор, CRUD `/admin/specialists/*`, чекбоксы «кто делает эту услугу» в форме услуги, третья плитка «Мастеров» на дашборде.

## Scope

### База данных
- [ ] `database/schema.sql` — **обновить**: добавить таблицы `specialists` (id, name, role, experience_years, bio, photo, is_visible, sort_order, created_at, updated_at) и `service_specialists` (service_id, specialist_id, PRIMARY KEY, FK ON DELETE CASCADE для обеих сторон) + индексы `idx_specialists_is_visible`, `idx_specialists_sort_order`
- [ ] `database/seeds.sql` — **обновить**: 4 демо-мастера (имена и роли по аналогии с `prototypes/specialists.html`) + связи `service_specialists` для существующих 8 услуг (каждая получает 1–3 мастера)
- [ ] `database/init.php` — не трогаем, он пересоздаёт БД из schema + seeds

### Модель
- [ ] `app/models/specialist.php` — `getAllSpecialists(): array`, `getVisibleSpecialists(): array`, `getPopularSpecialists(int $limit): array`, `getSpecialistById(int $id): array|false`, `createSpecialist(array $data): int`, `updateSpecialist(int $id, array $data): void`, `deleteSpecialist(int $id): void`, `countSpecialists(): int`, `getSpecialistsByServiceId(int $serviceId): array`, `getSpecialistIdsByServiceId(int $serviceId): array`, `setServiceSpecialists(int $serviceId, array $specialistIds): void` (внутри — транзакция: `DELETE FROM service_specialists WHERE service_id = ?` + `INSERT` всех выбранных связей, с `rollBack` при ошибке)

### Валидатор
- [ ] `app/validators/specialist.php` — `validateSpecialistData(array $post): array`
  - `name`: обязательно, 2–100 символов
  - `role`: обязательно, 2–100 символов
  - `experience_years`: целое число ≥ 0
  - `bio`: опционально, до 2000 символов
  - `sort_order`: число (по аналогии с `service.php`)

### Сервис загрузки фото
- [ ] `app/services/image-upload.php` — **обновить**: добавить `saveSpecialistImage(array $file, int $specialistId): string|false` и `deleteSpecialistImageFile(string $filename): void` по аналогии с существующими `saveServiceImage`/`deleteServiceImageFile`. Файлы кладутся в `uploads/specialists/`. Валидация переиспользует существующий `validateUploadedImage()`.

### Контроллеры — admin
- [ ] `app/controllers/admin/specialists.php` — list / create / edit / delete в одном файле по образцу `app/controllers/admin/services.php` (ветки `$rawAction = $segments[2] ?? 'list'`, numeric-id в `segments[2]`, PRG, `abort404()` для несуществующих id, flash-сообщения)
- [ ] `app/controllers/admin/_router.php` — **обновить**: добавить ветку `'specialists' => require ROOT . 'app/controllers/admin/specialists.php'` в `match()`
- [ ] `app/controllers/admin/services.php` — **обновить**:
  - В GET-ветку edit: подгружать `getSpecialistIdsByServiceId($serviceId)` → передавать в форму как `selectedSpecialistIds`
  - В GET-ветку create: `selectedSpecialistIds = []`
  - Общее: передавать в оба случая `allSpecialists = getAllSpecialists()`
  - После `createService()` / `updateService()`: приводить `$_POST['specialist_ids']` (массив строк) к `array_map('intval', ...)`, фильтровать дубли (`array_unique`), вызывать `setServiceSpecialists($id, $ids)`. Проверка существования мастеров — внутри `setServiceSpecialists` (игнорировать несуществующие или падать с 400 — на усмотрение; **принимаем: тихо игнорировать несуществующие**).
  - Подключить в начале файла: `require ROOT . 'app/models/specialist.php';`
- [ ] `app/controllers/admin/dashboard.php` — **обновить**: добавить `countSpecialists` для третьей плитки; подключить модель.

### Шаблоны — admin
- [ ] `templates/pages/admin/specialists/list.tpl` — таблица (миниатюра, имя, роль, опыт, статус-бейдж, экшны). Стилистически по `templates/pages/admin/services/list.tpl`. Кнопка «Добавить мастера» ведёт на `/admin/specialists/create`. Экшны редактировать/удалить через POST-форму с `confirm()`. Пустое состояние.
- [ ] `templates/pages/admin/specialists/form.tpl` — общая форма create/edit. Поля: name, role, experience_years, bio (textarea), photo (file + превью текущего), is_visible (toggle), sort_order. Общая для обеих операций — переменные `$specialist` (nullable), `$errors`, `$input`.
- [ ] `templates/pages/admin/services/form.tpl` — **обновить**: добавить fieldset «Кто делает эту услугу» с чекбоксами `name="specialist_ids[]"` по всем мастерам из `$allSpecialists`; состояние берётся из `$selectedSpecialistIds`. Если мастеров нет — вывести подсказку «Сначала добавьте мастеров в разделе «Мастера»».
- [ ] `templates/partials/admin-header.tpl` — **обновить**: добавить пункт «Мастера» в сайдбар после «Услуги»; активный при `$activeNav === 'specialists'`
- [ ] `templates/pages/admin/dashboard.tpl` — **обновить**: третья плитка «Мастеров» рядом с «Услуг» и «Заявок всего», ссылка «Открыть →» на `/admin/specialists`

### Служебные каталоги
- [ ] `uploads/specialists/` — создать + `.gitkeep`

## Out of scope

- Публичная часть мастеров: каталог `/specialists`, блок «Наша команда» на главной, блок «Мастера, которые делают эту процедуру» на `/services/{slug}` — **Таск 2 этой фазы**
- Страница одного мастера `/specialists/{slug}` (биография, портфолио) — Phase 3
- Фильтр по специализации в каталоге, теги как отдельная сущность — Phase 3
- Привязка мастера в форме заявки (выбор конкретного мастера клиентом) — Phase 3
- Кастомный select в модалке заявки — Phase 3 (техдолг Phase 1)
- Статусы заявок, категории услуг как сущность, акции, отзывы — Средний тир
- Генерация 2x-версий фото мастеров
- SEO-мета на страницах
- Трогать публичные контроллеры/шаблоны (`home.php`, `services.php`, `booking.php`, `templates/pages/home.tpl`, `templates/pages/services/*`, `templates/partials/header.tpl`, `templates/partials/footer.tpl`, `templates/partials/booking-modal.tpl`)
- Миграции — не используем, `init.php` пересоздаёт БД

## Acceptance criteria

### БД и данные
- [ ] `php database/init.php` создаёт новую БД: в ней таблицы `services`, `bookings`, `specialists`, `service_specialists`
- [ ] В `specialists` 4 демо-мастера с заполненными `name`, `role`, `experience_years`, `is_visible=1`
- [ ] В `service_specialists` есть связи для 8 демо-услуг (каждая услуга — 1–3 мастера)
- [ ] `FOREIGN KEY` работают: при удалении мастера связи в `service_specialists` удаляются каскадом; при удалении услуги — тоже

### Дашборд и навигация
- [ ] `/admin` показывает 3 плитки: «Услуг», «Мастеров» (=4 после init), «Заявок всего»
- [ ] В сайдбаре админки есть пункт «Мастера» (между «Услугами» и подвалом)
- [ ] При переходе на `/admin/specialists` пункт «Мастера» в сайдбаре подсвечен

### `/admin/specialists`
- [ ] Таблица отображает 4 демо-мастера с миниатюрой-плейсхолдером, именем, ролью, опытом, статусом-бейджем и экшнами
- [ ] Клик «Добавить мастера» ведёт на `/admin/specialists/create`

### Create
- [ ] `/admin/specialists/create` (GET) — пустая форма со всеми полями
- [ ] POST с валидными данными — создаёт запись, фото сохраняется в `uploads/specialists/`, редирект на список с flash «Мастер «Имя» добавлен»
- [ ] POST с пустым именем / пустой ролью / отрицательным опытом — остаёмся на форме, подсветка ошибок, данные в полях сохранены
- [ ] POST без фото — запись создаётся (фото опционально)

### Edit
- [ ] `/admin/specialists/{id}/edit` — предзаполненная форма, видно текущее фото
- [ ] POST с валидными данными — обновляет запись, flash «Мастер «Имя» обновлён»
- [ ] Загрузка нового фото — заменяет старое, старый файл удаляется
- [ ] `/admin/specialists/9999/edit` (несуществующий id) → 404

### Delete
- [ ] POST `/admin/specialists/{id}/delete` — удаляет запись, файл фото, все связи в `service_specialists`; редирект на список с flash «Мастер «Имя» удалён»
- [ ] POST `/admin/specialists/9999/delete` → 404
- [ ] GET `/admin/specialists/{id}/delete` → 404 (удаление только по POST)

### Привязка в форме услуги
- [ ] `/admin/services/create` (GET) — видно fieldset «Кто делает эту услугу» с чекбоксами по всем мастерам, ни один не отмечен
- [ ] POST create с отмеченными мастерами — после создания услуги связи появляются в `service_specialists`
- [ ] `/admin/services/{id}/edit` (GET) — отмечены именно те мастера, которые привязаны к услуге в БД
- [ ] POST edit: снимаем галочку → связь исчезает; ставим новую → связь появляется
- [ ] POST edit без ни одной галочки (все сняты) → у услуги не остаётся связей
- [ ] Операция атомарна (транзакция) — при ошибке связи остаются в прежнем состоянии
- [ ] Если в БД нет мастеров — на форме услуги видна подсказка «Сначала добавьте мастеров…»

### Безопасность и ничего не сломано
- [ ] Валидация фото: jpg/png, ≤5 МБ, имя санитизируется
- [ ] Все строки в шаблонах — через `e()`, числа — через `(int)`
- [ ] Прямой заход на `/admin/specialists` без сессии → редирект на `/admin/login`
- [ ] Публичная часть работает по-прежнему: `/`, `/services`, `/services/{slug}`, `/booking` отрабатывают как в Phase 1
- [ ] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings

## Important rules

- Следовать `docs/project-structure.md` и `docs/app/ARCHITECTURE.md` (разделение по слоям, PRG-паттерн, один файл = одно действие в контроллере)
- Следовать `docs/app/router.md` (безопасная работа с `$segments`, `return;` после include, `requireAuth()` до защищённых маршрутов)
- Следовать `docs/app/templates.md` (`renderTemplate()`, `e()` для строк, `(int)` для чисел, `HOST` для ссылок, `ROOT` для `require`/`include`)
- Следовать `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- Следовать `docs/security-rules.md`: валидация в `app/validators/`, экранирование через `e()`, фото только после `validateUploadedImage()`
- SQL **только** в `app/models/`. Логика не в шаблонах. Редиректов/сервисных вызовов в шаблонах нет.
- POST-действия всегда заканчиваются `redirectTo(...)` (PRG)
- Все мутирующие действия (create/update/delete) — только POST
- `setServiceSpecialists()` — внутри транзакции (`BEGIN` → `DELETE` → `INSERT`-ы → `COMMIT`; при исключении — `rollBack`)
- `FOREIGN KEY` с `ON DELETE CASCADE` в `service_specialists` для обеих сторон
- `specialist_ids[]` из `$_POST` — каждый элемент через `(int)`, через `array_unique`, фильтрация несуществующих id — внутри `setServiceSpecialists`
- CSS и JS **не править** — всё уже скопировано в Phase 1; класс `.specialist-card` в прототипе используется публичной частью (Task 2), сейчас не нужен
- Разметку, классы и структуру админ-страниц брать по аналогии с существующими `admin/services/list.tpl` и `admin/services/form.tpl`
- Не трогать файлы вне Scope. Публичка — только Task 2.
- Схема переписывается «в лоб» через `init.php` — миграции не используем
