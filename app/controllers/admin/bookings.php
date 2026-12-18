<?php

/**
 * Admin bookings controller.
 *
 * URL-паттерны:
 *   /admin/bookings                       → list (с опциональным фильтром ?status=slug)
 *   /admin/bookings/{id}/status (POST)    → смена статуса заявки
 */

require ROOT . 'app/models/booking.php';

const BOOKING_STATUSES      = ['new', 'handled', 'cancelled'];
const BOOKING_STATUS_LABELS = [
    'new'       => 'Новая',
    'handled'   => 'Обработана',
    'cancelled' => 'Отменена',
];

$rawAction = $segments[2] ?? null;

// --- POST status action: /admin/bookings/{id}/status ---------------------
if ($rawAction !== null && is_numeric($rawAction) && ($segments[3] ?? null) === 'status' && isPost()) {
    $bookingId = requireNumericId($rawAction);
    $booking   = getBookingById($bookingId);
    requireFound($booking);

    $newStatus = $_POST['status'] ?? '';
    if (!in_array($newStatus, BOOKING_STATUSES, true)) {
        abort404();
    }

    updateBookingStatus($bookingId, $newStatus);

    $label = BOOKING_STATUS_LABELS[$newStatus];
    setFlash('success', 'Статус заявки «' . $booking['name'] . '» обновлён на «' . $label . '»');

    // Сохраняем фильтр, если он был в referer-е
    $referer = $_SERVER['HTTP_REFERER'] ?? '';
    $returnUrl = HOST . 'admin/bookings';
    if ($referer !== '' && str_contains($referer, 'status=')) {
        // Извлечём ?status=... из referer-а
        $parsed = parse_url($referer);
        if (!empty($parsed['query'])) {
            parse_str($parsed['query'], $q);
            if (isset($q['status']) && in_array($q['status'], BOOKING_STATUSES, true)) {
                $returnUrl .= '?' . http_build_query(['status' => $q['status']]);
            }
        }
    }
    header('Location: ' . $returnUrl);
    exit;
}

// --- LIST ----------------------------------------------------------------
$statusParam  = $_GET['status'] ?? null;
$activeStatus = in_array($statusParam, BOOKING_STATUSES, true) ? $statusParam : null;

$statusCounts = [
    'all'       => countBookingsByStatus(null),
    'new'       => countBookingsByStatus('new'),
    'handled'   => countBookingsByStatus('handled'),
    'cancelled' => countBookingsByStatus('cancelled'),
];

$bookings = getAllBookings($activeStatus);

renderTemplate('pages/admin/bookings/list.tpl', [
    'bookings'      => $bookings,
    'activeStatus'  => $activeStatus,
    'statusCounts'  => $statusCounts,
    'statusLabels'  => BOOKING_STATUS_LABELS,
]);
