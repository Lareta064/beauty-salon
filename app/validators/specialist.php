<?php

/**
 * Validator: specialist data (admin).
 * Возвращает массив ошибок — пустой, если данные валидны.
 */

function validateSpecialistData(array $post): array
{
    $errors = [];

    $name = trim($post['name'] ?? '');
    $nameLen = mb_strlen($name);
    if ($nameLen < 2) {
        $errors['name'] = 'Введите имя мастера (мин. 2 символа)';
    } elseif ($nameLen > 100) {
        $errors['name'] = 'Имя слишком длинное (макс. 100 символов)';
    }

    $role = trim($post['role'] ?? '');
    $roleLen = mb_strlen($role);
    if ($roleLen < 2) {
        $errors['role'] = 'Укажите роль (например, «Врач-косметолог»)';
    } elseif ($roleLen > 100) {
        $errors['role'] = 'Роль слишком длинная (макс. 100 символов)';
    }

    $expRaw = $post['experience_years'] ?? '';
    if ($expRaw === '' || !is_numeric($expRaw) || (int)$expRaw < 0) {
        $errors['experience_years'] = 'Укажите опыт в годах (целое число ≥ 0)';
    } elseif ((int)$expRaw > 70) {
        $errors['experience_years'] = 'Опыт слишком большой — проверьте значение';
    }

    $bio = trim($post['bio'] ?? '');
    if (mb_strlen($bio) > 2000) {
        $errors['bio'] = 'Биография слишком длинная (макс. 2000 символов)';
    }

    $sortOrderRaw = $post['sort_order'] ?? '0';
    if (!is_numeric($sortOrderRaw)) {
        $errors['sort_order'] = 'Порядок сортировки должен быть числом';
    }

    return $errors;
}
