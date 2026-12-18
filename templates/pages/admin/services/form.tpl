<?php
$isEdit         = !empty($service);
$pageTitle      = $isEdit ? 'Редактирование услуги' : 'Новая услуга';
$activeNav      = 'services';
$topbarTitle    = $pageTitle;
$topbarSubtitle = $isEdit ? ('ID: ' . (int)$service['id']) : '';

$formAction = $isEdit
    ? HOST . 'admin/services/' . (int)$service['id'] . '/edit'
    : HOST . 'admin/services/create';

// Значения полей: сначала берём из $input (POST после ошибки),
// затем из $service (edit), затем пустые
$valTitle       = $input['title']        ?? ($service['title']        ?? '');
$valCategoryId  = $input['category_id']  ?? ($service['category_id']  ?? '');
$valPriceFrom   = $input['price_from']   ?? ($service['price_from']   ?? '');
$valDurationMin = $input['duration_min'] ?? ($service['duration_min'] ?? '');
$valDescription = $input['description']  ?? ($service['description']  ?? '');
$valSortOrder   = $input['sort_order']   ?? ($service['sort_order']   ?? 0);

// Чекбокс is_visible:
// - при POST читаем из $input (чекбокс либо в POST есть, либо нет)
// - при первом GET-edit — из $service
// - при первом GET-create — по умолчанию true
if (!empty($input)) {
    $valIsVisible = !empty($input['is_visible']);
} elseif ($isEdit) {
    $valIsVisible = (int)$service['is_visible'] === 1;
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
					<label class="form-field__label" for="sf-title">Название<span class="form-field__required">*</span></label>
					<input class="input<?= !empty($errors['title']) ? ' input--error' : '' ?>"
					       id="sf-title" type="text" name="title"
					       value="<?= e((string)$valTitle) ?>" required>
					<?php if (!empty($errors['title'])): ?>
						<span class="form-field__error"><?= e($errors['title']) ?></span>
					<?php endif; ?>
				</div>

				<div class="service-form-grid">
					<div class="form-field">
						<label class="form-field__label" for="sf-cat">Категория</label>
						<select class="select<?= !empty($errors['category_id']) ? ' input--error' : '' ?>"
						        id="sf-cat" name="category_id">
							<option value="">Без категории</option>
							<?php foreach ($allCategories as $cat): ?>
								<option value="<?= (int)$cat['id'] ?>"<?= (int)$valCategoryId === (int)$cat['id'] ? ' selected' : '' ?>><?= e($cat['name']) ?></option>
							<?php endforeach; ?>
						</select>
						<?php if (!empty($errors['category_id'])): ?>
							<span class="form-field__error"><?= e($errors['category_id']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-dur">Длительность (мин)<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($errors['duration_min']) ? ' input--error' : '' ?>"
						       id="sf-dur" type="number" name="duration_min" min="0"
						       value="<?= e((string)$valDurationMin) ?>" required>
						<?php if (!empty($errors['duration_min'])): ?>
							<span class="form-field__error"><?= e($errors['duration_min']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-price">Цена «от», ₽<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($errors['price_from']) ? ' input--error' : '' ?>"
						       id="sf-price" type="number" name="price_from" min="0"
						       value="<?= e((string)$valPriceFrom) ?>" required>
						<?php if (!empty($errors['price_from'])): ?>
							<span class="form-field__error"><?= e($errors['price_from']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-sort">Порядок сортировки</label>
						<input class="input<?= !empty($errors['sort_order']) ? ' input--error' : '' ?>"
						       id="sf-sort" type="number" name="sort_order"
						       value="<?= e((string)$valSortOrder) ?>">
						<?php if (!empty($errors['sort_order'])): ?>
							<span class="form-field__error"><?= e($errors['sort_order']) ?></span>
						<?php endif; ?>
					</div>
				</div>

				<div class="form-field">
					<label class="form-field__label" for="sf-desc">Описание</label>
					<textarea class="textarea" id="sf-desc" name="description" rows="6"><?= e((string)$valDescription) ?></textarea>
				</div>

				<div class="form-field">
					<label class="form-field__label">Фото услуги</label>

					<?php if ($isEdit && !empty($service['image'])): ?>
						<p class="form-field__hint">Текущее фото:</p>
						<img src="<?= HOST ?>uploads/services/<?= e($service['image']) ?>"
						     alt="<?= e((string)$valTitle) ?>"
						     width="200" height="150" loading="lazy">
						<p class="form-field__hint">Выберите новый файл, чтобы заменить.</p>
					<?php endif; ?>

					<input class="input" type="file" name="image" accept="image/jpeg,image/png">
					<span class="form-field__hint">JPG или PNG, до 5 МБ</span>
					<?php if (!empty($errors['image'])): ?>
						<span class="form-field__error"><?= e($errors['image']) ?></span>
					<?php endif; ?>
				</div>

				<fieldset class="form-field">
					<legend class="form-field__label">Кто делает эту услугу</legend>
					<?php if (empty($allSpecialists)): ?>
						<p class="form-field__hint">Сначала добавьте мастеров в разделе <a href="<?= HOST ?>admin/specialists">«Мастера»</a>.</p>
					<?php else: ?>
						<div class="stack stack--tight">
							<?php foreach ($allSpecialists as $sp): ?>
								<?php
								$spId      = (int)$sp['id'];
								$isChecked = in_array($spId, $selectedSpecialistIds ?? [], true);
								?>
								<label class="checkbox">
									<input class="checkbox__input" type="checkbox"
									       name="specialist_ids[]" value="<?= $spId ?>"
									       <?= $isChecked ? 'checked' : '' ?>>
									<span class="checkbox__box"></span>
									<span class="checkbox__label">
										<?= e($sp['name']) ?>
										<span class="form-field__hint"><?= e($sp['role']) ?></span>
									</span>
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
					<a href="<?= HOST ?>admin/services" class="btn btn--ghost">Отмена</a>
					<button type="submit" class="btn btn--primary"><?= $isEdit ? 'Сохранить' : 'Создать услугу' ?></button>
				</div>

			</form>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
