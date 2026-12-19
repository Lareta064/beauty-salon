<?php

/**
 * Booking model — работа с таблицей bookings.
 */

function getAllBookings(?string $status = null): array
{
    $pdo = getDB();
    if ($status === null) {
        $stmt = $pdo->query('
            SELECT b.id, b.name, b.phone, b.service_id, b.master_id, b.comment, b.status, b.created_at,
                   s.title AS service_title,
                   sp.name AS master_name
            FROM bookings b
            LEFT JOIN services s     ON s.id  = b.service_id
            LEFT JOIN specialists sp ON sp.id = b.master_id
            ORDER BY b.created_at DESC, b.id DESC
        ');
    } else {
        $stmt = $pdo->prepare('
            SELECT b.id, b.name, b.phone, b.service_id, b.master_id, b.comment, b.status, b.created_at,
                   s.title AS service_title,
                   sp.name AS master_name
            FROM bookings b
            LEFT JOIN services s     ON s.id  = b.service_id
            LEFT JOIN specialists sp ON sp.id = b.master_id
            WHERE b.status = :status
            ORDER BY b.created_at DESC, b.id DESC
        ');
        $stmt->execute([':status' => $status]);
    }
    return $stmt->fetchAll();
}

function getBookingById(int $id): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT b.*, s.title AS service_title, sp.name AS master_name
        FROM bookings b
        LEFT JOIN services s     ON s.id  = b.service_id
        LEFT JOIN specialists sp ON sp.id = b.master_id
        WHERE b.id = :id
    ');
    $stmt->execute([':id' => $id]);
    return $stmt->fetch();
}

function countBookings(): int
{
    $pdo = getDB();
    return (int)$pdo->query('SELECT COUNT(*) FROM bookings')->fetchColumn();
}

function countBookingsByStatus(?string $status = null): int
{
    $pdo = getDB();
    if ($status === null) {
        return (int)$pdo->query('SELECT COUNT(*) FROM bookings')->fetchColumn();
    }
    $stmt = $pdo->prepare('SELECT COUNT(*) FROM bookings WHERE status = :status');
    $stmt->execute([':status' => $status]);
    return (int)$stmt->fetchColumn();
}

function countNewBookings(): int
{
    return countBookingsByStatus('new');
}

function updateBookingStatus(int $id, string $status): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('UPDATE bookings SET status = :status WHERE id = :id');
    $stmt->execute([':id' => $id, ':status' => $status]);
}

/**
 * Создание заявки. Используется из публичного обработчика POST /booking.
 * Статус новой заявки — всегда 'new'.
 */
function createBooking(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO bookings (name, phone, service_id, master_id, comment, status, created_at)
        VALUES (:name, :phone, :service_id, :master_id, :comment, :status, datetime("now"))
    ');
    $stmt->execute([
        ':name'       => $data['name'],
        ':phone'      => $data['phone'],
        ':service_id' => $data['service_id'] ?? null,
        ':master_id'  => $data['master_id']  ?? null,
        ':comment'    => $data['comment']    ?? null,
        ':status'     => 'new',
    ]);
    return (int)$pdo->lastInsertId();
}
