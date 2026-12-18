<?php

/**
 * Admin inquiries controller.
 *
 * URL-паттерны:
 *   /admin/inquiries                       → list (с опциональным ?status=slug)
 *   /admin/inquiries/{id}/status (POST)    → смена статуса
 *   /admin/inquiries/{id}/delete (POST)    → удаление
 */

require ROOT . 'app/models/inquiry.php';

const INQUIRY_STATUSES      = ['new', 'handled'];
const INQUIRY_STATUS_LABELS = [
    'new'     => 'Новое',
    'handled' => 'Обработано',
];

$rawAction = $segments[2] ?? null;

// --- POST actions: /admin/inquiries/{id}/status | /delete ----------------
if ($rawAction !== null && is_numeric($rawAction) && isPost()) {
    $subAction = $segments[3] ?? null;
    $inquiryId = requireNumericId($rawAction);
    $inquiry   = getInquiryById($inquiryId);
    requireFound($inquiry);

    if ($subAction === 'status') {
        $newStatus = $_POST['status'] ?? '';
        if (!in_array($newStatus, INQUIRY_STATUSES, true)) {
            abort404();
        }
        updateInquiryStatus($inquiryId, $newStatus);
        $label = INQUIRY_STATUS_LABELS[$newStatus];
        setFlash('success', 'Обращение «' . $inquiry['name'] . '» помечено как «' . $label . '»');

        // Сохраняем фильтр из Referer
        $referer   = $_SERVER['HTTP_REFERER'] ?? '';
        $returnUrl = HOST . 'admin/inquiries';
        if ($referer !== '' && str_contains($referer, 'status=')) {
            $parsed = parse_url($referer);
            if (!empty($parsed['query'])) {
                parse_str($parsed['query'], $q);
                if (isset($q['status']) && in_array($q['status'], INQUIRY_STATUSES, true)) {
                    $returnUrl .= '?' . http_build_query(['status' => $q['status']]);
                }
            }
        }
        header('Location: ' . $returnUrl);
        exit;
    }

    if ($subAction === 'delete') {
        deleteInquiry($inquiryId);
        setFlash('success', 'Обращение «' . $inquiry['name'] . '» удалено');
        redirectTo('admin/inquiries');
    }

    abort404();
}

// --- LIST ----------------------------------------------------------------
$statusParam  = $_GET['status'] ?? null;
$activeStatus = in_array($statusParam, INQUIRY_STATUSES, true) ? $statusParam : null;

$statusCounts = [
    'all'     => countInquiriesByStatus(null),
    'new'     => countInquiriesByStatus('new'),
    'handled' => countInquiriesByStatus('handled'),
];

$inquiries = getAllInquiries($activeStatus);

renderTemplate('pages/admin/inquiries/list.tpl', [
    'inquiries'    => $inquiries,
    'activeStatus' => $activeStatus,
    'statusCounts' => $statusCounts,
    'statusLabels' => INQUIRY_STATUS_LABELS,
]);
