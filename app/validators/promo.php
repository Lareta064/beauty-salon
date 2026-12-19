<?php

/**
 * Validator: promo data (admin).
 * Возвращает массив ошибок — пустой, если данные валидны.
 */

function validatePromoData(array $post): array
{
    $errors = [];

    $title = trim($post['title'] ?? '');
    $len   = mb_strlen($title);
    if ($len < 2) {
        $errors['title'] = 'Укажите название акции (мин. 2 символа)';
    } elseif ($len > 200) {
        $errors['title'] = 'Название слишком длинное (макс. 200 символов)';
    }

    $badge = trim($post['badge_text'] ?? '');
    if (mb_strlen($badge) > 50) {
        $errors['badge_text'] = 'Бейдж слишком длинный (макс. 50 символов)';
    }

    $text    = trim($post['text'] ?? '');
    $textLen = mb_strlen($text);
    if ($textLen < 5) {
        $errors['text'] = 'Текст слишком короткий (мин. 5 символов)';
    } elseif ($textLen > 1000) {
        $errors['text'] = 'Текст слишком длинный (макс. 1000 символов)';
    }

    $cta = trim($post['cta_text'] ?? '');
    if (mb_strlen($cta) > 100) {
        $errors['cta_text'] = 'Текст кнопки слишком длинный (макс. 100 символов)';
    }

    $sortOrderRaw = $post['sort_order'] ?? '0';
    if (!is_numeric($sortOrderRaw)) {
        $errors['sort_order'] = 'Порядок сортировки должен быть числом';
    }

    return $errors;
}
