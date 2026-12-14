# Database Schema

Актуальная схема базы данных проекта. Обновляется после каждой фазы, добавляющей или изменяющей таблицы.

---

## Правила

- Все таблицы используют `id INTEGER PRIMARY KEY AUTOINCREMENT`
- Даты хранятся как `TEXT` в формате ISO 8601: `datetime('now')`
- Внешние ключи объявляются через `REFERENCES table(id)`
- `PRAGMA foreign_keys = ON` включён в `config/database.php`

---

## Таблицы

<!-- Пример. Замени на реальные таблицы проекта после Phase 1. -->

### users

| Поле         | Тип     | Ограничения                          |
|--------------|---------|--------------------------------------|
| id           | INTEGER | PRIMARY KEY AUTOINCREMENT            |
| email        | TEXT    | NOT NULL UNIQUE                      |
| password     | TEXT    | NOT NULL                             |
| name         | TEXT    | NOT NULL                             |
| role         | TEXT    | NOT NULL DEFAULT 'user'              |
| created_at   | TEXT    | NOT NULL DEFAULT (datetime('now'))   |

```sql
CREATE TABLE users (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    email      TEXT    NOT NULL UNIQUE,
    password   TEXT    NOT NULL,
    name       TEXT    NOT NULL,
    role       TEXT    NOT NULL DEFAULT 'user',
    created_at TEXT    NOT NULL DEFAULT (datetime('now'))
);
```

---

### sessions

| Поле       | Тип     | Ограничения                          |
|------------|---------|--------------------------------------|
| id         | INTEGER | PRIMARY KEY AUTOINCREMENT            |
| user_id    | INTEGER | NOT NULL REFERENCES users(id)        |
| token      | TEXT    | NOT NULL UNIQUE                      |
| created_at | TEXT    | NOT NULL DEFAULT (datetime('now'))   |
| expires_at | TEXT    | NOT NULL                             |

```sql
CREATE TABLE sessions (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id    INTEGER NOT NULL REFERENCES users(id),
    token      TEXT    NOT NULL UNIQUE,
    created_at TEXT    NOT NULL DEFAULT (datetime('now')),
    expires_at TEXT    NOT NULL
);
```

---

## Индексы

```sql
-- Добавляй сюда индексы по мере роста проекта
CREATE INDEX idx_sessions_token ON sessions(token);
CREATE INDEX idx_sessions_user_id ON sessions(user_id);
```

---

## Миграции

Миграции выполняются вручную через SQLite CLI или скрипт `scripts/migrate.php`.

Порядок:
1. Добавить `ALTER TABLE` или новый `CREATE TABLE` в файл миграции
2. Выполнить миграцию
3. Обновить схему в этом файле

> Никогда не редактируй существующие `CREATE TABLE` задним числом — только через миграцию.
