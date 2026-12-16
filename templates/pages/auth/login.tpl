<!DOCTYPE html>
<html lang="ru">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="description" content="Вход в административную панель LUMINA">
	<title>Вход — LUMINA Admin</title>
	<link rel="preconnect" href="https://fonts.googleapis.com">
	<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
	<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Playfair+Display:ital,wght@0,400;0,500;0,600;1,400&display=swap" rel="stylesheet">
	<link rel="stylesheet" href="<?= HOST ?>assets/css/main.css">
</head>
<body>

<main class="auth-page">
	<form class="auth-card" action="<?= HOST ?>admin/login" method="post" novalidate>
		<div class="auth-card__logo">LUMINA</div>
		<h1 class="auth-card__title">Вход в админку</h1>
		<p class="auth-card__sub">Введите логин и пароль администратора</p>

		<?php if (!empty($errors['form'])): ?>
			<div class="alert alert--error" role="alert">
				<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M15 9l-6 6M9 9l6 6"/></svg>
				<div class="alert__content"><div class="alert__text"><?= e($errors['form']) ?></div></div>
			</div>
		<?php endif; ?>

		<div class="form-field">
			<label class="form-field__label" for="l-login">Логин<span class="form-field__required">*</span></label>
			<input class="input<?= !empty($errors['login']) ? ' input--error' : '' ?>"
			       id="l-login" type="text" name="login"
			       value="<?= e($input['login'] ?? '') ?>"
			       autocomplete="username" required>
			<?php if (!empty($errors['login'])): ?>
				<span class="form-field__error"><?= e($errors['login']) ?></span>
			<?php endif; ?>
		</div>

		<div class="form-field">
			<label class="form-field__label" for="l-pass">Пароль<span class="form-field__required">*</span></label>
			<input class="input<?= !empty($errors['password']) ? ' input--error' : '' ?>"
			       id="l-pass" type="password" name="password"
			       autocomplete="current-password" required>
			<?php if (!empty($errors['password'])): ?>
				<span class="form-field__error"><?= e($errors['password']) ?></span>
			<?php endif; ?>
		</div>

		<button type="submit" class="btn btn--primary btn--full-width btn--lg">Войти</button>

		<div class="divider--labeled">или</div>

		<a href="<?= HOST ?>" class="btn btn--secondary btn--full-width">← Вернуться на сайт</a>
	</form>
</main>

<script type="module" src="<?= HOST ?>assets/js/main.js"></script>
</body>
</html>
