# Current Task

## Current phase
Phase 7 — UX-полировка модалки заявки

## Task
Таск 1 — Кастомный select + поле «мастер» в заявке: кастомный стилизованный select для модалки заявки (JS-компонент на базе native `<select>` + CSS-блок), поле выбора мастера в форме заявки (опционально), валидация и сохранение `master_id` в `bookings`, отображение имени мастера в email админу и в таблице `/admin/bookings`.

## Scope

### База данных
- [ ] `database/schema.sql` — **обновить**: добавить в `bookings`:
  - `master_id INTEGER NULL`
  - `FOREIGN KEY (master_id) REFERENCES specialists(id) ON DELETE SET NULL`
  - `idx_bookings_master_id`
- [ ] `database/init.php` — обновить сводку (опц.)

### Модель
- [ ] `app/models/booking.php` — **обновить**:
  - `createBooking` принимает `master_id` (nullable int) и сохраняет в INSERT
  - `getAllBookings(?string)` и `getBookingById(int)` — добавить `LEFT JOIN specialists sp ON sp.id = b.master_id` → поле `master_name` в результат

### Валидатор
- [ ] `app/validators/booking.php` — **обновить**: валидация `master_id`:
  - Если `$_POST['master_id']` пустое — пропустить (ок, значит «Любой свободный»)
  - Если задано — должно быть числом; `getSpecialistById((int)$id)` должен вернуть существующего мастера с `is_visible === 1`; иначе ошибка `'master_id' => 'Мастер недоступен'`

### Сервис
- [ ] `app/services/mail.php` — **обновить** `sendBookingNotification`:
  - Добавить аргумент `?array $master = null`
  - В теле письма отрисовывать «Мастер: {имя}» если задан, иначе «Мастер: любой свободный / не выбран»

### Контроллеры
- [ ] `app/controllers/booking.php` — **обновить**:
  - Подключить `require ROOT . 'app/models/specialist.php'` (уже должно быть, т.к. валидатор вызывает `getSpecialistById`)
  - `$masterIdRaw = $_POST['master_id'] ?? '';`
  - `$masterId = ($masterIdRaw !== '' && is_numeric($masterIdRaw)) ? (int)$masterIdRaw : null;`
  - Передавать `'master_id' => $masterId` в `createBooking(...)` массив
  - Получить `$master = $masterId !== null ? getSpecialistById($masterId) : null;`
  - Передавать `$master` в `sendBookingNotification($booking, $service, $master)`
  - В сессионном `booking_form_input` при ошибке — сохранять `'master_id' => (string)$_POST['master_id'] ?? ''`
- [ ] `app/controllers/home.php`, `app/controllers/services.php`, `app/controllers/specialists.php`, `app/controllers/contacts.php`, `app/controllers/policy.php`, `app/controllers/terms.php` — **обновить**:
  - Подключить `require ROOT . 'app/models/specialist.php'` там, где ещё нет
  - Передавать в `renderTemplate` ключ `'allVisibleSpecialists' => getVisibleSpecialists()` (чтобы модалка через include имела список мастеров)

### CSS
- [ ] `assets/css/blocks/custom-select.css` — создать:
  - `.custom-select` — `position: relative; display: block; width: 100%;`
  - `.custom-select__native` — визуально скрыт, но доступен формам: `position: absolute; opacity: 0; pointer-events: none; height: 0; width: 100%;` (не `display:none`, чтобы value попадал в POST)
  - `.custom-select__trigger` — внешне как `.input`: высота 48px (как input), padding, border 1px, border-radius `var(--radius-input)`, bg `var(--color-bg-secondary)`, cursor pointer, display flex align-items center justify-content space-between
  - `.custom-select__chevron` — svg-стрелка справа
  - `.custom-select--open .custom-select__trigger` — border `var(--color-accent-primary)` + `box-shadow: 0 0 0 3px rgba(168, 128, 90, 0.15);`
  - `.custom-select__list` — position absolute, top 100%, left 0, right 0, mt 4px, bg `var(--color-bg-secondary)`, border, border-radius, `box-shadow: var(--shadow-md);`, z-index 10, max-height 240px, overflow-y auto
  - `.custom-select__list[hidden]` — `display: none;` (override)
  - `.custom-select__option` — padding, cursor pointer, hover bg `var(--color-accent-light)`, aria-selected bg `var(--color-accent-light)` + color accent
  - `.custom-select__option--active` (клавиатура) — bg `var(--color-accent-light)`
