# Phase 2 — Мастера (специалисты)

## Цель
Клиент может посмотреть команду салона в каталоге `/specialists` и увидеть на странице любой процедуры, какие мастера её делают. Администратор может заводить и редактировать мастеров и указывать, какие услуги каждый выполняет.

## Порядок реализации
- **Таск 1 — БД + админка мастеров + привязка к услугам:** таблицы `specialists` и `service_specialists`, модель, валидатор, CRUD `/admin/specialists/*`, чекбоксы «кто делает эту услугу» в форме редактирования услуги.
- **Таск 2 — Публичный каталог + интеграция:** страница `/specialists`, блок «Мастера, которые делают эту процедуру» на `/services/{slug}`, блок команды на главной (превью 3–4 мастера).

## Публичная часть
| Маршрут | Описание |
|---------|----------|
| `/specialists` | Каталог мастеров — сетка видимых карточек (фото, роль, имя, опыт, CTA «Записаться»). Без фильтра и пагинации. |
| `/services/{slug}` | На существующую страницу услуги добавляется блок «Мастера, которые делают эту процедуру» — карточки привязанных мастеров. Если мастеров нет — блок не выводится. |
| `/` | На главную добавляется блок «Наша команда» (превью до 4 мастеров с `is_visible=1`, сортировка по `sort_order`, ссылка «Все врачи →» на `/specialists`). |

## Админка
| Маршрут | Описание |
|---------|----------|
| `/admin/specialists` | Таблица мастеров (фото, имя, роль, опыт, статус, действия). |
| `/admin/specialists/create` | Форма создания (GET + POST). |
| `/admin/specialists/{id}/edit` | Форма редактирования (GET + POST). Можно отметить галочками, какие услуги проводит мастер. |
| `/admin/specialists/{id}/delete` | Удаление (POST, с подтверждением). Связи в `service_specialists` удаляются каскадом. |
| `/admin/services/{id}/edit` | На существующую форму услуги добавляется блок чекбоксов «Кто делает эту услугу» — список всех мастеров. |

## База данных
| Таблица | Поля |
|---------|------|
| `specialists` | id (PK), name (TEXT), role (TEXT — «Врач-косметолог» и т.п.), experience_years (INTEGER), bio (TEXT, nullable), photo (TEXT, nullable — имя файла в `uploads/specialists/`), is_visible (INTEGER 0/1, default 1), sort_order (INTEGER, default 0), created_at, updated_at |
| `service_specialists` | service_id (INTEGER, FK → services.id ON DELETE CASCADE), specialist_id (INTEGER, FK → specialists.id ON DELETE CASCADE), PRIMARY KEY (service_id, specialist_id) |

Начальные данные:
- 4 демо-мастера в `specialists` (можно взять имена и роли из прототипа `prototypes/specialists.html`)
- Привязки `service_specialists` для существующих 8 демо-услуг (каждая услуга — 1–3 мастера)

## Прототипы

**Страницы:**
- `prototypes/specialists.html` → маршрут `/specialists`
- Блок `.specialist-card` из того же прототипа → переиспользуется на главной и странице услуги
- `prototypes/service.html` — там уже сверстан блок «Мастера, которые делают эту процедуру», структура берётся напрямую оттуда
- `prototypes/admin/services.html` — для референса формы услуги, в неё добавится блок чекбоксов «кто делает»

Отдельного прототипа для `/admin/specialists` нет — вёрстку таблицы и формы собрать по аналогии с `prototypes/admin/services.html` и дизайн-системой `prototypes/ui-design-system.html`. CSS-блок `.specialist-card` уже скопирован в `assets/css/blocks/` в Phase 1.

Вёрстку, CSS-классы и структуру разметки брать из прототипов напрямую. Новые CSS/JS не создавать — всё нужное уже есть в `assets/`.

## Файлы для создания

### Таск 1 — БД + админка мастеров + привязка к услугам

- [ ] `database/schema.sql` — **обновить**: добавить таблицы `specialists` и `service_specialists` + индексы
- [ ] `database/seeds.sql` — **обновить**: 4 демо-мастера + связи с услугами
- [ ] `database/init.php` — пересоздавать БД, как сейчас
- [ ] `app/models/specialist.php` — `getAllSpecialists(): array`, `getVisibleSpecialists(): array`, `getPopularSpecialists(int $limit): array`, `getSpecialistById(int $id): array|false`, `createSpecialist(array $data): int`, `updateSpecialist(int $id, array $data): void`, `deleteSpecialist(int $id): void`, `getSpecialistsByServiceId(int $serviceId): array`, `setServiceSpecialists(int $serviceId, array $specialistIds): void`
- [ ] `app/validators/specialist.php` — `validateSpecialistData(array $post): array` (name, role, experience_years, bio, sort_order)
- [ ] `app/services/image-upload.php` — **обновить**: добавить `saveSpecialistImage(array $file, int $specialistId): string|false`, `deleteSpecialistImageFile(string $filename): void` (или вынести в универсальный хелпер — на усмотрение)
- [ ] `app/controllers/admin/specialists.php` — list / create / edit / delete в одном файле (структура по образцу `admin/services.php`)
- [ ] `app/controllers/admin/_router.php` — **обновить**: добавить ветку `specialists`
- [ ] `app/controllers/admin/services.php` — **обновить**: на create/edit читать `$_POST['specialist_ids']`, после save вызывать `setServiceSpecialists()`
- [ ] `app/controllers/admin/dashboard.php` — **обновить**: добавить третью плитку «Мастеров» с `count(specialists)`
- [ ] `templates/pages/admin/specialists/list.tpl` — таблица мастеров
- [ ] `templates/pages/admin/specialists/form.tpl` — общая форма create/edit (поля name, role, experience_years, bio, photo, is_visible, sort_order)
- [ ] `templates/pages/admin/services/form.tpl` — **обновить**: добавить fieldset с чекбоксами «Кто делает эту услугу»
- [ ] `templates/partials/admin-header.tpl` — **обновить**: добавить пункт «Мастера» в сайдбар
- [ ] `templates/pages/admin/dashboard.tpl` — **обновить**: третья плитка
- [ ] `uploads/specialists/` — создать папку с `.gitkeep`

