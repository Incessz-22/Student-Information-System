<?php
// Central application loader.
// This file replaces the old config.php + bootstrap.php split.
// Every page includes this once; session and constants are set here first.

if (!defined('PUPITECH_ROOT')) {
    define('PUPITECH_ROOT', __DIR__);
}

// Database constants
define('BASE_PATH', '');
define('DB_HOST',    '127.0.0.1');
define('DB_NAME',    'pupitech_sis');
define('DB_USER',    'root');
define('DB_PASS',    '');
define('DB_CHARSET', 'utf8mb4');

// Session — must run before any output and before requires ─
// 'secure' auto-detects HTTPS so the cookie is HTTPS-only in production.
if (session_status() === PHP_SESSION_NONE) {
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'domain'   => '',
        'secure'   => isset($_SERVER['HTTPS']),
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}

// Error handling — never expose raw errors to users
ini_set('display_errors', '0');
error_reporting(E_ALL);
ini_set('log_errors', '1');

// Core includes
require_once PUPITECH_ROOT . '/includes/db.php';
require_once PUPITECH_ROOT . '/includes/domain.php';
require_once PUPITECH_ROOT . '/includes/auth.php';
require_once PUPITECH_ROOT . '/includes/workflow.php';
require_once PUPITECH_ROOT . '/includes/academic.php';
require_once PUPITECH_ROOT . '/includes/bin.php';
require_once PUPITECH_ROOT . '/includes/grades.php';
require_once PUPITECH_ROOT . '/includes/transcript.php';
require_once PUPITECH_ROOT . '/includes/stats.php';

// URL helpers
function url(string $path = ''): string {
    return BASE_PATH . '/' . ltrim($path, '/');
}

function redirect(string $path): void {
    header('Location: ' . url($path));
    exit;
}
