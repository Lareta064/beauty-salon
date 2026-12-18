<?php
$pageTitle      = 'Обращения';
$activeNav      = 'inquiries';
$topbarTitle    = 'Обращения клиентов';
$topbarSubtitle = (int)$statusCounts['all'] . ' обращений всего';
include ROOT . 'templates/partials/admin-header.tpl';

$buildUrl = static function (?string $slug): string {
    return HOST . 'admin/inquiries' . ($slug !== null ? '?' . http_build_query(['status' => $slug]) : '');
};

$tabs = [
    ['slug' => null,      'label' => 'Все',        'count' => (int)$statusCounts['all']],
    ['slug' => 'new',     'label' => 'Новые',      'count' => (int)$statusCounts['new']],
    ['slug' => 'handled', 'label' => 'Обработаны', 'count' => (int)$statusCounts['handled']],
];

$badgeClass = [
    'new'     => 'badge--warning',
    'handled' => 'badge--success',
];
?>

			<section class="band-tinted" aria-label="Фильтры">
				<div class="container">
					<div class="catalog-filters">
						<span class="catalog-filters__label">Статус:</span>
						<div class="tabs tabs--pills catalog-filters__group">
							<div class="tabs__list" role="tablist" aria-label="Статус обращения">
								<?php foreach ($tabs as $tab): ?>
									<?php $isActive = $activeStatus === $tab['slug']; ?>
									<a href="<?= $buildUrl($tab['slug']) ?>"
									   role="tab"
									   aria-selected="<?= $isActive ? 'true' : 'false' ?>"
									   tabindex="<?= $isActive ? '0' : '-1' ?>"
									   class="tabs__tab"><?= e($tab['label']) ?> (<?= (int)$tab['count'] ?>)</a>
								<?php endforeach; ?>
							</div>
						</div>
					</div>
				</div>
			</section>

			<?php if (empty($inquiries)): ?>
				<div class="alert alert--info" role="status">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg>
					<div class="alert__content">
						<div class="alert__title"><?= $activeStatus === null ? 'Обращений пока нет' : 'Обращений в этом статусе нет' ?></div>
						<div class="alert__text"><?= $activeStatus === null ? 'Новые обращения с формы «Контакты» будут появляться здесь.' : 'Выберите другой статус выше.' ?></div>
					</div>
				</div>
			<?php else: ?>
				<div class="table-wrap">
					<table class="table">
						<thead>
							<tr>
								<th scope="col">Дата / время</th>
								<th scope="col">Имя</th>
								<th scope="col">Email</th>
								<th scope="col">Тема</th>
								<th scope="col">Сообщение</th>
								<th scope="col">Статус</th>
								<th scope="col" class="text-right">Действия</th>
							</tr>
						</thead>
						<tbody>
							<?php foreach ($inquiries as $inquiry): ?>
								<?php
								$dateStr = date('d.m.Y · H:i', strtotime($inquiry['created_at']));
								$status  = (string)$inquiry['status'];
								$badge   = $badgeClass[$status] ?? 'badge--warning';
								$label   = $statusLabels[$status] ?? $status;
								$msg     = (string)$inquiry['message'];
								$msgShort = mb_strlen($msg) > 80 ? mb_substr($msg, 0, 80) . '…' : $msg;
								?>
								<tr>
									<td><strong><?= e($dateStr) ?></strong></td>
									<td class="table__name"><?= e($inquiry['name']) ?></td>
									<td><a href="mailto:<?= e($inquiry['email']) ?>"><?= e($inquiry['email']) ?></a></td>
									<td>
										<?php if (!empty($inquiry['subject'])): ?>
											<?= e($inquiry['subject']) ?>
										<?php else: ?>
											<span class="text-caption">—</span>
										<?php endif; ?>
									</td>
									<td title="<?= e($msg) ?>"><?= e($msgShort) ?></td>
									<td>
										<span class="badge <?= e($badge) ?>"><?= e($label) ?></span>
									</td>
									<td class="table__actions">
										<?php if ($status === 'new'): ?>
											<form action="<?= HOST ?>admin/inquiries/<?= (int)$inquiry['id'] ?>/status" method="post" style="display:inline">
												<input type="hidden" name="status" value="handled">
												<button type="submit" class="btn btn--sm btn--sage">Обработать</button>
											</form>
										<?php else: /* handled */ ?>
											<form action="<?= HOST ?>admin/inquiries/<?= (int)$inquiry['id'] ?>/status" method="post" style="display:inline">
												<input type="hidden" name="status" value="new">
												<button type="submit" class="btn btn--sm btn--ghost">Вернуть в новые</button>
											</form>
										<?php endif; ?>
										<form action="<?= HOST ?>admin/inquiries/<?= (int)$inquiry['id'] ?>/delete" method="post" style="display:inline"
										      onsubmit="return confirm('Удалить обращение «<?= e(addslashes($inquiry['name'])) ?>»?')">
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
