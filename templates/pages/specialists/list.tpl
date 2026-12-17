<?php
/**
 * Public specialists catalog.
 * Ожидает:
 *   $specialists — массив видимых мастеров
 *   $services    — все видимые услуги (для select в модалке)
 */
include ROOT . 'templates/partials/header.tpl';

$count = count($specialists);
// Циклический список плейсхолдеров — чтобы без фото карточки выглядели вариативно
$placeholders = ['placeholder--sand', 'placeholder--wheat', 'placeholder--cream', 'placeholder--bronze'];
?>

<main>

	<nav class="breadcrumbs-bar" aria-label="Хлебные крошки">
		<div class="container">
			<ol class="breadcrumbs">
				<li class="breadcrumbs__item"><a class="breadcrumbs__link" href="<?= HOST ?>">Главная</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><span class="breadcrumbs__current" aria-current="page">Врачи</span></li>
			</ol>
		</div>
	</nav>

	<section aria-label="Заголовок раздела">
		<div class="container">
			<div class="page-intro">
				<div class="text-overline">Команда</div>
				<h1 class="page-title">Врачи и мастера LUMINA</h1>
				<p class="lead">Профессионалы с медицинским образованием и большим опытом работы. Каждый специалист регулярно проходит обучение у лидеров индустрии.</p>
			</div>
		</div>
	</section>

	<section class="section our-specialists" aria-label="Каталог мастеров">
		<div class="container">
			<?php if ($count === 0): ?>
				<div class="alert alert--info" role="status">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg>
					<div class="alert__content">
						<div class="alert__title">Скоро здесь появится наша команда</div>
						<div class="alert__text">Подбираем профессионалов. Вы можете оставить заявку — мы свяжемся и подберём специалиста лично.</div>
					</div>
				</div>
			<?php else: ?>
				<div class="card-grid card-grid--3">
					<?php foreach ($specialists as $i => $sp): ?>
						<?php
						$photo = $sp['photo'] ?? null;
						$placeholder = $placeholders[$i % count($placeholders)];
						?>
						<article class="specialist-card">
							<a href="<?= HOST ?>specialists/<?= e($sp['slug']) ?>" class="specialist-card__photo<?= $photo ? '' : ' ' . $placeholder ?>"
							     aria-label="Подробнее про <?= e($sp['name']) ?>"
							     <?= $photo ? 'style="background-image:url(' . HOST . 'uploads/specialists/' . e($photo) . ');background-size:cover;background-position:center;"' : '' ?>></a>
							<div class="specialist-card__body">
								<div class="specialist-card__role"><?= e($sp['role']) ?></div>
								<h2 class="specialist-card__name"><a class="service-card__title-link" href="<?= HOST ?>specialists/<?= e($sp['slug']) ?>"><?= e($sp['name']) ?></a></h2>
								<div class="specialist-card__experience">Опыт — <?= (int)$sp['experience_years'] ?> лет</div>
								<?php if (!empty($sp['bio'])): ?>
									<p class="specialist-card__bio"><?= e(mb_substr((string)$sp['bio'], 0, 160)) ?></p>
								<?php endif; ?>
								<button class="btn btn--secondary btn--sm specialist-card__cta" data-modal-open="booking-modal">Записаться</button>
							</div>
						</article>
					<?php endforeach; ?>
				</div>
			<?php endif; ?>
		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
