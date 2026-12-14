# Prototype Map

Прототипы — статические HTML/CSS/JS страницы без бэкенда.
Расположены в папке `prototypes/`.
Используются как основа для вёрстки при реализации фаз.

Все страницы подключают единый CSS-бандл `prototypes/assets/css/main.css` и JS-точку входа `prototypes/assets/js/main.js` (модульный ES, инициализирует modal, tabs, accordion, reviews-slider, mobile-menu).

---

## Страницы публичной части

### Главная — `prototypes/home.html`
**Назначение:** основная посадочная страница клиники, задача — рассказать о клинике, показать популярные процедуры и подтолкнуть к записи.

**Содержимое:**
- Шапка `site-header` с логотипом, горизонтальной навигацией (Услуги / Врачи / О клинике / Цены / Акции / Контакты), телефоном и часами работы, CTA «Записаться» и бургером (на мобильном)
- Hero `hero-wrapper` → `hero` с заголовком «Эстетика вашей лучшей версии», подзаголовком, CTA «Записаться на консультацию» и фотоплашкой справа
- Секция `our-benefits` — сетка из 4 карточек `advantage-card` (иконка + заголовок + подпись): специалисты, безопасность, индивидуальный подход, комфорт
- Секция `popular-services` — заголовок «Популярные процедуры» + ссылка «Все услуги →», сетка 4 карточек `service-card` (фото/плейсхолдер, заголовок-ссылка, описание, цена «от … ₽», стрелка-CTA)
- Секция `about-clinic` (id=about) — блок `about-block`: фото интерьера + заголовок, описание, список буллетов и `stats` (3 цифры: 7+ лет, 15 000+ клиентов, 20+ врачей)
- Секция `how-we-work` (тонированная `bg-tertiary`) — 4 шага `process-step` (Консультация → Планирование → Процедуры → Результат)
- Секция `promo-offer` (id=promo) — `promo-card` с бейджем «Акция», заголовком «Дарим 10% на первую процедуру», текстом и CTA
- Секция `reviews` — Swiper-слайдер `reviews-slider` с 6 карточками отзывов (имя, услуга, цитата), стрелки prev/next и пагинация
- Футер `site-footer` на шоколадном фоне: логотип + описание + соцсети, колонки «Услуги», «Клиника», «Контакты» (адрес, телефон, email + CTA «Записаться»), нижняя строка с копирайтом и ссылками на политику
- Модалка `booking-modal` — форма записи (имя, телефон, услуга, согласие)
- Drawer `site-nav` (мобильный) и оверлей `site-nav-overlay`

**Переходы:**
- → `services.html` — пункт меню «Услуги» и кнопка «Все услуги →»
- → `specialists.html` — пункт меню «Врачи»
- → `service.html` — клик по картинке, заголовку и стрелке каждой карточки услуги
- → `#about`, `#promo`, `#contacts` — якорные ссылки в шапке
- Открывает `booking-modal` — CTA в шапке, hero, акционном баннере, футере и drawer-меню

---

### Каталог услуг — `prototypes/services.html`
**Назначение:** список всех процедур клиники с фильтрацией по категориям.

**Содержимое:**
- Шапка `site-header` (как на главной)
- Полоса хлебных крошек `breadcrumbs-bar` — «Главная / Услуги»
- Заголовочный блок `page-intro` — `text-overline` «Каталог», `page-title` «Услуги и процедуры», `lead`-описание
- Секция фильтров `band-tinted` — `catalog-filters`: лейбл «Категория:», пилюли-табы (Все / Аппаратная косметология / Инъекции / Уход за лицом / Уход за телом / Эпиляция), счётчик «Показано 12 из 42». На мобильных пилюли свайпаются с full-bleed справа.
- Секция `services-catalog` — сетка 12 карточек `service-card` с разными услугами (цены от 1 500 до 18 000 ₽)
- Пагинация `pagination-wrap` — 1/2/3…4 + стрелки
- Футер `site-footer` (сокращённые колонки)
- Модалка `booking-modal`
- Drawer + оверлей

