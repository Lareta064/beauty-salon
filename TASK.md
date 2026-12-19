# Current Task

## Current phase
Phase 8 — Закрыть Минимальный тир

## Task
Таск 3 — Настройки сайта + страница 500: таблица `site_settings` (key/value), модель, валидатор, админ-страница `/admin/settings` с единой формой; настройки читаются в header/footer/contacts; шаблон `500.tpl` рендерится из exception/shutdown-handler.

## Scope

### База данных
- [ ] `database/schema.sql` — **обновить**: таблица `site_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL DEFAULT '')`
- [ ] `database/seeds.sql` — **обновить**: 6 записей с дефолтами LUMINA:
  - `site_phone`    = `+7 (495) 123-45-67`
  - `site_email`    = `info@lumina-clinic.ru`
  - `site_address`  = `г. Москва, ул. Тверская, 12`
  - `site_hours`    = `Ежедневно 09:00–21:00`
  - `instagram_url` = `` (пусто)
  - `telegram_url`  = `` (пусто)
- [ ] `database/init.php` — обновить сводку (добавить `site_settings`)

### Модель
- [ ] `app/models/settings.php` — создать:
  - `getAllSettings(): array` — ассоциативный массив `[key => value]`, с внутренним статическим кэшем на запрос
  - `getSetting(string $key, string $default = ''): string` — одно значение (через кэш `getAllSettings()`)
  - `setSetting(string $key, string $value): void` — одна запись (`INSERT OR REPLACE`)
  - `setSettings(array $pairs): void` — все разом в транзакции (`INSERT OR REPLACE`)

### Валидатор
- [ ] `app/validators/settings.php` — `validateSettingsData(array $post): array`:
  - `site_phone`: до 50 символов (опционально)
  - `site_email`: `filter_var(FILTER_VALIDATE_EMAIL)` если не пусто
  - `site_address`: до 200 символов
  - `site_hours`: до 100 символов
  - `instagram_url`: если не пусто — `filter_var(FILTER_VALIDATE_URL)`
  - `telegram_url`: аналогично

### Контроллеры
- [ ] `app/controllers/admin/settings.php` — создать:
  - GET: `renderTemplate('pages/admin/settings/form.tpl', ['settings' => getAllSettings(), 'errors' => [], 'input' => []])`
  - POST: валидация, `setSettings([...6 ключей...])`, flash «Настройки обновлены», редирект на `/admin/settings`; при ошибках — рендер формы с `errors` и `input`
- [ ] `app/controllers/admin/_router.php` — **обновить**: ветка `'settings' => require ROOT . 'app/controllers/admin/settings.php'`

### Error handler
- [ ] `app/core/error-logger.php` — **обновить**:
  - В `set_exception_handler`: после `http_response_code(500)` + логирования — `require ROOT . 'templates/pages/500.tpl'; exit;`
  - В `register_shutdown_function`: аналогично для фатальных ошибок — рендерить `500.tpl` вместо `echo`
  - 500-шаблон не должен обращаться к БД и не зависеть от `header.tpl`/`footer.tpl`

### Шаблоны admin
- [ ] `templates/pages/admin/settings/form.tpl` — создать: единая форма с 6 полями, flash-алерт при успехе, подсветка ошибок валидации
- [ ] `templates/partials/admin-header.tpl` — **обновить**: пункт «Настройки» в сайдбаре после «Акции»; `$activeNav === 'settings'`

### Шаблоны public — читать настройки через `getSetting()`
- [ ] `templates/partials/header.tpl` — **обновить**: `site_header__phone`, `site_nav__phone`, `site_header__hours`, `site_nav__hours` — берутся из `getSetting('site_phone', ...)`, `getSetting('site_hours', ...)`; `tel:` href — очищенный номер (цифры + `+`)
- [ ] `templates/partials/footer.tpl` — **обновить**: `address`, телефон, email, иконки Instagram/Telegram (если URL пустой — скрыть ссылку)
- [ ] `templates/pages/contacts.tpl` — **обновить**: блок «Салон LUMINA» (адрес, телефон, email, часы, соцсети) — из настроек
- [ ] `templates/pages/500.tpl` — создать по образцу `404.tpl`, самодостаточный HTML (`<link rel="stylesheet" href="<?= HOST ?>assets/css/main.css">`, `.auth-page`/`.auth-card`), текст «Что-то пошло не так. Попробуйте обновить страницу позже.»

## Out of scope

