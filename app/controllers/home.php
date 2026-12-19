<?php

/**
 * Public home page controller — GET /.
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';
require ROOT . 'app/models/specialization.php';
require ROOT . 'app/models/review.php';
require ROOT . 'app/models/promo.php';

$popularServices    = getPopularServices(4);
$popularSpecialists = getPopularSpecialists(4);
$services           = getVisibleServices();
$reviews            = getVisibleReviews();
$activePromo        = getActivePromo();

$popularSpecialistsSpecsMap = [];
foreach ($popularSpecialists as $sp) {
    $popularSpecialistsSpecsMap[(int)$sp['id']] = getSpecializationsBySpecialistId((int)$sp['id']);
}

renderTemplate('pages/home.tpl', [
    'popularServices'            => $popularServices,
    'popularSpecialists'         => $popularSpecialists,
    'popularSpecialistsSpecsMap' => $popularSpecialistsSpecsMap,
    'services'                   => $services,
    'reviews'                    => $reviews,
    'activePromo'                => $activePromo,
    'allVisibleSpecialists'      => getVisibleSpecialists(),
    'pageTitle'                  => 'LUMINA — Салон красоты и косметологии',
    'pageDescription'            => 'LUMINA — салон красоты и косметологии в центре Москвы. Запись на процедуры онлайн, опытные врачи, премиальный сервис.',
    'activeNav'                  => 'home',
]);
