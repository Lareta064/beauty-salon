/**
 * Reviews slider — Swiper-based testimonials carousel.
 * Target: [data-reviews-slider] inside .reviews-slider.
 * Requires window.Swiper (loaded as a non-module <script> in the page).
 */

export function initReviewsSlider() {
	const sliders = document.querySelectorAll('[data-reviews-slider]');
	if (!sliders.length) return;

	if (typeof window.Swiper === 'undefined') {
		console.error('Reviews slider: window.Swiper is not loaded');
		return;
	}

	sliders.forEach(el => {
		const wrap = el.closest('.reviews-slider');
		const prev = wrap ? wrap.querySelector('.reviews-slider__btn--prev') : null;
		const next = wrap ? wrap.querySelector('.reviews-slider__btn--next') : null;
		const pagination = el.querySelector('.reviews-slider__pagination');

		new window.Swiper(el, {
			slidesPerView: 1,
			spaceBetween: 20,
			loop: true,
			grabCursor: true,
			speed: 400,
			autoHeight: false,
			a11y: {
				prevSlideMessage: 'Предыдущий отзыв',
				nextSlideMessage: 'Следующий отзыв',
			},
			navigation: {
				prevEl: prev,
				nextEl: next,
			},
			pagination: pagination ? {
				el: pagination,
				clickable: true,
			} : false,
			breakpoints: {
				640: { slidesPerView: 2, spaceBetween: 24 },
				1024: { slidesPerView: 3, spaceBetween: 24 },
			},
		});
	});
}