**Переходы:**
- → `home.html` — крошки, логотип
- → `specialists.html` — пункт «Врачи»
- → `home.html#about`, `home.html#promo`, `home.html#contacts` — из меню
- → `service.html` — клик по любой карточке услуги (картинка, заголовок, стрелка)
- Открывает `booking-modal` — CTA в шапке и drawer

---

### Страница услуги — `prototypes/service.html`
**Назначение:** детальная карточка процедуры с описанием, ценой, мастерами и записью.

**Содержимое:**
- Шапка `site-header`
- Хлебные крошки `breadcrumbs-bar` — «Главная / Услуги / Инъекционные методики / Биоревитализация»
- Секция `service-hero` (`section--tight`) — `about-block`: фото-плашка + `text-overline` «Инъекционные методики», `page-title` «Биоревитализация», lead-описание, карточка `service-info-card` с `service-meta` (длительность 40–60 мин / эффект до 6 мес / цена от 6 500 ₽) и кнопкой «Записаться», сноска-ремарка о сертификатах
- Секция `service-details` (тонированная `bg-tertiary`) — заголовок «Подробнее о процедуре», табы `tabs--narrow` (Описание / Как проходит / Показания / Противопоказания), в последнем — алерт-предупреждение о консультации
- Секция `our-specialists` — заголовок «Мастера, которые делают эту процедуру» + ссылка «Все врачи →», сетка 3 карточек `specialist-card` (фото, роль, имя, опыт, chip-теги `chip--soft`, кнопка «Записаться»)
- Секция `related-services` (тонированная) — «Похожие процедуры», 4 карточки `service-card` (Мезотерапия, Контурная пластика, RF-лифтинг, Чистка лица)
- Футер `site-footer` (сокращённые колонки)
- Модалка `booking-modal` с выбором мастера
- Drawer + оверлей

**Переходы:**
- → `home.html`, `services.html` — крошки и логотип
- → `specialists.html` — пункт «Врачи» и ссылка «Все врачи →»
- → `service.html` — клики по карточкам в блоке «Похожие процедуры»
- Открывает `booking-modal` — CTA в hero, на каждой карточке мастера, в шапке

---

### Каталог мастеров — `prototypes/specialists.html`
**Назначение:** список всех врачей/мастеров клиники с фильтрацией по специализации.

**Содержимое:**
- Шапка `site-header`
- Хлебные крошки `breadcrumbs-bar` — «Главная / Врачи»
- Заголовочный блок `page-intro` — `text-overline` «Команда», `page-title` «Наши врачи и мастера», `lead`
- Секция фильтров `band-tinted` — `catalog-filters`: лейбл «Специализация:», пилюли (Все / Косметологи / Дерматологи / Эстетисты / Трихологи), счётчик «Показано 8 из 24»
- Секция `specialists-catalog` — сетка 8 карточек `specialist-card` (роль, имя, опыт, chip-теги `chip--soft` со специализациями, кнопка «Записаться»)
- Пагинация
- Футер `site-footer` (сокращённые колонки)
- Модалка `booking-modal` (упрощённая — имя, телефон, согласие)
- Drawer + оверлей

**Переходы:**
- → `home.html`, `services.html` — крошки, логотип, пункт меню «Услуги»
- → `home.html#about`, `home.html#promo`, `home.html#contacts` — из меню
- Открывает `booking-modal` — CTA в шапке, на каждой карточке мастера

---

## Страницы админки

### Вход — `prototypes/admin/login.html`
**Назначение:** форма входа администратора в CMS клиники.

**Содержимое:**
- `auth-page` — центровка на весь экран
- `auth-card` — логотип LUMINA, заголовок «Вход в админку», подпись, поля Email (`type=email`, autocomplete), Пароль (`type=password`, autocomplete), чекбокс «Запомнить меня», кнопка «Войти», ссылка «Забыли пароль?», разделитель с подписью «или», кнопка «← Вернуться на сайт»

