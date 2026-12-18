<?php
include ROOT . 'templates/partials/header.tpl';
?>

<main>

	<nav class="breadcrumbs-bar" aria-label="Хлебные крошки">
		<div class="container">
			<ol class="breadcrumbs">
				<li class="breadcrumbs__item"><a class="breadcrumbs__link" href="<?= HOST ?>">Главная</a></li>
				<li class="breadcrumbs__item"><span class="breadcrumbs__sep">/</span><span class="breadcrumbs__current" aria-current="page">Политика конфиденциальности</span></li>
			</ol>
		</div>
	</nav>

	<section aria-label="Заголовок раздела">
		<div class="container">
			<div class="page-intro">
				<div class="text-overline">Правовая информация</div>
				<h1 class="page-title">Политика конфиденциальности</h1>
				<p class="lead">Настоящая Политика описывает, как {{название салона}} собирает, использует и защищает персональные данные посетителей сайта.</p>
			</div>
		</div>
	</section>

	<section class="section">
		<div class="container">

			<h2 class="section__title">1. Общие положения</h2>
			<p>Настоящая Политика конфиденциальности разработана в соответствии с требованиями Федерального закона № 152-ФЗ «О персональных данных» и определяет порядок обработки персональных данных, принимаемых оператором — {{название салона}} (далее — «Оператор»), а также меры по защите персональных данных посетителей сайта {{адрес сайта}}.</p>
			<p>Пользуясь сайтом и отправляя формы обратной связи или заявки на запись, вы соглашаетесь с условиями настоящей Политики.</p>

			<h2 class="section__title">2. Цели обработки персональных данных</h2>
			<p>Оператор обрабатывает персональные данные в следующих целях:</p>
			<ul class="about-block__bullets">
				<li class="about-block__bullet">обработка заявок на процедуры и консультации;</li>
				<li class="about-block__bullet">ответы на обращения через форму «Контакты»;</li>
				<li class="about-block__bullet">информирование о статусе заявки и предстоящем визите;</li>
				<li class="about-block__bullet">улучшение качества обслуживания и работы сайта.</li>
			</ul>

			<h2 class="section__title">3. Перечень обрабатываемых персональных данных</h2>
			<p>При оставлении заявки или обращения через сайт обрабатываются следующие данные:</p>
			<ul class="about-block__bullets">
				<li class="about-block__bullet">имя;</li>
				<li class="about-block__bullet">номер телефона;</li>
				<li class="about-block__bullet">адрес электронной почты (для обращений);</li>
				<li class="about-block__bullet">текст сообщения или комментария к заявке.</li>
			</ul>
			<p>Технические данные (IP-адрес, тип браузера, страницы посещения) собираются автоматически для анализа работы сайта и не связываются с персональными данными конкретных посетителей.</p>

			<h2 class="section__title">4. Права субъекта персональных данных</h2>
			<p>Вы имеете право:</p>
			<ul class="about-block__bullets">
				<li class="about-block__bullet">получать информацию о своих персональных данных, которые обрабатываются Оператором;</li>
				<li class="about-block__bullet">требовать уточнения, блокирования или уничтожения персональных данных, если они неполны, устарели, недостоверны или незаконно получены;</li>
				<li class="about-block__bullet">отозвать согласие на обработку персональных данных в любой момент, направив письменное обращение Оператору.</li>
			</ul>

			<h2 class="section__title">5. Сроки хранения и защита данных</h2>
			<p>Персональные данные обрабатываются и хранятся в течение срока, необходимого для достижения целей обработки, но не более {{срок хранения}} с момента последнего обращения, либо до момента отзыва согласия субъектом персональных данных.</p>
			<p>Оператор принимает организационные и технические меры для защиты персональных данных от неправомерного или случайного доступа, уничтожения, изменения и распространения.</p>

			<h2 class="section__title">6. Контакты оператора</h2>
			<p>По всем вопросам, связанным с обработкой персональных данных, вы можете обратиться к Оператору:</p>
			<ul class="about-block__bullets">
				<li class="about-block__bullet"><strong>Название:</strong> {{название салона}}</li>
				<li class="about-block__bullet"><strong>Адрес:</strong> {{адрес}}</li>
				<li class="about-block__bullet"><strong>Email:</strong> {{email}}</li>
				<li class="about-block__bullet"><strong>Телефон:</strong> {{телефон}}</li>
			</ul>

			<p class="text-caption" style="margin-top: var(--space-6)">Дата последнего обновления: {{дата обновления}}</p>

		</div>
	</section>

</main>

<?php include ROOT . 'templates/partials/footer.tpl'; ?>
