# Phase 5 — Коллекция кнопок и статусы заявок

## Цель
В дизайн-систему добавляются три новых цветных варианта кнопок. Администратор отмечает статус каждой заявки (новая / обработана / отменена), фильтрует таблицу по статусу и видит на дашборде отдельный счётчик непрочитанных заявок.

## Порядок реализации
- **Таск 1 — Расширение коллекции кнопок:** 3 новых CSS-токена и 3 новых модификатора `.btn--gold` / `.btn--rose` / `.btn--sage` в `vars.css` + `button.css`. Существующие классы кнопок не трогаем. Применяем `.btn--sage` на кнопке «Записаться» на карточке мастера как первый пример использования.
- **Таск 2 — Статусы заявок:** поле `status` в таблице `bookings` (с миграцией через `init.php`), модель + контроллер + шаблон админки получают табы фильтра + бейдж-колонку + inline-экшны POST, на дашборде появляется отдельная плитка «Новых заявок».

## Публичная часть
Публичная часть в этой фазе не меняется. `/booking` (POST) продолжает сохранять заявку с дефолтным статусом `new`.

## Админка
| Маршрут | Описание |
|---------|----------|
| `/admin` | **Обновить:** добавить плитку «Новых заявок» с цветовой подсветкой (`.btn--gold` или бейдж) рядом с существующими. |
| `/admin/bookings` | **Обновить:** колонка «Статус» со бейджем, табы `Все | Новые | Обработаны | Отменены` через `?status=slug`, в строке таблицы быстрые POST-кнопки «Обработать» / «Отменить» (видимы только когда статус позволяет). |
| `/admin/bookings/{id}/status` (POST) | Обновить статус (`new` → `handled` → `cancelled` или напрямую `cancelled`). Поле `status` приходит в POST-теле. |

## База данных
| Таблица | Поля |
|---------|------|
| `bookings` | **Миграция:** добавить `status TEXT NOT NULL DEFAULT 'new'` + `idx_bookings_status`. Допустимые значения: `new`, `handled`, `cancelled`. |

## Прототипы

**Страницы:**
- `prototypes/admin/bookings.html` → `/admin/bookings`. В прототипе уже есть колонка со статусами и фильтр-табы.
- `prototypes/ui-design-system.html` — раздел «Кнопки» для референса визуальных вариантов.

Отдельного прототипа для нового цветного CTA на карточке мастера нет — используем те же классы и структуру, что в Phase 2–4, просто меняется CSS-модификатор.

Вёрстку брать напрямую из прототипов. Для бейджей статуса — уже есть `.badge .badge--success / --warning / --error` в `assets/css/blocks/badge.css`.

## Файлы для создания

### Таск 1 — Расширение коллекции кнопок

- [ ] `assets/css/base/vars.css` — **обновить**: добавить 6 новых токенов:
  ```
  --color-accent-gold:         #C88A3B;
  --color-accent-gold-hover:   #B07833;
  --color-accent-rose:         #FBE8E5;
  --color-accent-rose-hover:   #F4D6D1;
  --color-accent-sage:         #6B8A5A;
  --color-accent-sage-hover:   #5A7A4A;
  ```
- [ ] `assets/css/blocks/button.css` — **обновить**: добавить три модификатора в блок кнопок. Стилистика — bg + text-color + hover. Обводка/box-shadow как у `.btn--primary` для консистентности.
  - `.btn--gold` — bg `--color-accent-gold`, text `--color-text-inverse` (белый), hover `--color-accent-gold-hover`
  - `.btn--rose` — bg `--color-accent-rose`, text `--color-text-primary` (тёмный), hover `--color-accent-rose-hover`
  - `.btn--sage` — bg `--color-accent-sage`, text `--color-text-inverse`, hover `--color-accent-sage-hover`
- [ ] `templates/pages/specialists/list.tpl` — **обновить**: `btn--secondary` на кнопке «Записаться» внутри `.specialist-card__cta` → `btn--sage` (первое применение, живой пример в каталоге)
- [ ] `templates/pages/home.tpl` — **обновить** (опционально): то же для карточек в блоке «Наша команда»
- [ ] `templates/pages/services/show.tpl` — **обновить** (опционально): то же для карточек мастеров в блоке «Мастера, которые делают эту процедуру»

Существующие `.btn--primary`, `.btn--secondary`, `.btn--ghost`, `.btn--link`, `.btn--sm`, `.btn--lg`, `.btn--full-width` **не трогаем**.

### Таск 2 — Статусы заявок

- [ ] `database/schema.sql` — **обновить**: `bookings.status TEXT NOT NULL DEFAULT 'new'` + `idx_bookings_status`
- [ ] `database/seeds.sql` — изменений нет (bookings остаются пустыми, добавятся через публичную форму)
- [ ] `database/init.php` — обновить сводку
- [ ] `app/models/booking.php` — **обновить**:
  - `getAllBookings(?string $status = null): array` — опциональный фильтр
  - `countBookingsByStatus(?string $status = null): int`
  - `countNewBookings(): int` — шорткат для дашборда
  - `updateBookingStatus(int $id, string $status): void`
  - `createBooking` — сохраняет `status = 'new'` (явный INSERT)
