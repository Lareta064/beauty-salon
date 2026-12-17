<?php
$pageTitle      = 'Мастера';
$activeNav      = 'specialists';
$topbarTitle    = 'Мастера';
$topbarSubtitle = count($specialists) . ' мастеров в команде';
include ROOT . 'templates/partials/admin-header.tpl';
?>

			<div class="admin__page-header">
				<div></div>
				<div class="row">
					<a href="<?= HOST ?>admin/specialists/create" class="btn btn--primary">
						<svg class="btn__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
						Добавить мастера
					</a>
				</div>
			</div>

			<?php if (empty($specialists)): ?>
				<div class="alert alert--info" role="status">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg>
					<div class="alert__content">
						<div class="alert__title">Мастеров ещё нет</div>
						<div class="alert__text">Нажмите «Добавить мастера», чтобы завести первого.</div>
					</div>
				</div>
			<?php else: ?>
				<div class="table-wrap">
					<table class="table">
						<thead>
							<tr>
								<th scope="col" class="table__col-thumb"></th>
								<th scope="col">Имя</th>
								<th scope="col">Роль</th>
								<th scope="col">Опыт</th>
								<th scope="col">Статус</th>
								<th scope="col" class="text-right">Действия</th>
							</tr>
						</thead>
						<tbody>
							<?php foreach ($specialists as $sp): ?>
								<tr>
									<td>
										<?php if (!empty($sp['photo'])): ?>
											<span class="avatar avatar--sm avatar--square" aria-hidden="true">
												<img src="<?= HOST ?>uploads/specialists/<?= e($sp['photo']) ?>" alt="">
											</span>
										<?php else: ?>
											<span class="avatar avatar--sm avatar--square placeholder--sand" aria-hidden="true"></span>
										<?php endif; ?>
									</td>
									<td class="table__name"><?= e($sp['name']) ?></td>
									<td><?= e($sp['role']) ?></td>
									<td><?= (int)$sp['experience_years'] ?> лет</td>
									<td>
										<?php if ((int)$sp['is_visible'] === 1): ?>
											<span class="badge badge--success">Активен</span>
										<?php else: ?>
											<span class="badge badge--warning">Скрыт</span>
										<?php endif; ?>
									</td>
									<td class="table__actions">
										<a href="<?= HOST ?>admin/specialists/<?= (int)$sp['id'] ?>/edit"
										   class="btn btn--sm btn--ghost" aria-label="Редактировать">
											<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.1 2.1 0 1 1 3 3L12 15l-4 1 1-4z"/></svg>
										</a>
										<form action="<?= HOST ?>admin/specialists/<?= (int)$sp['id'] ?>/delete"
										      method="post"
										      onsubmit="return confirm('Удалить мастера «<?= e(addslashes($sp['name'])) ?>»?')">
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
