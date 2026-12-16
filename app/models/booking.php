<?php

/**
 * Booking model — работа с таблицей bookings.
 */

function getAllBookings(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT b.id, b.name, b.phone, b.service_id, b.comment, b.created_at,
               s.title AS service_title
        FROM bookings b
        LEFT JOIN services s ON s.id = b.service_id
        ORDER BY b.created_at DESC, b.id DESC
    ');
    return $stmt->fetchAll();
}

function countBookings(): int
{
    $pdo = getDB();
    return (int)$pdo->query('SELECT COUNT(*) FROM bookings')->fetchColumn();
}

/**
 * Создание заявки. Используется из публичного обработчика POST /booking (Task 2).
 * В Task 1 определено заранее, но ещё не вызывается.
 */
function createBooking(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO bookings (name, phone, service_id, comment, created_at)
        VALUES (:name, :phone, :service_id, :comment, datetime("now"))
    ');
    $stmt->execute([
        ':name'       => $data['name'],
        ':phone'      => $data['phone'],
        ':service_id' => $data['service_id'] ?? null,
        ':comment'    => $data['comment'] ?? null,
    ]);
    return (int)$pdo->lastInsertId();
}
