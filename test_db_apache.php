<?php
require_once __DIR__ . '/bootstrap.php';
$pdo = db();
echo "Connected DB: " . $pdo->query("SELECT DATABASE()")->fetchColumn() . "\n";
echo "Columns in student_profiles:\n";
foreach ($pdo->query("DESCRIBE student_profiles")->fetchAll() as $col) {
    echo "  " . $col['Field'] . " (" . $col['Type'] . ")\n";
}