**Переходы:**
- → `admin/dashboard.html` — submit формы (action)
- → `../home.html` — кнопка возврата на сайт

---

### Дашборд — `prototypes/admin/dashboard.html`
**Назначение:** стартовая страница админки — сводка по записям, выручке и загрузке на день.

**Содержимое:**
- Сайдбар `admin-sidebar` — лого, навигация `admin-nav` (Дашборд / Записи / Услуги / Мастера / Клиенты + группа «Контент»: Акции, Отзывы + группа «Система»: Настройки), в низу блок пользователя с аватаркой «АЛ»
- Топбар `admin__topbar` — заголовок «Дашборд», подзаголовок с датой, кнопка «Экспорт», ссылка «Выйти»
- 4 `stat-card` — Записей сегодня (18), Выручка за день (84 500 ₽), Новых клиентов (5), Загрузка мастеров (72%) — с дельтами к вчерашнему
- Карточка «Ближайшие записи» — заголовок + ссылка «Все записи →», таблица на 5 строк (время, клиент, услуга, мастер, статус-badge, кнопка «Открыть»)
- Карточка «Загрузка мастеров сегодня» — 4 `progress`-строки с именем, слотами и прогресс-баром (40/50/83/100%)

**Переходы:**
- → `bookings.html` — пункт сайдбара «Записи» и ссылка «Все записи →»
- → `services.html` — пункт «Услуги»
- → `login.html` — ссылка «Выйти»

---

### Управление услугами — `prototypes/admin/services.html`
**Назначение:** CRUD-таблица услуг клиники с фильтрами и модалкой создания/редактирования.

**Содержимое:**
- Сайдбар `admin-sidebar` (как на дашборде, активен пункт «Услуги»)
- Топбар — заголовок «Услуги», подзаголовок «42 услуги в 5 категориях», «Выйти»
- Шапка страницы `admin__page-header` — кнопки «Импорт» и «Добавить услугу» (открывает модалку)
- Панель фильтров `filter-bar` — поиск, селект категорий, селект статусов, счётчик «Найдено: 42»
- Таблица `table` — столбцы Миниатюра / Название / Категория / Длительность / Цена / Статус / Действия (редактировать, удалить) — 6 демо-строк разных услуг со статусами «Активна»/«Скрыта»
- Пагинация `pagination-wrap--sm`
- Модалка `service-form` — форма новой услуги: название, категория, длительность, цена, эффект, описание (textarea), dropzone для фото, toggle «Показывать на сайте»

**Переходы:**
- → `dashboard.html` — пункт «Дашборд» и логотип
- → `bookings.html` — пункт «Записи»
- → `login.html` — «Выйти»
- Открывает `service-form` — кнопка «Добавить услугу»

---

### Записи клиентов — `prototypes/admin/bookings.html`
**Назначение:** лента записей клиентов с фильтрами, статусами и быстрым подтверждением.

**Содержимое:**
- Сайдбар `admin-sidebar` (активен пункт «Записи»)
- Топбар — заголовок «Записи клиентов», подзаголовок «Все заявки с сайта, по телефону и мессенджерам», «Выйти»
- Статус-табы `bookings-status-tabs` — Все (42) / Новые (5) / Подтверждённые (28) / Выполненные / Отменённые — с `counter-badge`
- Панель фильтров `filter-bar` — поиск (имя, телефон), date-input, селект мастеров, селект услуг
- Таблица `table` — столбцы Дата/время / Клиент (с телефоном) / Услуга / Мастер / Источник (chip: Сайт/Телефон/Telegram/Instagram) / Статус / Действия — 8 демо-строк, в новых и ожидающих — кнопка «Подтвердить», в прочих — «Открыть»
- Пагинация `pagination-wrap--sm`

