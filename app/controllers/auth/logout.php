<?php

/**
 * POST /admin/logout — разлогинить и редирект на форму входа.
 */

if (!isPost()) {
    redirectTo('admin');
}

$_SESSION = [];
if (ini_get('session.use_cookies')) {
    $params = session_get_cookie_params();
    setcookie(session_name(), '', time() - 42000,
        $params['path'], $params['domain'],
        $params['secure'], $params['httponly']
    );
}
session_destroy();

redirectTo('admin/login');
