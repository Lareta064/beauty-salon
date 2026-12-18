
<footer class="site-footer" id="contacts">
	<div class="container">
		<div class="site-footer__grid">
			<div class="site-footer__col">
				<a href="<?= HOST ?>" class="site-header__logo">LUMINA<span class="site-header__logo-sub">косметология</span></a>
				<p class="footer-col__text">Пространство эстетики и профессионализма в самом центре Москвы.</p>
				<div class="social">
					<a href="#" class="social__link" aria-label="Instagram"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><rect x="2" y="2" width="20" height="20" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="1"/></svg></a>
					<a href="#" class="social__link" aria-label="Telegram"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" aria-hidden="true"><path d="M22 2L11 13M22 2l-7 20-4-9-9-4z"/></svg></a>
				</div>
			</div>
			<div class="site-footer__col">
				<div class="site-footer__title">Услуги</div>
				<a href="<?= HOST ?>services" class="site-footer__link">Все процедуры</a>
			</div>
			<div class="site-footer__col">
				<div class="site-footer__title">Клиника</div>
				<a href="<?= HOST ?>#about" class="site-footer__link">О клинике</a>
				<a href="<?= HOST ?>specialists" class="site-footer__link">Врачи</a>
				<a href="<?= HOST ?>#promo" class="site-footer__link">Акции</a>
			</div>
			<div class="site-footer__col">
				<div class="site-footer__title">Контакты</div>
				<address class="site-footer__link">г. Москва, ул. Тверская, 12</address>
				<a href="tel:+74951234567" class="site-footer__link">+7 (495) 123-45-67</a>
				<a href="mailto:info@lumina-clinic.ru" class="site-footer__link">info@lumina-clinic.ru</a>
				<button class="btn btn--primary btn--sm footer-booking-btn" data-modal-open="booking-modal">Записаться</button>
			</div>
		</div>
		<div class="site-footer__bottom">
			<span>© <?= (int)date('Y') ?> LUMINA. Все права защищены.</span>
			<div class="footer-legal">
				<a href="<?= HOST ?>policy" class="site-footer__link">Политика конфиденциальности</a>
				<a href="<?= HOST ?>terms" class="site-footer__link">Пользовательское соглашение</a>
			</div>
		</div>
	</div>
</footer>

<?php include ROOT . 'templates/partials/booking-modal.tpl'; ?>

<div id="cookie-banner" class="cookie-banner" hidden>
	<p class="cookie-banner__text">Мы используем cookies для улучшения работы сайта. Продолжая просмотр, вы соглашаетесь с нашей <a href="<?= HOST ?>policy">Политикой конфиденциальности</a>.</p>
	<div class="cookie-banner__actions">
		<button type="button" class="btn btn--primary btn--sm" data-cookie-accept>Согласен</button>
	</div>
</div>

<script type="module" src="<?= HOST ?>assets/js/main.js"></script>
</body>
</html>
