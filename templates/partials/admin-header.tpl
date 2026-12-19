<?php
/**
 * Admin header partial.
 * Ожидает:
 *   $pageTitle  — заголовок вкладки
 *   $activeNav  — ключ активного пункта меню: 'dashboard' | 'services' | 'bookings'
 *   $topbarTitle (optional) — заголовок в топбаре (если не задан — $pageTitle)
 *   $topbarSubtitle (optional) — подзаголовок в топбаре
 */
$activeNav      = $activeNav      ?? 'dashboard';
$topbarTitle    = $topbarTitle    ?? ($pageTitle ?? 'Админ-панель');
$topbarSubtitle = $topbarSubtitle ?? '';
?>
<!DOCTYPE html>
<html lang="ru">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="description" content="Админ-панель LUMINA">
	<title><?= e($pageTitle ?? 'Админ-панель') ?> — LUMINA Admin</title>
	<link rel="preconnect" href="https://fonts.googleapis.com">
	<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
	<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Playfair+Display:ital,wght@0,400;0,500;0,600;1,400&display=swap" rel="stylesheet">
	<link rel="stylesheet" href="<?= HOST ?>assets/css/main.css">
</head>
<body class="admin">

<div class="admin__layout">

	<aside class="admin-sidebar">
		<a href="<?= HOST ?>admin" class="admin-sidebar__logo">LUMINA<span class="admin-sidebar__logo-sub">админ-панель</span></a>

		<nav class="admin-nav" aria-label="Боковое меню">
			<a href="<?= HOST ?>admin" class="admin-nav__link"<?= $activeNav === 'dashboard' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="7" height="9"/><rect x="14" y="3" width="7" height="5"/><rect x="14" y="12" width="7" height="9"/><rect x="3" y="16" width="7" height="5"/></svg>
				Дашборд
			</a>
			<a href="<?= HOST ?>admin/bookings" class="admin-nav__link"<?= $activeNav === 'bookings' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg>
				Записи
			</a>
			<a href="<?= HOST ?>admin/inquiries" class="admin-nav__link"<?= $activeNav === 'inquiries' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 4h16v12H5.17L4 17.17V4z"/><path d="M8 9h8M8 12h6"/></svg>
				Обращения
			</a>
			<a href="<?= HOST ?>admin/reviews" class="admin-nav__link"<?= $activeNav === 'reviews' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polygon points="12 2 15 8.5 22 9.3 17 14.1 18.2 21 12 17.8 5.8 21 7 14.1 2 9.3 9 8.5 12 2"/></svg>
				Отзывы
			</a>
			<a href="<?= HOST ?>admin/promos" class="admin-nav__link"<?= $activeNav === 'promos' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.59 13.41L13.42 20.58a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><line x1="7" y1="7" x2="7.01" y2="7"/></svg>
				Акции
			</a>
			<a href="<?= HOST ?>admin/settings" class="admin-nav__link"<?= $activeNav === 'settings' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09a1.65 1.65 0 0 0-1-1.51 1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.6 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
				Настройки
			</a>
			<a href="<?= HOST ?>admin/services" class="admin-nav__link"<?= $activeNav === 'services' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
				Услуги
			</a>
			<a href="<?= HOST ?>admin/categories" class="admin-nav__link"<?= $activeNav === 'categories' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 7h-9M20 12H4M20 17h-9"/><circle cx="6" cy="7" r="2"/><circle cx="18" cy="17" r="2"/></svg>
				Категории
			</a>
			<a href="<?= HOST ?>admin/specialists" class="admin-nav__link"<?= $activeNav === 'specialists' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a4 4 0 0 1 4-4h8a4 4 0 0 1 4 4v2"/></svg>
				Мастера
			</a>
			<a href="<?= HOST ?>admin/specializations" class="admin-nav__link"<?= $activeNav === 'specializations' ? ' aria-current="page"' : '' ?>>
				<svg class="admin-nav__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><circle cx="7" cy="7" r="1"/></svg>
				Специализации
			</a>
		</nav>

		<div class="admin-sidebar__footer">
			<span class="avatar avatar--md" aria-hidden="true">А</span>
			<div class="admin-sidebar__user">
				<span class="admin-sidebar__user-name">Администратор</span>
				<span class="admin-sidebar__user-role">LUMINA</span>
			</div>
		</div>
	</aside>

	<section class="admin__content">
		<header class="admin__topbar">
			<div>
				<h1 class="admin__topbar-title"><?= e($topbarTitle) ?></h1>
				<?php if ($topbarSubtitle !== ''): ?>
					<p class="admin__page-subtitle"><?= e($topbarSubtitle) ?></p>
				<?php endif; ?>
			</div>
			<form action="<?= HOST ?>admin/logout" method="post" class="row">
				<button type="submit" class="btn btn--ghost btn--sm">Выйти</button>
			</form>
		</header>

		<main class="admin__page">
			<?php
			$flashSuccess = getFlash('success');
			$flashError   = getFlash('error');
			?>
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
