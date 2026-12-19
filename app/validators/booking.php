<?php

/**
 * Validator: booking form (public /booking POST).
 * Возвращает массив ошибок — пустой, если данные валидны.
 *
 * Поля:
 *   name     — обязательно, 2–100 символов
 *   phone    — обязательно, 11 цифр российского формата (→ +7XXXXXXXXXX)
 *   service_id — опционально, если задано — существующая видимая услуга
 *   comment  — опционально, до 1000 символов
 *   consent  — обязательный чекбокс
 */

function validateBookingData(array $post): array
{
    $errors = [];

    $name = trim($post['name'] ?? '');
    $nameLen = mb_strlen($name);
    if ($nameLen < 2) {
        $errors['name'] = 'Укажите имя';
    } elseif ($nameLen > 100) {
        $errors['name'] = 'Имя слишком длинное (макс. 100 символов)';
    }

    $phoneNormalized = normalizePhone($post['phone'] ?? '');
    if ($phoneNormalized === null) {
        $errors['phone'] = 'Укажите корректный номер телефона';
    }

    $serviceIdRaw = $post['service_id'] ?? '';
    if ($serviceIdRaw !== '' && $serviceIdRaw !== null) {
        if (!is_numeric($serviceIdRaw) || (int)$serviceIdRaw <= 0) {
            $errors['service_id'] = 'Некорректный выбор услуги';
        } else {
            $service = getServiceById((int)$serviceIdRaw);
            if (!$service || (int)$service['is_visible'] !== 1) {
                $errors['service_id'] = 'Услуга недоступна';
            }
        }
    }

    $masterIdRaw = $post['master_id'] ?? '';
    if ($masterIdRaw !== '' && $masterIdRaw !== null) {
        if (!is_numeric($masterIdRaw) || (int)$masterIdRaw <= 0) {
            $errors['master_id'] = 'Некорректный выбор мастера';
        } else {
            $master = getSpecialistById((int)$masterIdRaw);
            if (!$master || (int)$master['is_visible'] !== 1) {
                $errors['master_id'] = 'Мастер недоступен';
            }
        }
    }

    $comment = trim($post['comment'] ?? '');
    if (mb_strlen($comment) > 1000) {
        $errors['comment'] = 'Комментарий слишком длинный (макс. 1000 символов)';
    }

    if (empty($post['consent'])) {
        $errors['consent'] = 'Необходимо согласие на обработку персональных данных';
    }

    return $errors;
}

/**
 * Нормализует телефон до формата +7XXXXXXXXXX.
 * Возвращает null, если номер невалиден.
 *
 * Правила:
 *   - только цифры из ввода
 *   - 11 цифр, начинающиеся с 7 или 8 → +7XXXXXXXXXX
 *   - 10 цифр, начинающиеся с 9 → +79XXXXXXXXX
 */
function normalizePhone(string $raw): ?string
{
    $digits = preg_replace('/\D+/', '', $raw);

    if ($digits === '' || $digits === null) {
        return null;
    }

    if (strlen($digits) === 11 && ($digits[0] === '7' || $digits[0] === '8')) {
        return '+7' . substr($digits, 1);
    }

    if (strlen($digits) === 10 && $digits[0] === '9') {
        return '+7' . $digits;
    }

    return null;
}
