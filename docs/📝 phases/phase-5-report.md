# Phase 5 — Коллекция кнопок и статусы заявок

**Дата:** 2026-12-18

---

## Что сделано

- В дизайн-систему добавлены три новых варианта CTA (`.btn--gold`, `.btn--rose`, `.btn--sage`) с шестью токенами в `vars.css` и примером использования `.btn--sage` на карточках мастеров
- Добавлена отдельная ботаническая подгруппа «Leaf» (`#EEF2EC`, `#4A6B53`, `#3A4D39`) с модификатором `.chip--leaf` для тегов специализаций
- Полный визуальный апдейт карточек мастера: имя стало weight 600, чипы перешли на leaf-зелёный, круглая стрелка на карточке услуги — 48×48 в sage-цвете
- В таблицу `bookings` добавлено поле `status` (new/handled/cancelled, default 'new') с индексом
- В модели заявок появились `getAllBookings(?string)`, `countBookingsByStatus`, `countNewBookings`, `updateBookingStatus`, `getBookingById`
- В админке `/admin/bookings` появились табы `Все | Новые | Обработаны | Отменены` со счётчиками, колонка «Статус» с бейджем, inline-кнопки «Обработать»/«Отменить»/«Вернуть в новые» в зависимости от текущего статуса
- На дашборд добавлена 4-я плитка «Новых заявок» с янтарным акцентом и ссылкой на отфильтрованный список

---

## Кратко

После Phase 5 админ перестал быть пассивным наблюдателем за заявками — теперь он прямо из таблицы отмечает, какие обработал, а какие отменил, и фильтрует по статусу одним кликом. На дашборде сразу видно непрочитанное — янтарная плитка «Новых заявок» с цифрой. Параллельно дизайн-система выросла: появились три новых цветных CTA и отдельная ботаническая подгруппа Leaf для тегов. Карточка мастера визуально выросла в ценности — имя стало жирнее, теги специализаций ушли в тёплый зелёный, а стрелки на карточках услуг стали крупнее и ярче (sage-круги 48×48). Публичная часть ни строчкой не изменилась по функционалу — публика продолжает работать как в Phase 4, но смотрится теперь более «собранно».

---

## Описание проблемы

До Phase 5 заявки лежали в таблице плоским списком — нельзя было понять, с какой из них админ уже работал, какую отклонил, какая требует ответа. На дашборде счётчик «Заявок всего» рос, но какой из них новая — невидно, приходилось вручную помнить или сверяться с email'ами. Параллельно у дизайн-системы был единственный акцентный цвет (золотистая латунь), и все CTA на сайте выглядели одинаково — в карточке мастера бледная `.btn--secondary` терялась, а визуального способа отделить «запись» от «подробнее» или «активации акции» в будущем не было.

---

## Схема решения

Phase 5 разбита на два таска по принципу «сначала быстрая визуальная итерация, потом бизнес-функционал».

**Таск 1 — расширение коллекции кнопок.** Правка минимальная и целенаправленная: 6 токенов в `vars.css` (gold/rose/sage, каждый с `-hover`), 3 модификатора в `button.css` (все через `var(--...)`, без хардкода). Замена `btn--secondary` → `btn--sage` на кнопке «Записаться» в трёх шаблонах, где эта карточка встречается: `specialists/list.tpl`, `home.tpl` (блок «Наша команда»), `services/show.tpl` (блок «Мастера, которые делают эту процедуру»). Параллельно те же правки синхронизированы с прототипом в `prototypes/assets/css/` и показательно продемонстрированы в разделе «Кнопки» на `prototypes/ui-design-system.html` — туда добавлен подраздел «Дополнительная CTA-палитра».

**По ходу Phase 5 — отдельный «вечер дизайна».** Пока оценивали результат Таск 1, с пользовательской стороны пришёл пакет визуальных правок: добавить leaf-палитру (`#EEF2EC`, `#3A4D39`, `#4A6B53`), заменить теги `.chip--soft` на новый `.chip--leaf` на всех карточках мастера, поднять имя мастера до weight 600, увеличить `.service-card__cta` до 48×48 и перекрасить в sage. Всё сделано в тех же четырёх файлах CSS (vars, badge, card в assets + prototypes) и четырёх шаблонах, UI-страница синхронизирована.

