<?php
/**
 * Public services catalog.
 * Ожидает:
 *   $services — все видимые услуги (используется и в сетке, и в <select> модалки)
 */
include ROOT . 'templates/partials/header.tpl';
$count = count($services);
?>

<main>

	<nav class="breadcrumbs-bar" aria-label="Хлебные крошки">
		<div class="container">
			<ol class="breadcrumbs">
				<li class="breadcrumbs__item"><a class="breadcrumbs__link" href="<?= HOST ?>">Главная</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><span class="breadcrumbs__current" aria-current="page">Услуги</span></li>
			</ol>
		</div>
	</nav>

	<section aria-label="Заголовок раздела">
		<div class="container">
			<div class="page-intro">
				<div class="text-overline">Каталог</div>
				<h1 class="page-title">Услуги и процедуры</h1>
				<p class="lead">От ежедневного ухода до серьёзных anti-age программ. Запишитесь на бесплатную консультацию, чтобы подобрать оптимальный подход.</p>
			</div>
		</div>
	</section>

	<section class="section services-catalog" aria-label="Каталог услуг">
		<div class="container">
			<?php if ($count === 0): ?>
				<div class="alert" role="status">
					<div class="alert__content">
						<div class="alert__title">Каталог пока пуст</div>
						<div class="alert__text">Скоро здесь появятся процедуры. А пока — оставьте заявку, и мы свяжемся с вами.</div>
					</div>
				</div>
			<?php else: ?>
				<div class="card-grid card-grid--4">
					<?php foreach ($services as $svc): ?>
						<?php
						$slug      = (string)$svc['slug'];
						$title     = (string)$svc['title'];
						$priceFrom = (int)$svc['price_from'];
						$descLine  = mb_substr(trim((string)$svc['description']), 0, 110);
						if (mb_strlen((string)$svc['description']) > 110) {
							$descLine .= '…';
						}
						$image = $svc['image'] ?? null;
						?>
						<article class="service-card">
							<a href="<?= HOST ?>services/<?= e($slug) ?>" class="service-card__media<?= $image ? '' : ' placeholder--sand' ?>" aria-label="Подробнее про <?= e($title) ?>"<?= $image ? ' style="background-image:url(' . HOST . 'uploads/services/' . e($image) . ');background-size:cover;background-position:center;"' : '' ?>></a>
							<div class="service-card__body">
								<h3 class="service-card__title">
									<a href="<?= HOST ?>services/<?= e($slug) ?>" class="service-card__title-link"><?= e($title) ?></a>
								</h3>
								<p class="service-card__description"><?= e($descLine) ?></p>
								<div class="service-card__footer">
									<div class="service-card__price">
										<span class="service-card__price-prefix">от</span>
										<span class="service-card__price-value"><?= e(formatPrice($priceFrom)) ?></span>
									</div>
									<a href="<?= HOST ?>services/<?= e($slug) ?>" class="service-card__cta" aria-label="Подробнее про <?= e($title) ?>">→</a>
								</div>
							</div>
						</article>
					<?php endforeach; ?>
				</div>
			<?php endif; ?>
		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
