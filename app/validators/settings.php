<?php

/**
 * Validator: site_settings form.
 * Возвращает массив ошибок — пустой, если данные валидны.
 */

function validateSettingsData(array $post): array
{
    $errors = [];

    $phone = trim($post['site_phone'] ?? '');
    if (mb_strlen($phone) > 50) {
        $errors['site_phone'] = 'Телефон слишком длинный (макс. 50 символов)';
    }

    $email = trim($post['site_email'] ?? '');
    if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $errors['site_email'] = 'Укажите корректный email';
    }

    $address = trim($post['site_address'] ?? '');
    if (mb_strlen($address) > 200) {
        $errors['site_address'] = 'Адрес слишком длинный (макс. 200 символов)';
    }

    $hours = trim($post['site_hours'] ?? '');
    if (mb_strlen($hours) > 100) {
        $errors['site_hours'] = 'Часы работы слишком длинные (макс. 100 символов)';
    }

    $instagram = trim($post['instagram_url'] ?? '');
    if ($instagram !== '' && !filter_var($instagram, FILTER_VALIDATE_URL)) {
        $errors['instagram_url'] = 'Укажите полный URL (начиная с https://)';
    }

    $telegram = trim($post['telegram_url'] ?? '');
    if ($telegram !== '' && !filter_var($telegram, FILTER_VALIDATE_URL)) {
        $errors['telegram_url'] = 'Укажите полный URL (начиная с https://)';
    }

    return $errors;
}
