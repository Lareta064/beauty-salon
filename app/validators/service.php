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

    $categoryIdRaw = $post['category_id'] ?? '';
    if ($categoryIdRaw !== '' && $categoryIdRaw !== null) {
        if (!is_numeric($categoryIdRaw) || (int)$categoryIdRaw <= 0) {
            $errors['category_id'] = 'Некорректная категория';
        } else {
            $category = getCategoryById((int)$categoryIdRaw);
            if (!$category) {
                $errors['category_id'] = 'Категория не найдена';
            }
        }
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
