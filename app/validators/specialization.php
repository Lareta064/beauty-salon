<?php

/**
 * Validator: specialization data (admin).
 * Возвращает массив ошибок — пустой, если данные валидны.
 */

function validateSpecializationData(array $post): array
{
    $errors = [];

    $name = trim($post['name'] ?? '');
    $nameLen = mb_strlen($name);
    if ($nameLen < 2) {
        $errors['name'] = 'Введите название специализации (мин. 2 символа)';
    } elseif ($nameLen > 100) {
        $errors['name'] = 'Название слишком длинное (макс. 100 символов)';
    }

    $sortOrderRaw = $post['sort_order'] ?? '0';
    if (!is_numeric($sortOrderRaw)) {
        $errors['sort_order'] = 'Порядок сортировки должен быть числом';
    }

    return $errors;
}
