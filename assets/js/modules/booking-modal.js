/**
 * booking-modal — предзаполнение, валидация и авто-переоткрытие модалки заявки.
 *
 * Работает поверх общего initModal(): открывает модалку из data-modal-open как обычно,
 * но дополнительно:
 *   — если триггер несёт data-service-id — выбирает соответствующий <option> в селекте
 *   — если модалка пришла с сервера с ошибками (data-reopen="1") — показывает её сразу
 *   — выполняет клиентскую валидацию перед submit
 */

export function initBookingModal() {
	const overlay = document.getElementById('booking-modal');
	if (!overlay) return;

	const form   = overlay.querySelector('[data-booking-form]');
	const select = overlay.querySelector('#bm-serv');

	// Предзаполнение service_id из триггера
	document.querySelectorAll('[data-modal-open="booking-modal"][data-service-id]').forEach(trigger => {
		trigger.addEventListener('click', () => {
			const id = trigger.dataset.serviceId;
			if (select && id) {
				select.value = id;
				// Диспатчим change, чтобы кастомный select обновил отображение
				select.dispatchEvent(new Event('change', { bubbles: true }));
			}
		});
	});

	// Авто-переоткрытие при серверных ошибках
	if (overlay.dataset.reopen === '1') {
		overlay.removeAttribute('hidden');
		document.body.style.overflow = 'hidden';
		const dialog = overlay.querySelector('.modal');
		if (dialog) dialog.focus();
	}

	if (!form) return;

	form.addEventListener('submit', (e) => {
		if (!validateBookingForm(form)) {
			e.preventDefault();
		}
	});
}

function validateBookingForm(form) {
	let valid = true;

	clearErrors(form);

	const name = form.querySelector('[name="name"]');
	if (!name.value.trim() || name.value.trim().length < 2) {
		setFieldError(name, 'Укажите имя');
		valid = false;
	}

	const phone = form.querySelector('[name="phone"]');
	const digits = (phone.value.match(/\d/g) || []).join('');
	const okPhone =
		(digits.length === 11 && (digits[0] === '7' || digits[0] === '8')) ||
		(digits.length === 10 && digits[0] === '9');
	if (!okPhone) {
		setFieldError(phone, 'Укажите корректный номер телефона');
		valid = false;
	}

	const consent = form.querySelector('[name="consent"]');
	if (!consent.checked) {
		setFieldError(consent, 'Необходимо согласие на обработку персональных данных');
		valid = false;
	}

	return valid;
}

function setFieldError(input, message) {
	input.setAttribute('aria-invalid', 'true');
	const field = input.closest('.form-field, .checkbox') || input.parentElement;
	if (!field) return;
	let err = field.querySelector('.form-field__error--js');
	if (!err) {
		err = document.createElement('div');
		err.className = 'form-field__error form-field__error--js';
		field.appendChild(err);
	}
	err.textContent = message;
}

function clearErrors(form) {
	form.querySelectorAll('[aria-invalid="true"]').forEach(el => el.removeAttribute('aria-invalid'));
	form.querySelectorAll('.form-field__error--js').forEach(el => el.remove());
}
