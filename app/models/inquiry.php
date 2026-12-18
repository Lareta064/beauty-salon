<?php

/**
 * Inquiry model — работа с таблицей inquiries.
 */

function getAllInquiries(?string $status = null): array
{
    $pdo = getDB();
    if ($status === null) {
        $stmt = $pdo->query('
            SELECT id, name, email, subject, message, status, created_at
            FROM inquiries
            ORDER BY created_at DESC, id DESC
        ');
    } else {
        $stmt = $pdo->prepare('
            SELECT id, name, email, subject, message, status, created_at
            FROM inquiries
            WHERE status = :status
            ORDER BY created_at DESC, id DESC
        ');
        $stmt->execute([':status' => $status]);
    }
    return $stmt->fetchAll();
}

function getInquiryById(int $id): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT * FROM inquiries WHERE id = :id');
    $stmt->execute([':id' => $id]);
    return $stmt->fetch();
}

function countInquiriesByStatus(?string $status = null): int
{
    $pdo = getDB();
    if ($status === null) {
        return (int)$pdo->query('SELECT COUNT(*) FROM inquiries')->fetchColumn();
    }
    $stmt = $pdo->prepare('SELECT COUNT(*) FROM inquiries WHERE status = :status');
    $stmt->execute([':status' => $status]);
    return (int)$stmt->fetchColumn();
}

function countNewInquiries(): int
{
    return countInquiriesByStatus('new');
}

function createInquiry(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO inquiries (name, email, subject, message, status, created_at)
        VALUES (:name, :email, :subject, :message, :status, datetime("now"))
    ');
    $stmt->execute([
        ':name'    => $data['name'],
        ':email'   => $data['email'],
        ':subject' => $data['subject'] ?? '',
        ':message' => $data['message'],
        ':status'  => 'new',
    ]);
    return (int)$pdo->lastInsertId();
}

function updateInquiryStatus(int $id, string $status): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('UPDATE inquiries SET status = :status WHERE id = :id');
    $stmt->execute([':id' => $id, ':status' => $status]);
}

function deleteInquiry(int $id): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('DELETE FROM inquiries WHERE id = :id');
    $stmt->execute([':id' => $id]);
}
