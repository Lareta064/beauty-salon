<?php
/**
 * Public specialist detail page.
 * Ожидает:
 *   $specialist         — запись из specialists
 *   $specialistServices — услуги, которые проводит мастер (видимые)
 *   $services           — все видимые услуги (для select в модалке)
 */
include ROOT . 'templates/partials/header.tpl';

$name   = (string)$specialist['name'];
$role   = trim((string)$specialist['role']);
$exp    = (int)$specialist['experience_years'];
$bio    = trim((string)($specialist['bio'] ?? ''));
$photo  = $specialist['photo'] ?? null;
?>

<main>

	<nav class="breadcrumbs-bar" aria-label="Хлебные крошки">
		<div class="container">
			<ol class="breadcrumbs">
				<li class="breadcrumbs__item"><a class="breadcrumbs__link" href="<?= HOST ?>">Главная</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><a class="breadcrumbs__link" href="<?= HOST ?>specialists">Врачи</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><span class="breadcrumbs__current" aria-current="page"><?= e($name) ?></span></li>
			</ol>
		</div>
	</nav>

	<section class="section section--tight service-hero" aria-label="О мастере">
		<div class="container">
			<div class="about-block">
				<div class="about-block__media<?= $photo ? '' : ' placeholder--sand' ?>" role="img" aria-label="Фото <?= e($name) ?>"<?= $photo ? ' style="background-image:url(' . HOST . 'uploads/specialists/' . e($photo) . ');background-size:cover;background-position:center;"' : '' ?>></div>
				<div class="about-block__body">
					<?php if ($role !== ''): ?>
						<div class="text-overline"><?= e($role) ?></div>
					<?php endif; ?>
					<h1 class="page-title page-title--plain"><?= e($name) ?></h1>

					<?php if (!empty($specialistSpecializations)): ?>
						<div class="specialist-card__tags">
							<?php foreach ($specialistSpecializations as $spec): ?>
								<span class="chip chip--leaf"><?= e($spec['name']) ?></span>
							<?php endforeach; ?>
						</div>
					<?php endif; ?>

					<div class="service-info-card">
						<div class="service-meta">
							<?php if ($exp > 0): ?>
							<div class="service-meta__item">
								<span class="service-meta__label">Опыт</span>
								<span class="service-meta__value"><?= $exp ?> лет</span>
							</div>
							<?php endif; ?>
							<?php if (!empty($specialistServices)): ?>
							<div class="service-meta__item">
								<span class="service-meta__label">Процедур</span>
								<span class="service-meta__value"><?= count($specialistServices) ?></span>
							</div>
							<?php endif; ?>
						</div>
						<button class="btn btn--primary btn--full-width btn--lg" data-modal-open="booking-modal">Записаться</button>
					</div>

					<div class="service-safety-note">
						<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
						<span>Сертифицированные препараты · Безопасность 18+</span>
					</div>
				</div>
			</div>
		</div>
	</section>

	<?php if ($bio !== ''): ?>
	<section class="section section--tight" aria-labelledby="specialist-bio-title">
		<div class="container">
			<h2 class="section__title" id="specialist-bio-title">Об этом мастере</h2>
			<p class="text-body-lead"><?= nl2br(e($bio)) ?></p>
		</div>
	</section>
	<?php endif; ?>

	<?php if (!empty($specialistServices)): ?>
	<section class="section bg-tertiary" aria-labelledby="specialist-services-title">
		<div class="container">
			<div class="section__header">
				<h2 class="section__title" id="specialist-services-title">Услуги, которые проводит мастер</h2>
				<a href="<?= HOST ?>services" class="btn btn--link">Все услуги →</a>
			</div>

			<div class="card-grid card-grid--3">
				<?php foreach ($specialistServices as $svc):
					$svcSlug  = (string)$svc['slug'];
					$svcTitle = (string)$svc['title'];
					$svcPrice = (int)$svc['price_from'];
					$descLine = mb_substr(trim((string)$svc['description']), 0, 110);
					if (mb_strlen((string)$svc['description']) > 110) {
						$descLine .= '…';
					}
					$svcImg = $svc['image'] ?? null;
				?>
					<article class="service-card">
						<a href="<?= HOST ?>services/<?= e($svcSlug) ?>" class="service-card__media<?= $svcImg ? '' : ' placeholder--sand' ?>" aria-label="Подробнее про <?= e($svcTitle) ?>"<?= $svcImg ? ' style="background-image:url(' . HOST . 'uploads/services/' . e($svcImg) . ');background-size:cover;background-position:center;"' : '' ?>></a>
						<div class="service-card__body">
							<h3 class="service-card__title">
								<a href="<?= HOST ?>services/<?= e($svcSlug) ?>" class="service-card__title-link"><?= e($svcTitle) ?></a>
							</h3>
							<p class="service-card__description"><?= e($descLine) ?></p>
							<div class="service-card__footer">
								<div class="service-card__price">
									<span class="service-card__price-prefix">от</span>
									<span class="service-card__price-value"><?= e(formatPrice($svcPrice)) ?></span>
								</div>
								<a href="<?= HOST ?>services/<?= e($svcSlug) ?>" class="service-card__cta" aria-label="Подробнее про <?= e($svcTitle) ?>">→</a>
							</div>
						</div>
					</article>
				<?php endforeach; ?>
			</div>
		</div>
	</section>
	<?php endif; ?>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
