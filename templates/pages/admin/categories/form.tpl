<?php
$isEdit         = !empty($category);
$pageTitle      = $isEdit ? 'Редактирование категории' : 'Новая категория';
$activeNav      = 'categories';
$topbarTitle    = $pageTitle;
$topbarSubtitle = $isEdit ? ('ID: ' . (int)$category['id']) : '';

$formAction = $isEdit
    ? HOST . 'admin/categories/' . (int)$category['id'] . '/edit'
    : HOST . 'admin/categories/create';

$valName     = $input['name']       ?? ($category['name']       ?? '');
$valSortOrd  = $input['sort_order'] ?? ($category['sort_order'] ?? 0);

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

				<div class="form-field">
					<label class="form-field__label" for="cf-name">Название<span class="form-field__required">*</span></label>
					<input class="input<?= !empty($errors['name']) ? ' input--error' : '' ?>"
					       id="cf-name" type="text" name="name"
					       value="<?= e((string)$valName) ?>" required>
					<?php if (!empty($errors['name'])): ?>
						<span class="form-field__error"><?= e($errors['name']) ?></span>
					<?php endif; ?>
				</div>

				<div class="form-field">
					<label class="form-field__label" for="cf-sort">Порядок сортировки</label>
					<input class="input<?= !empty($errors['sort_order']) ? ' input--error' : '' ?>"
					       id="cf-sort" type="number" name="sort_order"
					       value="<?= e((string)$valSortOrd) ?>">
					<?php if (!empty($errors['sort_order'])): ?>
						<span class="form-field__error"><?= e($errors['sort_order']) ?></span>
					<?php endif; ?>
					<span class="form-field__hint">Меньше — выше в списке. Slug сгенерируется автоматически из названия.</span>
				</div>

				<div class="row row--end">
					<a href="<?= HOST ?>admin/categories" class="btn btn--ghost">Отмена</a>
					<button type="submit" class="btn btn--primary"><?= $isEdit ? 'Сохранить' : 'Создать категорию' ?></button>
				</div>

			</form>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
