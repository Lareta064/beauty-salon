<?php

/**
 * Review model — работа с таблицей reviews.
 */

function getAllReviews(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, author_name, author_initials, text, service_mention,
               sort_order, is_visible, created_at, updated_at
        FROM reviews
        ORDER BY sort_order ASC, id ASC
    ');
    return $stmt->fetchAll();
}

function getVisibleReviews(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, author_name, author_initials, text, service_mention, sort_order
        FROM reviews
        WHERE is_visible = 1
        ORDER BY sort_order ASC, id ASC
    ');
    return $stmt->fetchAll();
}

function getReviewById(int $id): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT * FROM reviews WHERE id = :id');
    $stmt->execute([':id' => $id]);
    return $stmt->fetch();
}

function countReviews(): int
{
    $pdo = getDB();
    return (int)$pdo->query('SELECT COUNT(*) FROM reviews')->fetchColumn();
}

function createReview(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO reviews
            (author_name, author_initials, text, service_mention, sort_order, is_visible,
             created_at, updated_at)
        VALUES
            (:author_name, :author_initials, :text, :service_mention, :sort_order, :is_visible,
             datetime("now"), datetime("now"))
    ');
    $stmt->execute([
        ':author_name'     => $data['author_name'],
        ':author_initials' => $data['author_initials'],
        ':text'            => $data['text'],
        ':service_mention' => $data['service_mention'] ?? '',
        ':sort_order'      => $data['sort_order'],
        ':is_visible'      => $data['is_visible'],
    ]);
    return (int)$pdo->lastInsertId();
}

function updateReview(int $id, array $data): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        UPDATE reviews SET
            author_name     = :author_name,
            author_initials = :author_initials,
            text            = :text,
            service_mention = :service_mention,
            sort_order      = :sort_order,
            is_visible      = :is_visible,
            updated_at      = datetime("now")
        WHERE id = :id
    ');
    $stmt->execute([
        ':id'              => $id,
        ':author_name'     => $data['author_name'],
        ':author_initials' => $data['author_initials'],
        ':text'            => $data['text'],
        ':service_mention' => $data['service_mention'] ?? '',
        ':sort_order'      => $data['sort_order'],
        ':is_visible'      => $data['is_visible'],
    ]);
}

function deleteReview(int $id): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('DELETE FROM reviews WHERE id = :id');
    $stmt->execute([':id' => $id]);
}
