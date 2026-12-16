<?php

/**
 * Admin bookings controller.
 *
 * URL-паттерны (Task 1):
 *   /admin/bookings  → list
 *
 * Статусы, удаление и подтверждение — не входят в Phase 1.
 */

require ROOT . 'app/models/booking.php';

$bookings = getAllBookings();

renderTemplate('pages/admin/bookings/list.tpl', [
    'bookings' => $bookings,
]);
