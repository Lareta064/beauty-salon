# Phase 7 — UX-полировка модалки заявки

## Цель
В модалке заявки клиент может выбрать конкретного мастера через стилизованный кастомный select вместо нативного; эта привязка сохраняется в заявке и видна администратору.

## Порядок реализации
- **Таск 1 — Кастомный select + поле «мастер» в заявке:** БД-колонка `bookings.master_id`, модель + контроллер booking принимают и валидируют `master_id`, кастомный JS-компонент `.custom-select` (CSS-блок + JS-модуль), применение в обоих select'ах модалки заявки (услуга и мастер), отображение мастера в `/admin/bookings`.

> Блок «Похожие услуги» на странице `/services/{slug}` **отложен** — вернёмся в Phase 8+ при желании.

## Публичная часть
| Маршрут | Описание |
|---------|----------|
| `/services/{slug}` | **Обновить:** после блока `.service-hero` и перед блоком «Мастера, которые делают эту процедуру» появляется `.related-services` с 4 карточками `.service-card` похожих услуг (той же категории, без текущей). Если похожих нет — блок скрыт. |
| `/booking` (POST) | **Обновить:** принимает поле `master_id` (опциональное, int), валидирует, сохраняет в `bookings.master_id`. |
| Модалка заявки `booking-modal.tpl` | **Обновить:** оба `<select>` оборачиваются в контейнер `.custom-select` с триггером-кнопкой и выпадающим `.custom-select__list` из `<li>`. Native `<select>` остаётся для формы (скрывается CSS), JS синхронизирует его со значением триггера. Поле «Мастер» добавляется — select с опциями видимых мастеров + «Любой свободный» (значение пусто). |

## Админка
| Маршрут | Описание |
|---------|----------|
| `/admin/bookings` | **Обновить:** в таблице заявок добавить колонку «Мастер» (имя мастера или «—»). |

## База данных
| Таблица | Поля |
|---------|------|
| `bookings` | **Миграция:** добавить `master_id INTEGER NULL` + FK → `specialists(id) ON DELETE SET NULL` + `idx_bookings_master_id` |

Миграция через `init.php` (пересоздание БД).

## Прототипы

**Страницы:**
- `prototypes/service.html` — блок `.related-services` на строке 189 уже сверстан; разметку берём оттуда. В модалке услуги строка 284 — поле «Мастер» c native `<select>` — служит образцом структуры (мы оборачиваем её в custom select).
- `prototypes/ui-design-system.html` — классы `.chip`, `.form-field`, `.input`, `.select` уже описаны; для `.custom-select` блок придётся собрать по мотивам `.tabs--pills` и `.select` (одна кнопка-триггер, выпадающий список, выбранный элемент).

Отдельного прототипа для `.custom-select` **нет** — делаем новый CSS-блок `cookie-banner`-подобным одиноким блоком. Разметку и семантику (роль combobox, ARIA-атрибуты) обсуждаем в TASK.md.

## Файлы для создания

### Таск 1 — Кастомный select + «мастер» в заявке

**БД:**
- [ ] `database/schema.sql` — **обновить**: `bookings.master_id INTEGER NULL` + FK + индекс
- [ ] `database/init.php` — обновить сводку (опц.)

**Модели / валидатор:**
- [ ] `app/models/booking.php` — **обновить**:
  - `createBooking` принимает `master_id` (nullable int)
  - `getAllBookings` и `getBookingById` расширяются JOIN'ом с `specialists` → возвращают `master_name`
- [ ] `app/validators/booking.php` — **обновить**: валидация `master_id` — если задан, должен существовать и быть видимым мастером

**Контроллер:**
- [ ] `app/controllers/booking.php` — **обновить**:
  - Читать `$masterIdRaw = $_POST['master_id'] ?? ''`
  - Приводить к `(int)` или `null`
  - Передавать в `createBooking` как `master_id`
  - В теле письма `sendBookingNotification` — показывать имя мастера, если задан

