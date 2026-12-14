/**
 * Accordion / Disclosure — toggles [aria-expanded] trigger and its panel
 * referenced via aria-controls.
 */

export function initAccordion() {
	const triggers = document.querySelectorAll('[data-accordion-trigger]');
	if (!triggers.length) return;

	triggers.forEach(trigger => {
		trigger.addEventListener('click', () => toggle(trigger));
	});
}

function toggle(trigger) {
	const panelId = trigger.getAttribute('aria-controls');
	const panel = panelId ? document.getElementById(panelId) : null;
	if (!panel) return;

	const expanded = trigger.getAttribute('aria-expanded') === 'true';
	trigger.setAttribute('aria-expanded', String(!expanded));
	if (expanded) {
		panel.setAttribute('hidden', '');
	} else {
		panel.removeAttribute('hidden');
	}
}
