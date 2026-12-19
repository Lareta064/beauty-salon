<?php

/**
 * Settings model — работа с таблицей site_settings (key/value).
 * getAllSettings кэширует результат в статической переменной на время запроса.
 */

function getAllSettings(): array
{
    static $cache = null;

    if ($cache !== null) {
        return $cache;
    }

    $pdo  = getDB();
    $rows = $pdo->query('SELECT key, value FROM site_settings')->fetchAll();

    $cache = [];
    foreach ($rows as $row) {
        $cache[(string)$row['key']] = (string)$row['value'];
    }

    return $cache;
}

function getSetting(string $key, string $default = ''): string
{
    $settings = getAllSettings();
    return $settings[$key] ?? $default;
}

function setSetting(string $key, string $value): void
{
    $pdo  = getDB();
    $stmt = $pdo->prepare('INSERT OR REPLACE INTO site_settings (key, value) VALUES (:key, :value)');
    $stmt->execute([':key' => $key, ':value' => $value]);
}

function setSettings(array $pairs): void
{
    if (empty($pairs)) {
        return;
    }

    $pdo = getDB();
    $pdo->beginTransaction();
    try {
        $stmt = $pdo->prepare('INSERT OR REPLACE INTO site_settings (key, value) VALUES (:key, :value)');
        foreach ($pairs as $key => $value) {
            $stmt->execute([':key' => (string)$key, ':value' => (string)$value]);
        }
        $pdo->commit();
    } catch (\Throwable $e) {
        $pdo->rollBack();
        throw $e;
    }
}
