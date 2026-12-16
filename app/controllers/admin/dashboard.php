<?php

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/booking.php';

$servicesCount = countServices();
$bookingsCount = countBookings();

renderTemplate('pages/admin/dashboard.tpl', [
    'servicesCount' => $servicesCount,
    'bookingsCount' => $bookingsCount,
]);
