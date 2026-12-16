<?php

/**
 * Validator: service data (admin).
 * Возвращает массив ошибок — пустой, если данные валидны.
 */

function validateServiceData(array $post): array
{
    $errors = [];

    $title = trim($post['title'] ?? '');
    if ($title === '') {
        $errors['title'] = 'Введите название услуги';
    } elseif (mb_strlen($title) > 200) {
        $errors['title'] = 'Название слишком длинное (макс. 200 символов)';
    }

    $category = trim($post['category'] ?? '');
    if (mb_strlen($category) > 100) {
        $errors['category'] = 'Название категории слишком длинное (макс. 100 символов)';
    }

    $priceFromRaw = $post['price_from'] ?? '';
    if ($priceFromRaw === '' || !is_numeric($priceFromRaw) || (int)$priceFromRaw < 0) {
        $errors['price_from'] = 'Введите корректную цену (целое число ≥ 0)';
    }

    $durationRaw = $post['duration_min'] ?? '';
    if ($durationRaw === '' || !is_numeric($durationRaw) || (int)$durationRaw < 0) {
        $errors['duration_min'] = 'Введите корректную длительность в минутах (≥ 0)';
    }

    $sortOrderRaw = $post['sort_order'] ?? '0';
    if (!is_numeric($sortOrderRaw)) {
        $errors['sort_order'] = 'Порядок сортировки должен быть числом';
    }

    return $errors;
}
