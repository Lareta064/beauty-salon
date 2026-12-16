/**
 * Modal — open/close dialog via [data-modal-open] triggers
 * and [data-modal-close] close buttons. Closes on overlay click and Escape.
 */

export function initModal() {
	const triggers = document.querySelectorAll('[data-modal-open]');
	if (!triggers.length) return;

	triggers.forEach(trigger => {
		trigger.addEventListener('click', () => {
			const id = trigger.dataset.modalOpen;
			openModal(id, trigger);
		});
	});

	document.addEventListener('click', (e) => {
		const closeBtn = e.target.closest('[data-modal-close]');
		if (closeBtn) {
			const overlay = closeBtn.closest('.modal-overlay');
			if (overlay) closeOverlay(overlay);
			return;
		}

		if (e.target.classList.contains('modal-overlay')) {
			closeOverlay(e.target);
		}
	});

	document.addEventListener('keydown', (e) => {
		if (e.key !== 'Escape') return;
		const open = document.querySelector('.modal-overlay:not([hidden])');
		if (open) closeOverlay(open);
	});
}

function openModal(id, trigger) {
	const overlay = document.getElementById(id);
	if (!overlay) return;
	overlay.removeAttribute('hidden');
	overlay._trigger = trigger;
	const dialog = overlay.querySelector('.modal');
	if (dialog) dialog.focus();
	document.body.style.overflow = 'hidden';
}

function closeOverlay(overlay) {
	overlay.setAttribute('hidden', '');
	document.body.style.overflow = '';
	if (overlay._trigger) overlay._trigger.focus();
}
