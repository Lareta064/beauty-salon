-- ============================================================================
-- Schema for beauty-salon project
-- Phase 1 — Services and Bookings
-- Phase 2 — Specialists and service↔specialist links
-- ============================================================================

-- Service categories (справочник категорий)
CREATE TABLE IF NOT EXISTS service_categories (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT    NOT NULL,
    slug       TEXT    NOT NULL UNIQUE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TEXT    NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_service_categories_sort_order ON service_categories(sort_order);

-- Services (процедуры салона)
CREATE TABLE IF NOT EXISTS services (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    title        TEXT    NOT NULL,
    slug         TEXT    NOT NULL UNIQUE,
    category_id  INTEGER NULL,
    price_from   INTEGER NOT NULL DEFAULT 0,
    duration_min INTEGER NOT NULL DEFAULT 0,
    description  TEXT    NOT NULL DEFAULT '',
    image        TEXT    NULL,
    is_visible   INTEGER NOT NULL DEFAULT 1,
    sort_order   INTEGER NOT NULL DEFAULT 0,
    created_at   TEXT    NOT NULL DEFAULT (datetime('now')),
    updated_at   TEXT    NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (category_id) REFERENCES service_categories(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_services_is_visible  ON services(is_visible);
CREATE INDEX IF NOT EXISTS idx_services_sort_order  ON services(sort_order);
CREATE INDEX IF NOT EXISTS idx_services_category_id ON services(category_id);

-- Bookings (заявки клиентов на запись)
CREATE TABLE IF NOT EXISTS bookings (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT    NOT NULL,
    phone      TEXT    NOT NULL,
    service_id INTEGER NULL,
    master_id  INTEGER NULL,
    comment    TEXT    NULL,
    status     TEXT    NOT NULL DEFAULT 'new',
    created_at TEXT    NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (service_id) REFERENCES services(id)    ON DELETE SET NULL,
    FOREIGN KEY (master_id)  REFERENCES specialists(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_bookings_created_at ON bookings(created_at);
CREATE INDEX IF NOT EXISTS idx_bookings_status     ON bookings(status);
CREATE INDEX IF NOT EXISTS idx_bookings_master_id  ON bookings(master_id);

-- Specialists (мастера / врачи клиники)
CREATE TABLE IF NOT EXISTS specialists (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    name             TEXT    NOT NULL,
    slug             TEXT    NOT NULL UNIQUE,
    role             TEXT    NOT NULL DEFAULT '',
    experience_years INTEGER NOT NULL DEFAULT 0,
    bio              TEXT    NULL,
    photo            TEXT    NULL,
    is_visible       INTEGER NOT NULL DEFAULT 1,
    sort_order       INTEGER NOT NULL DEFAULT 0,
    created_at       TEXT    NOT NULL DEFAULT (datetime('now')),
    updated_at       TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_specialists_is_visible ON specialists(is_visible);
CREATE INDEX IF NOT EXISTS idx_specialists_sort_order ON specialists(sort_order);

-- Service ↔ Specialist (многие-ко-многим)
CREATE TABLE IF NOT EXISTS service_specialists (
    service_id    INTEGER NOT NULL,
    specialist_id INTEGER NOT NULL,
    PRIMARY KEY (service_id, specialist_id),
    FOREIGN KEY (service_id)    REFERENCES services(id)    ON DELETE CASCADE,
    FOREIGN KEY (specialist_id) REFERENCES specialists(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_service_specialists_specialist ON service_specialists(specialist_id);

-- Specializations (справочник специализаций мастеров)
CREATE TABLE IF NOT EXISTS specializations (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT    NOT NULL,
    slug       TEXT    NOT NULL UNIQUE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TEXT    NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_specializations_sort_order ON specializations(sort_order);

-- Specialist ↔ Specialization (многие-ко-многим)
CREATE TABLE IF NOT EXISTS specialist_specializations (
    specialist_id     INTEGER NOT NULL,
    specialization_id INTEGER NOT NULL,
    PRIMARY KEY (specialist_id, specialization_id),
    FOREIGN KEY (specialist_id)     REFERENCES specialists(id)     ON DELETE CASCADE,
    FOREIGN KEY (specialization_id) REFERENCES specializations(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_specialist_specializations_specialization ON specialist_specializations(specialization_id);

-- Reviews (отзывы клиентов, публикация через админку)
CREATE TABLE IF NOT EXISTS reviews (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    author_name     TEXT    NOT NULL,
    author_initials TEXT    NOT NULL DEFAULT '',
    text            TEXT    NOT NULL,
    service_mention TEXT    NOT NULL DEFAULT '',
    sort_order      INTEGER NOT NULL DEFAULT 0,
    is_visible      INTEGER NOT NULL DEFAULT 1,
    created_at      TEXT    NOT NULL DEFAULT (datetime('now')),
    updated_at      TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_reviews_sort_order ON reviews(sort_order);
CREATE INDEX IF NOT EXISTS idx_reviews_is_visible ON reviews(is_visible);

-- Promos (акции — баннер на главной + страница /promo)
CREATE TABLE IF NOT EXISTS promos (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    title      TEXT    NOT NULL,
    badge_text TEXT    NOT NULL DEFAULT 'Акция',
    text       TEXT    NOT NULL,
    cta_text   TEXT    NOT NULL DEFAULT 'Записаться',
    image      TEXT    NULL,
    is_active  INTEGER NOT NULL DEFAULT 1,
    sort_order INTEGER NOT NULL DEFAULT 0,
    created_at TEXT    NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_promos_is_active  ON promos(is_active);
CREATE INDEX IF NOT EXISTS idx_promos_sort_order ON promos(sort_order);

-- Inquiries (обращения с публичной формы «Контакты»)
CREATE TABLE IF NOT EXISTS inquiries (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT    NOT NULL,
    email      TEXT    NOT NULL,
    subject    TEXT    NOT NULL DEFAULT '',
    message    TEXT    NOT NULL,
    status     TEXT    NOT NULL DEFAULT 'new',
    created_at TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_inquiries_status     ON inquiries(status);
CREATE INDEX IF NOT EXISTS idx_inquiries_created_at ON inquiries(created_at);

-- Site settings (key/value — контакты, часы работы, соцсети)
CREATE TABLE IF NOT EXISTS site_settings (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL DEFAULT ''
);
