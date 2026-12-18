<?php
$isEdit         = !empty($specialist);
$pageTitle      = $isEdit ? 'Редактирование мастера' : 'Новый мастер';
$activeNav      = 'specialists';
$topbarTitle    = $pageTitle;
$topbarSubtitle = $isEdit ? ('ID: ' . (int)$specialist['id']) : '';

$formAction = $isEdit
    ? HOST . 'admin/specialists/' . (int)$specialist['id'] . '/edit'
    : HOST . 'admin/specialists/create';

// Значения полей: сначала $input (POST после ошибки), потом $specialist (edit), потом пустые
$valName     = $input['name']             ?? ($specialist['name']             ?? '');
$valRole     = $input['role']             ?? ($specialist['role']             ?? '');
$valExp      = $input['experience_years'] ?? ($specialist['experience_years'] ?? '');
$valBio      = $input['bio']              ?? ($specialist['bio']              ?? '');
$valSortOrd  = $input['sort_order']       ?? ($specialist['sort_order']       ?? 0);

if (!empty($input)) {
    $valIsVisible = !empty($input['is_visible']);
} elseif ($isEdit) {
    $valIsVisible = (int)$specialist['is_visible'] === 1;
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

			<form class="stack" action="<?= $formAction ?>" method="post" enctype="multipart/form-data" novalidate>

				<div class="form-field">
					<label class="form-field__label" for="spf-name">Имя<span class="form-field__required">*</span></label>
					<input class="input<?= !empty($errors['name']) ? ' input--error' : '' ?>"
					       id="spf-name" type="text" name="name"
					       value="<?= e((string)$valName) ?>" required>
					<?php if (!empty($errors['name'])): ?>
						<span class="form-field__error"><?= e($errors['name']) ?></span>
					<?php endif; ?>
				</div>

				<div class="service-form-grid">
					<div class="form-field">
						<label class="form-field__label" for="spf-role">Роль<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($errors['role']) ? ' input--error' : '' ?>"
						       id="spf-role" type="text" name="role"
						       value="<?= e((string)$valRole) ?>"
						       placeholder="Напр. Врач-косметолог" required>
						<?php if (!empty($errors['role'])): ?>
							<span class="form-field__error"><?= e($errors['role']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="spf-exp">Опыт (лет)<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($errors['experience_years']) ? ' input--error' : '' ?>"
						       id="spf-exp" type="number" name="experience_years" min="0" max="70"
						       value="<?= e((string)$valExp) ?>" required>
						<?php if (!empty($errors['experience_years'])): ?>
							<span class="form-field__error"><?= e($errors['experience_years']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="spf-sort">Порядок сортировки</label>
						<input class="input<?= !empty($errors['sort_order']) ? ' input--error' : '' ?>"
						       id="spf-sort" type="number" name="sort_order"
						       value="<?= e((string)$valSortOrd) ?>">
						<?php if (!empty($errors['sort_order'])): ?>
							<span class="form-field__error"><?= e($errors['sort_order']) ?></span>
						<?php endif; ?>
					</div>
				</div>

				<div class="form-field">
					<label class="form-field__label" for="spf-bio">Биография</label>
					<textarea class="textarea" id="spf-bio" name="bio" rows="6" maxlength="2000"><?= e((string)$valBio) ?></textarea>
					<?php if (!empty($errors['bio'])): ?>
						<span class="form-field__error"><?= e($errors['bio']) ?></span>
					<?php endif; ?>
				</div>

				<div class="form-field">
					<label class="form-field__label">Фото мастера</label>

					<?php if ($isEdit && !empty($specialist['photo'])): ?>
						<p class="form-field__hint">Текущее фото:</p>
						<img src="<?= HOST ?>uploads/specialists/<?= e($specialist['photo']) ?>"
						     alt="<?= e((string)$valName) ?>"
						     width="200" height="200" loading="lazy">
						<p class="form-field__hint">Выберите новый файл, чтобы заменить.</p>
					<?php endif; ?>

					<input class="input" type="file" name="photo" accept="image/jpeg,image/png">
					<span class="form-field__hint">JPG или PNG, до 5 МБ</span>
					<?php if (!empty($errors['photo'])): ?>
						<span class="form-field__error"><?= e($errors['photo']) ?></span>
					<?php endif; ?>
				</div>

				<fieldset class="form-field">
					<legend class="form-field__label">Специализации</legend>
					<?php if (empty($allSpecializations)): ?>
						<p class="form-field__hint">Сначала добавьте специализации в разделе <a href="<?= HOST ?>admin/specializations">«Специализации»</a>.</p>
					<?php else: ?>
						<div class="stack stack--tight">
							<?php foreach ($allSpecializations as $sp): ?>
								<?php
								$spId      = (int)$sp['id'];
								$isChecked = in_array($spId, $selectedSpecializationIds ?? [], true);
								?>
								<label class="checkbox">
									<input class="checkbox__input" type="checkbox"
									       name="specialization_ids[]" value="<?= $spId ?>"
									       <?= $isChecked ? 'checked' : '' ?>>
									<span class="checkbox__box"></span>
									<span class="checkbox__label"><?= e($sp['name']) ?></span>
								</label>
							<?php endforeach; ?>
						</div>
					<?php endif; ?>
				</fieldset>

				<label class="toggle">
					<input class="toggle__input" type="checkbox" name="is_visible" value="1"<?= $valIsVisible ? ' checked' : '' ?>>
					<span class="toggle__track"></span>
					<span class="toggle__label">Показывать на сайте</span>
				</label>

				<div class="row row--end">
					<a href="<?= HOST ?>admin/specialists" class="btn btn--ghost">Отмена</a>
					<button type="submit" class="btn btn--primary"><?= $isEdit ? 'Сохранить' : 'Создать мастера' ?></button>
				</div>

			</form>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