**Таск 2 — статусы заявок.** Миграция через `init.php` (без ALTER TABLE): `status TEXT NOT NULL DEFAULT 'new'` + `idx_bookings_status`. В `app/models/booking.php` переписан `getAllBookings(?string $status)` с опциональным фильтром + добавлены `countBookingsByStatus`, `countNewBookings`, `updateBookingStatus`, `getBookingById`; `createBooking` теперь явно передаёт `status='new'` в INSERT. В контроллере `admin/bookings.php` появилась константа-whitelist `BOOKING_STATUSES = ['new','handled','cancelled']` плюс `BOOKING_STATUS_LABELS` для русских подписей во flash-сообщениях. Новый URL-паттерн `POST /admin/bookings/{id}/status` обрабатывает экшн — валидация id (`requireNumericId` + `requireFound`), whitelist статуса (невалидный → `abort404`), обновление, flash, редирект с сохранением фильтра из `Referer`. В `admin/dashboard.php` добавлен `countNewBookings` для 4-й плитки. Шаблон `bookings/list.tpl` переписан с табами `.catalog-filters .tabs--pills` (реюз из `/services`), колонкой «Статус» с `.badge--warning/success/error` и колонкой «Действия» с условной рендерингом кнопок в зависимости от текущего статуса — для `new` показаны «Обработать» (`.btn--sage`) и «Отменить» (`.btn--ghost` с `confirm()`), для `handled` только «Отменить», для `cancelled` только «Вернуть в новые». На дашборде 4-я `.stat-card` подсвечена цветом `--color-accent-gold` и бейджем «new».

**Отклонения и решения по ходу:**
- Отдельный валидатор для статуса не делали — проверка whitelist происходит в контроллере и этого достаточно.
- `BOOKING_STATUS_LABELS` сделана константой в контроллере, а не в модели — это UI-слой, в SQL она не нужна.
- Фильтр в `Referer` переносится через `parse_url` + `parse_str` — чтобы после смены статуса пользователь оставался на той же вкладке (например, продолжал обрабатывать «Новые»).

---

## Затронутые файлы

### Таск 1 — Коллекция кнопок (+ визуальные правки по ходу фазы)

| Файл | Изменение |
|------|-----------|
| `assets/css/base/vars.css` | Изменён — 6 токенов `--color-accent-gold/-hover/-rose/-hover/-sage/-hover` + 3 токена Leaf-подгруппы (`--color-leaf-bg/-dark/-accent`) |
| `assets/css/blocks/button.css` | Изменён — модификаторы `.btn--gold`, `.btn--rose`, `.btn--sage` |
| `assets/css/blocks/badge.css` | Изменён — модификатор `.chip--leaf` и его interactive-hover |
| `assets/css/blocks/card.css` | Изменён — `.specialist-card__name` (weight 600), `.service-card__cta` (48×48, sage-фон + hover) |
| `prototypes/assets/css/base/vars.css` | Изменён — синхронизирован с assets |
| `prototypes/assets/css/blocks/button.css` | Изменён — синхронизирован с assets |
| `prototypes/assets/css/blocks/badge.css` | Изменён — синхронизирован с assets |
| `prototypes/assets/css/blocks/card.css` | Изменён — синхронизирован с assets |
| `prototypes/ui-design-system.html` | Изменён — подраздел «Дополнительная CTA-палитра» в разделе «Кнопки», подраздел «Leaf — ботаническая зелень» в палитре, пример `.chip--leaf`, карточки мастера переведены на `.chip--leaf` + `.btn--sage` |
| `prototypes/service.html` | Изменён — `.btn--secondary btn--sm specialist-card__cta` → `.btn--sage btn--sm` на карточках мастеров блока похожих процедур |
| `templates/pages/specialists/list.tpl` | Изменён — кнопка «Записаться» → `.btn--sage`, чипы → `.chip--leaf` |
| `templates/pages/home.tpl` | Изменён — то же в блоке «Наша команда» |
| `templates/pages/services/show.tpl` | Изменён — то же в блоке «Мастера, которые делают эту процедуру» |
| `templates/pages/specialists/show.tpl` | Изменён — чипы специализаций в hero → `.chip--leaf` |

