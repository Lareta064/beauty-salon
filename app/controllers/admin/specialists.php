<?php

/**
 * Admin specialists controller.
 *
 * URL-паттерны:
 *   /admin/specialists              → list
 *   /admin/specialists/create       → create (GET + POST)
 *   /admin/specialists/{id}/edit    → edit (GET + POST)
 *   /admin/specialists/{id}/delete  → delete (POST only)
 */

require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/specialization.php';
require ROOT . 'app/validators/specialist.php';
require ROOT . 'app/services/image-upload.php';

$rawAction    = $segments[2] ?? 'list';
$specialistId = null;

if (is_numeric($rawAction)) {
    $specialistId = requireNumericId($rawAction);
    $rawAction    = $segments[3] ?? 'edit';
}

// --- LIST ---------------------------------------------------------------
if ($rawAction === 'list') {
    $specialists = getAllSpecialists();
    renderTemplate('pages/admin/specialists/list.tpl', [
        'specialists' => $specialists,
    ]);
    return;
}

// --- CREATE -------------------------------------------------------------
if ($rawAction === 'create') {
    if (isPost()) {
        $errors = validateSpecialistData($_POST);
        $imageUploadError = null;

        $hasImage = !empty($_FILES['photo']['name']);
        if ($hasImage) {
            $imageUploadError = validateUploadedImage($_FILES['photo']);
            if ($imageUploadError !== null) {
                $errors['photo'] = $imageUploadError;
            }
        }

        if (empty($errors)) {
            $name     = trim($_POST['name']);
            $slugBase = generateSpecialistSlug($name);
            $slug     = makeUniqueSpecialistSlug($slugBase);

            $data = [
                'name'             => $name,
                'slug'             => $slug,
                'role'             => trim($_POST['role']),
                'experience_years' => (int)$_POST['experience_years'],
                'bio'              => trim($_POST['bio'] ?? '') !== '' ? trim($_POST['bio']) : null,
                'photo'            => null,
                'is_visible'       => !empty($_POST['is_visible']) ? 1 : 0,
                'sort_order'       => (int)($_POST['sort_order'] ?? 0),
            ];

            $newId = createSpecialist($data);

            if ($hasImage) {
                $filename = saveSpecialistImage($_FILES['photo'], $newId);
                if ($filename !== false) {
                    updateSpecialist($newId, array_merge($data, ['photo' => $filename]));
                }
            }

            setSpecialistSpecializations($newId, $_POST['specialization_ids'] ?? []);

            setFlash('success', 'Мастер «' . $name . '» добавлен');
            redirectTo('admin/specialists');
        }

        renderTemplate('pages/admin/specialists/form.tpl', [
            'specialist'                 => null,
            'errors'                     => $errors,
            'input'                      => $_POST,
            'allSpecializations'         => getAllSpecializations(),
            'selectedSpecializationIds'  => array_map('intval', $_POST['specialization_ids'] ?? []),
        ]);
        return;
    }

    renderTemplate('pages/admin/specialists/form.tpl', [
        'specialist'                 => null,
        'errors'                     => [],
        'input'                      => [],
        'allSpecializations'         => getAllSpecializations(),
        'selectedSpecializationIds'  => [],
    ]);
    return;
}

// --- ВСЕ ДАЛЬНЕЙШИЕ ДЕЙСТВИЯ ТРЕБУЮТ ID -------------------------------
if ($specialistId === null) {
    abort404();
}

$specialist = getSpecialistById($specialistId);
requireFound($specialist);

// --- EDIT ---------------------------------------------------------------
if ($rawAction === 'edit') {
    if (isPost()) {
        $errors = validateSpecialistData($_POST);
        $imageUploadError = null;

        $hasImage = !empty($_FILES['photo']['name']);
        if ($hasImage) {
            $imageUploadError = validateUploadedImage($_FILES['photo']);
            if ($imageUploadError !== null) {
                $errors['photo'] = $imageUploadError;
            }
        }

        if (empty($errors)) {
            $newPhoto = $specialist['photo']; // по умолчанию оставляем текущее фото

            if ($hasImage) {
                $filename = saveSpecialistImage($_FILES['photo'], $specialistId);
                if ($filename !== false) {
                    deleteSpecialistImageFile($specialist['photo']);
                    $newPhoto = $filename;
                }
            }

            $name     = trim($_POST['name']);
            $bio      = trim($_POST['bio'] ?? '');
            $slugBase = generateSpecialistSlug($name);
            $slug     = makeUniqueSpecialistSlug($slugBase, $specialistId);

            updateSpecialist($specialistId, [
                'name'             => $name,
                'slug'             => $slug,
                'role'             => trim($_POST['role']),
                'experience_years' => (int)$_POST['experience_years'],
                'bio'              => $bio !== '' ? $bio : null,
                'photo'            => $newPhoto,
                'is_visible'       => !empty($_POST['is_visible']) ? 1 : 0,
                'sort_order'       => (int)($_POST['sort_order'] ?? 0),
            ]);

            setSpecialistSpecializations($specialistId, $_POST['specialization_ids'] ?? []);

            setFlash('success', 'Мастер «' . $name . '» обновлён');
            redirectTo('admin/specialists');
        }

        renderTemplate('pages/admin/specialists/form.tpl', [
            'specialist'                 => $specialist,
            'errors'                     => $errors,
            'input'                      => $_POST,
            'allSpecializations'         => getAllSpecializations(),
            'selectedSpecializationIds'  => array_map('intval', $_POST['specialization_ids'] ?? []),
        ]);
        return;
    }

    renderTemplate('pages/admin/specialists/form.tpl', [
        'specialist'                 => $specialist,
        'errors'                     => [],
        'input'                      => [],
        'allSpecializations'         => getAllSpecializations(),
        'selectedSpecializationIds'  => getSpecializationIdsBySpecialistId($specialistId),
    ]);
    return;
}

// --- DELETE -------------------------------------------------------------
if ($rawAction === 'delete' && isPost()) {
    deleteSpecialistImageFile($specialist['photo']);
    deleteSpecialist($specialistId);
    setFlash('success', 'Мастер «' . $specialist['name'] . '» удалён');
    redirectTo('admin/specialists');
}

abort404();
