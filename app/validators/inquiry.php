<?php

/**
 * Validator: inquiry form (public /contacts POST).
 * Возвращает массив ошибок — пустой, если данные валидны.
 */

function validateInquiryData(array $post): array
{
    $errors = [];

    $name = trim($post['name'] ?? '');
    $nameLen = mb_strlen($name);
    if ($nameLen < 2) {
        $errors['name'] = 'Укажите имя (мин. 2 символа)';
    } elseif ($nameLen > 100) {
        $errors['name'] = 'Имя слишком длинное (макс. 100 символов)';
    }

    $email = trim($post['email'] ?? '');
    if ($email === '') {
        $errors['email'] = 'Укажите email';
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $errors['email'] = 'Укажите корректный email';
    }

    $subject = trim($post['subject'] ?? '');
    if (mb_strlen($subject) > 200) {
        $errors['subject'] = 'Тема слишком длинная (макс. 200 символов)';
    }

    $message = trim($post['message'] ?? '');
    $messageLen = mb_strlen($message);
    if ($messageLen < 5) {
        $errors['message'] = 'Сообщение слишком короткое (мин. 5 символов)';
    } elseif ($messageLen > 2000) {
        $errors['message'] = 'Сообщение слишком длинное (макс. 2000 символов)';
    }

    if (empty($post['consent'])) {
        $errors['consent'] = 'Необходимо согласие на обработку персональных данных';
    }

    return $errors;
}