### Таск 2 — Статусы заявок

| Файл | Изменение |
|------|-----------|
| `database/schema.sql` | Изменён — `bookings.status TEXT NOT NULL DEFAULT 'new'` + `idx_bookings_status` |
| `app/models/booking.php` | Изменён — `getAllBookings(?string)`, `countBookingsByStatus`, `countNewBookings`, `updateBookingStatus`, `getBookingById`, `createBooking` явно сохраняет `status='new'` |
| `app/controllers/admin/bookings.php` | Изменён — константы `BOOKING_STATUSES` + `BOOKING_STATUS_LABELS`, POST-ветка `/admin/bookings/{id}/status` с whitelist + flash + редирект с сохранением фильтра, list с резолвом `?status=` |
| `app/controllers/admin/dashboard.php` | Изменён — `countNewBookings` → `newBookingsCount` в шаблон |
| `templates/pages/admin/bookings/list.tpl` | Изменён — табы `.catalog-filters .tabs--pills`, колонка «Статус» с бейджем, колонка «Действия» с условными inline-формами POST |
| `templates/pages/admin/dashboard.tpl` | Изменён — 4-я `.stat-card` «Новых заявок» с янтарным акцентом и бейджем |

---

## Acceptance criteria

### Таск 1 — Кнопки
- [x] В `vars.css` появились 6 новых токенов `--color-accent-gold/-hover/-rose/-hover/-sage/-hover`
- [x] В `button.css` появились три модификатора; цвета фона соответствуют заданным hex (подтверждено computed styles)
- [x] На `/specialists` кнопка «Записаться» на карточке мастера теперь шалфейно-зелёная (`.btn--sage`)
- [x] На `/` и `/services/{slug}` в блоках мастеров те же кнопки стали `.btn--sage`
- [x] Существующие кнопки в других местах выглядят как раньше (шапка/футер — `.btn--primary` золотые)
- [x] Hover корректный на всех трёх новых вариантах
- [x] Коллекция добавлена в `prototypes/ui-design-system.html`

### Таск 2 — Статусы
- [x] `php database/init.php` создаёт обновлённую БД: `bookings.status` существует с default `'new'`
- [x] Отправка новой заявки через `/booking` создаёт запись со статусом `new` (подтверждено вставкой INSERT и чтением)
- [x] `/admin/bookings` — таблица, колонка «Статус» с правильными бейджами `.badge--warning/success/error`
- [x] Табы `Все (3) | Новые (2) | Обработаны (1) | Отменены (0)` работают, счётчики корректны
- [x] `/admin/bookings?status=new` — только `new`; `?status=bad` → сброс на «Все»
- [x] В строке с `new` есть кнопки «Обработать» (`.btn--sage`) и «Отменить» (`.btn--ghost` с `confirm()`)
- [x] POST `/admin/bookings/{id}/status` с `status=handled` — заявка переходит, flash «Статус заявки «Иван» обновлён на «Обработана»», редирект сохраняет фильтр из Referer
- [x] POST с `status=bad` или несуществующим id → 404
- [x] На `/admin` 4-я плитка «Новых заявок» показывает корректное число со ссылкой на `/admin/bookings?status=new`
- [x] Плитка визуально выделена (янтарный `color: var(--color-accent-gold)` + бейдж «new»)
- [x] Регрессий нет: все публичные и админские роуты работают как после Phase 4
- [x] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings
- [x] Адаптив 320/768/1024/1440 — табы и кнопки не ломаются

---

## Что дальше

- Phase 6 по плану — Контакты + техдолг: страница контактов с картой и формой обратной связи, cookie-баннер, политика конфиденциальности, кастомный стилизованный select в модалке заявки, поле «любимый мастер» в форме заявки, блок «Похожие услуги» на странице услуги
- Обновить `docs/database-schema.md` — добавить `bookings.status` + индекс
- Применение `.btn--gold` и `.btn--rose` в разметке — пока только в коллекции; по мере роста сайта найдутся места (например, `.btn--gold` для баннеров акций, `.btn--rose` для soft-CTA «Подробнее»)
