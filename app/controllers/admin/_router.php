<?php

/**
 * Admin section router.
 * Диспетчер URL /admin/*.
 *
 * Публичные (без auth):
 *   /admin/login
 *   /admin/logout  (POST, но проверка метода внутри контроллера)
 *
 * Защищённые (requireAuth):
 *   /admin                → dashboard
 *   /admin/dashboard
 *   /admin/services/*
 *   /admin/bookings/*
 */

$adminSection = $segments[1] ?? 'dashboard';

// Публичные экшны
if ($adminSection === 'login') {
    require ROOT . 'app/controllers/auth/login.php';
    return;
}

if ($adminSection === 'logout') {
    require ROOT . 'app/controllers/auth/logout.php';
    return;
}

// Всё, что ниже — только для авторизованного админа
requireAuth();

match ($adminSection) {
    'services'        => require ROOT . 'app/controllers/admin/services.php',
    'specialists'     => require ROOT . 'app/controllers/admin/specialists.php',
    'specializations' => require ROOT . 'app/controllers/admin/specializations.php',
    'categories'      => require ROOT . 'app/controllers/admin/categories.php',
    'bookings'        => require ROOT . 'app/controllers/admin/bookings.php',
    'inquiries'       => require ROOT . 'app/controllers/admin/inquiries.php',
    'reviews'         => require ROOT . 'app/controllers/admin/reviews.php',
    'promos'          => require ROOT . 'app/controllers/admin/promos.php',
    'settings'        => require ROOT . 'app/controllers/admin/settings.php',
    'dashboard'       => require ROOT . 'app/controllers/admin/dashboard.php',
    default           => (function () {
        http_response_code(404);
        require ROOT . 'app/controllers/not-found.php';
    })(),
};
