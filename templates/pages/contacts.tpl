<?php
/**
 * Public contacts page.
 * Ожидает:
 *   $services — все видимые услуги (для select в модалке заявки)
 */
include ROOT . 'templates/partials/header.tpl';

$inquiryErrors = $_SESSION['inquiry_form_errors'] ?? [];
$inquiryInput  = $_SESSION['inquiry_form_input']  ?? [];
unset($_SESSION['inquiry_form_errors'], $_SESSION['inquiry_form_input']);

$valName    = (string)($inquiryInput['name']    ?? '');
$valEmail   = (string)($inquiryInput['email']   ?? '');
$valSubject = (string)($inquiryInput['subject'] ?? '');
$valMessage = (string)($inquiryInput['message'] ?? '');
$valConsent = !empty($inquiryInput['consent']);

$contactPhone     = getSetting('site_phone',    '+7 (495) 123-45-67');
$contactEmail     = getSetting('site_email',    'info@lumina-clinic.ru');
$contactAddress   = getSetting('site_address',  'г. Москва, ул. Тверская, 12');
$contactHours     = getSetting('site_hours',    'Ежедневно 09:00–21:00');
$contactInstagram = getSetting('instagram_url', '');
$contactTelegram  = getSetting('telegram_url',  '');
?>

<main>

	<nav class="breadcrumbs-bar" aria-label="Хлебные крошки">
		<div class="container">
			<ol class="breadcrumbs">
				<li class="breadcrumbs__item"><a class="breadcrumbs__link" href="<?= HOST ?>">Главная</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><span class="breadcrumbs__current" aria-current="page">Контакты</span></li>
			</ol>
		</div>
	</nav>

	<section aria-label="Заголовок раздела">
		<div class="container">
			<div class="page-intro">
				<div class="text-overline">Связаться</div>
				<h1 class="page-title">Контакты</h1>
				<p class="lead">Мы в самом центре Москвы. Запишитесь по телефону или оставьте сообщение — мы перезвоним в течение 15 минут.</p>
			</div>
		</div>
	</section>

	<section class="section bg-tertiary" aria-label="Контактная информация">
		<div class="container">
			<div class="about-block">
				<div class="about-block__body">
					<h2 class="section__title">Салон LUMINA</h2>
					<ul class="about-block__bullets">
						<li class="about-block__bullet"><strong>Адрес:</strong> <?= e($contactAddress) ?></li>
						<li class="about-block__bullet"><strong>Телефон:</strong> <a href="tel:<?= e(telHref($contactPhone)) ?>"><?= e($contactPhone) ?></a></li>
						<li class="about-block__bullet"><strong>Email:</strong> <a href="mailto:<?= e($contactEmail) ?>"><?= e($contactEmail) ?></a></li>
						<li class="about-block__bullet"><strong>Часы работы:</strong> <?= e($contactHours) ?></li>
					</ul>
					<?php if ($contactInstagram !== '' || $contactTelegram !== ''): ?>
						<div class="social">
							<?php if ($contactInstagram !== ''): ?>
								<a href="<?= e($contactInstagram) ?>" class="social__link" aria-label="Instagram" target="_blank" rel="noopener"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><rect x="2" y="2" width="20" height="20" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="1"/></svg></a>
							<?php endif; ?>
							<?php if ($contactTelegram !== ''): ?>
								<a href="<?= e($contactTelegram) ?>" class="social__link" aria-label="Telegram" target="_blank" rel="noopener"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M22 2L11 13M22 2l-7 20-4-9-9-4z"/></svg></a>
							<?php endif; ?>
						</div>
					<?php endif; ?>
				</div>
				<div style="min-height:400px">
					<iframe
						src="https://yandex.ru/map-widget/v1/?ll=37.605187%2C55.760862&amp;z=16&amp;pt=37.605187,55.760862,round"
						width="100%"
						height="400"
						frameborder="0"
						style="border:0;border-radius:var(--radius-card);display:block;"
						loading="lazy"
						title="Карта: Москва, Тверская 12">
					</iframe>
				</div>
			</div>
		</div>
	</section>

	<section class="section contacts-form-section" aria-labelledby="feedback-title">
		<div class="container">
			<div class="contacts-form-section__row">	
				<div class="page-intro">
					<h2 class="section__title" id="feedback-title">Напишите нам</h2>
					<p class="lead">Задайте вопрос о процедурах, уточните стоимость или запишитесь на консультацию — мы с радостью поможем.</p>
					<p class="lead">Отвечаем в день обращения в рабочие часы. Если напишете поздно вечером — получите ответ утром первым делом.</p>
					<p class="lead">Если вам удобнее общаться голосом — просто позвоните или оставьте номер, и мы свяжемся с вами сами.</p>
				</div>

				<form class="stack cf-block" action="<?= HOST ?>contacts" method="post" novalidate>

					<div class="form-field">
						<label class="form-field__label" for="cf-name">Имя<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($inquiryErrors['name']) ? ' input--error' : '' ?>"
							id="cf-name" type="text" name="name" autocomplete="name"
							value="<?= e($valName) ?>" required>
						<?php if (!empty($inquiryErrors['name'])): ?>
							<span class="form-field__error"><?= e($inquiryErrors['name']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="cf-email">Email<span class="form-field__required">*</span></label>
						<input class="input<?= !empty($inquiryErrors['email']) ? ' input--error' : '' ?>"
							id="cf-email" type="email" name="email" autocomplete="email"
							value="<?= e($valEmail) ?>" required>
						<?php if (!empty($inquiryErrors['email'])): ?>
							<span class="form-field__error"><?= e($inquiryErrors['email']) ?></span>
						<?php endif; ?>
					</div>

					<div class="form-field">
						<label class="form-field__label" for="cf-message">Сообщение<span class="form-field__required">*</span></label>
						<textarea class="input" id="cf-message" name="message" maxlength="2000" required><?= e($valMessage) ?></textarea>
						<?php if (!empty($inquiryErrors['message'])): ?>
							<span class="form-field__error"><?= e($inquiryErrors['message']) ?></span>
						<?php endif; ?>
					</div>

					<!-- Honeypot: скрытое поле для ботов -->
					<div aria-hidden="true" style="position:absolute;left:-10000px;top:auto;width:1px;height:1px;overflow:hidden;">
						<label for="cf-website">Сайт (не заполняйте)</label>
						<input type="text" id="cf-website" name="website" tabindex="-1" autocomplete="off">
					</div>

					<label class="checkbox">
						<input class="checkbox__input" type="checkbox" name="consent" value="1"<?= $valConsent ? ' checked' : '' ?> required>
						<span class="checkbox__box"></span>
						<span class="checkbox__label">Согласен на обработку персональных данных</span>
					</label>
					<?php if (!empty($inquiryErrors['consent'])): ?>
						<span class="form-field__error"><?= e($inquiryErrors['consent']) ?></span>
					<?php endif; ?>

					<div class="row row--end">
						<button type="submit" class="btn btn--primary">Отправить</button>
					</div>

				</form>
			</div>
		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
