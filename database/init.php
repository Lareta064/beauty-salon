<?php

/**
 * database/init.php
 *
 * Одноразовый скрипт инициализации БД.
 * Создаёт SQLite-файл заново (удаляет существующий, если есть),
 * применяет schema.sql и seeds.sql.
 *
 * Запуск из командной строки:
 *   php database/init.php
 *
 * Запуск из браузера:
 *   http://localhost/database/init.php
 */

require __DIR__ . '/../config/app.php';
require __DIR__ . '/../config/database.php';

$dbPath = ROOT . 'database/database.sqlite';

// Удаляем старую БД, если есть
if (file_exists($dbPath)) {
    unlink($dbPath);
    echo "Удалена существующая БД: {$dbPath}\n";
}

// Создаём новую БД
$pdo = new PDO('sqlite:' . $dbPath, null, null, [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);

$pdo->exec('PRAGMA foreign_keys = ON');

// Применяем схему
$schema = file_get_contents(__DIR__ . '/schema.sql');
if ($schema === false) {
    exit("Не удалось прочитать schema.sql\n");
}
$pdo->exec($schema);
echo "Схема применена (schema.sql)\n";

// Применяем сиды
$seeds = file_get_contents(__DIR__ . '/seeds.sql');
if ($seeds === false) {
    exit("Не удалось прочитать seeds.sql\n");
}
$pdo->exec($seeds);
echo "Демо-данные загружены (seeds.sql)\n";

// Небольшая сводка
$categoriesCount              = (int)$pdo->query('SELECT COUNT(*) FROM service_categories')->fetchColumn();
$servicesCount                = (int)$pdo->query('SELECT COUNT(*) FROM services')->fetchColumn();
$bookingsCount                = (int)$pdo->query('SELECT COUNT(*) FROM bookings')->fetchColumn();
$specialistsCount             = (int)$pdo->query('SELECT COUNT(*) FROM specialists')->fetchColumn();
$serviceSpecialistLinks       = (int)$pdo->query('SELECT COUNT(*) FROM service_specialists')->fetchColumn();
$specializationsCount         = (int)$pdo->query('SELECT COUNT(*) FROM specializations')->fetchColumn();
$specialistSpecializationLinks = (int)$pdo->query('SELECT COUNT(*) FROM specialist_specializations')->fetchColumn();
$inquiriesCount               = (int)$pdo->query('SELECT COUNT(*) FROM inquiries')->fetchColumn();
$reviewsCount                 = (int)$pdo->query('SELECT COUNT(*) FROM reviews')->fetchColumn();
$promosCount                  = (int)$pdo->query('SELECT COUNT(*) FROM promos')->fetchColumn();
$siteSettingsCount            = (int)$pdo->query('SELECT COUNT(*) FROM site_settings')->fetchColumn();

echo "\nИтог:\n";
echo "  service_categories:          {$categoriesCount} записей\n";
echo "  services:                    {$servicesCount} записей\n";
echo "  bookings:                    {$bookingsCount} записей\n";
echo "  specialists:                 {$specialistsCount} записей\n";
echo "  service_specialists:         {$serviceSpecialistLinks} связей\n";
echo "  specializations:             {$specializationsCount} записей\n";
echo "  specialist_specializations:  {$specialistSpecializationLinks} связей\n";
echo "  inquiries:                   {$inquiriesCount} записей\n";
echo "  reviews:                     {$reviewsCount} записей\n";
echo "  promos:                      {$promosCount} записей\n";
echo "  site_settings:               {$siteSettingsCount} записей\n";
echo "\nГотово. БД: {$dbPath}\n";
