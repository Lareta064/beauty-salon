<?php

/**
 * Admin promos controller.
 *
 * URL-паттерны:
 *   /admin/promos              → list
 *   /admin/promos/create       → create (GET + POST)
 *   /admin/promos/{id}/edit    → edit (GET + POST)
 *   /admin/promos/{id}/delete  → delete (POST only)
 */

require ROOT . 'app/models/promo.php';
require ROOT . 'app/validators/promo.php';
require ROOT . 'app/services/image-upload.php';

$rawAction = $segments[2] ?? 'list';
$promoId   = null;

if (is_numeric($rawAction)) {
    $promoId   = requireNumericId($rawAction);
    $rawAction = $segments[3] ?? 'edit';
}

// --- LIST ---------------------------------------------------------------
if ($rawAction === 'list') {
    $promos = getAllPromos();
    renderTemplate('pages/admin/promos/list.tpl', [
        'promos' => $promos,
    ]);
    return;
}

// --- CREATE -------------------------------------------------------------
if ($rawAction === 'create') {
    if (isPost()) {
        $errors = validatePromoData($_POST);

        $hasImage = !empty($_FILES['image']['name']);
        if ($hasImage) {
            $imageUploadError = validateUploadedImage($_FILES['image']);
            if ($imageUploadError !== null) {
                $errors['image'] = $imageUploadError;
            }
        }

        if (empty($errors)) {
            $title = trim($_POST['title']);
            $data = [
                'title'      => $title,
                'badge_text' => trim($_POST['badge_text'] ?? '') !== '' ? trim($_POST['badge_text']) : 'Акция',
                'text'       => trim($_POST['text']),
                'cta_text'   => trim($_POST['cta_text'] ?? '') !== '' ? trim($_POST['cta_text']) : 'Записаться',
                'image'      => null,
                'is_active'  => !empty($_POST['is_active']) ? 1 : 0,
                'sort_order' => (int)($_POST['sort_order'] ?? 0),
            ];

            $newId = createPromo($data);

            if ($hasImage) {
                $filename = savePromoImage($_FILES['image'], $newId);
                if ($filename !== false) {
                    updatePromo($newId, array_merge($data, ['image' => $filename]));
                }
            }

            setFlash('success', 'Акция «' . $title . '» добавлена');
            redirectTo('admin/promos');
        }

        renderTemplate('pages/admin/promos/form.tpl', [
            'promo'  => null,
            'errors' => $errors,
            'input'  => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/promos/form.tpl', [
        'promo'  => null,
        'errors' => [],
        'input'  => [],
    ]);
    return;
}

// --- ВСЕ ДАЛЬНЕЙШИЕ ДЕЙСТВИЯ ТРЕБУЮТ ID -------------------------------
if ($promoId === null) {
    abort404();
}

$promo = getPromoById($promoId);
requireFound($promo);

// --- EDIT ---------------------------------------------------------------
if ($rawAction === 'edit') {
    if (isPost()) {
        $errors = validatePromoData($_POST);

        $hasImage = !empty($_FILES['image']['name']);
        if ($hasImage) {
            $imageUploadError = validateUploadedImage($_FILES['image']);
            if ($imageUploadError !== null) {
                $errors['image'] = $imageUploadError;
            }
        }

        if (empty($errors)) {
            $title = trim($_POST['title']);

            $newImage = $promo['image']; // по умолчанию оставляем текущее фото

            if ($hasImage) {
                $filename = savePromoImage($_FILES['image'], $promoId);
                if ($filename !== false) {
                    deletePromoImageFile($promo['image']);
                    $newImage = $filename;
                }
            } elseif (!empty($_POST['remove_image'])) {
                deletePromoImageFile($promo['image']);
                $newImage = null;
            }

            updatePromo($promoId, [
                'title'      => $title,
                'badge_text' => trim($_POST['badge_text'] ?? '') !== '' ? trim($_POST['badge_text']) : 'Акция',
                'text'       => trim($_POST['text']),
                'cta_text'   => trim($_POST['cta_text'] ?? '') !== '' ? trim($_POST['cta_text']) : 'Записаться',
                'image'      => $newImage,
                'is_active'  => !empty($_POST['is_active']) ? 1 : 0,
                'sort_order' => (int)($_POST['sort_order'] ?? 0),
            ]);

            setFlash('success', 'Акция «' . $title . '» обновлена');
            redirectTo('admin/promos');
        }

        renderTemplate('pages/admin/promos/form.tpl', [
            'promo'  => $promo,
            'errors' => $errors,
            'input'  => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/promos/form.tpl', [
        'promo'  => $promo,
        'errors' => [],
        'input'  => [],
    ]);
    return;
}

// --- DELETE -------------------------------------------------------------
if ($rawAction === 'delete' && isPost()) {
    deletePromoImageFile($promo['image']);
    deletePromo($promoId);
    setFlash('success', 'Акция «' . $promo['title'] . '» удалена');
    redirectTo('admin/promos');
}

abort404();
