<?php

/**
 * Public services controller.
 *
 * URL-паттерны:
 *   /services                       → каталог с фильтром по категории и пагинацией
 *   /services?category={slug}&page=N
 *   /services/{slug}                → страница услуги
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/category.php';
require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/specialization.php';

const SERVICES_PER_PAGE = 12;

$slug = $segments[1] ?? null;

// --- LIST ---------------------------------------------------------------
if ($slug === null) {
    $allCategories      = getAllCategories();
    $categorySlugParam  = isset($_GET['category']) ? (string)$_GET['category'] : '';
    $activeCategory     = $categorySlugParam !== '' ? getCategoryBySlug($categorySlugParam) : false;
    $activeCategorySlug = $activeCategory ? (string)$activeCategory['slug'] : '';
    $activeCategoryId   = $activeCategory ? (int)$activeCategory['id']   : null;

    $total       = countVisibleServices($activeCategoryId);
    $totalPages  = max(1, (int)ceil($total / SERVICES_PER_PAGE));
    $pageRaw     = isset($_GET['page']) ? (int)$_GET['page'] : 1;
    $currentPage = max(1, min($pageRaw, $totalPages));

    $services = getVisibleServicesPaged($activeCategoryId, $currentPage, SERVICES_PER_PAGE);

    renderTemplate('pages/services/list.tpl', [
        'services'              => $services,
        'allCategories'         => $allCategories,
        'activeCategorySlug'    => $activeCategorySlug,
        'currentPage'           => $currentPage,
        'totalPages'            => $totalPages,
        'servicesTotal'         => $total,
        'allVisibleSpecialists' => getVisibleSpecialists(),
        'pageTitle'             => 'Услуги и процедуры — LUMINA',
        'pageDescription'       => 'Полный каталог услуг LUMINA — косметология, инъекции, уход за лицом и телом с ценами и описанием.',
        'activeNav'             => 'services',
    ]);
    return;
}

// --- SHOW ---------------------------------------------------------------
$service = getServiceBySlug($slug);
requireFound($service);

$serviceSpecialists = getSpecialistsByServiceId((int)$service['id']);
$serviceSpecialistsSpecsMap = [];
foreach ($serviceSpecialists as $sp) {
    $serviceSpecialistsSpecsMap[(int)$sp['id']] = getSpecializationsBySpecialistId((int)$sp['id']);
}

renderTemplate('pages/services/show.tpl', [
    'service'                    => $service,
    'services'                   => getVisibleServices(),
    'serviceSpecialists'         => $serviceSpecialists,
    'serviceSpecialistsSpecsMap' => $serviceSpecialistsSpecsMap,
    'allVisibleSpecialists'      => getVisibleSpecialists(),
    'pageTitle'                  => $service['title'] . ' — LUMINA',
    'pageDescription'            => mb_substr(trim((string)$service['description']), 0, 160),
    'activeNav'                  => 'services',
]);