**Переходы:**
- → `dashboard.html`, `services.html` — пункты сайдбара
- → `login.html` — «Выйти»

---

## Переиспользуемые компоненты

Компоненты из `prototypes/assets/css/blocks/`:

- **button** (`blocks/button.css`) — `.btn` + модификаторы типов (`--primary` золотистый pill, `--secondary` белый с границей, `--ghost`, `--danger`, `--link`), размеров (`--sm/md/lg`), иконочные (`--icon-only`), `--full-width`. Состояния hover/active/disabled/loading через `aria-busy`. Используется везде.
- **input** (`blocks/input.css`) — поля форм: `.input`, `.textarea`, `.select` (с SVG-стрелкой), группа `.form-field` с label/hint/error, `.checkbox`, `.radio`, `.toggle` с кастомной отрисовкой, `.slider`/`.range`, специальные: `.tags-input`, `.counter-input`, `.dropzone`, `.color-dots`, `.size-badges`. Используется в модалках записи, форме услуги, админ-фильтрах, странице логина.
- **card** (`blocks/card.css`) — коллекция карточек:
  - `.card` + `.card__media/body/title/text/footer` — базовая карточка
  - `.advantage-card` — иконка + заголовок + текст (блок «Наши преимущества» на главной)
  - `.service-card` + кликабельные `__media`/`__title-link` + `__price` + `__cta` (стрелка) — карточка услуги на главной, в каталоге, в похожих и в слайдере
  - `.specialist-card` + `__photo/__name/__role/__experience/__tags/__cta` — карточка мастера
  - `.promo-card` — тёмная 2-колоночная плашка акции (главная)
  - `.about-block` + `__media/__body/__title/__bullets` + сетка `.stats/__item/__value/__label` — блок «О клинике» и hero-заголовки внутренних страниц
  - `.testimonial-card` — отзыв клиента в слайдере
  - `.process-step` — шаг процесса (4 шага на главной), c `.process-steps` grid-обёрткой
  - `.card-grid--2/3/4` — адаптивные сетки карточек
- **badge** (`blocks/badge.css`) — `.badge` (размеры `--sm/md/lg`, варианты `--default/accent/outline/success/warning/error/info` + продуктовые `--sale/new/hit/out`), `.chip` с модификаторами `--interactive/active/soft` (`chip--soft` — тёплая бежевая заливка для карточек на белом фоне), `.counter-badge` (счётчик-точка). Бейджи статусов в админке, chip-и специализаций у мастеров и в фильтрах/источниках.
- **table** (`blocks/table.css`) — `.table-wrap` + `.table` c thead/tbody-разметкой, вариантами `--compact/striped`, ячейка `__price`, `__name`, `__actions`, `__col-thumb`. Плюс `.price-list` для сгруппированного прайса. Используется в админ-дашборде, списке услуг, списке записей.
- **modal** (`blocks/modal.css`) — `.modal-overlay` + `.modal` с размерами `--sm/md/lg/full`, `__header/__title/__close/__body/__footer`. Используется в `booking-modal` на всех публичных страницах и `service-form` в админке. Ещё — `.tooltip-wrap` + `.tooltip--top/bottom/left/right`.
- **alert** (`blocks/alert.css`) — `.alert` с вариантами `--info/success/warning/error`, `__icon/__content/__title/__text/__close`. Плюс `.toast` + `.toast-container` для будущих нотификаций. Используется на странице услуги в табе «Противопоказания».
- **nav** (`blocks/nav.css`) — крупный модуль с:
  - `.site-header` + `__inner/__logo/__logo-sub/__contact/__phone/__hours/__burger/__actions`
  - `.site-nav` + `__link` (горизонтальный на десктопе, drawer справа на ≤1023px) + `__close/__footer/__phone/__hours` + `.site-nav-overlay`
  - `.breadcrumbs` + `.breadcrumbs-bar` (тонированная полоса) + `__item/__link/__current/__sep`
  - `.pagination` + `__item/__link/__current/__dots/__arrow`
  - `.tabs` + `__list/__tab/__panel` + варианты `--pills/narrow/sm/lg`, со свайпом по горизонтали, скрытым скроллбаром
  - `.accordion` + `__item/__trigger/__icon/__panel` + `.accordion--bordered`
  - `.divider`, `.divider--vertical`, `.divider--labeled`
  - `.avatar` в размерах `--xs/sm/md/lg/xl` + `--square/with-indicator/__indicator`
  - `.skeleton` + варианты `--text/title/circle/rect/button`
  - `.site-footer` (тёмно-шоколадный) + `__grid/__col/__title/__link/__bottom` с инверсией цветов
  - `.social` + `__link`
