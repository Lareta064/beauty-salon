<?php

/**
 * Public terms page — пользовательское соглашение.
 */

require ROOT . 'app/models/service.php';

renderTemplate('pages/terms.tpl', [
    'services'        => getVisibleServices(),
    'pageTitle'       => 'Пользовательское соглашение — LUMINA',
    'pageDescription' => 'Условия использования сайта LUMINA.',
    'activeNav'       => '',
]);
