import { initModal } from './modules/modal.js';
import { initTabs } from './modules/tabs.js';
import { initAccordion } from './modules/accordion.js';
import { initReviewsSlider } from './modules/reviews-slider.js';
import { initMobileMenu } from './modules/mobile-menu.js';

document.addEventListener('DOMContentLoaded', () => {
	initModal();
	initTabs();
	initAccordion();
	initReviewsSlider();
	initMobileMenu();
});
