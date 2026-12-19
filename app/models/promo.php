<?php

/**
 * Promo model — работа с таблицей promos.
 */

function getAllPromos(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, title, badge_text, text, cta_text, image,
               is_active, sort_order, created_at, updated_at
        FROM promos
        ORDER BY sort_order ASC, id ASC
    ');
    return $stmt->fetchAll();
}

function getActivePromos(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, title, badge_text, text, cta_text, image, sort_order
        FROM promos
        WHERE is_active = 1
        ORDER BY sort_order ASC, id ASC
    ');
    return $stmt->fetchAll();
}

function getActivePromo(): array|false
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, title, badge_text, text, cta_text, image, sort_order
        FROM promos
        WHERE is_active = 1
        ORDER BY sort_order ASC, id ASC
        LIMIT 1
    ');
    return $stmt->fetch();
}

function getPromoById(int $id): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT * FROM promos WHERE id = :id');
    $stmt->execute([':id' => $id]);
    return $stmt->fetch();
}

function countPromos(): int
{
    $pdo = getDB();
    return (int)$pdo->query('SELECT COUNT(*) FROM promos')->fetchColumn();
}

function createPromo(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO promos
            (title, badge_text, text, cta_text, image, is_active, sort_order,
             created_at, updated_at)
        VALUES
            (:title, :badge_text, :text, :cta_text, :image, :is_active, :sort_order,
             datetime("now"), datetime("now"))
    ');
    $stmt->execute([
        ':title'      => $data['title'],
        ':badge_text' => $data['badge_text'] ?? 'Акция',
        ':text'       => $data['text'],
        ':cta_text'   => $data['cta_text'] ?? 'Записаться',
        ':image'      => $data['image'] ?? null,
        ':is_active'  => $data['is_active'],
        ':sort_order' => $data['sort_order'],
    ]);
    return (int)$pdo->lastInsertId();
}

function updatePromo(int $id, array $data): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        UPDATE promos SET
            title      = :title,
            badge_text = :badge_text,
            text       = :text,
            cta_text   = :cta_text,
            image      = :image,
            is_active  = :is_active,
            sort_order = :sort_order,
            updated_at = datetime("now")
        WHERE id = :id
    ');
    $stmt->execute([
        ':id'         => $id,
        ':title'      => $data['title'],
        ':badge_text' => $data['badge_text'] ?? 'Акция',
        ':text'       => $data['text'],
        ':cta_text'   => $data['cta_text'] ?? 'Записаться',
        ':image'      => $data['image'] ?? null,
        ':is_active'  => $data['is_active'],
        ':sort_order' => $data['sort_order'],
    ]);
}

function deletePromo(int $id): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('DELETE FROM promos WHERE id = :id');
    $stmt->execute([':id' => $id]);
}
