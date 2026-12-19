<?php

/**
 * Public promo page controller — GET /promo.
 * Показывает все активные акции сеткой карточек.
 */

require ROOT . 'app/models/promo.php';
require ROOT . 'app/models/specialist.php';

$promos = getActivePromos();

renderTemplate('pages/promo.tpl', [
    'promos'                => $promos,
    'allVisibleSpecialists' => getVisibleSpecialists(),
    'pageTitle'             => 'Акции — LUMINA',
    'pageDescription'       => 'Актуальные акции и спецпредложения салона красоты LUMINA.',
    'activeNav'             => 'promo',
]);
