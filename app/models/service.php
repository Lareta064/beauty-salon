<?php

/**
 * Service model — работа с таблицей services.
 * Все SQL-запросы через PDO с именованными параметрами.
 * JOIN с service_categories возвращает category_name и category_slug.
 */

function getAllServices(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT s.id, s.title, s.slug, s.category_id,
               s.price_from, s.duration_min, s.description, s.image,
               s.is_visible, s.sort_order, s.created_at, s.updated_at,
               c.name AS category_name, c.slug AS category_slug
        FROM services s
        LEFT JOIN service_categories c ON c.id = s.category_id
        ORDER BY s.sort_order ASC, s.id ASC
    ');
    return $stmt->fetchAll();
}

function getVisibleServices(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT s.id, s.title, s.slug, s.category_id,
               s.price_from, s.duration_min, s.description, s.image, s.sort_order,
               c.name AS category_name, c.slug AS category_slug
        FROM services s
        LEFT JOIN service_categories c ON c.id = s.category_id
        WHERE s.is_visible = 1
        ORDER BY s.sort_order ASC, s.id ASC
    ');
    return $stmt->fetchAll();
}

function getPopularServices(int $limit = 4): array
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT s.id, s.title, s.slug, s.category_id,
               s.price_from, s.duration_min, s.description, s.image,
               c.name AS category_name, c.slug AS category_slug
        FROM services s
        LEFT JOIN service_categories c ON c.id = s.category_id
        WHERE s.is_visible = 1
        ORDER BY s.sort_order ASC, s.id ASC
        LIMIT :lim
    ');
    $stmt->bindValue(':lim', $limit, PDO::PARAM_INT);
    $stmt->execute();
    return $stmt->fetchAll();
}

/**
 * Видимые услуги с пагинацией и опциональным фильтром по категории.
 */
function getVisibleServicesPaged(?int $categoryId, int $page, int $perPage): array
{
    $pdo = getDB();
    $offset = ($page - 1) * $perPage;

    if ($categoryId === null) {
        $stmt = $pdo->prepare('
            SELECT s.id, s.title, s.slug, s.category_id,
                   s.price_from, s.duration_min, s.description, s.image, s.sort_order,
                   c.name AS category_name, c.slug AS category_slug
            FROM services s
            LEFT JOIN service_categories c ON c.id = s.category_id
            WHERE s.is_visible = 1
            ORDER BY s.sort_order ASC, s.id ASC
            LIMIT :lim OFFSET :off
        ');
    } else {
        $stmt = $pdo->prepare('
            SELECT s.id, s.title, s.slug, s.category_id,
                   s.price_from, s.duration_min, s.description, s.image, s.sort_order,
                   c.name AS category_name, c.slug AS category_slug
            FROM services s
            LEFT JOIN service_categories c ON c.id = s.category_id
            WHERE s.is_visible = 1 AND s.category_id = :cat
            ORDER BY s.sort_order ASC, s.id ASC
            LIMIT :lim OFFSET :off
        ');
        $stmt->bindValue(':cat', $categoryId, PDO::PARAM_INT);
    }

    $stmt->bindValue(':lim', $perPage, PDO::PARAM_INT);
    $stmt->bindValue(':off', $offset,  PDO::PARAM_INT);
    $stmt->execute();
    return $stmt->fetchAll();
}

function countVisibleServices(?int $categoryId): int
{
    $pdo = getDB();
    if ($categoryId === null) {
        return (int)$pdo->query('SELECT COUNT(*) FROM services WHERE is_visible = 1')->fetchColumn();
    }
    $stmt = $pdo->prepare('SELECT COUNT(*) FROM services WHERE is_visible = 1 AND category_id = :cat');
    $stmt->execute([':cat' => $categoryId]);
    return (int)$stmt->fetchColumn();
}

function getServiceById(int $id): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT s.*, c.name AS category_name, c.slug AS category_slug
        FROM services s
        LEFT JOIN service_categories c ON c.id = s.category_id
        WHERE s.id = :id
    ');
    $stmt->execute([':id' => $id]);
    return $stmt->fetch();
}

function getServiceBySlug(string $slug): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        SELECT s.*, c.name AS category_name, c.slug AS category_slug
        FROM services s
        LEFT JOIN service_categories c ON c.id = s.category_id
        WHERE s.slug = :slug AND s.is_visible = 1
    ');
    $stmt->execute([':slug' => $slug]);
    return $stmt->fetch();
}