**CSS — кастомный select:**
- [ ] `assets/css/blocks/custom-select.css` — создать:
  - `.custom-select` — relative container
  - `.custom-select__trigger` — выглядит как `.input` (padding, border, radius), с иконкой-стрелкой справа
  - `.custom-select__list` — absolute, hidden by default, snap to trigger width, shadow, scroll max-height
  - `.custom-select__option` — hover/selected states
  - `.custom-select--open` — состояние открытого
  - `.custom-select[data-hidden]` — скрытый native select (визуально)
- [ ] `assets/css/main.css` — **обновить**: `@import './blocks/custom-select.css'`
- [ ] `prototypes/assets/css/blocks/custom-select.css` — синхронизировать
- [ ] `prototypes/assets/css/main.css` — синхронизировать `@import`

**JS — кастомный select:**
- [ ] `assets/js/modules/custom-select.js` — создать `initCustomSelect()`:
  - Находит все `<select data-custom-select>` в DOM
  - Строит рядом DOM-структуру `.custom-select` (trigger + list) на основе options нативного
  - Подписывает: клик по trigger → toggle open; клик по опции → выбирает в native select + обновляет trigger + close; `Escape` → close; клик вне → close
  - Диспатчит `change` на native select, чтобы остальной код (включая honeypot или валидацию формы) видел значение
- [ ] `assets/js/main.js` — **обновить**: импорт и вызов `initCustomSelect`
- [ ] `assets/js/modules/booking-modal.js` — **обновить**: при предзаполнении `data-service-id` триггера — обновлять не только native, но и визуальный триггер custom-select

**Шаблоны:**
- [ ] `templates/partials/booking-modal.tpl` — **обновить**:
  - Добавить к select `data-custom-select` атрибут
  - Добавить новое поле «Мастер» с select'ом (тот же паттерн; значения — `$services` → `$specialists` от контроллеров)
  - Если список мастеров пуст (не вызвали из страницы услуги) — передавать через новую переменную `$allVisibleSpecialists`
- [ ] `app/controllers/home.php`, `app/controllers/services.php`, `app/controllers/specialists.php`, `app/controllers/contacts.php`, `app/controllers/policy.php`, `app/controllers/terms.php` — **обновить**:
  - Везде, где рендерится публичная страница, передавать `$allVisibleSpecialists = getVisibleSpecialists()` в шаблон; шаблон модалки получит его автоматически через `include` из footer

**Шаблон admin:**
- [ ] `templates/pages/admin/bookings/list.tpl` — **обновить**: добавить колонку «Мастер» в `<thead>` и `<tbody>` (имя из JOIN или «—»)

### Таск 2 — Блок «Похожие услуги»

**Модель:**
- [ ] `app/models/service.php` — **обновить**: `getRelatedServices(int $serviceId, ?int $categoryId, int $limit = 4): array`
  - Если `$categoryId` задан: SELECT 4 видимых услуги той же категории, WHERE `id != :serviceId`, ORDER sort/id
  - Если результатов меньше 4 — дополнить популярными услугами (не считая текущую и уже выбранных)
  - Возвращает массив — пустой, если и популярных нет

**Контроллер:**
- [ ] `app/controllers/services.php` — **обновить**: в show-ветке подгружать `getRelatedServices((int)$service['id'], $service['category_id'], 4)` и передавать как `$relatedServices` в шаблон

**Шаблон:**
- [ ] `templates/pages/services/show.tpl` — **обновить**: после блока `.service-hero` и перед блоком «Мастера, которые делают эту процедуру» добавить секцию `.related-services` (разметку брать из `prototypes/service.html` строки 189–241), обернуть в `<?php if (!empty($relatedServices)): ?>`. Карточки — `.service-card` с ссылками на `/services/{slug}` и ценой.

## Что НЕ входит в фазу

