<?php

/**
 * Category model — работа с таблицей service_categories.
 * Все SQL-запросы через PDO с именованными параметрами.
 */

function getAllCategories(): array
{
    $pdo = getDB();
    $stmt = $pdo->query('
        SELECT id, name, slug, sort_order, created_at, updated_at
        FROM service_categories
        ORDER BY sort_order ASC, id ASC
    ');
    return $stmt->fetchAll();
}

function getCategoryById(int $id): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT * FROM service_categories WHERE id = :id');
    $stmt->execute([':id' => $id]);
    return $stmt->fetch();
}

function getCategoryBySlug(string $slug): array|false
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT * FROM service_categories WHERE slug = :slug');
    $stmt->execute([':slug' => $slug]);
    return $stmt->fetch();
}

function countCategories(): int
{
    $pdo = getDB();
    return (int)$pdo->query('SELECT COUNT(*) FROM service_categories')->fetchColumn();
}

function countServicesInCategory(int $id): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('SELECT COUNT(*) FROM services WHERE category_id = :id');
    $stmt->execute([':id' => $id]);
    return (int)$stmt->fetchColumn();
}

function createCategory(array $data): int
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        INSERT INTO service_categories (name, slug, sort_order, created_at, updated_at)
        VALUES (:name, :slug, :sort_order, datetime("now"), datetime("now"))
    ');
    $stmt->execute([
        ':name'       => $data['name'],
        ':slug'       => $data['slug'],
        ':sort_order' => $data['sort_order'],
    ]);
    return (int)$pdo->lastInsertId();
}

function updateCategory(int $id, array $data): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('
        UPDATE service_categories SET
            name       = :name,
            slug       = :slug,
            sort_order = :sort_order,
            updated_at = datetime("now")
        WHERE id = :id
    ');
    $stmt->execute([
        ':id'         => $id,
        ':name'       => $data['name'],
        ':slug'       => $data['slug'],
        ':sort_order' => $data['sort_order'],
    ]);
}

function deleteCategory(int $id): void
{
    $pdo = getDB();
    $stmt = $pdo->prepare('DELETE FROM service_categories WHERE id = :id');
    $stmt->execute([':id' => $id]);
}

/**
 * Простая транслитерация + нормализация → latin slug.
 */
function generateCategorySlug(string $name): string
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
    return $slug === '' ? 'category' : $slug;
}

/**
 * Гарантирует уникальность slug.
 */
function makeUniqueCategorySlug(string $base, ?int $excludeId = null): string
{
    $pdo = getDB();
    $slug = $base;
    $suffix = 2;

    while (true) {
        if ($excludeId === null) {
            $stmt = $pdo->prepare('SELECT COUNT(*) FROM service_categories WHERE slug = :slug');
            $stmt->execute([':slug' => $slug]);
        } else {
            $stmt = $pdo->prepare('SELECT COUNT(*) FROM service_categories WHERE slug = :slug AND id != :id');
            $stmt->execute([':slug' => $slug, ':id' => $excludeId]);
        }
        if ((int)$stmt->fetchColumn() === 0) {
            return $slug;
        }
        $slug = $base . '-' . $suffix;
        $suffix++;
    }
}
