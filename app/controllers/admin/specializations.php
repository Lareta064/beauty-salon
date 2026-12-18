<?php

/**
 * Admin specializations controller.
 *
 * URL-паттерны:
 *   /admin/specializations              → list
 *   /admin/specializations/create       → create (GET + POST)
 *   /admin/specializations/{id}/edit    → edit (GET + POST)
 *   /admin/specializations/{id}/delete  → delete (POST only)
 */

require ROOT . 'app/models/specialization.php';
require ROOT . 'app/validators/specialization.php';

$rawAction        = $segments[2] ?? 'list';
$specializationId = null;

if (is_numeric($rawAction)) {
    $specializationId = requireNumericId($rawAction);
    $rawAction        = $segments[3] ?? 'edit';
}

// --- LIST ---------------------------------------------------------------
if ($rawAction === 'list') {
    $specializations = getAllSpecializations();
    foreach ($specializations as &$sp) {
        $sp['specialists_count'] = countSpecialistsInSpecialization((int)$sp['id']);
    }
    unset($sp);

    renderTemplate('pages/admin/specializations/list.tpl', [
        'specializations' => $specializations,
    ]);
    return;
}

// --- CREATE -------------------------------------------------------------
if ($rawAction === 'create') {
    if (isPost()) {
        $errors = validateSpecializationData($_POST);

        if (empty($errors)) {
            $name     = trim($_POST['name']);
            $slugBase = generateSpecializationSlug($name);
            $slug     = makeUniqueSpecializationSlug($slugBase);

            createSpecialization([
                'name'       => $name,
                'slug'       => $slug,
                'sort_order' => (int)($_POST['sort_order'] ?? 0),
            ]);

            setFlash('success', 'Специализация «' . $name . '» добавлена');
            redirectTo('admin/specializations');
        }

        renderTemplate('pages/admin/specializations/form.tpl', [
            'specialization' => null,
            'errors'         => $errors,
            'input'          => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/specializations/form.tpl', [
        'specialization' => null,
        'errors'         => [],
        'input'          => [],
    ]);
    return;
}

// --- ВСЕ ДАЛЬНЕЙШИЕ ДЕЙСТВИЯ ТРЕБУЮТ ID -------------------------------
if ($specializationId === null) {
    abort404();
}

$specialization = getSpecializationById($specializationId);
requireFound($specialization);

// --- EDIT ---------------------------------------------------------------
if ($rawAction === 'edit') {
    if (isPost()) {
        $errors = validateSpecializationData($_POST);

        if (empty($errors)) {
            $name     = trim($_POST['name']);
            $slugBase = generateSpecializationSlug($name);
            $slug     = makeUniqueSpecializationSlug($slugBase, $specializationId);

            updateSpecialization($specializationId, [
                'name'       => $name,
                'slug'       => $slug,
                'sort_order' => (int)($_POST['sort_order'] ?? 0),
            ]);

            setFlash('success', 'Специализация «' . $name . '» обновлена');
            redirectTo('admin/specializations');
        }

        renderTemplate('pages/admin/specializations/form.tpl', [
            'specialization' => $specialization,
            'errors'         => $errors,
            'input'          => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/specializations/form.tpl', [
        'specialization' => $specialization,
        'errors'         => [],
        'input'          => [],
    ]);
    return;
}

// --- DELETE -------------------------------------------------------------
if ($rawAction === 'delete' && isPost()) {
    deleteSpecialization($specializationId);
    setFlash('success', 'Специализация «' . $specialization['name'] . '» удалена');
    redirectTo('admin/specializations');
}

abort404();
