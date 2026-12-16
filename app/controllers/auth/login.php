<?php

/**
 * GET /admin/login — показать форму
 * POST /admin/login — проверить и залогинить
 */

require ROOT . 'app/validators/auth.php';

// Если уже залогинен — сразу в админку
if (isAdmin()) {
    redirectTo('admin');
}

$errors = [];
$input  = [];

if (isPost()) {
    $input = [
        'login' => trim($_POST['login'] ?? ''),
    ];

    $errors = validateLoginData($_POST);

    if (empty($errors)) {
        $login    = trim($_POST['login'] ?? '');
        $password = (string)($_POST['password'] ?? '');

        if ($login === ADMIN_LOGIN && password_verify($password, ADMIN_PASSWORD_HASH)) {
            session_regenerate_id(true);
            $_SESSION['is_admin'] = true;
            redirectTo('admin');
        }

        $errors['form'] = 'Неверный логин или пароль';
    }
}

renderTemplate('pages/auth/login.tpl', [
    'errors' => $errors,
    'input'  => $input,
]);
