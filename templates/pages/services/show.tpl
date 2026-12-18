<?php
/**
 * Public service detail page.
 * Ожидает:
 *   $service   — запись из services
 *   $services  — все видимые услуги (для select в модалке)
 */
include ROOT . 'templates/partials/header.tpl';

$title       = (string)$service['title'];
$category    = trim((string)($service['category_name'] ?? ''));
$priceFrom   = (int)$service['price_from'];
$duration    = (int)$service['duration_min'];
$description = trim((string)$service['description']);
$image       = $service['image'] ?? null;
?>

<main>

	<nav class="breadcrumbs-bar" aria-label="Хлебные крошки">
		<div class="container">
			<ol class="breadcrumbs">
				<li class="breadcrumbs__item"><a class="breadcrumbs__link" href="<?= HOST ?>">Главная</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><a class="breadcrumbs__link" href="<?= HOST ?>services">Услуги</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><span class="breadcrumbs__current" aria-current="page"><?= e($title) ?></span></li>
			</ol>
		</div>
	</nav>

	<section class="section section--tight service-hero" aria-label="О процедуре">
		<div class="container">
			<div class="about-block">
				<div class="about-block__media<?= $image ? '' : ' placeholder--sand' ?>" role="img" aria-label="Фото процедуры «<?= e($title) ?>»"<?= $image ? ' style="background-image:url(' . HOST . 'uploads/services/' . e($image) . ');background-size:cover;background-position:center;"' : '' ?>></div>
				<div class="about-block__body">
					<?php if ($category !== ''): ?>
						<div class="text-overline"><?= e($category) ?></div>
					<?php endif; ?>
					<h1 class="page-title page-title--plain"><?= e($title) ?></h1>
					<?php if ($description !== ''): ?>
						<p class="text-body-lead"><?= nl2br(e($description)) ?></p>
					<?php endif; ?>

					<div class="service-info-card">
						<div class="service-meta">
							<?php if ($duration > 0): ?>
							<div class="service-meta__item">
								<span class="service-meta__label">Длительность</span>
								<span class="service-meta__value"><?= (int)$duration ?> мин</span>
							</div>
							<?php endif; ?>
							<div class="service-meta__item">
								<span class="service-meta__label">Цена</span>
								<span class="service-meta__value service-meta__value--price">от <?= e(formatPrice($priceFrom)) ?></span>
							</div>
						</div>
						<button class="btn btn--primary btn--full-width btn--lg" data-modal-open="booking-modal" data-service-id="<?= (int)$service['id'] ?>">Записаться</button>
					</div>

					<div class="service-safety-note">
						<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
						<span>Сертифицированные препараты · Безопасность 18+</span>
					</div>
				</div>
			</div>
		</div>
	</section>

	<?php if (!empty($serviceSpecialists)): ?>
	<section class="section our-specialists bg-tertiary" aria-labelledby="service-team-title">
		<div class="container">
			<div class="section__header">
				<h2 class="section__title" id="service-team-title">Мастера, которые делают эту процедуру</h2>
				<a href="<?= HOST ?>specialists" class="btn btn--link">Все врачи →</a>
			</div>

			<div class="card-grid card-grid--3">
				<?php
				$svcTeamPlaceholders = ['placeholder--sand', 'placeholder--wheat', 'placeholder--cream', 'placeholder--bronze'];
				foreach ($serviceSpecialists as $i => $sp):
					$photo       = $sp['photo'] ?? null;
					$placeholder = $svcTeamPlaceholders[$i % count($svcTeamPlaceholders)];
				?>
					<?php $specs = $serviceSpecialistsSpecsMap[(int)$sp['id']] ?? []; ?>
					<article class="specialist-card">
						<a href="<?= HOST ?>specialists/<?= e($sp['slug']) ?>" class="specialist-card__photo<?= $photo ? '' : ' ' . $placeholder ?>"
						     aria-label="Подробнее про <?= e($sp['name']) ?>"
						     <?= $photo ? 'style="background-image:url(' . HOST . 'uploads/specialists/' . e($photo) . ');background-size:cover;background-position:center;"' : '' ?>></a>
						<div class="specialist-card__body">
							<div class="specialist-card__role"><?= e($sp['role']) ?></div>
							<h3 class="specialist-card__name"><a class="service-card__title-link" href="<?= HOST ?>specialists/<?= e($sp['slug']) ?>"><?= e($sp['name']) ?></a></h3>
							<div class="specialist-card__experience">Опыт — <?= (int)$sp['experience_years'] ?> лет</div>
							<?php if (!empty($specs)): ?>
								<div class="specialist-card__tags">
									<?php foreach ($specs as $spec): ?>
										<span class="chip chip--leaf"><?= e($spec['name']) ?></span>
									<?php endforeach; ?>
								</div>
							<?php endif; ?>
							<button class="btn btn--sage btn--sm specialist-card__cta" data-modal-open="booking-modal" data-service-id="<?= (int)$service['id'] ?>">Записаться</button>
						</div>
					</article>
				<?php endforeach; ?>
			</div>
		</div>
	</section>
	<?php endif; ?>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
