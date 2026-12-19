<?php
/**
 * Booking modal partial.
 * Ожидает:
 *   $services       — массив видимых услуг (id, title) для <select>
 *   $service (optional) — текущая услуга со страницы services/show.tpl для предзаполнения
 */
$services = $services ?? [];

$bookingErrors = $_SESSION['booking_form_errors'] ?? [];
$bookingInput  = $_SESSION['booking_form_input']  ?? [];
unset($_SESSION['booking_form_errors'], $_SESSION['booking_form_input']);

$selectedServiceId = (int)($bookingInput['service_id'] ?? ($service['id'] ?? 0));
$selectedMasterId  = (int)($bookingInput['master_id']  ?? 0);
$inputName         = (string)($bookingInput['name']    ?? '');
$inputPhone        = (string)($bookingInput['phone']   ?? '');
$inputComment      = (string)($bookingInput['comment'] ?? '');
$inputConsent      = !empty($bookingInput['consent']);
$allVisibleSpecialists = $allVisibleSpecialists ?? [];

$hasErrors = !empty($bookingErrors);
?>
<div id="booking-modal" class="modal-overlay"<?= $hasErrors ? ' data-reopen="1"' : ' hidden' ?>>
	<div class="modal modal--md" role="dialog" aria-modal="true" aria-labelledby="booking-modal-title" tabindex="-1">
		<div class="modal__header">
			<h2 id="booking-modal-title" class="modal__title">Записаться на процедуру</h2>
			<button type="button" class="modal__close" data-modal-close aria-label="Закрыть">✕</button>
		</div>
		<form class="stack" action="<?= HOST ?>booking" method="post" novalidate data-booking-form>
			<div class="modal__body">
				<div class="form-field">
					<label class="form-field__label" for="bm-name">Имя<span class="form-field__required">*</span></label>
					<input class="input" id="bm-name" type="text" name="name" autocomplete="name" value="<?= e($inputName) ?>" required>
					<?php if (isset($bookingErrors['name'])): ?>
						<div class="form-field__error"><?= e($bookingErrors['name']) ?></div>
					<?php endif; ?>
				</div>
				<div class="form-field">
					<label class="form-field__label" for="bm-phone">Телефон<span class="form-field__required">*</span></label>
					<input class="input" id="bm-phone" type="tel" name="phone" placeholder="+7 (___) ___-__-__" autocomplete="tel" value="<?= e($inputPhone) ?>" required>
					<?php if (isset($bookingErrors['phone'])): ?>
						<div class="form-field__error"><?= e($bookingErrors['phone']) ?></div>
					<?php endif; ?>
				</div>
				<div class="form-field">
					<label class="form-field__label" for="bm-serv">Услуга</label>
					<select class="select" id="bm-serv" name="service_id" data-custom-select>
						<option value="">Выберите из списка</option>
						<?php foreach ($services as $svc): ?>
							<option value="<?= (int)$svc['id'] ?>"<?= $selectedServiceId === (int)$svc['id'] ? ' selected' : '' ?>><?= e($svc['title']) ?></option>
						<?php endforeach; ?>
					</select>
					<?php if (isset($bookingErrors['service_id'])): ?>
						<div class="form-field__error"><?= e($bookingErrors['service_id']) ?></div>
					<?php endif; ?>
				</div>
				<div class="form-field">
					<label class="form-field__label" for="bm-master">Мастер</label>
					<select class="select" id="bm-master" name="master_id" data-custom-select>
						<option value="">Любой свободный</option>
						<?php foreach ($allVisibleSpecialists as $sp): ?>
							<option value="<?= (int)$sp['id'] ?>"<?= $selectedMasterId === (int)$sp['id'] ? ' selected' : '' ?>><?= e($sp['name']) ?></option>
						<?php endforeach; ?>
					</select>
					<?php if (isset($bookingErrors['master_id'])): ?>
						<div class="form-field__error"><?= e($bookingErrors['master_id']) ?></div>
					<?php endif; ?>
				</div>
				<div class="form-field">
					<label class="form-field__label" for="bm-comment">Комментарий</label>
					<textarea class="input" id="bm-comment" name="comment" rows="3" maxlength="1000"><?= e($inputComment) ?></textarea>
					<?php if (isset($bookingErrors['comment'])): ?>
						<div class="form-field__error"><?= e($bookingErrors['comment']) ?></div>
					<?php endif; ?>
				</div>

				<!-- Honeypot: скрытое поле, которое заполнят только боты. Инлайн-стиль — уникальный случай, чтобы не плодить CSS. -->
				<div aria-hidden="true" style="position:absolute;left:-10000px;top:auto;width:1px;height:1px;overflow:hidden;">
					<label for="bm-website">Сайт (не заполняйте)</label>
					<input type="text" id="bm-website" name="website" tabindex="-1" autocomplete="off">
				</div>

				<label class="checkbox">
					<input class="checkbox__input" type="checkbox" name="consent" value="1"<?= $inputConsent ? ' checked' : '' ?> required>
					<span class="checkbox__box"></span>
					<span class="checkbox__label">Согласен на обработку персональных данных</span>
				</label>
				<?php if (isset($bookingErrors['consent'])): ?>
					<div class="form-field__error"><?= e($bookingErrors['consent']) ?></div>
				<?php endif; ?>
			</div>
			<div class="modal__footer">
				<button type="button" class="btn btn--ghost" data-modal-close>Отмена</button>
				<button type="submit" class="btn btn--primary">Отправить заявку</button>
			</div>
		</form>
	</div>
</div>
