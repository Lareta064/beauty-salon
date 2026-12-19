/**
 * custom-select — визуальный слой поверх native <select data-custom-select>.
 *
 * Native select остаётся источником правды для формы (его value уходит в POST),
 * но визуально скрыт через off-screen. JS-модуль строит DOM-пару trigger + list.
 * Без JS — пользователь видит native select, форма работает.
 */

let instanceCounter = 0;

export function initCustomSelect() {
	const selects = document.querySelectorAll('select[data-custom-select]');
	selects.forEach(build);

	// Клик вне любого custom-select закрывает все открытые
	document.addEventListener('click', (e) => {
		if (!e.target.closest('.custom-select')) {
			closeAll();
		}
	});

	// Escape — закрыть все
	document.addEventListener('keydown', (e) => {
		if (e.key === 'Escape') closeAll();
	});
}

function build(nativeSelect) {
	if (nativeSelect.dataset.customSelectInit === '1') return;
	nativeSelect.dataset.customSelectInit = '1';

	const id = ++instanceCounter;
	const listId = `custom-select-list-${id}`;

	const wrapper = document.createElement('div');
	wrapper.className = 'custom-select';

	const trigger = document.createElement('button');
	trigger.type = 'button';
	trigger.className = 'custom-select__trigger';
	trigger.setAttribute('role', 'combobox');
	trigger.setAttribute('aria-expanded', 'false');
	trigger.setAttribute('aria-controls', listId);
	trigger.setAttribute('aria-haspopup', 'listbox');

	const valueSpan = document.createElement('span');
	valueSpan.className = 'custom-select__value';
	trigger.appendChild(valueSpan);

	const chevron = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
	chevron.classList.add('custom-select__chevron');
	chevron.setAttribute('viewBox', '0 0 24 24');
	chevron.setAttribute('fill', 'none');
	chevron.setAttribute('stroke', 'currentColor');
	chevron.setAttribute('stroke-width', '1.5');
	chevron.setAttribute('aria-hidden', 'true');
	chevron.innerHTML = '<polyline points="6 9 12 15 18 9"/>';
	trigger.appendChild(chevron);

	const list = document.createElement('ul');
	list.className = 'custom-select__list';
	list.id = listId;
	list.setAttribute('role', 'listbox');
	list.hidden = true;

	// Собираем опции из native
	[...nativeSelect.options].forEach((opt) => {
		const li = document.createElement('li');
		li.className = 'custom-select__option';
		li.setAttribute('role', 'option');
		li.dataset.value = opt.value;
		li.textContent = opt.textContent;
		if (opt.selected) li.setAttribute('aria-selected', 'true');
		else li.setAttribute('aria-selected', 'false');
		list.appendChild(li);
	});

	// Переносим native внутрь wrapper
	const parent = nativeSelect.parentNode;
	parent.insertBefore(wrapper, nativeSelect);
	wrapper.appendChild(trigger);
	wrapper.appendChild(list);
	wrapper.appendChild(nativeSelect);
	nativeSelect.classList.add('custom-select__native');

	// Отобразить текущее значение
	syncTriggerFromNative(nativeSelect, valueSpan);

	// --- События ---
	trigger.addEventListener('click', (e) => {
		e.preventDefault();
		toggleOpen(wrapper, trigger, list);
	});

	list.addEventListener('click', (e) => {
		const li = e.target.closest('.custom-select__option');
		if (!li) return;
		selectOption(nativeSelect, li.dataset.value);
		close(wrapper, trigger, list);
		trigger.focus();
	});

	trigger.addEventListener('keydown', (e) => {
		const isOpen = wrapper.classList.contains('custom-select--open');

		if (e.key === 'ArrowDown') {
			e.preventDefault();
			if (!isOpen) {
				open(wrapper, trigger, list);
				setActive(list, 0);
			} else {
				moveActive(list, 1);
			}
		} else if (e.key === 'ArrowUp') {
			e.preventDefault();
			if (isOpen) moveActive(list, -1);
		} else if (e.key === 'Enter' || e.key === ' ') {
			if (isOpen) {
				e.preventDefault();
				const active = list.querySelector('.custom-select__option--active');
				if (active) {
					selectOption(nativeSelect, active.dataset.value);
					close(wrapper, trigger, list);
				}
			} else if (e.key === ' ') {
				e.preventDefault();
				open(wrapper, trigger, list);
			}
		}
	});

	// Внешнее изменение native select (например, предзаполнение из data-service-id)
	nativeSelect.addEventListener('change', () => {
		syncTriggerFromNative(nativeSelect, valueSpan);
		// Обновляем aria-selected у опций
		const currentValue = nativeSelect.value;
		[...list.children].forEach((li) => {
			li.setAttribute('aria-selected', li.dataset.value === currentValue ? 'true' : 'false');
		});
	});
}

function syncTriggerFromNative(nativeSelect, valueSpan) {
	const selectedOpt = nativeSelect.options[nativeSelect.selectedIndex];
	if (selectedOpt) {
		valueSpan.textContent = selectedOpt.textContent;
		if (selectedOpt.value === '') {
			valueSpan.classList.add('custom-select__value--placeholder');
		} else {
			valueSpan.classList.remove('custom-select__value--placeholder');
		}
	}
}

function selectOption(nativeSelect, value) {
	nativeSelect.value = value;
	nativeSelect.dispatchEvent(new Event('change', { bubbles: true }));
}

function toggleOpen(wrapper, trigger, list) {
	if (wrapper.classList.contains('custom-select--open')) {
		close(wrapper, trigger, list);
	} else {
		closeAll();
		open(wrapper, trigger, list);
	}
}

function open(wrapper, trigger, list) {
	wrapper.classList.add('custom-select--open');
	trigger.setAttribute('aria-expanded', 'true');
	list.hidden = false;
	// Если нет активной опции — активируем выбранную
	if (!list.querySelector('.custom-select__option--active')) {
		const selected = list.querySelector('[aria-selected="true"]');
		if (selected) selected.classList.add('custom-select__option--active');
	}
}

function close(wrapper, trigger, list) {
	wrapper.classList.remove('custom-select--open');
	trigger.setAttribute('aria-expanded', 'false');
	list.hidden = true;
	list.querySelectorAll('.custom-select__option--active').forEach((o) => o.classList.remove('custom-select__option--active'));
}

function closeAll() {
	document.querySelectorAll('.custom-select--open').forEach((wrapper) => {
		const trigger = wrapper.querySelector('.custom-select__trigger');
		const list    = wrapper.querySelector('.custom-select__list');
		close(wrapper, trigger, list);
	});
}

function setActive(list, index) {
	list.querySelectorAll('.custom-select__option--active').forEach((o) => o.classList.remove('custom-select__option--active'));
	const options = list.querySelectorAll('.custom-select__option');
	const clamped = Math.max(0, Math.min(options.length - 1, index));
	const target = options[clamped];
	if (target) {
		target.classList.add('custom-select__option--active');
		target.scrollIntoView({ block: 'nearest' });
	}
}

function moveActive(list, delta) {
	const options = [...list.querySelectorAll('.custom-select__option')];
	const activeIdx = options.findIndex((o) => o.classList.contains('custom-select__option--active'));
	setActive(list, activeIdx + delta);
}
