<?php

/**
 * Public specialists catalog — GET /specialists.
 */

require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/service.php';

// /specialists/{anything} — страницы мастера пока нет (Phase 3)
if (isset($segments[1])) {
    abort404();
}

$specialists = getVisibleSpecialists();
$services    = getVisibleServices(); // для select в модалке заявки

renderTemplate('pages/specialists/list.tpl', [
    'specialists'     => $specialists,
    'services'        => $services,
    'pageTitle'       => 'Врачи и мастера — LUMINA',
    'pageDescription' => 'Врачи и мастера салона LUMINA — профессионалы с медицинским образованием и большим опытом работы.',
    'activeNav'       => 'specialists',
]);