- Админ-редактура юр. текстов `/policy`, `/terms` — не делаем
- SEO-мета (title/description) редактируемые — следующая фаза
- Генерация 2x-версий и ресайз фото — следующая фаза
- Редактируемые координаты карты в контактах — `iframe` остаётся с текущими координатами (37.605, 55.760)
- Загрузка логотипа/favicon через настройки — не делаем
- Логин, смена пароля админа, роли — не трогаем
- Другие админ-разделы (услуги/мастера/категории/специализации/отзывы/акции/заявки/обращения) — не правим
- Публичка кроме header/footer/contacts/500 — не трогаем
- CSS и JS — не создаём и не правим

## Acceptance criteria

### БД и миграция
- [ ] `php database/init.php` создаёт обновлённую БД: `site_settings` — 6 записей
- [ ] Сводка в `init.php` показывает `site_settings: 6 записей`

### Админка — Settings
- [ ] `/admin/settings` открывается, форма предзаполнена значениями из БД
- [ ] В сайдбаре появился пункт «Настройки», подсветка активного
- [ ] POST с валидными данными → все 6 ключей сохранены (`INSERT OR REPLACE` в транзакции), flash «Настройки обновлены», редирект на `/admin/settings`
- [ ] POST с невалидным email → ошибка `site_email` в форме, прочие поля не затёрты, flash не показан, запись не изменена
- [ ] POST с невалидным `instagram_url` (например, `not-a-url`) → ошибка `instagram_url`, остальное сохранено в полях
- [ ] POST с пустым `instagram_url` и `telegram_url` → валидация проходит (поля опциональные), значения сохраняются пустыми

### Публика — шапка
- [ ] В шапке `.site-header__phone` и `.site-nav__phone` показывают `getSetting('site_phone')`
- [ ] `.site-header__hours` и `.site-nav__hours` показывают `getSetting('site_hours')`
- [ ] После смены телефона в админке и перезагрузки — в шапке новое значение
- [ ] `tel:` href построен из цифр телефона (пробелы/скобки убраны)

### Публика — футер
- [ ] Адрес, телефон, email в футере — из настроек
- [ ] Если `instagram_url` пустой → ссылка Instagram скрыта (аналогично для Telegram)
- [ ] Если оба соцсеть-URL есть — обе иконки видны и ведут на правильные URL

### Публика — контакты
- [ ] На `/contacts` блок «Салон LUMINA» (адрес, телефон, email, часы) — из настроек
- [ ] Соцсети в блоке — по тем же правилам (пустые URL = скрытые иконки)

### Страница 500
- [ ] Временный `throw new \Exception('test')` в любом публичном контроллере → HTTP 500, рендер `pages/500.tpl`
- [ ] `500.tpl` рендерится без ошибок, даже если БД недоступна
- [ ] Ошибка записана в `storage/logs/errors-YYYY-MM-DD.log`
- [ ] После удаления тестового `throw` страница снова работает

### Регрессии
- [ ] Все роуты Phase 1–7 и Таск 1–2 Phase 8 работают (`/`, `/services`, `/specialists`, `/contacts`, `/policy`, `/terms`, `/promo`, `/admin/*`)
- [ ] В консоли браузера нет JS-ошибок
- [ ] В логах PHP нет warnings/notices (кроме намеренного `throw` при проверке 500)
- [ ] Адаптив 320/768/1024/1440 — ничего не ломается

## Important rules

- Следовать `docs/project-structure.md`, `docs/app/ARCHITECTURE.md`, `docs/specs/php.md`, `docs/specs/html.md`
- SQL **только** в `app/models/`
- Все строки из БД в шаблонах — через `e()`
- `getAllSettings()` кэширует результат в статической переменной — по одному запросу к БД за весь request
- `setSettings()` — транзакция (`beginTransaction()` → `INSERT OR REPLACE` для каждого ключа → `commit()`)
- Миграция через `init.php` — пересоздание БД
- `getSetting('site_phone', '+7 (495) 123-45-67')` — всегда с дефолтом на случай отсутствия ключа
- Email в футере → `mailto:` href, телефон → `tel:` href с очищенным номером
- `telCleaned` в шаблоне — inline: `preg_replace('/[^\d+]/', '', $phone)` через вспомогательную функцию в `app/core/helpers.php` или прямо в header/footer (один раз)
- `500.tpl` — самодостаточный: `<!DOCTYPE html>`, своя разметка, НЕ подключает `header.tpl`/`footer.tpl` (там flash, cookies, модалки — всё что может упасть)
- 500-handler рендерит шаблон через `require` (не `renderTemplate()` — рендерер может сам упасть)
- `app/models/settings.php` нужно подключать в любом контроллере, который использует `getSetting()` в шаблоне; проще — подключить в `index.php` после `db.php`, до роутера (глобально доступно) — обсудить при реализации
- Пункт сайдбара «Настройки» — **после** «Акции»
- Не создавать новые CSS-блоки
- Не трогать файлы вне Scope
