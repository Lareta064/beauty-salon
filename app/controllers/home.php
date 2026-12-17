<?php

/**
 * Public home page controller — GET /.
 */

require ROOT . 'app/models/service.php';
require ROOT . 'app/models/specialist.php';

$popularServices    = getPopularServices(4);
$popularSpecialists = getPopularSpecialists(4);
$services           = getVisibleServices();

renderTemplate('pages/home.tpl', [
    'popularServices'    => $popularServices,
    'popularSpecialists' => $popularSpecialists,
    'services'           => $services,
    'pageTitle'          => 'LUMINA — Салон красоты и косметологии',
    'pageDescription'    => 'LUMINA — салон красоты и косметологии в центре Москвы. Запись на процедуры онлайн, опытные врачи, премиальный сервис.',
    'activeNav'          => 'home',
]);
