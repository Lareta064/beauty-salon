<?php

/**
 * Public services controller.
 *
 * URL-паттерны:
 *   /services         → каталог
 *   /services/{slug}  → страница услуги
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';

$slug = $segments[1] ?? null;

// --- LIST ---------------------------------------------------------------
if ($slug === null) {
    $services = getVisibleServices();
    renderTemplate('pages/services/list.tpl', [
        'services'        => $services,
        'pageTitle'       => 'Услуги и процедуры — LUMINA',
        'pageDescription' => 'Полный каталог услуг LUMINA — косметология, инъекции, уход за лицом и телом с ценами и описанием.',
        'activeNav'       => 'services',
    ]);
    return;
}

// --- SHOW ---------------------------------------------------------------
$service = getServiceBySlug($slug);
requireFound($service);

renderTemplate('pages/services/show.tpl', [
    'service'            => $service,
    'services'           => getVisibleServices(),
    'serviceSpecialists' => getSpecialistsByServiceId((int)$service['id']),
    'pageTitle'          => $service['title'] . ' — LUMINA',
    'pageDescription'    => mb_substr(trim((string)$service['description']), 0, 160),
    'activeNav'          => 'services',
]);
