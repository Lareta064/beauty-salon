<?php
$pageTitle      = 'Акции';
$activeNav      = 'promos';
$topbarTitle    = 'Акции и спецпредложения';
$topbarSubtitle = count($promos) . ' акций в базе';
include ROOT . 'templates/partials/admin-header.tpl';
?>

			<div class="admin__page-header">
				<div></div>
				<div class="row">
					<a href="<?= HOST ?>admin/promos/create" class="btn btn--primary">
						<svg class="btn__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
						Добавить акцию
					</a>
				</div>
			</div>

			<?php if (empty($promos)): ?>
				<div class="alert alert--info" role="status">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg>
					<div class="alert__content">
						<div class="alert__title">Акций ещё нет</div>
						<div class="alert__text">Нажмите «Добавить акцию», чтобы опубликовать первую.</div>
					</div>
				</div>
			<?php else: ?>
				<div class="table-wrap">
					<table class="table">
						<thead>
							<tr>
								<th scope="col">Фото</th>
								<th scope="col">Название</th>
								<th scope="col">Бейдж</th>
								<th scope="col">Текст</th>
								<th scope="col">Порядок</th>
								<th scope="col">Статус</th>
								<th scope="col" class="text-right">Действия</th>
							</tr>
						</thead>
						<tbody>
							<?php foreach ($promos as $pr): ?>
								<?php
								$text      = (string)$pr['text'];
								$textShort = mb_strlen($text) > 80 ? mb_substr($text, 0, 80) . '…' : $text;
								?>
								<tr>
									<td>
										<?php if (!empty($pr['image'])): ?>
											<span class="avatar avatar--sm avatar--square" aria-hidden="true">
												<img src="<?= HOST ?>uploads/promos/<?= e($pr['image']) ?>" alt="">
											</span>
										<?php else: ?>
											<span class="avatar avatar--sm avatar--square placeholder--chocolate" aria-hidden="true"></span>
										<?php endif; ?>
									</td>
									<td class="table__name"><?= e($pr['title']) ?></td>
									<td><?= e($pr['badge_text']) ?></td>
									<td title="<?= e($text) ?>"><?= e($textShort) ?></td>
									<td><?= (int)$pr['sort_order'] ?></td>
									<td>
										<?php if ((int)$pr['is_active'] === 1): ?>
											<span class="badge badge--success">Активна</span>
										<?php else: ?>
											<span class="badge badge--warning">Скрыта</span>
										<?php endif; ?>
									</td>
									<td class="table__actions">
										<a href="<?= HOST ?>admin/promos/<?= (int)$pr['id'] ?>/edit"
										   class="btn btn--sm btn--ghost" aria-label="Редактировать">
											<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.1 2.1 0 1 1 3 3L12 15l-4 1 1-4z"/></svg>
										</a>
										<form action="<?= HOST ?>admin/promos/<?= (int)$pr['id'] ?>/delete"
										      method="post"
										      onsubmit="return confirm('Удалить акцию «<?= e(addslashes($pr['title'])) ?>»?')">
											<button type="submit" class="btn btn--sm btn--ghost" aria-label="Удалить">
												<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="3 6 5 6 21 6"/><path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6M10 11v6M14 11v6M9 6V4a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v2"/></svg>
											</button>
										</form>
									</td>
								</tr>
							<?php endforeach; ?>
						</tbody>
					</table>
				</div>
			<?php endif; ?>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