- [ ] `assets/css/main.css` — **обновить**: `@import './blocks/custom-select.css'`
- [ ] `prototypes/assets/css/blocks/custom-select.css` — синхронизировать
- [ ] `prototypes/assets/css/main.css` — синхронизировать `@import`

### JS
- [ ] `assets/js/modules/custom-select.js` — создать `initCustomSelect()`:
  - Находит `document.querySelectorAll('select[data-custom-select]')`
  - Для каждого: создаёт рядом DOM-структуру `.custom-select` + `.custom-select__trigger` (role=combobox, aria-expanded, aria-controls) + `.custom-select__list` (role=listbox) из `<option>` → `<li role="option" data-value="X" aria-selected="...">`
  - Переносит `<select>` внутрь `.custom-select`, даёт ему класс `.custom-select__native`
  - Копирует текст выбранной опции в trigger
  - Слушатели:
    - Клик по trigger → toggle `--open` + `aria-expanded` + `hidden` на list
    - Клик по `.custom-select__option` → `native.value = li.dataset.value; native.dispatchEvent(new Event('change', {bubbles:true}));` + обновить trigger + aria-selected + закрыть
    - Document click вне `.custom-select` → закрыть все
    - `Escape` → закрыть все
    - На trigger клавиши: ArrowDown → открыть и перенести фокус на `--active` опцию; ArrowDown/ArrowUp на открытом → переключить `--active`; Enter → выбрать активную; Escape → закрыть
  - Слушатель `change` на native: обновить trigger (на случай внешнего `select.value = ...`)
- [ ] `assets/js/main.js` — **обновить**: импорт `initCustomSelect`, вызов **до** `initBookingModal()` (чтобы при предзаполнении `service_id` custom-select уже был построен)
- [ ] `assets/js/modules/booking-modal.js` — **обновить**:
  - В обработчике предзаполнения `service_id` после `select.value = id` диспатчить `select.dispatchEvent(new Event('change', {bubbles:true}))` — чтобы кастомный trigger обновился

### Шаблоны
- [ ] `templates/partials/booking-modal.tpl` — **обновить**:
  - На `<select name="service_id">` добавить атрибут `data-custom-select`
  - Добавить новое поле `.form-field` «Мастер» (между «Услуга» и «Комментарий»):
    ```html
    <div class="form-field">
        <label class="form-field__label" for="bm-master">Мастер</label>
        <select class="select" id="bm-master" name="master_id" data-custom-select>
            <option value="">Любой свободный</option>
            <?php foreach ($allVisibleSpecialists ?? [] as $sp): ?>
                <option value="<?= (int)$sp['id'] ?>" <?= $selectedMasterId === (int)$sp['id'] ? 'selected' : '' ?>>
                    <?= e($sp['name']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <?php if (isset($bookingErrors['master_id'])): ?>
            <div class="form-field__error"><?= e($bookingErrors['master_id']) ?></div>
        <?php endif; ?>
    </div>
    ```
  - Перед формой — объявить `$selectedMasterId = (int)($bookingInput['master_id'] ?? 0);`
- [ ] `templates/pages/admin/bookings/list.tpl` — **обновить**: добавить колонку «Мастер» в `<thead>` между «Услуга» и «Комментарий», в `<tbody>` — `<?= !empty($booking['master_name']) ? e($booking['master_name']) : '<span class="text-caption">—</span>' ?>`

## Out of scope

- Блок «Похожие услуги» на странице услуги — **отложен** из Phase 7 (решение разработчика)
- Валидация соответствия «мастер делает эту услугу» (через `service_specialists`) — не делаем, допускаем любого видимого мастера, даже если он не привязан к выбранной услуге
- Rate-limit, honeypot, флоу бронирования — остаются как есть
- Email-подтверждение клиенту о бронировании — не делаем
- Админ-редактирование заявки (смена мастера/услуги/комментария после) — не делаем
- SEO-мета, 500-страница, ресайз фото, страница «О клинике», акции, отзывы — следующие фазы
- Публичная часть, кроме моделей/контроллеров/передачи `$allVisibleSpecialists` и шаблона `booking-modal.tpl` — не трогаем
- Админка кроме `templates/pages/admin/bookings/list.tpl` — не трогаем
- Второй `.tpl` для модалки не создаём — остаётся **один** файл `booking-modal.tpl`
- Многоуровневые select (groupings, оптгруппы) — не делаем, достаточно плоского списка
- Фильтр / поиск по опциям кастомного select — не делаем
- Анимации появления выпадашки — не делаем (CLAUDE.md запрещает сложные анимации)
- Загружать мастеров AJAX'ом — не делаем, рендерим серверно

