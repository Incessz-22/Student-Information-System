<?php
require_once __DIR__ . '/bootstrap.php';

if (is_logged_in()) {
    // Already logged in — go straight to dashboard
    role_redirect();
    exit;
}

// Not logged in — show the landing page
include __DIR__ . '/landing.html';
