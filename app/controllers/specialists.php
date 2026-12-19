<?php

/**
 * Public specialists controller.
 *
 * URL-паттерны:
 *   /specialists         → каталог
 *   /specialists/{slug}  → страница мастера
 */

require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/specialization.php';
require ROOT . 'app/models/service.php';

$slug = $segments[1] ?? null;

// /specialists/{slug}/что-то-ещё — таких страниц нет
if (isset($segments[2])) {
    abort404();
}

// --- LIST ---------------------------------------------------------------
if ($slug === null) {
    $allSpecializations      = getAllSpecializations();
    $specSlugParam           = isset($_GET['specialization']) ? (string)$_GET['specialization'] : '';
    $activeSpecialization    = $specSlugParam !== '' ? getSpecializationBySlug($specSlugParam) : false;
    $activeSpecializationSlug = $activeSpecialization ? (string)$activeSpecialization['slug'] : '';
    $activeSpecializationId  = $activeSpecialization ? (int)$activeSpecialization['id']   : null;

    $specialists = getVisibleSpecialistsBySpecialization($activeSpecializationId);

    // Карта специализаций для чипов
    $specsMap = [];
    foreach ($specialists as $sp) {
        $specsMap[(int)$sp['id']] = getSpecializationsBySpecialistId((int)$sp['id']);
    }

    renderTemplate('pages/specialists/list.tpl', [
        'specialists'              => $specialists,
        'services'                 => getVisibleServices(),
        'allSpecializations'       => $allSpecializations,
        'activeSpecializationSlug' => $activeSpecializationSlug,
        'specialistsSpecsMap'      => $specsMap,
        'allVisibleSpecialists'    => getVisibleSpecialists(),
        'pageTitle'                => 'Врачи и мастера — LUMINA',
        'pageDescription'          => 'Врачи и мастера салона LUMINA — профессионалы с медицинским образованием и большим опытом работы.',
        'activeNav'                => 'specialists',
    ]);
    return;
}

// --- SHOW ---------------------------------------------------------------
$specialist = getSpecialistBySlug($slug);
requireFound($specialist);

renderTemplate('pages/specialists/show.tpl', [
    'specialist'              => $specialist,
    'specialistServices'      => getServicesBySpecialistId((int)$specialist['id']),
    'specialistSpecializations' => getSpecializationsBySpecialistId((int)$specialist['id']),
    'services'                => getVisibleServices(),
    'allVisibleSpecialists'   => getVisibleSpecialists(),
    'pageTitle'               => $specialist['name'] . ' — LUMINA',
    'pageDescription'         => mb_substr(trim((string)($specialist['bio'] ?? $specialist['role'])), 0, 160),
    'activeNav'               => 'specialists',
]);
