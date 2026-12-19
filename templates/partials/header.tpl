<?php
/**
 * Public header partial.
 * Ожидает:
 *   $pageTitle       — <title>
 *   $pageDescription — meta description
 *   $activeNav       — 'home' | 'services' | null
 *   $useSwiper (optional) — подключить Swiper CSS/JS (bool), по умолчанию false
 */
$pageTitle       = $pageTitle       ?? 'LUMINA — Салон красоты и косметологии';
$pageDescription = $pageDescription ?? 'LUMINA — салон красоты и косметологии в центре Москвы. Запись на процедуры онлайн, опытные врачи, премиальный сервис.';
$activeNav       = $activeNav       ?? '';
$useSwiper       = $useSwiper       ?? false;

$sitePhone = getSetting('site_phone', '+7 (495) 123-45-67');
$siteHours = getSetting('site_hours', 'Ежедневно 09:00–21:00');
?>
<!DOCTYPE html>
<html lang="ru">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="description" content="<?= e($pageDescription) ?>">
	<title><?= e($pageTitle) ?></title>
	<link rel="preconnect" href="https://fonts.googleapis.com">
	<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
	<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Playfair+Display:ital,wght@0,400;0,500;0,600;1,400&display=swap" rel="stylesheet">
	<?php if ($useSwiper): ?>
	<link rel="stylesheet" href="<?= HOST ?>assets/libs/swiper/swiper.min.css">
	<script defer src="<?= HOST ?>assets/libs/swiper/swiper.js"></script>
	<?php endif; ?>
	<link rel="stylesheet" href="<?= HOST ?>assets/css/main.css">
</head>
<body>

<header class="site-header">
	<div class="container">
		<div class="site-header__inner">
			<a href="<?= HOST ?>" class="site-header__logo">LUMINA<span class="site-header__logo-sub">косметология</span></a>
			<nav class="site-nav" id="site-nav" aria-label="Главное меню">
				<button type="button" class="site-nav__close" data-menu-close aria-label="Закрыть меню">
					<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" aria-hidden="true"><path d="M18 6L6 18M6 6l12 12"/></svg>
				</button>
				<a href="<?= HOST ?>services" class="site-nav__link"<?= $activeNav === 'services' ? ' aria-current="page"' : '' ?>>Услуги</a>
				<a href="<?= HOST ?>specialists" class="site-nav__link"<?= $activeNav === 'specialists' ? ' aria-current="page"' : '' ?>>Врачи</a>
				<a href="<?= HOST ?>#about" class="site-nav__link">О клинике</a>
				<a href="<?= HOST ?>#promo" class="site-nav__link">Акции</a>
				<a href="<?= HOST ?>contacts" class="site-nav__link"<?= $activeNav === 'contacts' ? ' aria-current="page"' : '' ?>>Контакты</a>
				<div class="site-nav__footer">
					<a href="tel:<?= e(telHref($sitePhone)) ?>" class="site-nav__phone"><?= e($sitePhone) ?></a>
					<span class="site-nav__hours"><?= e($siteHours) ?></span>
				</div>
			</nav>
			<div class="site-header__actions">
				<div class="site-header__contact">
					<a href="tel:<?= e(telHref($sitePhone)) ?>" class="site-header__phone"><?= e($sitePhone) ?></a>
					<span class="site-header__hours"><?= e($siteHours) ?></span>
				</div>
				<button class="btn btn--primary btn--sm" data-modal-open="booking-modal">Записаться</button>
				<button type="button" class="site-header__burger" data-menu-toggle aria-controls="site-nav" aria-expanded="false" aria-label="Меню">
					<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" aria-hidden="true"><path d="M3 6h18M3 12h18M3 18h18"/></svg>
				</button>
			</div>
		</div>
	</div>
	<div class="site-nav-overlay" data-menu-close aria-hidden="true"></div>
</header>

<?php
$flashSuccess = getFlash('success');
$flashError   = getFlash('error');
?>
<?php if ($flashSuccess !== null || $flashError !== null): ?>
<div class="container">
	<?php if ($flashSuccess !== null): ?>
		<div class="alert alert--success" role="status">
			<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 6L9 17l-5-5"/></svg>
			<div class="alert__content"><div class="alert__text"><?= e($flashSuccess) ?></div></div>
		</div>
	<?php endif; ?>
	<?php if ($flashError !== null): ?>
		<div class="alert alert--error" role="alert">
			<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M15 9l-6 6M9 9l6 6"/></svg>
			<div class="alert__content"><div class="alert__text"><?= e($flashError) ?></div></div>
		</div>
	<?php endif; ?>
</div>
<?php endif; ?>
