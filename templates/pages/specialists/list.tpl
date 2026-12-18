<?php
/**
 * Public specialists catalog with specialization filter.
 * Ожидает:
 *   $specialists                — отфильтрованный массив мастеров
 *   $services                   — все видимые услуги (для select в модалке)
 *   $allSpecializations         — все специализации для табов
 *   $activeSpecializationSlug   — slug активной специализации (или '')
 *   $specialistsSpecsMap        — [specialistId => array_of_specs]
 */
include ROOT . 'templates/partials/header.tpl';

$count = count($specialists);
$placeholders = ['placeholder--sand', 'placeholder--wheat', 'placeholder--cream', 'placeholder--bronze'];

$buildUrl = static function (string $slug): string {
    return HOST . 'specialists' . ($slug !== '' ? '?' . http_build_query(['specialization' => $slug]) : '');
};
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

	<?php if (!empty($allSpecializations)): ?>
	<section class="band-tinted" aria-label="Фильтры">
		<div class="container">
			<div class="catalog-filters">
				<span class="catalog-filters__label">Специализация:</span>
				<div class="tabs tabs--pills catalog-filters__group">
					<div class="tabs__list" role="tablist" aria-label="Специализации">
						<?php $isAll = $activeSpecializationSlug === ''; ?>
						<a href="<?= $buildUrl('') ?>"
						   role="tab"
						   aria-selected="<?= $isAll ? 'true' : 'false' ?>"
						   tabindex="<?= $isAll ? '0' : '-1' ?>"
						   class="tabs__tab">Все</a>
						<?php foreach ($allSpecializations as $sp): ?>
							<?php $isActive = $activeSpecializationSlug === (string)$sp['slug']; ?>
							<a href="<?= $buildUrl((string)$sp['slug']) ?>"
							   role="tab"
							   aria-selected="<?= $isActive ? 'true' : 'false' ?>"
							   tabindex="<?= $isActive ? '0' : '-1' ?>"
							   class="tabs__tab"><?= e($sp['name']) ?></a>
						<?php endforeach; ?>
					</div>
				</div>
				<span class="catalog-filters__results">Показано <?= $count ?></span>
			</div>
		</div>
	</section>
	<?php endif; ?>

	<section class="section our-specialists" aria-label="Каталог мастеров">
		<div class="container">
			<?php if ($count === 0): ?>
				<div class="alert alert--info" role="status">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg>
					<div class="alert__content">
						<div class="alert__title">В этой специализации пока нет мастеров</div>
						<div class="alert__text">Выберите другую специализацию выше или вернитесь ко «Всем».</div>
					</div>
				</div>
			<?php else: ?>
				<div class="card-grid card-grid--3">
					<?php foreach ($specialists as $i => $sp): ?>
						<?php
						$photo = $sp['photo'] ?? null;
						$placeholder = $placeholders[$i % count($placeholders)];
						$specs = $specialistsSpecsMap[(int)$sp['id']] ?? [];
						?>
						<article class="specialist-card">
							<a href="<?= HOST ?>specialists/<?= e($sp['slug']) ?>" class="specialist-card__photo<?= $photo ? '' : ' ' . $placeholder ?>"
							     aria-label="Подробнее про <?= e($sp['name']) ?>"
							     <?= $photo ? 'style="background-image:url(' . HOST . 'uploads/specialists/' . e($photo) . ');background-size:cover;background-position:center;"' : '' ?>></a>
							<div class="specialist-card__body">
								<div class="specialist-card__role"><?= e($sp['role']) ?></div>
								<h2 class="specialist-card__name"><a class="service-card__title-link" href="<?= HOST ?>specialists/<?= e($sp['slug']) ?>"><?= e($sp['name']) ?></a></h2>
								<div class="specialist-card__experience">Опыт — <?= (int)$sp['experience_years'] ?> лет</div>
								<?php if (!empty($specs)): ?>
									<div class="specialist-card__tags">
										<?php foreach ($specs as $spec): ?>
											<span class="chip chip--leaf"><?= e($spec['name']) ?></span>
										<?php endforeach; ?>
									</div>
								<?php endif; ?>
								<?php if (!empty($sp['bio'])): ?>
									<p class="specialist-card__bio"><?= e(mb_substr((string)$sp['bio'], 0, 160)) ?></p>
								<?php endif; ?>
								<button class="btn btn--sage btn--sm specialist-card__cta" data-modal-open="booking-modal">Записаться</button>
							</div>
						</article>
					<?php endforeach; ?>
				</div>
			<?php endif; ?>
		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
