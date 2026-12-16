/**
 * Mobile menu — drawer выезжает справа.
 * Триггер: [data-menu-toggle] (кнопка бургера).
 * Закрытие: [data-menu-close] (крестик, оверлей), Escape, клик по ссылке.
 */

export function initMobileMenu() {
	const triggers = document.querySelectorAll('[data-menu-toggle]');
	if (!triggers.length) return;

	triggers.forEach(trigger => {
		trigger.addEventListener('click', () => {
			const id = trigger.getAttribute('aria-controls');
			const nav = id ? document.getElementById(id) : null;
			if (!nav) return;
			nav.classList.contains('is-open') ? closeMenu(nav) : openMenu(nav, trigger);
		});
	});

	document.addEventListener('click', (e) => {
		if (e.target.closest('[data-menu-close]')) {
			const nav = document.querySelector('.site-nav.is-open');
			if (nav) closeMenu(nav);
			return;
		}

		const link = e.target.closest('.site-nav__link');
		if (link) {
			const nav = link.closest('.site-nav');
			if (nav && nav.classList.contains('is-open')) closeMenu(nav);
		}
	});

	document.addEventListener('keydown', (e) => {
		if (e.key !== 'Escape') return;
		const nav = document.querySelector('.site-nav.is-open');
		if (nav) closeMenu(nav);
	});
}

function openMenu(nav, trigger) {
	nav.classList.add('is-open');
	trigger.setAttribute('aria-expanded', 'true');
	document.body.classList.add('menu-open');

	const overlay = document.querySelector('.site-nav-overlay');
	if (overlay) overlay.classList.add('is-open');

	nav._trigger = trigger;
	const firstFocusable = nav.querySelector('button, a[href]');
	if (firstFocusable) firstFocusable.focus();
}

function closeMenu(nav) {
	nav.classList.remove('is-open');
	document.body.classList.remove('menu-open');

	const overlay = document.querySelector('.site-nav-overlay');
	if (overlay) overlay.classList.remove('is-open');

	const trigger = nav._trigger || document.querySelector('[data-menu-toggle]');
	if (trigger) {
		trigger.setAttribute('aria-expanded', 'false');
		trigger.focus();
	}
}
