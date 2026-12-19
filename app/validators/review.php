<?php

/**
 * Validator: review data (admin).
 * Возвращает массив ошибок — пустой, если данные валидны.
 */

function validateReviewData(array $post): array
{
    $errors = [];

    $authorName = trim($post['author_name'] ?? '');
    $len = mb_strlen($authorName);
    if ($len < 2) {
        $errors['author_name'] = 'Укажите имя автора (мин. 2 символа)';
    } elseif ($len > 100) {
        $errors['author_name'] = 'Имя слишком длинное (макс. 100 символов)';
    }

    $authorInitials = trim($post['author_initials'] ?? '');
    $initLen = mb_strlen($authorInitials);
    if ($initLen < 1) {
        $errors['author_initials'] = 'Укажите инициалы (например «АП»)';
    } elseif ($initLen > 4) {
        $errors['author_initials'] = 'Инициалы слишком длинные (макс. 4 символа)';
    }

    $text = trim($post['text'] ?? '');
    $textLen = mb_strlen($text);
    if ($textLen < 10) {
        $errors['text'] = 'Текст слишком короткий (мин. 10 символов)';
    } elseif ($textLen > 1000) {
        $errors['text'] = 'Текст слишком длинный (макс. 1000 символов)';
    }

    $serviceMention = trim($post['service_mention'] ?? '');
    if (mb_strlen($serviceMention) > 100) {
        $errors['service_mention'] = 'Название услуги слишком длинное (макс. 100 символов)';
    }

    $sortOrderRaw = $post['sort_order'] ?? '0';
    if (!is_numeric($sortOrderRaw)) {
        $errors['sort_order'] = 'Порядок сортировки должен быть числом';
    }

    return $errors;
}
