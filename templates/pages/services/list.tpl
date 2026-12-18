<?php
/**
 * Public services catalog with category filter and pagination.
 * Ожидает:
 *   $services            — услуги текущей страницы (отфильтрованы и спагинированы)
 *   $allCategories       — все категории для табов
 *   $activeCategorySlug  — slug активной категории (или '' для «Все»)
 *   $currentPage         — номер текущей страницы
 *   $totalPages          — общее кол-во страниц
 *   $servicesTotal       — общее кол-во услуг (в текущей выборке категории)
 */
include ROOT . 'templates/partials/header.tpl';

$count = count($services);

/**
 * Собирает URL с нужными GET-параметрами без лишних.
 */
$buildUrl = static function (string $categorySlug, int $page): string {
    $qs = [];
    if ($categorySlug !== '') {
        $qs['category'] = $categorySlug;
    }
    if ($page > 1) {
        $qs['page'] = $page;
    }
    return HOST . 'services' . ($qs ? '?' . http_build_query($qs) : '');
};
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

	<?php if (!empty($allCategories)): ?>
	<section class="band-tinted" aria-label="Фильтры">
		<div class="container">
			<div class="catalog-filters">
				<span class="catalog-filters__label">Категория:</span>
				<div class="tabs tabs--pills catalog-filters__group">
					<div class="tabs__list" role="tablist" aria-label="Категории услуг">
						<?php $isAll = $activeCategorySlug === ''; ?>
						<a href="<?= $buildUrl('', 1) ?>"
						   role="tab"
						   aria-selected="<?= $isAll ? 'true' : 'false' ?>"
						   tabindex="<?= $isAll ? '0' : '-1' ?>"
						   class="tabs__tab">Все</a>
						<?php foreach ($allCategories as $cat): ?>
							<?php $isActive = $activeCategorySlug === (string)$cat['slug']; ?>
							<a href="<?= $buildUrl((string)$cat['slug'], 1) ?>"
							   role="tab"
							   aria-selected="<?= $isActive ? 'true' : 'false' ?>"
							   tabindex="<?= $isActive ? '0' : '-1' ?>"
							   class="tabs__tab"><?= e($cat['name']) ?></a>
						<?php endforeach; ?>
					</div>
				</div>
				<span class="catalog-filters__results">Показано <?= $count ?> из <?= (int)$servicesTotal ?></span>
			</div>
		</div>
	</section>
	<?php endif; ?>

	<section class="section services-catalog" aria-label="Каталог услуг">
		<div class="container">
			<?php if ($count === 0): ?>
				<div class="alert alert--info" role="status">
					<div class="alert__content">
						<div class="alert__title">В этой категории пока нет услуг</div>
						<div class="alert__text">Выберите другую категорию выше или вернитесь ко «Всем».</div>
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

				<?php if ($totalPages > 1): ?>
					<nav class="pagination-wrap" aria-label="Пагинация">
						<ol class="pagination">
							<?php if ($currentPage > 1): ?>
								<li class="pagination__item"><a href="<?= $buildUrl($activeCategorySlug, $currentPage - 1) ?>" class="pagination__arrow" aria-label="Предыдущая">←</a></li>
							<?php else: ?>
								<li class="pagination__item"><span class="pagination__arrow" aria-disabled="true">←</span></li>
							<?php endif; ?>

							<?php for ($p = 1; $p <= $totalPages; $p++): ?>
								<?php if ($p === $currentPage): ?>
									<li class="pagination__item"><span class="pagination__current" aria-current="page"><?= $p ?></span></li>
								<?php else: ?>
									<li class="pagination__item"><a href="<?= $buildUrl($activeCategorySlug, $p) ?>" class="pagination__link"><?= $p ?></a></li>
								<?php endif; ?>
							<?php endfor; ?>

							<?php if ($currentPage < $totalPages): ?>
								<li class="pagination__item"><a href="<?= $buildUrl($activeCategorySlug, $currentPage + 1) ?>" class="pagination__arrow" aria-label="Следующая">→</a></li>
							<?php else: ?>
								<li class="pagination__item"><span class="pagination__arrow" aria-disabled="true">→</span></li>
							<?php endif; ?>
						</ol>
					</nav>
				<?php endif; ?>
			<?php endif; ?>
		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
