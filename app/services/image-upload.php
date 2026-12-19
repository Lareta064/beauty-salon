<?php

/**
 * Image upload service — для фото услуг.
 * Файлы сохраняются в uploads/services/
 */

const SERVICE_IMAGE_MAX_SIZE    = 5 * 1024 * 1024; // 5 MB
const SERVICE_IMAGE_DIR         = 'uploads/services/';
const SPECIALIST_IMAGE_DIR      = 'uploads/specialists/';
const PROMO_IMAGE_DIR           = 'uploads/promos/';

/**
 * Валидация загруженного файла.
 * Возвращает null — если ок, или строку с ошибкой.
 */
function validateUploadedImage(array $file): ?string
{
    if (($file['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
        return 'Файл не загружен';
    }

    if ($file['error'] !== UPLOAD_ERR_OK) {
        return 'Ошибка загрузки файла (код ' . (int)$file['error'] . ')';
    }

    if (($file['size'] ?? 0) <= 0) {
        return 'Файл пустой';
    }

    if ($file['size'] > SERVICE_IMAGE_MAX_SIZE) {
        return 'Файл слишком большой (максимум 5 МБ)';
    }

    $finfo = new finfo(FILEINFO_MIME_TYPE);
    $mime  = $finfo->file($file['tmp_name']);

    $allowed = ['image/jpeg', 'image/png'];
    if (!in_array($mime, $allowed, true)) {
        return 'Поддерживаются только JPG и PNG';
    }

    return null;
}

/**
 * Сохраняет файл в uploads/services/ с безопасным именем.
 * Возвращает имя сохранённого файла или false при ошибке.
 */
function saveServiceImage(array $file, int $serviceId): string|false
{
    $uploadDir = ROOT . SERVICE_IMAGE_DIR;

    if (!is_dir($uploadDir) && !mkdir($uploadDir, 0755, true) && !is_dir($uploadDir)) {
        return false;
    }

    $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    if (!in_array($ext, ['jpg', 'jpeg', 'png'], true)) {
        $ext = 'jpg';
    }

    $filename = 'service-' . $serviceId . '-' . bin2hex(random_bytes(6)) . '.' . $ext;
    $target   = $uploadDir . $filename;

    if (!move_uploaded_file($file['tmp_name'], $target)) {
        return false;
    }

    return $filename;
}

/**
 * Удаляет файл фото из uploads/services/
 */
function deleteServiceImageFile(?string $filename): void
{
    if ($filename === null || $filename === '') {
        return;
    }

    // Защита от выхода из каталога через ../
    $filename = basename($filename);

    $target = ROOT . SERVICE_IMAGE_DIR . $filename;
    if (is_file($target)) {
        @unlink($target);
    }
}

/**
 * Сохраняет файл в uploads/specialists/ с безопасным именем.
 * Возвращает имя сохранённого файла или false при ошибке.
 */
function saveSpecialistImage(array $file, int $specialistId): string|false
{
    $uploadDir = ROOT . SPECIALIST_IMAGE_DIR;

    if (!is_dir($uploadDir) && !mkdir($uploadDir, 0755, true) && !is_dir($uploadDir)) {
        return false;
    }

    $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    if (!in_array($ext, ['jpg', 'jpeg', 'png'], true)) {
        $ext = 'jpg';
    }

    $filename = 'specialist-' . $specialistId . '-' . bin2hex(random_bytes(6)) . '.' . $ext;
    $target   = $uploadDir . $filename;

    if (!move_uploaded_file($file['tmp_name'], $target)) {
        return false;
    }

    return $filename;
}

/**
 * Удаляет файл фото из uploads/specialists/
 */
function deleteSpecialistImageFile(?string $filename): void
{
    if ($filename === null || $filename === '') {
        return;
    }

    $filename = basename($filename);

    $target = ROOT . SPECIALIST_IMAGE_DIR . $filename;
    if (is_file($target)) {
        @unlink($target);
    }
}

/**
 * Сохраняет файл в uploads/promos/ с безопасным именем.
 * Возвращает имя сохранённого файла или false при ошибке.
 */
function savePromoImage(array $file, int $promoId): string|false
{
    $uploadDir = ROOT . PROMO_IMAGE_DIR;

    if (!is_dir($uploadDir) && !mkdir($uploadDir, 0755, true) && !is_dir($uploadDir)) {
        return false;
    }

    $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    if (!in_array($ext, ['jpg', 'jpeg', 'png'], true)) {
        $ext = 'jpg';
    }

    $filename = 'promo-' . $promoId . '-' . bin2hex(random_bytes(6)) . '.' . $ext;
    $target   = $uploadDir . $filename;

    if (!move_uploaded_file($file['tmp_name'], $target)) {
        return false;
    }

    return $filename;
}

/**
 * Удаляет файл фото из uploads/promos/
 */
function deletePromoImageFile(?string $filename): void
{
    if ($filename === null || $filename === '') {
        return;
    }

    $filename = basename($filename);

    $target = ROOT . PROMO_IMAGE_DIR . $filename;
    if (is_file($target)) {
        @unlink($target);
    }
}
