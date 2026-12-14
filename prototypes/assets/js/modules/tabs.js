/**
 * Tabs — switches [role="tab"] inside [role="tablist"] and toggles panels
 * referenced via aria-controls.
 */

export function initTabs() {
	const tablists = document.querySelectorAll('[role="tablist"]');
	if (!tablists.length) return;

	tablists.forEach(tablist => {
		const tabs = tablist.querySelectorAll('[role="tab"]');
		tabs.forEach(tab => {
			tab.addEventListener('click', () => activateTab(tab, tabs));
			tab.addEventListener('keydown', (e) => handleKey(e, tabs));
		});
	});
}

function activateTab(tab, tabs) {
	tabs.forEach(t => {
		const selected = t === tab;
		t.setAttribute('aria-selected', String(selected));
		t.setAttribute('tabindex', selected ? '0' : '-1');
		const panelId = t.getAttribute('aria-controls');
		const panel = panelId ? document.getElementById(panelId) : null;
		if (!panel) return;
		if (selected) {
			panel.removeAttribute('hidden');
		} else {
			panel.setAttribute('hidden', '');
		}
	});
}

function handleKey(e, tabs) {
	const list = Array.from(tabs);
	const current = list.indexOf(document.activeElement);
	if (current === -1) return;

	let next = current;
	if (e.key === 'ArrowRight') next = (current + 1) % list.length;
	else if (e.key === 'ArrowLeft') next = (current - 1 + list.length) % list.length;
	else if (e.key === 'Home') next = 0;
	else if (e.key === 'End') next = list.length - 1;
	else return;

	e.preventDefault();
	list[next].focus();
	activateTab(list[next], tabs);
}
