<?php
$pageTitle      = 'Дашборд';
$activeNav      = 'dashboard';
$topbarTitle    = 'Дашборд';
$topbarSubtitle = 'Обзор клиники';
include ROOT . 'templates/partials/admin-header.tpl';
?>

			<div class="card-grid card-grid--4 admin__stats-grid">
				<div class="stat-card">
					<span class="stat-card__label">Услуг в каталоге</span>
					<span class="stat-card__value"><?= (int)$servicesCount ?></span>
					<a href="<?= HOST ?>admin/services" class="stat-card__delta">Открыть →</a>
				</div>
				<div class="stat-card">
					<span class="stat-card__label">Мастеров</span>
					<span class="stat-card__value"><?= (int)$specialistsCount ?></span>
					<a href="<?= HOST ?>admin/specialists" class="stat-card__delta">Открыть →</a>
				</div>
				<div class="stat-card">
					<span class="stat-card__label">Заявок всего</span>
					<span class="stat-card__value"><?= (int)$bookingsCount ?></span>
					<a href="<?= HOST ?>admin/bookings" class="stat-card__delta">Все заявки →</a>
				</div>
				<div class="stat-card">
					<span class="stat-card__label">Новых заявок <span class="badge badge--warning">new</span></span>
					<span class="stat-card__value" style="color: var(--color-accent-gold)"><?= (int)$newBookingsCount ?></span>
					<a href="<?= HOST ?>admin/bookings?status=new" class="stat-card__delta">Открыть →</a>
				</div>
				<div class="stat-card">
					<span class="stat-card__label">Новых обращений <span class="badge badge--warning">new</span></span>
					<span class="stat-card__value" style="color: var(--color-accent-gold)"><?= (int)$newInquiriesCount ?></span>
					<a href="<?= HOST ?>admin/inquiries?status=new" class="stat-card__delta">Открыть →</a>
				</div>
			</div>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
