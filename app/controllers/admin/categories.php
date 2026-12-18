<?php

/**
 * Admin categories controller.
 *
 * URL-паттерны:
 *   /admin/categories              → list
 *   /admin/categories/create       → create (GET + POST)
 *   /admin/categories/{id}/edit    → edit (GET + POST)
 *   /admin/categories/{id}/delete  → delete (POST only)
 */

require ROOT . 'app/models/category.php';
require ROOT . 'app/validators/category.php';

$rawAction  = $segments[2] ?? 'list';
$categoryId = null;

if (is_numeric($rawAction)) {
    $categoryId = requireNumericId($rawAction);
    $rawAction  = $segments[3] ?? 'edit';
}

// --- LIST ---------------------------------------------------------------
if ($rawAction === 'list') {
    $categories = getAllCategories();
    // Для колонки «Услуг» — посчитаем на уровне контроллера
    foreach ($categories as &$cat) {
        $cat['services_count'] = countServicesInCategory((int)$cat['id']);
    }
    unset($cat);

    renderTemplate('pages/admin/categories/list.tpl', [
        'categories' => $categories,
    ]);
    return;
}

// --- CREATE -------------------------------------------------------------
if ($rawAction === 'create') {
    if (isPost()) {
        $errors = validateCategoryData($_POST);

        if (empty($errors)) {
            $name     = trim($_POST['name']);
            $slugBase = generateCategorySlug($name);
            $slug     = makeUniqueCategorySlug($slugBase);

            createCategory([
                'name'       => $name,
                'slug'       => $slug,
                'sort_order' => (int)($_POST['sort_order'] ?? 0),
            ]);

            setFlash('success', 'Категория «' . $name . '» добавлена');
            redirectTo('admin/categories');
        }

        renderTemplate('pages/admin/categories/form.tpl', [
            'category' => null,
            'errors'   => $errors,
            'input'    => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/categories/form.tpl', [
        'category' => null,
        'errors'   => [],
        'input'    => [],
    ]);
    return;
}

// --- ВСЕ ДАЛЬНЕЙШИЕ ДЕЙСТВИЯ ТРЕБУЮТ ID -------------------------------
if ($categoryId === null) {
    abort404();
}

$category = getCategoryById($categoryId);
requireFound($category);

// --- EDIT ---------------------------------------------------------------
if ($rawAction === 'edit') {
    if (isPost()) {
        $errors = validateCategoryData($_POST);

        if (empty($errors)) {
            $name     = trim($_POST['name']);
            $slugBase = generateCategorySlug($name);
            $slug     = makeUniqueCategorySlug($slugBase, $categoryId);

            updateCategory($categoryId, [
                'name'       => $name,
                'slug'       => $slug,
                'sort_order' => (int)($_POST['sort_order'] ?? 0),
            ]);

            setFlash('success', 'Категория «' . $name . '» обновлена');
            redirectTo('admin/categories');
        }

        renderTemplate('pages/admin/categories/form.tpl', [
            'category' => $category,
            'errors'   => $errors,
            'input'    => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/categories/form.tpl', [
        'category' => $category,
        'errors'   => [],
        'input'    => [],
    ]);
    return;
}

// --- DELETE -------------------------------------------------------------
if ($rawAction === 'delete' && isPost()) {
    deleteCategory($categoryId);
    setFlash('success', 'Категория «' . $category['name'] . '» удалена');
    redirectTo('admin/categories');
}

abort404();
