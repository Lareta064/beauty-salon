<?php
$pageTitle      = 'Настройки сайта';
$activeNav      = 'settings';
$topbarTitle    = 'Настройки сайта';
$topbarSubtitle = 'Контакты, часы работы и соцсети';

/**
 * Приоритет значений: POST-input (ошибка валидации) → БД → ''.
 * $input — массив $_POST при неудачной валидации.
 * $settings — массив [key => value] из БД.
 */
$val = static function (string $key) use ($input, $settings): string {
    if (array_key_exists($key, $input)) {
        return (string)$input[$key];
    }
    return (string)($settings[$key] ?? '');
};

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

			<form class="stack" action="<?= HOST ?>admin/settings" method="post" novalidate>

				<div class="service-form-grid">
					<div class="form-field">
						<label class="form-field__label" for="sf-phone">Телефон</label>
						<input class="input<?= !empty($errors['site_phone']) ? ' input--error' : '' ?>"
						       id="sf-phone" type="text" name="site_phone" maxlength="50"
						       value="<?= e($val('site_phone')) ?>" placeholder="+7 (495) 123-45-67">
						<?php if (!empty($errors['site_phone'])): ?>
							<span class="form-field__error"><?= e($errors['site_phone']) ?></span>
						<?php endif; ?>
						<span class="form-field__hint">Отображается в шапке и футере</span>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-email">Email</label>
						<input class="input<?= !empty($errors['site_email']) ? ' input--error' : '' ?>"
						       id="sf-email" type="email" name="site_email" maxlength="100"
						       value="<?= e($val('site_email')) ?>" placeholder="info@lumina-clinic.ru">
						<?php if (!empty($errors['site_email'])): ?>
							<span class="form-field__error"><?= e($errors['site_email']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-hours">Часы работы</label>
						<input class="input<?= !empty($errors['site_hours']) ? ' input--error' : '' ?>"
						       id="sf-hours" type="text" name="site_hours" maxlength="100"
						       value="<?= e($val('site_hours')) ?>" placeholder="Ежедневно 09:00–21:00">
						<?php if (!empty($errors['site_hours'])): ?>
							<span class="form-field__error"><?= e($errors['site_hours']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-address">Адрес</label>
						<input class="input<?= !empty($errors['site_address']) ? ' input--error' : '' ?>"
						       id="sf-address" type="text" name="site_address" maxlength="200"
						       value="<?= e($val('site_address')) ?>" placeholder="г. Москва, ул. Тверская, 12">
						<?php if (!empty($errors['site_address'])): ?>
							<span class="form-field__error"><?= e($errors['site_address']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-instagram">Instagram URL</label>
						<input class="input<?= !empty($errors['instagram_url']) ? ' input--error' : '' ?>"
						       id="sf-instagram" type="url" name="instagram_url" maxlength="200"
						       value="<?= e($val('instagram_url')) ?>" placeholder="https://instagram.com/lumina">
						<?php if (!empty($errors['instagram_url'])): ?>
							<span class="form-field__error"><?= e($errors['instagram_url']) ?></span>
						<?php endif; ?>
						<span class="form-field__hint">Оставьте пустым, чтобы скрыть иконку</span>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="sf-telegram">Telegram URL</label>
						<input class="input<?= !empty($errors['telegram_url']) ? ' input--error' : '' ?>"
						       id="sf-telegram" type="url" name="telegram_url" maxlength="200"
						       value="<?= e($val('telegram_url')) ?>" placeholder="https://t.me/lumina">
						<?php if (!empty($errors['telegram_url'])): ?>
							<span class="form-field__error"><?= e($errors['telegram_url']) ?></span>
						<?php endif; ?>
					</div>
				</div>

				<div class="row row--end">
					<button type="submit" class="btn btn--primary">Сохранить</button>
				</div>

			</form>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
