<?php

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/booking.php';
require ROOT . 'app/models/specialist.php';

$servicesCount    = countServices();
$bookingsCount    = countBookings();
$newBookingsCount = countNewBookings();
$specialistsCount = countSpecialists();

renderTemplate('pages/admin/dashboard.tpl', [
    'servicesCount'    => $servicesCount,
    'specialistsCount' => $specialistsCount,
    'bookingsCount'    => $bookingsCount,
    'newBookingsCount' => $newBookingsCount,
]);
