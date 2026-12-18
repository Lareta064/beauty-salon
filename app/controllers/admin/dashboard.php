<?php

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/booking.php';
require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/inquiry.php';

$servicesCount     = countServices();
$bookingsCount     = countBookings();
$newBookingsCount  = countNewBookings();
$specialistsCount  = countSpecialists();
$newInquiriesCount = countNewInquiries();

renderTemplate('pages/admin/dashboard.tpl', [
    'servicesCount'     => $servicesCount,
    'specialistsCount'  => $specialistsCount,
    'bookingsCount'     => $bookingsCount,
    'newBookingsCount'  => $newBookingsCount,
    'newInquiriesCount' => $newInquiriesCount,
]);
