<?php

/**
 * Public policy page — политика конфиденциальности.
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';

renderTemplate('pages/policy.tpl', [
    'services'              => getVisibleServices(),
    'allVisibleSpecialists' => getVisibleSpecialists(),
    'pageTitle'             => 'Политика конфиденциальности — LUMINA',
    'pageDescription'       => 'Политика обработки персональных данных на сайте LUMINA.',
    'activeNav'             => '',
]);
