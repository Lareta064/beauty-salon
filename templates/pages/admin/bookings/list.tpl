<?php
$pageTitle      = 'Заявки';
$activeNav      = 'bookings';
$topbarTitle    = 'Заявки клиентов';
$topbarSubtitle = (int)$statusCounts['all'] . ' заявок всего';
include ROOT . 'templates/partials/admin-header.tpl';

$buildUrl = static function (?string $slug): string {
    return HOST . 'admin/bookings' . ($slug !== null ? '?' . http_build_query(['status' => $slug]) : '');
};

$tabs = [
    ['slug' => null,         'label' => 'Все',        'count' => (int)$statusCounts['all']],
    ['slug' => 'new',        'label' => 'Новые',      'count' => (int)$statusCounts['new']],
    ['slug' => 'handled',    'label' => 'Обработаны', 'count' => (int)$statusCounts['handled']],
    ['slug' => 'cancelled',  'label' => 'Отменены',   'count' => (int)$statusCounts['cancelled']],
];

$badgeClass = [
    'new'       => 'badge--warning',
    'handled'   => 'badge--success',
    'cancelled' => 'badge--error',
];
?>

			<section class="band-tinted" aria-label="Фильтры">
				<div class="container">
					<div class="catalog-filters">
						<span class="catalog-filters__label">Статус:</span>
						<div class="tabs tabs--pills catalog-filters__group">
							<div class="tabs__list" role="tablist" aria-label="Статус заявки">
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

			<?php if (empty($bookings)): ?>
				<div class="alert alert--info" role="status">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg>
					<div class="alert__content">
						<div class="alert__title"><?= $activeStatus === null ? 'Заявок пока нет' : 'Заявок в этом статусе нет' ?></div>
						<div class="alert__text"><?= $activeStatus === null ? 'Новые заявки с сайта будут появляться здесь.' : 'Выберите другой статус выше.' ?></div>
					</div>
				</div>
			<?php else: ?>
				<div class="table-wrap">
					<table class="table">
						<thead>
							<tr>
								<th scope="col">Дата / время</th>
								<th scope="col">Имя</th>
								<th scope="col">Телефон</th>
								<th scope="col">Услуга</th>
								<th scope="col">Мастер</th>
								<th scope="col">Комментарий</th>
								<th scope="col">Статус</th>
								<th scope="col" class="text-right">Действия</th>
							</tr>
						</thead>
						<tbody>
							<?php foreach ($bookings as $booking): ?>
								<?php
								$dateStr = date('d.m.Y · H:i', strtotime($booking['created_at']));
								$status  = (string)$booking['status'];
								$badge   = $badgeClass[$status] ?? 'badge--warning';
								$label   = $statusLabels[$status] ?? $status;
								?>
								<tr>
									<td><strong><?= e($dateStr) ?></strong></td>
									<td class="table__name"><?= e($booking['name']) ?></td>
									<td><a href="tel:<?= e(preg_replace('~[^\d+]~', '', $booking['phone'])) ?>"><?= e($booking['phone']) ?></a></td>
									<td>
										<?php if (!empty($booking['service_title'])): ?>
											<?= e($booking['service_title']) ?>
										<?php else: ?>
											<span class="text-caption">—</span>
										<?php endif; ?>
									</td>
									<td>
										<?php if (!empty($booking['master_name'])): ?>
											<?= e($booking['master_name']) ?>
										<?php else: ?>
											<span class="text-caption">—</span>
										<?php endif; ?>
									</td>
									<td>
										<?php if (!empty($booking['comment'])): ?>
											<?= e($booking['comment']) ?>
										<?php else: ?>
											<span class="text-caption">—</span>
										<?php endif; ?>
									</td>
									<td>
										<span class="badge <?= e($badge) ?>"><?= e($label) ?></span>
									</td>
									<td class="table__actions">
										<?php if ($status === 'new'): ?>
											<form action="<?= HOST ?>admin/bookings/<?= (int)$booking['id'] ?>/status" method="post" style="display:inline">
												<input type="hidden" name="status" value="handled">
												<button type="submit" class="btn btn--sm btn--sage">Обработать</button>
											</form>
											<form action="<?= HOST ?>admin/bookings/<?= (int)$booking['id'] ?>/status" method="post" style="display:inline"
											      onsubmit="return confirm('Отменить заявку «<?= e(addslashes($booking['name'])) ?>»?')">
												<input type="hidden" name="status" value="cancelled">
												<button type="submit" class="btn btn--sm btn--ghost">Отменить</button>
											</form>
										<?php elseif ($status === 'handled'): ?>
											<form action="<?= HOST ?>admin/bookings/<?= (int)$booking['id'] ?>/status" method="post" style="display:inline"
											      onsubmit="return confirm('Отменить заявку «<?= e(addslashes($booking['name'])) ?>»?')">
												<input type="hidden" name="status" value="cancelled">
												<button type="submit" class="btn btn--sm btn--ghost">Отменить</button>
											</form>
										<?php else: /* cancelled */ ?>
											<form action="<?= HOST ?>admin/bookings/<?= (int)$booking['id'] ?>/status" method="post" style="display:inline">
												<input type="hidden" name="status" value="new">
												<button type="submit" class="btn btn--sm btn--ghost">Вернуть в новые</button>
											</form>
										<?php endif; ?>
									</td>
								</tr>
							<?php endforeach; ?>
						</tbody>
					</table>
				</div>
			<?php endif; ?>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
