<?php
/**
 * Public promo page — все активные акции.
 * Ожидает: $promos — массив активных акций.
 */
include ROOT . 'templates/partials/header.tpl';
?>

<main>

	<nav class="breadcrumbs-bar" aria-label="Хлебные крошки">
		<div class="container">
			<ol class="breadcrumbs">
				<li class="breadcrumbs__item"><a class="breadcrumbs__link" href="<?= HOST ?>">Главная</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><span class="breadcrumbs__current" aria-current="page">Акции</span></li>
			</ol>
		</div>
	</nav>

	<section aria-label="Заголовок раздела">
		<div class="container">
			<div class="page-intro">
				<div class="text-overline">Акции</div>
				<h1 class="page-title">Специальные предложения</h1>
				<p class="lead">Регулярно проводим акции и скидки на процедуры. Запишитесь по актуальному предложению и сэкономьте.</p>
			</div>
		</div>
	</section>

	<section class="section" aria-label="Список акций">
		<div class="container">
			<?php if (empty($promos)): ?>
				<div class="alert alert--info" role="status">
					<div class="alert__content">
						<div class="alert__title">Сейчас акций нет</div>
						<div class="alert__text">Загляните позже или подпишитесь на наши соцсети, чтобы не пропустить новые предложения.</div>
					</div>
				</div>
			<?php else: ?>
				<div class="card-grid card-grid--2">
					<?php foreach ($promos as $pr): ?>
						<article class="promo-card">
							<div class="promo-card__body">
								<span class="promo-card__badge"><?= e($pr['badge_text']) ?></span>
								<h2 class="promo-card__title"><?= e($pr['title']) ?></h2>
								<p class="promo-card__text"><?= e($pr['text']) ?></p>
								<div><button class="btn btn--primary" data-modal-open="booking-modal"><?= e($pr['cta_text']) ?> →</button></div>
							</div>
							<?php if (!empty($pr['image'])): ?>
								<div class="promo-card__media">
									<img src="<?= HOST ?>uploads/promos/<?= e($pr['image']) ?>" alt="<?= e($pr['title']) ?>" loading="lazy">
								</div>
							<?php else: ?>
								<div class="promo-card__media placeholder--chocolate" role="img" aria-label="Акционное фото"></div>
							<?php endif; ?>
						</article>
					<?php endforeach; ?>
				</div>
			<?php endif; ?>
		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
