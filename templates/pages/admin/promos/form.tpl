<?php
$isEdit         = !empty($promo);
$pageTitle      = $isEdit ? 'Редактирование акции' : 'Новая акция';
$activeNav      = 'promos';
$topbarTitle    = $pageTitle;
$topbarSubtitle = $isEdit ? ('ID: ' . (int)$promo['id']) : '';

$formAction = $isEdit
    ? HOST . 'admin/promos/' . (int)$promo['id'] . '/edit'
    : HOST . 'admin/promos/create';

$valTitle    = $input['title']      ?? ($promo['title']      ?? '');
$valBadge    = $input['badge_text'] ?? ($promo['badge_text'] ?? 'Акция');
$valText     = $input['text']       ?? ($promo['text']       ?? '');
$valCta      = $input['cta_text']   ?? ($promo['cta_text']   ?? 'Записаться');
$valSortOrd  = $input['sort_order'] ?? ($promo['sort_order'] ?? 0);

if (!empty($input)) {
    $valIsActive = !empty($input['is_active']);
} elseif ($isEdit) {
    $valIsActive = (int)$promo['is_active'] === 1;
} else {
    $valIsActive = true;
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

			<form class="stack" action="<?= $formAction ?>" method="post" enctype="multipart/form-data" novalidate>

				<div class="form-field">
					<label class="form-field__label" for="pf-title">Название акции<span class="form-field__required">*</span></label>
					<input class="input<?= !empty($errors['title']) ? ' input--error' : '' ?>"
					       id="pf-title" type="text" name="title" maxlength="200"
					       value="<?= e((string)$valTitle) ?>" required>
					<?php if (!empty($errors['title'])): ?>
						<span class="form-field__error"><?= e($errors['title']) ?></span>
					<?php endif; ?>
				</div>

				<div class="service-form-grid">
					<div class="form-field">
						<label class="form-field__label" for="pf-badge">Бейдж</label>
						<input class="input<?= !empty($errors['badge_text']) ? ' input--error' : '' ?>"
						       id="pf-badge" type="text" name="badge_text" maxlength="50"
						       value="<?= e((string)$valBadge) ?>" placeholder="Акция">
						<?php if (!empty($errors['badge_text'])): ?>
							<span class="form-field__error"><?= e($errors['badge_text']) ?></span>
						<?php endif; ?>
						<span class="form-field__hint">Короткая метка над заголовком</span>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="pf-cta">Текст кнопки</label>
						<input class="input<?= !empty($errors['cta_text']) ? ' input--error' : '' ?>"
						       id="pf-cta" type="text" name="cta_text" maxlength="100"
						       value="<?= e((string)$valCta) ?>" placeholder="Записаться">
						<?php if (!empty($errors['cta_text'])): ?>
							<span class="form-field__error"><?= e($errors['cta_text']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="pf-sort">Порядок сортировки</label>
						<input class="input<?= !empty($errors['sort_order']) ? ' input--error' : '' ?>"
						       id="pf-sort" type="number" name="sort_order"
						       value="<?= e((string)$valSortOrd) ?>">
						<?php if (!empty($errors['sort_order'])): ?>
							<span class="form-field__error"><?= e($errors['sort_order']) ?></span>
						<?php endif; ?>
						<span class="form-field__hint">Меньше — выше. На главной показана акция с минимальным порядком.</span>
					</div>
				</div>

				<div class="form-field">
					<label class="form-field__label" for="pf-text">Текст акции<span class="form-field__required">*</span></label>
					<textarea class="input<?= !empty($errors['text']) ? ' input--error' : '' ?>"
					          id="pf-text" name="text" maxlength="1000" required><?= e((string)$valText) ?></textarea>
					<?php if (!empty($errors['text'])): ?>
						<span class="form-field__error"><?= e($errors['text']) ?></span>
					<?php endif; ?>
				</div>

				<div class="form-field">
					<label class="form-field__label">Фото акции</label>

					<?php if ($isEdit && !empty($promo['image'])): ?>
						<p class="form-field__hint">Текущее фото:</p>
						<img src="<?= HOST ?>uploads/promos/<?= e($promo['image']) ?>"
						     alt="<?= e((string)$valTitle) ?>"
						     width="200" height="150" loading="lazy">
						<label class="checkbox">
							<input class="checkbox__input" type="checkbox" name="remove_image" value="1">
							<span class="checkbox__label">Удалить текущее фото</span>
						</label>
						<p class="form-field__hint">Выберите новый файл, чтобы заменить.</p>
					<?php endif; ?>

					<input class="input" type="file" name="image" accept="image/jpeg,image/png">
					<span class="form-field__hint">JPG или PNG, до 5 МБ</span>
					<?php if (!empty($errors['image'])): ?>
						<span class="form-field__error"><?= e($errors['image']) ?></span>
					<?php endif; ?>
				</div>

				<label class="toggle">
					<input class="toggle__input" type="checkbox" name="is_active" value="1"<?= $valIsActive ? ' checked' : '' ?>>
					<span class="toggle__track"></span>
					<span class="toggle__label">Акция активна</span>
				</label>

				<div class="row row--end">
					<a href="<?= HOST ?>admin/promos" class="btn btn--ghost">Отмена</a>
					<button type="submit" class="btn btn--primary"><?= $isEdit ? 'Сохранить' : 'Добавить акцию' ?></button>
				</div>

			</form>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