## Acceptance criteria

### БД и миграция
- [ ] `php database/init.php` создаёт обновлённую БД: `PRAGMA table_info(bookings)` показывает `master_id INTEGER NULL`
- [ ] FK работает: удаление мастера через `/admin/specialists/{id}/delete` → у заявок с этим `master_id` поле становится NULL (ON DELETE SET NULL)

### Модалка — кастомный select
- [ ] На любой публичной странице (`/`, `/services`, `/specialists`, `/contacts`, `/policy`, `/terms`) клик по «Записаться» открывает модалку
- [ ] Поле «Услуга» — внешне выглядит как `.input` (не нативный select), клик открывает стилизованный выпадающий список из 8 опций
- [ ] Поле «Мастер» присутствует, по умолчанию «Любой свободный», список содержит всех видимых мастеров
- [ ] Клик по опции в списке — обновляет отображение в триггере, значение попадает в `native.value`
- [ ] Клик вне списка — список закрывается
- [ ] Клавиатура: Tab фокусирует trigger; ↓/↑ в закрытом списке открывает его; ↓/↑ в открытом — меняет активную опцию; Enter выбирает активную и закрывает; Escape закрывает без изменения
- [ ] ARIA: `role="combobox"` + `aria-expanded="true/false"` на trigger; `role="listbox"` на list; `role="option"` + `aria-selected` на элементах

### Валидация и сохранение
- [ ] POST `/booking` с валидным `master_id` → запись в `bookings.master_id` соответствует
- [ ] POST `/booking` без `master_id` (значение «Любой свободный», value="") → `bookings.master_id` = NULL
- [ ] POST `/booking` с `master_id=99999` → редирект на referer с flash «Проверьте данные формы», ошибка поля master_id, запись не создана
- [ ] POST `/booking` с `master_id` = id скрытого мастера (is_visible=0) → такая же ошибка, запись не создана

### Email и админка
- [ ] Письмо админу (в `storage/mail-log/*.txt`) содержит строку «Мастер: {имя}» если задан, иначе «Мастер: любой свободный / не выбран»
- [ ] `/admin/bookings` таблица: между «Услуга» и «Комментарий» видна колонка «Мастер» — имя или прочерк «—»

### Регрессии и устойчивость
- [ ] Без JS (например, отключение JS в DevTools) — модалка показывает native `<select>`'ы (видимость: `.custom-select__native` не рендерится как `display:none`, а off-screen), форма отправляется корректно
- [ ] Все роуты Phase 1–6 работают: `/`, `/services`, `/specialists`, `/services/{slug}`, `/specialists/{slug}`, `/contacts`, `/policy`, `/terms`, `/booking` (POST), `/admin/*`
- [ ] В консоли браузера нет JS-ошибок
- [ ] В логах PHP нет warnings/notices
- [ ] Адаптив 320/768/1024/1440: модалка и кастомный select не ломаются

## Important rules

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`, `docs/specs/js.md`
- SQL **только** в `app/models/`
- **Progressive enhancement**: native `<select>` — источник правды. CSS прячет его через off-screen (position:absolute;opacity:0;pointer-events:none;height:0;), **не** через `display:none`. JS строит визуальный слой поверх. Без JS — native полноценно работает.
- **ARIA**: обязательные атрибуты — `role="combobox"`, `aria-expanded`, `aria-controls`; `role="listbox"` на list; `role="option"` + `aria-selected` на опциях
- **Клавиатура**: Tab, ↑, ↓, Enter, Escape
- `change` на native диспатчится через `dispatchEvent(new Event('change', {bubbles:true}))` — чтобы остальные слушатели видели новое значение
- `booking-modal.js` при предзаполнении `service_id` диспатчит `change` после `select.value = id`
- Валидатор использует `getSpecialistById($id)` + проверку `is_visible === 1`
- Email обогащается именем мастера через третий параметр функции `sendBookingNotification`
- CSS и JS синхронизируются с `prototypes/assets/`
- Если контроллер страницы не передал `$allVisibleSpecialists` — шаблон использует `?? []` и показывает только «Любой свободный»
- Миграция через `init.php` — пересоздание БД
- `booking-modal.tpl` остаётся **одним** файлом
- Не трогать файлы вне Scope
