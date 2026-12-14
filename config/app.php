<?php

define('ROOT', dirname(__DIR__) . '/');
define('HOST', (isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? 'https' : 'http') . '://' . ($_SERVER['HTTP_HOST'] ?? 'localhost') . '/');

// Admin credentials
// Default: login = admin, password = admin
// To change the password, generate a new hash: php -r "echo password_hash('your_password', PASSWORD_BCRYPT, ['cost' => 12]);"
define('ADMIN_LOGIN', 'admin');
define('ADMIN_PASSWORD_HASH', '$2y$12$nYSCc/rWPqoA.SULF6ix9.02VlP1by7rxAcfUm8RTE9rE7zJhRHlm');

// Admin email — receives order notifications
define('ADMIN_EMAIL', 'admin@site.com');

session_start();
