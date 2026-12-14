<?php

$pdo          = getDB();
$productCount = (int)$pdo->query('SELECT COUNT(*) FROM products')->fetchColumn();

renderTemplate('pages/admin/dashboard.tpl', [
    'productCount' => $productCount,
]);
