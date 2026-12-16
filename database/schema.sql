-- ============================================================================
-- Schema for beauty-salon project
-- Phase 1 — Services and Bookings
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
