<?php

/**
 * Public terms page — пользовательское соглашение.
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';

renderTemplate('pages/terms.tpl', [
    'services'              => getVisibleServices(),
    'allVisibleSpecialists' => getVisibleSpecialists(),
    'pageTitle'             => 'Пользовательское соглашение — LUMINA',
    'pageDescription'       => 'Условия использования сайта LUMINA.',
    'activeNav'             => '',
]);
