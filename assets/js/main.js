import { initModal } from './modules/modal.js';
import { initTabs } from './modules/tabs.js';
import { initAccordion } from './modules/accordion.js';
import { initReviewsSlider } from './modules/reviews-slider.js';
import { initMobileMenu } from './modules/mobile-menu.js';
import { initBookingModal } from './modules/booking-modal.js';
import { initCookieBanner } from './modules/cookie-banner.js';
import { initCustomSelect } from './modules/custom-select.js';

document.addEventListener('DOMContentLoaded', () => {
	initModal();
	initTabs();
	initAccordion();
	initReviewsSlider();
	initMobileMenu();
	initCustomSelect();
	initBookingModal();
	initCookieBanner();
});
