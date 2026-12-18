<?php
/**
 * Public home page.
 * Ожидает:
 *   $popularServices — до 4 популярных услуг
 *   $services        — все видимые услуги (для select в модалке)
 */
$useSwiper = true;
include ROOT . 'templates/partials/header.tpl';
?>

<main>

	<section class="hero-wrapper" aria-label="Главный экран">
		<div class="container">
			<div class="hero">
				<div class="hero__grid">
					<div class="hero__content">
						<h1 class="hero__title">Эстетика<br>вашей лучшей версии</h1>
						<p class="hero__subtitle">Современная косметология для естественной красоты и уверенности в себе на каждый день.</p>
						<div class="hero__actions">
							<button class="btn btn--primary btn--lg" data-modal-open="booking-modal">Записаться на&nbsp;консультацию</button>
						</div>
					</div>
					<div class="hero__media placeholder--hero" role="img" aria-label="Фото модели"></div>
				</div>
			</div>
		</div>
	</section>

	<section class="section our-benefits" aria-label="Наши преимущества">
		<div class="container">
			<div class="card-grid card-grid--4">
				<div class="advantage-card">
					<span class="advantage-card__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg></span>
					<div class="advantage-card__title">Высококлассные специалисты</div>
					<div class="advantage-card__text">Опытные врачи с медицинским образованием</div>
				</div>
				<div class="advantage-card">
					<span class="advantage-card__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg></span>
					<div class="advantage-card__title">Безопасность и качество</div>
					<div class="advantage-card__text">Лицензии, сертифицированные препараты и оборудование</div>
				</div>
				<div class="advantage-card">
					<span class="advantage-card__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="7" r="4"/><path d="M4 21v-2a4 4 0 0 1 4-4h8a4 4 0 0 1 4 4v2"/></svg></span>
					<div class="advantage-card__title">Индивидуальный подход</div>
					<div class="advantage-card__text">Персональные программы под ваши цели</div>
				</div>
				<div class="advantage-card">
					<span class="advantage-card__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg></span>
					<div class="advantage-card__title">Комфорт и приватность</div>
					<div class="advantage-card__text">Премиальный сервис и забота о вас</div>
				</div>
			</div>
		</div>
	</section>

	<?php if (!empty($popularServices)): ?>
	<section class="section popular-services" aria-labelledby="popular-title">
		<div class="container">
			<div class="section__header">
				<h2 class="section__title" id="popular-title">Популярные процедуры</h2>
				<a href="<?= HOST ?>services" class="btn btn--link">Все услуги →</a>
			</div>

			<div class="card-grid card-grid--4">
				<?php foreach ($popularServices as $svc): ?>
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
		</div>
	</section>
	<?php endif; ?>

	<?php if (!empty($popularSpecialists)): ?>
	<section class="section our-specialists" aria-labelledby="team-title">
		<div class="container">
			<div class="section__header">
				<h2 class="section__title" id="team-title">Наша команда</h2>
				<a href="<?= HOST ?>specialists" class="btn btn--link">Все врачи →</a>
			</div>

			<div class="card-grid card-grid--4">
				<?php
				$teamPlaceholders = ['placeholder--sand', 'placeholder--wheat', 'placeholder--cream', 'placeholder--bronze'];
				foreach ($popularSpecialists as $i => $sp):
					$photo       = $sp['photo'] ?? null;
					$placeholder = $teamPlaceholders[$i % count($teamPlaceholders)];
				?>
					<?php $specs = $popularSpecialistsSpecsMap[(int)$sp['id']] ?? []; ?>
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
							<button class="btn btn--sage btn--sm specialist-card__cta" data-modal-open="booking-modal">Записаться</button>
						</div>
					</article>
				<?php endforeach; ?>
			</div>
		</div>
	</section>
	<?php endif; ?>

	<section class="section about-clinic bg-secondary" id="about" aria-labelledby="about-title">
		<div class="container">
			<div class="about-block">
				<div class="about-block__media placeholder--sand" role="img" aria-label="Интерьер клиники LUMINA"></div>
				<div class="about-block__body">
					<div class="text-overline">О клинике</div>
					<h2 class="about-block__title" id="about-title">LUMINA — пространство эстетики</h2>
					<p>LUMINA — это пространство эстетики и профессионализма. Мы сочетаем передовые технологии, медицинский подход и заботу о вашей красоте на каждом этапе.</p>
					<ul class="about-block__bullets">
						<li class="about-block__bullet">Современное оборудование от ведущих мировых брендов</li>
						<li class="about-block__bullet">Авторские методики врачей-экспертов</li>
						<li class="about-block__bullet">Высокие стандарты сервиса и приватности</li>
					</ul>
					<div class="stats">
						<div class="stats__item"><span class="stats__value">7+</span><span class="stats__label">лет работы клиники</span></div>
						<div class="stats__item"><span class="stats__value">15 000+</span><span class="stats__label">довольных клиентов</span></div>
						<div class="stats__item"><span class="stats__value">20+</span><span class="stats__label">опытных врачей</span></div>
					</div>
				</div>
			</div>
		</div>
	</section>

	<section class="section how-we-work bg-tertiary" aria-labelledby="process-title">
		<div class="container">
			<div class="section__intro">
				<h2 class="section__title" id="process-title">Комплексный подход к вашей красоте</h2>
			</div>

			<div class="process-steps">
				<div class="process-step">
					<span class="process-step__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg></span>
					<div class="process-step__title">Консультация</div>
					<div class="process-step__text">Анализируем ваши потребности</div>
				</div>
				<div class="process-step">
					<span class="process-step__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6"/></svg></span>
					<div class="process-step__title">Планирование</div>
					<div class="process-step__text">Составляем персональную программу</div>
				</div>
				<div class="process-step">
					<span class="process-step__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg></span>
					<div class="process-step__title">Процедуры</div>
					<div class="process-step__text">Проводим процедуры с заботой</div>
				</div>
				<div class="process-step">
					<span class="process-step__icon"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg></span>
					<div class="process-step__title">Результат</div>
					<div class="process-step__text">Поддерживаем вашу красоту</div>
				</div>
			</div>
		</div>
	</section>

	<section class="section promo-offer" id="promo" aria-labelledby="promo-title">
		<div class="container">
			<div class="promo-card">
				<div class="promo-card__body">
					<span class="promo-card__badge">Акция</span>
					<h2 class="promo-card__title" id="promo-title">Дарим 10% на первую процедуру</h2>
					<p class="promo-card__text">Забота о вашей красоте начинается здесь. Запишитесь и получите персональное предложение.</p>
					<div><button class="btn btn--primary" data-modal-open="booking-modal">Записаться со скидкой →</button></div>
				</div>
				<div class="promo-card__media placeholder--chocolate" role="img" aria-label="Акционное фото"></div>
			</div>
		</div>
	</section>

	<section class="section reviews" aria-labelledby="testim-title">
		<div class="container">
			<div class="section__intro">
				<div class="text-overline">Отзывы</div>
				<h2 class="section__title" id="testim-title">Что говорят клиенты</h2>
			</div>

			<div class="reviews-slider">
				<div class="swiper reviews-slider__swiper" data-reviews-slider>
					<div class="swiper-wrapper">
						<article class="swiper-slide testimonial-card">
							<p class="testimonial-card__text">«Прекрасный сервис и команда. Елена подобрала процедуру, которая подошла именно мне.»</p>
							<div class="testimonial-card__footer">
								<span class="avatar avatar--md" aria-hidden="true">АП</span>
								<div class="testimonial-card__info"><span class="testimonial-card__name">Анна П.</span><span class="testimonial-card__service">Биоревитализация</span></div>
							</div>
						</article>
						<article class="swiper-slide testimonial-card">
							<p class="testimonial-card__text">«Хожу в LUMINA уже два года — каждый визит как маленький отпуск от города.»</p>
							<div class="testimonial-card__footer">
								<span class="avatar avatar--md" aria-hidden="true">МК</span>
								<div class="testimonial-card__info"><span class="testimonial-card__name">Мария К.</span><span class="testimonial-card__service">Уход за лицом</span></div>
							</div>
						</article>
						<article class="swiper-slide testimonial-card">
							<p class="testimonial-card__text">«Естественный результат без „пластмассового“ эффекта — именно то, чего хотела.»</p>
							<div class="testimonial-card__footer">
								<span class="avatar avatar--md" aria-hidden="true">ЕВ</span>
								<div class="testimonial-card__info"><span class="testimonial-card__name">Екатерина В.</span><span class="testimonial-card__service">Инъекции</span></div>
							</div>
						</article>
						<article class="swiper-slide testimonial-card">
							<p class="testimonial-card__text">«Очень внимательные специалисты, после процедуры всегда дают подробные рекомендации по уходу.»</p>
							<div class="testimonial-card__footer">
								<span class="avatar avatar--md" aria-hidden="true">ОС</span>
								<div class="testimonial-card__info"><span class="testimonial-card__name">Ольга С.</span><span class="testimonial-card__service">Чистка лица</span></div>
							</div>
						</article>
						<article class="swiper-slide testimonial-card">
							<p class="testimonial-card__text">«Прошла курс мезотерапии — кожа заметно подтянулась, цвет стал ровнее. Очень довольна результатом.»</p>
							<div class="testimonial-card__footer">
								<span class="avatar avatar--md" aria-hidden="true">ИЛ</span>
								<div class="testimonial-card__info"><span class="testimonial-card__name">Ирина Л.</span><span class="testimonial-card__service">Мезотерапия</span></div>
							</div>
						</article>
						<article class="swiper-slide testimonial-card">
							<p class="testimonial-card__text">«Клиника с атмосферой настоящего спа. Приятно, спокойно и профессионально — рекомендую подругам.»</p>
							<div class="testimonial-card__footer">
								<span class="avatar avatar--md" aria-hidden="true">ТК</span>
								<div class="testimonial-card__info"><span class="testimonial-card__name">Татьяна К.</span><span class="testimonial-card__service">RF-лифтинг</span></div>
							</div>
						</article>
					</div>
					<div class="reviews-slider__pagination swiper-pagination" aria-hidden="true"></div>
				</div>

				<div class="reviews-slider__controls">
					<button type="button" class="reviews-slider__btn reviews-slider__btn--prev" aria-label="Предыдущий отзыв">
						<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M19 12H5M12 19l-7-7 7-7"/></svg>
					</button>
					<button type="button" class="reviews-slider__btn reviews-slider__btn--next" aria-label="Следующий отзыв">
						<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
					</button>
				</div>
			</div>
		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