- **page** (`blocks/page.css`) — утилиты и общие паттерны вёрстки прототипов:
  - `.page-intro`, `.page-title` + `--plain`, `.lead` + `--narrow`
  - `.section--tight`, `.section--center`, `.section__intro`, `.band-tinted` (с `overflow-x: clip`)
  - `.stack` + `--sm/md/lg/xl`, `.row` + модификаторы
  - `.pagination-wrap` + `--sm`
  - `.service-meta` + `__item/__label/__value` + `--price`, `.service-info-card`, `.service-safety-note`
  - `.footer-col__text`, `.footer-booking-btn`, `.footer-legal`
  - `.filter-bar` + `__search/__select/__date`
  - `.bookings-status-tabs`
  - `.service-form-grid`
  - `.progress` + `__head/__track/__bar` + варианты цвета и демо-ширины
  - `.admin-grid`, `.admin-card__head/__head-title/__body/__table-wrap`, `.admin__topbar-title`, `.admin-counter-chip`, `.admin__stats-grid`
  - `.auth-card__center`
  - `.ba-card__pair/__side/__label` (before/after галерея)
- **reviews-slider** (`blocks/reviews-slider.css`) — обёртка `.reviews-slider` + Swiper-темизация: `__swiper/__pagination/__controls/__btn/--prev/--next`. Пагинация-«пилюля» для активного буллета, кнопки prev/next в стиле дизайн-системы. Используется только в секции «Отзывы» на главной.

Также в `prototypes/assets/css/sections/`:
- **hero** (`sections/hero.css`) — `.hero` + `__grid/__content/__title/__subtitle/__actions/__media` + модификатор `--framed`. Используется в hero-блоке главной.
- **filters** (`sections/filters.css`) — `.catalog-filters` + `__label/__group/__results` + full-bleed-правило для свайпа пилюль на ≤1023px.
- **admin-layout** (`sections/admin-layout.css`) — `.admin` + `__layout`, `.admin-sidebar` + `__logo/__logo-sub/__section-title/__footer/__user/__user-name/__user-role`, `.admin-nav` + `__link/__icon`, `.admin__content/__topbar/__page/__page-header/__page-title/__page-subtitle`, `.stat-card` + `__label/__value/__delta/--down`, `.auth-page/.auth-card` + `__logo/__title/__sub`. Используется на всех 4 админ-страницах.

JS-модули (`prototypes/assets/js/modules/`):
- `modal.js` — `initModal()` — открытие/закрытие по `data-modal-open/close`, Escape, клик по overlay
- `tabs.js` — `initTabs()` — переключение `role="tab"`/`tabpanel`, навигация клавиатурой (стрелки/Home/End)
- `accordion.js` — `initAccordion()` — раскрытие по `data-accordion-trigger` через `aria-expanded`
- `reviews-slider.js` — `initReviewsSlider()` — инициализация Swiper 8 (локально в `assets/libs/swiper/`) с адаптивным `slidesPerView` 1/2/3, loop, стрелками и пагинацией
- `mobile-menu.js` — `initMobileMenu()` — drawer `.site-nav` справа, оверлей, Escape, фокус-возврат, авто-закрытие при клике по ссылке
