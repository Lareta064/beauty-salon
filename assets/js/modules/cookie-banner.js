/**
 * cookie-banner — показ/скрытие баннера согласия с cookies.
 *
 * Хранит согласие в localStorage под ключом 'cookieConsent'.
 * На страницах /admin/* баннер не показывается.
 *
 * Клик обработан через делегирование на document — не зависит от того,
 * когда баннер появился в DOM и когда initCookieBanner был вызван.
 */

const STORAGE_KEY = 'cookieConsent';

function hideBanner(banner) {
	localStorage.setItem(STORAGE_KEY, 'true');
	banner.setAttribute('hidden', '');
}

export function initCookieBanner() {
	// Делегированный обработчик — работает всегда, даже если баннер появится позже
	document.addEventListener('click', (e) => {
		const btn = e.target.closest('[data-cookie-accept]');
		if (!btn) return;
		const banner = btn.closest('#cookie-banner') || document.getElementById('cookie-banner');
		if (banner) hideBanner(banner);
	});

	// В админке баннер не нужен
	if (window.location.pathname.startsWith('/admin')) return;

	const banner = document.getElementById('cookie-banner');
	if (!banner) return;

	// Если согласие уже получено — баннер остаётся скрытым через [hidden]
	if (localStorage.getItem(STORAGE_KEY) === 'true') return;

	// Показываем баннер
	banner.removeAttribute('hidden');
}
