<?php

function isAdmin(): bool
{
    return isset($_SESSION['is_admin']) && $_SESSION['is_admin'] === true;
}

function requireAuth(): void
{
    if (!isAdmin()) {
        header('Location: ' . HOST . 'admin/login');
        exit;
    }
}

function isUser(): bool
{
    return isset($_SESSION['user_id']) && (int)$_SESSION['user_id'] > 0;
}

function requireUser(): void
{
    if (!isUser()) {
        header('Location: ' . HOST . 'login');
        exit;
    }
}

function getCurrentUserId(): ?int
{
    return isUser() ? (int)$_SESSION['user_id'] : null;
}