- [ ] `app/validators/booking.php` — ничего не меняем; валидация статуса — в контроллере (whitelist)
- [ ] `app/controllers/admin/bookings.php` — **обновить**:
  - В list-ветке: query-param `status`, резолв через whitelist (`new`/`handled`/`cancelled`/null для «Все»), подсчёт счётчиков по статусам для табов, передача всего в шаблон
  - Новая ветка: если `$segments[2]` — numeric id, `$segments[3] === 'status'` и POST — валидация статуса (whitelist), `updateBookingStatus`, flash, redirect
- [ ] `app/controllers/admin/dashboard.php` — **обновить**: `countNewBookings` для 4-й плитки «Новых заявок»
- [ ] `templates/pages/admin/bookings/list.tpl` — **обновить**:
  - Табы `Все (N) | Новые (N) | Обработаны (N) | Отменены (N)`
  - Новая колонка «Статус» с бейджем (`.badge--warning` для new, `.badge--success` для handled, `.badge--error` для cancelled)
  - Новая колонка «Действия» (если ещё нет): две POST-формы кнопками-экшнами — «Обработать» (видна при `new`), «Отменить» (видна при `new` или `handled`)
- [ ] `templates/pages/admin/dashboard.tpl` — **обновить**: 4-я плитка «Новых заявок» со ссылкой на `/admin/bookings?status=new`

## Что НЕ входит в фазу

- Применение новых кнопок везде — делаем точечно только в 1–3 местах (`/specialists`, опц. главная и страница услуги), остальной сайт продолжает на старых классах
- Применение `.btn--gold` и `.btn--rose` — не применяем сразу, они просто появляются в коллекции
- Любые изменения на публичной части каталога/карточки/модалки заявки (кроме замены класса `.btn--secondary` → `.btn--sage` на 1–3 карточках)
- Страница контактов, форма обратной связи, карта — Phase 6
- Cookie-баннер, политика конфиденциальности — Phase 6
- Кастомный стилизованный select в модалке — Phase 6
- Блок «Похожие услуги» на странице услуги — отдельный таск Phase 6+
- Поле «любимый мастер» в форме заявки — Phase 6+
- Акции, отзывы через админку, прайс-лист отдельной страницей — Средний тир, Phase 7+
- Email-уведомления клиенту о смене статуса — не делаем
- История изменения статуса (audit log) — не делаем
- Admin-страница редактирования одной заявки — не нужна, статус меняется из таблицы

## Важные правила

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`
- SQL только в `app/models/`. Логика не в шаблонах.
- Статус в URL-параметре и в POST — через whitelist `['new', 'handled', 'cancelled']`. Невалидное значение → молчаливый сброс на «Все» (для фильтра) или `abort404()` (для POST обновления)
- Все мутирующие действия — только POST (PRG). Переходы между статусами допустимы любые (new → handled, new → cancelled, handled → cancelled, cancelled → new — для «ошиблись»); UI подсказывает основные сценарии кнопками
- Query-string в ссылках табов — через `http_build_query`
- CSS-токены новых цветов — обязательно через `var(--...)`, не хардкодить hex в button.css
- Разметка бейджей — через существующие `.badge .badge--success/--warning/--error`
- Миграция через `init.php` — пересоздание БД
- Не трогать файлы вне Scope. Публичка кроме 1–3 карточек мастера остаётся как есть.

## Definition of Done

### Таск 1 — Кнопки
- [ ] В `vars.css` появились 6 новых токенов `--color-accent-gold/-hover/-rose/-hover/-sage/-hover`
- [ ] В `button.css` появились три модификатора; их визуальное соответствие проверено (цвета фона совпадают с заданными hex)
- [ ] На `/specialists` кнопка «Записаться» на карточке мастера теперь шалфейно-зелёная (`.btn--sage`)
- [ ] (Опционально) На `/` и `/services/{slug}` в блоках мастеров те же кнопки стали `.btn--sage`
- [ ] Существующие кнопки в других местах выглядят как раньше
- [ ] Hover корректный на всех трёх новых вариантах

### Таск 2 — Статусы
- [ ] `php database/init.php` создаёт обновлённую БД: `bookings.status` существует
- [ ] Отправка новой заявки через `/booking` создаёт запись со статусом `new`
- [ ] `/admin/bookings` — таблица, колонка «Статус» с правильными бейджами
- [ ] Табы `Все (N) | Новые (N) | Обработаны (N) | Отменены (N)` работают, счётчики корректны
- [ ] `/admin/bookings?status=new` — только заявки со статусом `new`; `?status=bad` → сброс на «Все»
- [ ] В строке с новой заявкой видны кнопки «Обработать» и «Отменить»; в обработанной — только «Отменить»; в отменённой — экшнов нет (или только «Вернуть в новые», опционально)
- [ ] POST `/admin/bookings/{id}/status` (с `status=handled`) — обновляет запись, flash «Заявка Ивана обработана», редирект на `/admin/bookings`
- [ ] POST с `status=bad` или несуществующим id → 404 или flash-ошибка
- [ ] На `/admin` 4-я плитка «Новых заявок» показывает корректное число со ссылкой на отфильтрованный список
- [ ] Регрессий нет: `/`, `/services`, `/services?category=*`, `/services/{slug}`, `/specialists`, `/specialists/{slug}`, `/admin/categories`, `/admin/specializations`, `/admin/services`, `/admin/specialists`, `/booking` — всё работает как после Phase 4
- [ ] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings
- [ ] Адаптив 320/768/1024/1440 — ничего не ломается
