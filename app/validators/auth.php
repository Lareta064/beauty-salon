<?php

/**
 * Validator: admin login form.
 */

function validateLoginData(array $post): array
{
    $errors = [];

    $login = trim($post['login'] ?? '');
    if ($login === '') {
        $errors['login'] = 'Введите логин';
    }

    $password = (string)($post['password'] ?? '');
    if ($password === '') {
        $errors['password'] = 'Введите пароль';
    }

    return $errors;
}
