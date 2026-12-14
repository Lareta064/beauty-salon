import { initModal } from './modules/modal.js';
import { initTabs } from './modules/tabs.js';
import { initAccordion } from './modules/accordion.js';
import { initReviewsSlider } from './modules/reviews-slider.js';

document.addEventListener('DOMContentLoaded', () => {
	initModal();
	initTabs();
	initAccordion();
	initReviewsSlider();
});