function createService(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO services
            (title, slug, category_id, price_from, duration_min,
             description, image, is_visible, sort_order,
             created_at, updated_at)
        VALUES
            (:title, :slug, :category_id, :price_from, :duration_min,
             :description, :image, :is_visible, :sort_order,
             datetime("now"), datetime("now"))
    ');
    $stmt->execute([
        ':title'        => $data['title'],
        ':slug'         => $data['slug'],
        ':category_id'  => $data['category_id'] ?? null,
        ':price_from'   => $data['price_from'],
        ':duration_min' => $data['duration_min'],
        ':description'  => $data['description'],
        ':image'        => $data['image'] ?? null,
        ':is_visible'   => $data['is_visible'],
        ':sort_order'   => $data['sort_order'],
    ]);
    return (int)$pdo->lastInsertId();
}

function updateService(int $id, array $data): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        UPDATE services SET
            title        = :title,
            slug         = :slug,
            category_id  = :category_id,
            price_from   = :price_from,
            duration_min = :duration_min,
            description  = :description,
            image        = :image,
            is_visible   = :is_visible,
            sort_order   = :sort_order,
            updated_at   = datetime("now")
        WHERE id = :id
    ');
    $stmt->execute([
        ':id'           => $id,
        ':title'        => $data['title'],
        ':slug'         => $data['slug'],
        ':category_id'  => $data['category_id'] ?? null,
        ':price_from'   => $data['price_from'],
        ':duration_min' => $data['duration_min'],
        ':description'  => $data['description'],
        ':image'        => $data['image'] ?? null,
        ':is_visible'   => $data['is_visible'],
        ':sort_order'   => $data['sort_order'],
    ]);
}

function deleteService(int $id): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('DELETE FROM services WHERE id = :id');
    $stmt->execute([':id' => $id]);
}

function countServices(): int
{
    $pdo = getDB();
    return (int)$pdo->query('SELECT COUNT(*) FROM services')->fetchColumn();
}

/**
 * Простая транслитерация + нормализация → latin slug.
 */
function generateServiceSlug(string $title): string
{
    $map = [
        'а'=>'a','б'=>'b','в'=>'v','г'=>'g','д'=>'d','е'=>'e','ё'=>'yo','ж'=>'zh',
        'з'=>'z','и'=>'i','й'=>'y','к'=>'k','л'=>'l','м'=>'m','н'=>'n','о'=>'o',
        'п'=>'p','р'=>'r','с'=>'s','т'=>'t','у'=>'u','ф'=>'f','х'=>'h','ц'=>'c',
        'ч'=>'ch','ш'=>'sh','щ'=>'sch','ъ'=>'','ы'=>'y','ь'=>'','э'=>'e','ю'=>'yu','я'=>'ya',
    ];
    $slug = mb_strtolower(trim($title));
    $slug = strtr($slug, $map);
    $slug = preg_replace('~[^a-z0-9]+~', '-', $slug);
    $slug = trim($slug, '-');
    return $slug === '' ? 'service' : $slug;
}

/**
 * Гарантирует уникальность slug: если уже занят — добавляет -2, -3 и т.д.
 */
function makeUniqueServiceSlug(string $base, ?int $excludeId = null): string
{
    $pdo = getDB();
    $slug = $base;
    $suffix = 2;

    while (true) {
        if ($excludeId === null) {
            $stmt = $pdo->prepare('SELECT COUNT(*) FROM services WHERE slug = :slug');
            $stmt->execute([':slug' => $slug]);
        } else {
            $stmt = $pdo->prepare('SELECT COUNT(*) FROM services WHERE slug = :slug AND id != :id');
            $stmt->execute([':slug' => $slug, ':id' => $excludeId]);
        }
        if ((int)$stmt->fetchColumn() === 0) {
            return $slug;
        }
        $slug = $base . '-' . $suffix;
        $suffix++;
    }
}
