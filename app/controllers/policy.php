<?php

/**
 * Public policy page — политика конфиденциальности.
 */

require ROOT . 'app/models/service.php';

renderTemplate('pages/policy.tpl', [
    'services'        => getVisibleServices(), // для модалки заявки
    'pageTitle'       => 'Политика конфиденциальности — LUMINA',
    'pageDescription' => 'Политика обработки персональных данных на сайте LUMINA.',
    'activeNav'       => '',
]);
