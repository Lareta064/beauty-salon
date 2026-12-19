<?php

/**
 * Public contacts controller.
 *   GET  /contacts → форма + инфо-блок + карта
 *   POST /contacts → валидация, сохранение в inquiries, email админу, redirect
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/inquiry.php';
require ROOT . 'app/validators/inquiry.php';
require ROOT . 'app/services/mail.php';

if (isPost()) {
    $backUrl = HOST . 'contacts';

    // Honeypot
    if (!empty($_POST['website'])) {
        setFlash('success', 'Спасибо! Мы свяжемся с вами в ближайшее время.');
        header('Location: ' . $backUrl);
        exit;
    }

    $errors = validateInquiryData($_POST);

    if (!empty($errors)) {
        $_SESSION['inquiry_form_errors'] = $errors;
        $_SESSION['inquiry_form_input']  = [
            'name'    => (string)($_POST['name']    ?? ''),
            'email'   => (string)($_POST['email']   ?? ''),
            'subject' => (string)($_POST['subject'] ?? ''),
            'message' => (string)($_POST['message'] ?? ''),
            'consent' => !empty($_POST['consent']),
        ];
        setFlash('error', 'Проверьте данные формы.');
        header('Location: ' . $backUrl);
        exit;
    }

    $data = [
        'name'    => trim($_POST['name']),
        'email'   => trim($_POST['email']),
        'subject' => trim($_POST['subject'] ?? ''),
        'message' => trim($_POST['message']),
    ];

    $newId = createInquiry($data);

    sendInquiryNotification(array_merge($data, [
        'id'         => $newId,
        'created_at' => date('Y-m-d H:i:s'),
    ]));

    setFlash('success', 'Спасибо! Мы свяжемся с вами в ближайшее время.');
    header('Location: ' . $backUrl);
    exit;
}

// --- GET --------------------------------------------------------------
renderTemplate('pages/contacts.tpl', [
    'services'              => getVisibleServices(), // для модалки
    'allVisibleSpecialists' => getVisibleSpecialists(),
    'pageTitle'             => 'Контакты — LUMINA',
    'pageDescription'       => 'Контакты салона LUMINA в центре Москвы — адрес, телефон, email, часы работы и форма обратной связи.',
    'activeNav'             => 'contacts',
]);
