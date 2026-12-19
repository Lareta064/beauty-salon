<?php

/**
 * Admin reviews controller.
 *
 * URL-паттерны:
 *   /admin/reviews              → list
 *   /admin/reviews/create       → create (GET + POST)
 *   /admin/reviews/{id}/edit    → edit (GET + POST)
 *   /admin/reviews/{id}/delete  → delete (POST only)
 */

require ROOT . 'app/models/review.php';
require ROOT . 'app/validators/review.php';

$rawAction = $segments[2] ?? 'list';
$reviewId  = null;

if (is_numeric($rawAction)) {
    $reviewId  = requireNumericId($rawAction);
    $rawAction = $segments[3] ?? 'edit';
}

// --- LIST ---------------------------------------------------------------
if ($rawAction === 'list') {
    $reviews = getAllReviews();
    renderTemplate('pages/admin/reviews/list.tpl', [
        'reviews' => $reviews,
    ]);
    return;
}

// --- CREATE -------------------------------------------------------------
if ($rawAction === 'create') {
    if (isPost()) {
        $errors = validateReviewData($_POST);

        if (empty($errors)) {
            $data = [
                'author_name'     => trim($_POST['author_name']),
                'author_initials' => trim($_POST['author_initials']),
                'text'            => trim($_POST['text']),
                'service_mention' => trim($_POST['service_mention'] ?? ''),
                'sort_order'      => (int)($_POST['sort_order'] ?? 0),
                'is_visible'      => !empty($_POST['is_visible']) ? 1 : 0,
            ];
            createReview($data);
            setFlash('success', 'Отзыв от «' . $data['author_name'] . '» добавлен');
            redirectTo('admin/reviews');
        }

        renderTemplate('pages/admin/reviews/form.tpl', [
            'review' => null,
            'errors' => $errors,
            'input'  => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/reviews/form.tpl', [
        'review' => null,
        'errors' => [],
        'input'  => [],
    ]);
    return;
}

// --- ВСЕ ДАЛЬНЕЙШИЕ ДЕЙСТВИЯ ТРЕБУЮТ ID -------------------------------
if ($reviewId === null) {
    abort404();
}

$review = getReviewById($reviewId);
requireFound($review);

// --- EDIT ---------------------------------------------------------------
if ($rawAction === 'edit') {
    if (isPost()) {
        $errors = validateReviewData($_POST);

        if (empty($errors)) {
            $data = [
                'author_name'     => trim($_POST['author_name']),
                'author_initials' => trim($_POST['author_initials']),
                'text'            => trim($_POST['text']),
                'service_mention' => trim($_POST['service_mention'] ?? ''),
                'sort_order'      => (int)($_POST['sort_order'] ?? 0),
                'is_visible'      => !empty($_POST['is_visible']) ? 1 : 0,
            ];
            updateReview($reviewId, $data);
            setFlash('success', 'Отзыв от «' . $data['author_name'] . '» обновлён');
            redirectTo('admin/reviews');
        }

        renderTemplate('pages/admin/reviews/form.tpl', [
            'review' => $review,
            'errors' => $errors,
            'input'  => $_POST,
        ]);
        return;
    }

    renderTemplate('pages/admin/reviews/form.tpl', [
        'review' => $review,
        'errors' => [],
        'input'  => [],
    ]);
    return;
}

// --- DELETE -------------------------------------------------------------
if ($rawAction === 'delete' && isPost()) {
    deleteReview($reviewId);
    setFlash('success', 'Отзыв от «' . $review['author_name'] . '» удалён');
    redirectTo('admin/reviews');
}

abort404();
