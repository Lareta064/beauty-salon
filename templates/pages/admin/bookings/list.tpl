<?php
$pageTitle      = 'Заявки';
$activeNav      = 'bookings';
$topbarTitle    = 'Заявки клиентов';
$topbarSubtitle = count($bookings) . ' заявок всего';
include ROOT . 'templates/partials/admin-header.tpl';
?>

			<?php if (empty($bookings)): ?>
				<div class="alert alert--info" role="status">
					<svg class="alert__icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg>
					<div class="alert__content">
						<div class="alert__title">Заявок пока нет</div>
						<div class="alert__text">Новые заявки с сайта будут появляться здесь.</div>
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
								<th scope="col">Комментарий</th>
							</tr>
						</thead>
						<tbody>
							<?php foreach ($bookings as $booking): ?>
								<?php
								$dateStr = date('d.m.Y · H:i', strtotime($booking['created_at']));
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
										<?php if (!empty($booking['comment'])): ?>
											<?= e($booking['comment']) ?>
										<?php else: ?>
											<span class="text-caption">—</span>
										<?php endif; ?>
									</td>
								</tr>
							<?php endforeach; ?>
						</tbody>
					</table>
				</div>
			<?php endif; ?>

<?php include ROOT . 'templates/partials/admin-footer.tpl'; ?>
