<?php

/**
 * Public booking controller — POST /booking.
 * GET /booking → редирект на главную.
 */

if (!isPost()) {
    redirectTo('/');
}

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/booking.php';
require ROOT . 'app/validators/booking.php';
require ROOT . 'app/services/mail.php';
require ROOT . 'app/services/booking-rate-limit.php';

$referer = $_SERVER['HTTP_REFERER'] ?? '';
$backUrl = $referer !== '' ? $referer : HOST;

// Honeypot: бот заполнил скрытое поле "website" — делаем вид, что всё ок.
if (!empty($_POST['website'])) {
    setFlash('success', 'Заявка отправлена! Мы перезвоним в течение 15 минут.');
    header('Location: ' . $backUrl);
    exit;
}

$ip = $_SERVER['REMOTE_ADDR'] ?? '0.0.0.0';
if (!checkBookingRateLimit($ip)) {
    setFlash('error', 'Слишком много заявок с вашего адреса. Попробуйте через 10 минут.');
    header('Location: ' . $backUrl);
    exit;
}

$errors = validateBookingData($_POST);

if (!empty($errors)) {
    $_SESSION['booking_form_errors'] = $errors;
    $_SESSION['booking_form_input']  = [
        'name'       => (string)($_POST['name']       ?? ''),
        'phone'      => (string)($_POST['phone']      ?? ''),
        'service_id' => (string)($_POST['service_id'] ?? ''),
        'master_id'  => (string)($_POST['master_id']  ?? ''),
        'comment'    => (string)($_POST['comment']    ?? ''),
        'consent'    => !empty($_POST['consent']),
    ];
    setFlash('error', 'Проверьте данные формы.');
    header('Location: ' . $backUrl);
    exit;
}

$phone = normalizePhone($_POST['phone']);

$serviceIdRaw = $_POST['service_id'] ?? '';
$serviceId    = ($serviceIdRaw !== '' && is_numeric($serviceIdRaw))
    ? (int)$serviceIdRaw
    : null;

$masterIdRaw = $_POST['master_id'] ?? '';
$masterId    = ($masterIdRaw !== '' && is_numeric($masterIdRaw))
    ? (int)$masterIdRaw
    : null;

$name    = trim($_POST['name']);
$comment = trim((string)($_POST['comment'] ?? ''));

$bookingId = createBooking([
    'name'       => $name,
    'phone'      => $phone,
    'service_id' => $serviceId,
    'master_id'  => $masterId,
    'comment'    => $comment !== '' ? $comment : null,
]);

$service = $serviceId !== null ? getServiceById($serviceId) : null;
$master  = $masterId  !== null ? getSpecialistById($masterId) : null;

sendBookingNotification([
    'id'         => $bookingId,
    'name'       => $name,
    'phone'      => $phone,
    'comment'    => $comment,
    'created_at' => date('Y-m-d H:i:s'),
], $service ?: null, $master ?: null);

recordBookingAttempt($ip);

setFlash('success', 'Заявка отправлена! Мы перезвоним в течение 15 минут.');
header('Location: ' . $backUrl);
exit;
