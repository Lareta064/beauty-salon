<?php

require ROOT . 'app/models/product.php';
require ROOT . 'app/models/product-image.php';
require ROOT . 'app/services/image-upload.php';

$adminSection = $segments[1] ?? 'dashboard';

match ($adminSection) {
    'products' => require ROOT . 'app/controllers/admin/products.php',
    default    => require ROOT . 'app/controllers/admin/dashboard.php',
};
