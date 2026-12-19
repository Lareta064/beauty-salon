<?php

/**
 * Admin site settings controller.
 *
 * URL-паттерны:
 *   /admin/settings — GET (форма) + POST (сохранение)
 */

require_once ROOT . 'app/models/settings.php';
require ROOT . 'app/validators/settings.php';

if (isPost()) {
    $errors = validateSettingsData($_POST);

    if (empty($errors)) {
        setSettings([
            'site_phone'    => trim($_POST['site_phone']    ?? ''),
            'site_email'    => trim($_POST['site_email']    ?? ''),
            'site_address'  => trim($_POST['site_address']  ?? ''),
            'site_hours'    => trim($_POST['site_hours']    ?? ''),
            'instagram_url' => trim($_POST['instagram_url'] ?? ''),
            'telegram_url'  => trim($_POST['telegram_url']  ?? ''),
        ]);
        setFlash('success', 'Настройки обновлены');
        redirectTo('admin/settings');
    }

    renderTemplate('pages/admin/settings/form.tpl', [
        'settings' => getAllSettings(),
        'errors'   => $errors,
        'input'    => $_POST,
    ]);
    return;
}

renderTemplate('pages/admin/settings/form.tpl', [
    'settings' => getAllSettings(),
    'errors'   => [],
    'input'    => [],
]);
