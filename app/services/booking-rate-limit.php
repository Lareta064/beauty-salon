<?php

/**
 * Rate-limit для POST /booking.
 * Хранит попытки в storage/logs/booking-rate-limit.json: { ip => [ts, ts, ...] }.
 * Окно 10 минут, лимит 3 заявки с одного IP.
 */

const BOOKING_RATE_LIMIT_MAX     = 3;
const BOOKING_RATE_LIMIT_WINDOW  = 600; // seconds

function bookingRateLimitPath(): string
{
    return ROOT . 'storage/logs/booking-rate-limit.json';
}

function loadBookingRateLimitState(): array
{
    $path = bookingRateLimitPath();
    if (!is_file($path)) {
        return [];
    }
    $raw = @file_get_contents($path);
    if ($raw === false || $raw === '') {
        return [];
    }
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

function saveBookingRateLimitState(array $state): void
{
    $path = bookingRateLimitPath();
    $dir  = dirname($path);
    if (!is_dir($dir)) {
        mkdir($dir, 0755, true);
    }
    file_put_contents($path, json_encode($state), LOCK_EX);
}

/**
 * Возвращает true, если IP ещё может отправить заявку.
 * Побочно чистит устаревшие записи этого IP.
 */
function checkBookingRateLimit(string $ip): bool
{
    $state = loadBookingRateLimitState();
    $now   = time();
    $cutoff = $now - BOOKING_RATE_LIMIT_WINDOW;

    $attempts = $state[$ip] ?? [];
    $attempts = array_values(array_filter($attempts, fn($ts) => $ts >= $cutoff));

    $state[$ip] = $attempts;
    saveBookingRateLimitState($state);

    return count($attempts) < BOOKING_RATE_LIMIT_MAX;
}

/**
 * Регистрирует успешную попытку отправки заявки.
 */
function recordBookingAttempt(string $ip): void
{
    $state = loadBookingRateLimitState();
    $attempts = $state[$ip] ?? [];
    $attempts[] = time();
    $state[$ip] = $attempts;
    saveBookingRateLimitState($state);
}
