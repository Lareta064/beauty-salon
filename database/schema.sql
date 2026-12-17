-- ============================================================================
-- Schema for beauty-salon project
-- Phase 1 — Services and Bookings
-- Phase 2 — Specialists and service↔specialist links
-- ============================================================================

-- Services (процедуры салона)
CREATE TABLE IF NOT EXISTS services (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    title        TEXT    NOT NULL,
    slug         TEXT    NOT NULL UNIQUE,
    category     TEXT    NOT NULL DEFAULT '',
    price_from   INTEGER NOT NULL DEFAULT 0,
    duration_min INTEGER NOT NULL DEFAULT 0,
    description  TEXT    NOT NULL DEFAULT '',
    image        TEXT    NULL,
    is_visible   INTEGER NOT NULL DEFAULT 1,
    sort_order   INTEGER NOT NULL DEFAULT 0,
    created_at   TEXT    NOT NULL DEFAULT (datetime('now')),
    updated_at   TEXT    NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_services_is_visible ON services(is_visible);
CREATE INDEX IF NOT EXISTS idx_services_sort_order ON services(sort_order);

-- Bookings (заявки клиентов на запись)
CREATE TABLE IF NOT EXISTS bookings (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    name       TEXT    NOT NULL,
    phone      TEXT    NOT NULL,
    service_id INTEGER NULL,
    comment    TEXT    NULL,
    created_at TEXT    NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_bookings_created_at ON bookings(created_at);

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