- SEO-мета на страницы (редактируемые `title`/`description` в админке для каждой услуги/мастера) — Phase 8
- Генерация 2x-версий изображений и ресайз через GD — Phase 8
- Страница ошибки 500 — Phase 8
- Страница «О клинике» отдельной страницей — Phase 8+
- Акции, отзывы, прайс-лист отдельными страницами с админкой — Средний тир
- Editor.js — не делаем
- Футер с мини-формой записи (помимо кнопки) — не делаем
- Выбор времени записи клиентом — Премиум тир
- Умные рекомендации «похожие» по мастерам (JOIN через `service_specialists`) — делаем базовый вариант по категории + популярные
- Возможность отключить кастомный select и вернуться к native (пользовательская настройка) — не делаем, кастомный применяется везде
- Валидация `master_id` соответствия услуге (мастер должен уметь делать выбранную услугу) — не делаем, допускаем любого мастера

## Важные правила

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`, `docs/specs/js.md`
- SQL **только** в `app/models/`
- Кастомный select — native `<select>` остаётся источником правды (его `value` передаётся в POST); CSS-блок прячет его визуально, JS синхронизирует отображение
- Для accessibility триггер должен иметь `role="combobox"`, `aria-expanded`, `aria-controls`; список — `role="listbox"`; опции — `role="option"` с `aria-selected`
- Поддержка клавиатуры: Tab фокусирует триггер, Enter/Space открывает, стрелки Up/Down переключают активную опцию, Enter выбирает, Escape закрывает
- Honeypot в модалке остаётся как есть
- Миграция через `init.php` — пересоздание БД
- CSS и JS синхронизируются с `prototypes/assets/`
- Не трогать файлы вне Scope
- Фаллбек: если JS выключен — пользователь видит нативные `<select>`, и всё работает (прогрессивное улучшение)
- Не ломать существующую логику предзаполнения услуги в модалке через `data-service-id` на триггере «Записаться»

## Definition of Done

### Таск 1 — Кастомный select + мастер
- [ ] `php database/init.php` создаёт обновлённую БД: `bookings.master_id` существует
- [ ] Модалка заявки: поле «Услуга» выглядит как кастомный select (не native), открывается кликом, опции доступны
- [ ] Модалка заявки: появилось поле «Мастер» с опцией «Любой свободный» + все видимые мастера
- [ ] Клик по опции в кастомном select — отображается в триггере, значение попадает в native
- [ ] Отправка заявки с выбранным мастером — `bookings.master_id` заполнен в БД
- [ ] Отправка заявки без выбора мастера — `bookings.master_id = NULL`
- [ ] Отправка с невалидным `master_id` (несуществующий / скрытый) — валидатор возвращает ошибку, заявка не сохраняется
- [ ] `/admin/bookings` — в таблице колонка «Мастер» показывает имя или «—»
- [ ] Email администратору содержит имя мастера (если задан)
- [ ] Клавиатурная доступность: Tab фокусирует триггер, Enter открывает, стрелки переключают, Enter выбирает, Esc закрывает
- [ ] JS выключен (эмуляция) — модалка показывает native select'ы, форма отправляется

### Таск 2 — Похожие услуги
- [ ] `/services/biorevitalizaciya` — под hero виден блок «Похожие услуги» с 3–4 карточками из той же категории «Инъекции», исключая саму биоревитализацию
- [ ] Клик по карточке ведёт на `/services/{slug}` соответствующей услуги
- [ ] Для услуги, у которой в категории меньше 4 других — блок дополняется популярными
- [ ] Для услуги без категории — показаны популярные (не включая текущую)
- [ ] Если популярных тоже нет — блок скрыт (на реальных данных блок виден всегда, но обработано в `<?php if (!empty(...)) ?>`)

### Регрессии
- [ ] Все роуты Phase 1–6 работают
- [ ] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings
- [ ] Адаптив 320/768/1024/1440 — кастомный select и блок похожих услуг не ломаются
