<?php
$isEdit         = !empty($review);
$pageTitle      = $isEdit ? 'Редактирование отзыва' : 'Новый отзыв';
$activeNav      = 'reviews';
$topbarTitle    = $pageTitle;
$topbarSubtitle = $isEdit ? ('ID: ' . (int)$review['id']) : '';

$formAction = $isEdit
    ? HOST . 'admin/reviews/' . (int)$review['id'] . '/edit'
    : HOST . 'admin/reviews/create';

$valName     = $input['author_name']     ?? ($review['author_name']     ?? '');
$valInitials = $input['author_initials'] ?? ($review['author_initials'] ?? '');
$valText     = $input['text']            ?? ($review['text']            ?? '');
$valService  = $input['service_mention'] ?? ($review['service_mention'] ?? '');
$valSortOrd  = $input['sort_order']      ?? ($review['sort_order']      ?? 0);

if (!empty($input)) {
    $valIsVisible = !empty($input['is_visible']);
} elseif ($isEdit) {
    $valIsVisible = (int)$review['is_visible'] === 1;
} else {
    $valIsVisible = true;
}

include ROOT . 'templates/partials/admin-header.tpl';
?>

			<?php if (!empty($errors)): ?>
				<div class="alert alert--error" role="alert">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M15 9l-6 6M9 9l6 6"/></svg>
					<div class="alert__content">
						<div class="alert__title">Исправьте ошибки в форме</div>
					</div>
				</div>
			<?php endif; ?>

			<form class="stack" action="<?= $formAction ?>" method="post" novalidate>

				<div class="service-form-grid">
					<div class="form-field">
						<label class="form-field__label" for="rf-name">Имя автора<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($errors['author_name']) ? ' input--error' : '' ?>"
						       id="rf-name" type="text" name="author_name"
						       value="<?= e((string)$valName) ?>" required>
						<?php if (!empty($errors['author_name'])): ?>
							<span class="form-field__error"><?= e($errors['author_name']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="rf-init">Инициалы<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($errors['author_initials']) ? ' input--error' : '' ?>"
						       id="rf-init" type="text" name="author_initials" maxlength="4"
						       value="<?= e((string)$valInitials) ?>" placeholder="АП" required>
						<?php if (!empty($errors['author_initials'])): ?>
							<span class="form-field__error"><?= e($errors['author_initials']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="rf-service">Услуга (упоминание)</label>
						<input class="input<?= !empty($errors['service_mention']) ? ' input--error' : '' ?>"
						       id="rf-service" type="text" name="service_mention" maxlength="100"
						       value="<?= e((string)$valService) ?>" placeholder="Напр. Биоревитализация">
						<?php if (!empty($errors['service_mention'])): ?>
							<span class="form-field__error"><?= e($errors['service_mention']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="rf-sort">Порядок сортировки</label>
						<input class="input<?= !empty($errors['sort_order']) ? ' input--error' : '' ?>"
						       id="rf-sort" type="number" name="sort_order"
						       value="<?= e((string)$valSortOrd) ?>">
						<?php if (!empty($errors['sort_order'])): ?>
							<span class="form-field__error"><?= e($errors['sort_order']) ?></span>
						<?php endif; ?>
					</div>
				</div>

				<div class="form-field">
					<label class="form-field__label" for="rf-text">Текст отзыва<span class="form-field__required">*</span></label>
					<textarea class="input<?= !empty($errors['text']) ? ' input--error' : '' ?>"
					          id="rf-text" name="text" maxlength="1000" required><?= e((string)$valText) ?></textarea>
					<?php if (!empty($errors['text'])): ?>
						<span class="form-field__error"><?= e($errors['text']) ?></span>
					<?php endif; ?>
				</div>

				<label class="toggle">
					<input class="toggle__input" type="checkbox" name="is_visible" value="1"<?= $valIsVisible ? ' checked' : '' ?>>
					<span class="toggle__track"></span>
					<span class="toggle__label">Показывать на сайте</span>
				</label>

				<div class="row row--end">
					<a href="<?= HOST ?>admin/reviews" class="btn btn--ghost">Отмена</a>
					<button type="submit" class="btn btn--primary"><?= $isEdit ? 'Сохранить' : 'Добавить отзыв' ?></button>
				</div>

			</form>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
