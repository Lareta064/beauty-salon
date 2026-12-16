<?php

$segments = parseRoute();
$module   = $segments[0] ?? '/';

$routes = [
    '/'     => ROOT . 'app/controllers/home.php',
    'admin' => ROOT . 'app/controllers/admin/_router.php',
    '404'   => ROOT . 'app/controllers/not-found.php',
];

if (isset($routes[$module]) && file_exists($routes[$module])) {
    require $routes[$module];
} else {
    http_response_code(404);
    require $routes['404'];
    exit;
}
