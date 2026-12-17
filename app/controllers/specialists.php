<?php

/**
 * Public specialists controller.
 *
 * URL-паттерны:
 *   /specialists         → каталог
 *   /specialists/{slug}  → страница мастера
 */

require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/service.php';

$slug = $segments[1] ?? null;

// /specialists/{slug}/что-то-ещё — таких страниц нет
if (isset($segments[2])) {
    abort404();
}

// --- LIST ---------------------------------------------------------------
if ($slug === null) {
    $specialists = getVisibleSpecialists();
    renderTemplate('pages/specialists/list.tpl', [
        'specialists'     => $specialists,
        'services'        => getVisibleServices(), // для модалки
        'pageTitle'       => 'Врачи и мастера — LUMINA',
        'pageDescription' => 'Врачи и мастера салона LUMINA — профессионалы с медицинским образованием и большим опытом работы.',
        'activeNav'       => 'specialists',
    ]);
    return;
}

// --- SHOW ---------------------------------------------------------------
$specialist = getSpecialistBySlug($slug);
requireFound($specialist);

$specialistServices = getServicesBySpecialistId((int)$specialist['id']);

renderTemplate('pages/specialists/show.tpl', [
    'specialist'         => $specialist,
    'specialistServices' => $specialistServices,
    'services'           => getVisibleServices(), // для модалки
    'pageTitle'          => $specialist['name'] . ' — LUMINA',
    'pageDescription'    => mb_substr(trim((string)($specialist['bio'] ?? $specialist['role'])), 0, 160),
    'activeNav'          => 'specialists',
]);