### Таск 2 — Публичный каталог + интеграция

- [ ] `app/controllers/specialists.php` — GET `/specialists`, рендерит `pages/specialists/list.tpl`
- [ ] `config/routes.php` — **обновить**: добавить маршрут `specialists`
- [ ] `app/controllers/home.php` — **обновить**: подтянуть `getPopularSpecialists(4)` в шаблон
- [ ] `app/controllers/services.php` — **обновить**: в show-ветке подтянуть `getSpecialistsByServiceId($service['id'])` в шаблон
- [ ] `templates/pages/specialists/list.tpl` — каталог
- [ ] `templates/pages/home.tpl` — **обновить**: блок «Наша команда» после «Популярных процедур» (или вместо «О клинике» — по месту, смотри `prototypes/home.html`, если там блока нет — добавить по дизайн-системе через `.specialist-card`)
- [ ] `templates/pages/services/show.tpl` — **обновить**: блок «Мастера, которые делают эту процедуру» после описания; скрывается, если список пуст
- [ ] `templates/partials/header.tpl` — **обновить**: добавить ссылку «Врачи» на `/specialists`, выделять активный пункт при `$activeNav === 'specialists'`
- [ ] `templates/partials/footer.tpl` — **обновить**: добавить ссылку «Врачи» в блок «Клиника»

## Что НЕ входит в фазу
- Страница одного мастера `/specialists/{slug}` (биография, портфолио, услуги) — Phase 3
- Фильтр по специализации в каталоге мастеров и теги как отдельная сущность — Phase 3
- Привязка «любимого мастера» в форме заявки (можно выбрать конкретного мастера) — Phase 3
- Кастомный select в модалке заявки (техдолг из Phase 1) — Phase 3
- Статусы заявок, категории услуг, акции, отзывы — Средний тир (Phase 4+)
- Генерация 2x-версий фото мастеров
- SEO-мета на каждой странице

## Важные правила
- Следовать `docs/project-structure.md` и `docs/app/ARCHITECTURE.md` (слои, PRG-паттерн)
- Следовать `docs/specs/php.md`, `docs/specs/html.md`, `docs/specs/css.md`, `docs/specs/js.md`
- SQL **только** в `app/models/`. Логика не в шаблонах.
- Все строки из БД и `$_POST` в шаблонах — через `e()`. Числовые ID — через `(int)`.
- `service_specialists` обновляется атомарно внутри транзакции: сначала `DELETE FROM service_specialists WHERE service_id = ?`, затем `INSERT` всех выбранных связей (простой и достаточный подход).
- Фото мастера валидируется через существующий `validateUploadedImage()`; имя файла санитизируется.
- Разметку, классы и структуру брать **напрямую из прототипов** и уже существующих CSS-блоков — свои классы не выдумывать.
- CSS и JS **не править** — всё необходимое уже в `assets/` после копирования в Phase 1.
- Админ-ссылка «Мастера» появляется в сайдбаре после `/admin/services`.
- Не трогать файлы вне раздела «Файлы для создания».

## Definition of Done
- [ ] В БД появились таблицы `specialists` (с 4 демо-мастерами) и `service_specialists` (с привязками для демо-услуг)
- [ ] `/admin/specialists` — таблица видна, пустое состояние обработано
- [ ] `/admin/specialists/create` — форма создаёт мастера с фото; при ошибках валидации — подсветка полей
- [ ] `/admin/specialists/{id}/edit` — предзаполненная форма, обновление работает, можно заменить фото
- [ ] `/admin/specialists/{id}/delete` — удаляет запись, фото и связи в `service_specialists`
- [ ] На форме услуги `/admin/services/{id}/edit` видны чекбоксы «Кто делает эту услугу»; сохранение обновляет связи
- [ ] Дашборд `/admin` показывает 3 цифры: услуг, мастеров, заявок
- [ ] В сайдбаре админки появился пункт «Мастера»
- [ ] `/specialists` — виден каталог со всеми `is_visible=1` мастерами
- [ ] Скрытый мастер (`is_visible=0`) не отображается ни в `/specialists`, ни в блоке на `/`, ни в блоке услуги
- [ ] На `/services/{slug}` под описанием виден блок привязанных мастеров; если их нет — блок скрыт
- [ ] На главной виден блок команды (до 4 мастеров) со ссылкой «Все врачи →»
- [ ] В шапке и футере публичной части есть ссылка «Врачи», активный пункт подсвечивается
- [ ] Кнопка «Записаться» на карточке мастера открывает ту же модалку заявки
- [ ] Адаптив 320/768/1024/1440 — ничего не ломается
- [ ] В браузере в консоли нет JS-ошибок, в логах PHP нет warnings
