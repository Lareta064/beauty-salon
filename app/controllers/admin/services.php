<?php

/**
 * Admin services controller.
 *
 * URL-паттерны:
 *   /admin/services              → list
 *   /admin/services/create       → create (GET + POST)
 *   /admin/services/{id}/edit    → edit (GET + POST)
 *   /admin/services/{id}/delete  → delete (POST only)
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/category.php';
require ROOT . 'app/validators/service.php';
require ROOT . 'app/services/image-upload.php';

$rawAction = $segments[2] ?? 'list';
$serviceId = null;

if (is_numeric($rawAction)) {
    $serviceId = requireNumericId($rawAction);
    $rawAction = $segments[3] ?? 'edit';
}

// --- LIST ---------------------------------------------------------------
if ($rawAction === 'list') {
    $services = getAllServices();
    renderTemplate('pages/admin/services/list.tpl', [
        'services' => $services,
    ]);
    return;
}

// --- CREATE -------------------------------------------------------------
if ($rawAction === 'create') {
    if (isPost()) {
        $errors = validateServiceData($_POST);
        $imageUploadError = null;

        // Если файл приложен — валидируем до сохранения записи
        $hasImage = !empty($_FILES['image']['name']);
        if ($hasImage) {
            $imageUploadError = validateUploadedImage($_FILES['image']);
            if ($imageUploadError !== null) {
                $errors['image'] = $imageUploadError;
            }
        }

        if (empty($errors)) {
            $title         = trim($_POST['title']);
            $slugBase      = generateServiceSlug($title);
            $slug          = makeUniqueServiceSlug($slugBase);
            $categoryIdRaw = $_POST['category_id'] ?? '';
            $categoryId    = ($categoryIdRaw !== '' && is_numeric($categoryIdRaw)) ? (int)$categoryIdRaw : null;

            $data = [
                'title'        => $title,
                'slug'         => $slug,
                'category_id'  => $categoryId,
                'price_from'   => (int)$_POST['price_from'],
                'duration_min' => (int)$_POST['duration_min'],
                'description'  => trim($_POST['description'] ?? ''),
                'image'        => null,
                'is_visible'   => !empty($_POST['is_visible']) ? 1 : 0,
                'sort_order'   => (int)($_POST['sort_order'] ?? 0),
            ];

            $newId = createService($data);

            if ($hasImage) {
                $filename = saveServiceImage($_FILES['image'], $newId);
                if ($filename !== false) {
                    updateService($newId, array_merge($data, ['image' => $filename]));
                }
            }

            setServiceSpecialists($newId, $_POST['specialist_ids'] ?? []);

            setFlash('success', 'Услуга «' . $title . '» добавлена');
            redirectTo('admin/services');
        }

        renderTemplate('pages/admin/services/form.tpl', [
            'service'               => null,
            'errors'                => $errors,
            'input'                 => $_POST,
            'allSpecialists'        => getAllSpecialists(),
            'selectedSpecialistIds' => array_map('intval', $_POST['specialist_ids'] ?? []),
            'allCategories'         => getAllCategories(),
        ]);
        return;
    }

    renderTemplate('pages/admin/services/form.tpl', [
        'service'               => null,
        'errors'                => [],
        'input'                 => [],
        'allSpecialists'        => getAllSpecialists(),
        'selectedSpecialistIds' => [],
        'allCategories'         => getAllCategories(),
    ]);
    return;
}

// --- ВСЕ ДАЛЬНЕЙШИЕ ДЕЙСТВИЯ ТРЕБУЮТ ID -------------------------------
if ($serviceId === null) {
    abort404();
}

$service = getServiceById($serviceId);
requireFound($service);

// --- EDIT ---------------------------------------------------------------
if ($rawAction === 'edit') {
    if (isPost()) {
        $errors = validateServiceData($_POST);
        $imageUploadError = null;

        $hasImage = !empty($_FILES['image']['name']);
        if ($hasImage) {
            $imageUploadError = validateUploadedImage($_FILES['image']);
            if ($imageUploadError !== null) {
                $errors['image'] = $imageUploadError;
            }
        }

        if (empty($errors)) {
            $title         = trim($_POST['title']);
            $slugBase      = generateServiceSlug($title);
            $slug          = makeUniqueServiceSlug($slugBase, $serviceId);
            $categoryIdRaw = $_POST['category_id'] ?? '';
            $categoryId    = ($categoryIdRaw !== '' && is_numeric($categoryIdRaw)) ? (int)$categoryIdRaw : null;

            $newImage = $service['image']; // по умолчанию оставляем текущее фото

            if ($hasImage) {
                $filename = saveServiceImage($_FILES['image'], $serviceId);
                if ($filename !== false) {
                    // Удаляем старое фото перед заменой
                    deleteServiceImageFile($service['image']);
                    $newImage = $filename;
                }
            }

            updateService($serviceId, [
                'title'        => $title,
                'slug'         => $slug,
                'category_id'  => $categoryId,
                'price_from'   => (int)$_POST['price_from'],
                'duration_min' => (int)$_POST['duration_min'],
                'description'  => trim($_POST['description'] ?? ''),
                'image'        => $newImage,
                'is_visible'   => !empty($_POST['is_visible']) ? 1 : 0,
                'sort_order'   => (int)($_POST['sort_order'] ?? 0),
            ]);

            setServiceSpecialists($serviceId, $_POST['specialist_ids'] ?? []);

            setFlash('success', 'Услуга «' . $title . '» обновлена');
            redirectTo('admin/services');
        }

        renderTemplate('pages/admin/services/form.tpl', [
            'service'               => $service,
            'errors'                => $errors,
            'input'                 => $_POST,
            'allSpecialists'        => getAllSpecialists(),
            'selectedSpecialistIds' => array_map('intval', $_POST['specialist_ids'] ?? []),
            'allCategories'         => getAllCategories(),
        ]);
        return;
    }

    renderTemplate('pages/admin/services/form.tpl', [
        'service'               => $service,
        'errors'                => [],
        'input'                 => [],
        'allSpecialists'        => getAllSpecialists(),
        'selectedSpecialistIds' => getSpecialistIdsByServiceId($serviceId),
        'allCategories'         => getAllCategories(),
    ]);
    return;
}

// --- DELETE -------------------------------------------------------------
if ($rawAction === 'delete' && isPost()) {
    deleteServiceImageFile($service['image']);
    deleteService($serviceId);
    setFlash('success', 'Услуга «' . $service['title'] . '» удалена');
    redirectTo('admin/services');
}

abort404();
