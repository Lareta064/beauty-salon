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
        SELECT id, name, slug, role, experience_years, bio, photo, sort_order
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
        SELECT id, name, slug, role, experience_years, bio, photo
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

function getSpecialistBySlug(string $slug): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT * FROM specialists WHERE slug = :slug AND is_visible = 1');
    $stmt->execute([':slug' => $slug]);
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
            (name, slug, role, experience_years, bio, photo, is_visible, sort_order,
             created_at, updated_at)
        VALUES
            (:name, :slug, :role, :experience_years, :bio, :photo, :is_visible, :sort_order,
             datetime("now"), datetime("now"))
    ');
    $stmt->execute([
        ':name'             => $data['name'],
        ':slug'             => $data['slug'],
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
            slug             = :slug,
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
        ':slug'             => $data['slug'],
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
        SELECT s.id, s.name, s.slug, s.role, s.experience_years, s.bio, s.photo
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

/**
 * Возвращает видимые услуги, которые проводит мастер.
 */
function getServicesBySpecialistId(int $specialistId): array
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT s.id, s.title, s.slug, s.category_id, s.price_from, s.duration_min,
               s.description, s.image,
               c.name AS category_name, c.slug AS category_slug
        FROM services s
        INNER JOIN service_specialists ss ON ss.service_id = s.id
        LEFT JOIN service_categories c ON c.id = s.category_id
        WHERE ss.specialist_id = :pid AND s.is_visible = 1
        ORDER BY s.sort_order ASC, s.id ASC
    ');
    $stmt->execute([':pid' => $specialistId]);
    return $stmt->fetchAll();
}

/**
 * Генератор slug из имени мастера. Транслит кириллицы + дефисы.
 */
/**
 * Возвращает специализации мастера.
 */
function getSpecializationsBySpecialistId(int $specialistId): array
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT sp.id, sp.name, sp.slug, sp.sort_order
        FROM specializations sp
        INNER JOIN specialist_specializations ss ON ss.specialization_id = sp.id
        WHERE ss.specialist_id = :pid
        ORDER BY sp.sort_order ASC, sp.id ASC
    ');
    $stmt->execute([':pid' => $specialistId]);
    return $stmt->fetchAll();
}

/**
 * Возвращает только id специализаций — для предзаполнения чекбоксов.
 */
function getSpecializationIdsBySpecialistId(int $specialistId): array
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT specialization_id FROM specialist_specializations WHERE specialist_id = :pid
    ');
    $stmt->execute([':pid' => $specialistId]);
    return array_map('intval', $stmt->fetchAll(PDO::FETCH_COLUMN));
}

/**
 * Полностью переписывает связи мастера со специализациями атомарно.
 * Несуществующие id тихо игнорируются.
 */
function setSpecialistSpecializations(int $specialistId, array $specializationIds): void
{
    $pdo = getDB();

    $ids = array_values(array_unique(array_filter(
        array_map('intval', $specializationIds),
        static fn(int $id): bool => $id > 0
    )));

    $pdo->beginTransaction();
    try {
        $del = $pdo->prepare('DELETE FROM specialist_specializations WHERE specialist_id = :pid');
        $del->execute([':pid' => $specialistId]);

        if (!empty($ids)) {
            $placeholders = implode(',', array_fill(0, count($ids), '?'));
            $check = $pdo->prepare('SELECT id FROM specializations WHERE id IN (' . $placeholders . ')');
            $check->execute($ids);
            $existingIds = array_map('intval', $check->fetchAll(PDO::FETCH_COLUMN));

            if (!empty($existingIds)) {
                $ins = $pdo->prepare('
                    INSERT INTO specialist_specializations (specialist_id, specialization_id)
                    VALUES (:pid, :sid)
                ');
                foreach ($existingIds as $sid) {
                    $ins->execute([':pid' => $specialistId, ':sid' => $sid]);
                }
            }
        }

        $pdo->commit();
    } catch (\Throwable $e) {
        $pdo->rollBack();
        throw $e;
    }
}

/**
 * Видимые мастера с опциональным фильтром по специализации.
 */
function getVisibleSpecialistsBySpecialization(?int $specializationId): array
{
    $pdo = getDB();
    if ($specializationId === null) {
        return getVisibleSpecialists();
    }
    $stmt = $pdo->prepare('
        SELECT s.id, s.name, s.slug, s.role, s.experience_years, s.bio, s.photo, s.sort_order
        FROM specialists s
        INNER JOIN specialist_specializations ss ON ss.specialist_id = s.id
        WHERE ss.specialization_id = :sid AND s.is_visible = 1
        ORDER BY s.sort_order ASC, s.id ASC
    ');
    $stmt->execute([':sid' => $specializationId]);
    return $stmt->fetchAll();
}

function generateSpecialistSlug(string $name): string
{
    $map = [
        'а'=>'a','б'=>'b','в'=>'v','г'=>'g','д'=>'d','е'=>'e','ё'=>'yo','ж'=>'zh',
        'з'=>'z','и'=>'i','й'=>'y','к'=>'k','л'=>'l','м'=>'m','н'=>'n','о'=>'o',
        'п'=>'p','р'=>'r','с'=>'s','т'=>'t','у'=>'u','ф'=>'f','х'=>'h','ц'=>'c',
        'ч'=>'ch','ш'=>'sh','щ'=>'sch','ъ'=>'','ы'=>'y','ь'=>'','э'=>'e','ю'=>'yu','я'=>'ya',
    ];
    $slug = mb_strtolower(trim($name));
    $slug = strtr($slug, $map);
    $slug = preg_replace('~[^a-z0-9]+~', '-', $slug);
    $slug = trim($slug, '-');
    return $slug === '' ? 'specialist' : $slug;
}

/**
 * Гарантирует уникальность slug: если уже занят — добавляет -2, -3 и т.д.
 */
function makeUniqueSpecialistSlug(string $base, ?int $excludeId = null): string
{
    $pdo = getDB();
    $slug = $base;
    $suffix = 2;

    while (true) {
        if ($excludeId === null) {
            $stmt = $pdo->prepare('SELECT COUNT(*) FROM specialists WHERE slug = :slug');
            $stmt->execute([':slug' => $slug]);
        } else {
            $stmt = $pdo->prepare('SELECT COUNT(*) FROM specialists WHERE slug = :slug AND id != :id');
            $stmt->execute([':slug' => $slug, ':id' => $excludeId]);
        }
        if ((int)$stmt->fetchColumn() === 0) {
            return $slug;
        }
        $slug = $base . '-' . $suffix;
        $suffix++;
    }
}
