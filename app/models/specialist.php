<?php

/**
 * Specialist model — работа с таблицами specialists и service_specialists.
 * Все SQL-запросы через PDO с именованными параметрами.
 */

function getAllSpecialists(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, name, role, experience_years, bio, photo,
               is_visible, sort_order, created_at, updated_at
        FROM specialists
        ORDER BY sort_order ASC, id ASC
    ');
    return $stmt->fetchAll();
}

function getVisibleSpecialists(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, name, role, experience_years, bio, photo, sort_order
        FROM specialists
        WHERE is_visible = 1
        ORDER BY sort_order ASC, id ASC
    ');
    return $stmt->fetchAll();
}

function getPopularSpecialists(int $limit = 4): array
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT id, name, role, experience_years, bio, photo
        FROM specialists
        WHERE is_visible = 1
        ORDER BY sort_order ASC, id ASC
        LIMIT :lim
    ');
    $stmt->bindValue(':lim', $limit, PDO::PARAM_INT);
    $stmt->execute();
    return $stmt->fetchAll();
}

function getSpecialistById(int $id): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT * FROM specialists WHERE id = :id');
    $stmt->execute([':id' => $id]);
    return $stmt->fetch();
}

function countSpecialists(): int
{
    $pdo = getDB();
    return (int)$pdo->query('SELECT COUNT(*) FROM specialists')->fetchColumn();
}

function createSpecialist(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO specialists
            (name, role, experience_years, bio, photo, is_visible, sort_order,
             created_at, updated_at)
        VALUES
            (:name, :role, :experience_years, :bio, :photo, :is_visible, :sort_order,
             datetime("now"), datetime("now"))
    ');
    $stmt->execute([
        ':name'             => $data['name'],
        ':role'             => $data['role'],
        ':experience_years' => $data['experience_years'],
        ':bio'              => $data['bio']   ?? null,
        ':photo'            => $data['photo'] ?? null,
        ':is_visible'       => $data['is_visible'],
        ':sort_order'       => $data['sort_order'],
    ]);
    return (int)$pdo->lastInsertId();
}

function updateSpecialist(int $id, array $data): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        UPDATE specialists SET
            name             = :name,
            role             = :role,
            experience_years = :experience_years,
            bio              = :bio,
            photo            = :photo,
            is_visible       = :is_visible,
            sort_order       = :sort_order,
            updated_at       = datetime("now")
        WHERE id = :id
    ');
    $stmt->execute([
        ':id'               => $id,
        ':name'             => $data['name'],
        ':role'             => $data['role'],
        ':experience_years' => $data['experience_years'],
        ':bio'              => $data['bio']   ?? null,
        ':photo'            => $data['photo'] ?? null,
        ':is_visible'       => $data['is_visible'],
        ':sort_order'       => $data['sort_order'],
    ]);
}

function deleteSpecialist(int $id): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('DELETE FROM specialists WHERE id = :id');
    $stmt->execute([':id' => $id]);
}

/**
 * Возвращает мастеров, привязанных к услуге (только видимых).
 */
function getSpecialistsByServiceId(int $serviceId): array
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT s.id, s.name, s.role, s.experience_years, s.bio, s.photo
        FROM specialists s
        INNER JOIN service_specialists ss ON ss.specialist_id = s.id
        WHERE ss.service_id = :sid AND s.is_visible = 1
        ORDER BY s.sort_order ASC, s.id ASC
    ');
    $stmt->execute([':sid' => $serviceId]);
    return $stmt->fetchAll();
}

/**
 * Возвращает id привязанных мастеров (любых — видимых и скрытых).
 * Используется на форме услуги для предзаполнения чекбоксов.
 */
function getSpecialistIdsByServiceId(int $serviceId): array
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT specialist_id FROM service_specialists WHERE service_id = :sid
    ');
    $stmt->execute([':sid' => $serviceId]);
    return array_map('intval', $stmt->fetchAll(PDO::FETCH_COLUMN));
}

/**
 * Полностью переписывает связи услуги с мастерами атомарно.
 * Несуществующие id тихо игнорируются (защита от подделки POST).
 */
function setServiceSpecialists(int $serviceId, array $specialistIds): void
{
    $pdo = getDB();

    $ids = array_values(array_unique(array_filter(
        array_map('intval', $specialistIds),
        static fn(int $id): bool => $id > 0
    )));

    $pdo->beginTransaction();
    try {
        $del = $pdo->prepare('DELETE FROM service_specialists WHERE service_id = :sid');
        $del->execute([':sid' => $serviceId]);

        if (!empty($ids)) {
            // Фильтруем несуществующих мастеров
            $placeholders = implode(',', array_fill(0, count($ids), '?'));
            $check = $pdo->prepare('SELECT id FROM specialists WHERE id IN (' . $placeholders . ')');
            $check->execute($ids);
            $existingIds = array_map('intval', $check->fetchAll(PDO::FETCH_COLUMN));

            if (!empty($existingIds)) {
                $ins = $pdo->prepare('
                    INSERT INTO service_specialists (service_id, specialist_id)
                    VALUES (:sid, :pid)
                ');
                foreach ($existingIds as $pid) {
                    $ins->execute([':sid' => $serviceId, ':pid' => $pid]);
                }
            }
        }

        $pdo->commit();
    } catch (\Throwable $e) {
        $pdo->rollBack();
        throw $e;
    }
}
