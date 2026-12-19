<?php

/**
 * Mail service — отправка писем администратору.
 *
 * Для локальной разработки mail() часто не настроен — тогда письмо
 * логируется в storage/mail-log/ через helpers/mail-logger.php (logEmail).
 */

/**
 * Отправляет уведомление администратору о новой заявке.
 * Возвращает true, если письмо отправлено или залогировано.
 */
function sendBookingNotification(array $booking, ?array $service, ?array $master = null): bool
{
    $to      = ADMIN_EMAIL;
    $subject = '=?UTF-8?B?' . base64_encode('Новая заявка с сайта LUMINA') . '?=';

    $serviceLine = $service !== null
        ? $service['title'] . ' (ID ' . (int)$service['id'] . ')'
        : 'не выбрана';

    $masterLine = $master !== null
        ? $master['name'] . ' (ID ' . (int)$master['id'] . ')'
        : 'любой свободный / не выбран';

    $comment = trim((string)($booking['comment'] ?? ''));
    if ($comment === '') {
        $comment = '—';
    }

    $createdAt = $booking['created_at'] ?? date('Y-m-d H:i:s');

    $body  = "Новая заявка через сайт LUMINA\n";
    $body .= str_repeat('=', 40) . "\n\n";
    $body .= "Имя:       " . $booking['name'] . "\n";
    $body .= "Телефон:   " . $booking['phone'] . "\n";
    $body .= "Услуга:    " . $serviceLine . "\n";
    $body .= "Мастер:    " . $masterLine . "\n";
    $body .= "Создана:   " . $createdAt . "\n";
    $body .= "\nКомментарий клиента:\n" . $comment . "\n";
    $body .= "\n" . str_repeat('-', 40) . "\n";
    $body .= "Открыть в админке: " . HOST . "admin/bookings\n";

    $headers  = 'From: LUMINA <no-reply@' . ($_SERVER['HTTP_HOST'] ?? 'localhost') . ">\r\n";
    $headers .= "Content-Type: text/plain; charset=UTF-8\r\n";
    $headers .= "MIME-Version: 1.0\r\n";

    $sent = @mail($to, $subject, $body, $headers);

    if (!$sent) {
        logEmail($to, 'Новая заявка с сайта LUMINA', $body, $headers);
    }

    return true;
}

/**
 * Отправляет уведомление администратору о новом обращении через /contacts.
 */
function sendInquiryNotification(array $inquiry): bool
{
    $to      = ADMIN_EMAIL;
    $subject = '=?UTF-8?B?' . base64_encode('Новое обращение с сайта LUMINA') . '?=';

    $subjectLine = trim((string)($inquiry['subject'] ?? ''));
    if ($subjectLine === '') {
        $subjectLine = '— без темы —';
    }
    $createdAt = $inquiry['created_at'] ?? date('Y-m-d H:i:s');

    $body  = "Новое обращение через форму на сайте LUMINA\n";
    $body .= str_repeat('=', 40) . "\n\n";
    $body .= "Имя:     " . $inquiry['name'] . "\n";
    $body .= "Email:   " . $inquiry['email'] . "\n";
    $body .= "Тема:    " . $subjectLine . "\n";
    $body .= "Создано: " . $createdAt . "\n";
    $body .= "\nСообщение:\n" . $inquiry['message'] . "\n";
    $body .= "\n" . str_repeat('-', 40) . "\n";
    $body .= "Открыть в админке: " . HOST . "admin/inquiries\n";

    $headers  = 'From: LUMINA <no-reply@' . ($_SERVER['HTTP_HOST'] ?? 'localhost') . ">\r\n";
    $headers .= "Content-Type: text/plain; charset=UTF-8\r\n";
    $headers .= "MIME-Version: 1.0\r\n";

    $sent = @mail($to, $subject, $body, $headers);

    if (!$sent) {
        logEmail($to, 'Новое обращение с сайта LUMINA', $body, $headers);
    }

    return true;
}
