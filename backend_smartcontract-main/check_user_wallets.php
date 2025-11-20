<?php

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

echo "=== WALLETS DE USUARIOS ===" . PHP_EOL . PHP_EOL;

$users = \App\Models\User::select('id', 'name', 'email', 'wallet_address')->get();

foreach ($users as $user) {
    echo "ID: {$user->id}" . PHP_EOL;
    echo "Nombre: {$user->name}" . PHP_EOL;
    echo "Email: {$user->email}" . PHP_EOL;
    echo "Wallet: " . ($user->wallet_address ?? 'NULL') . PHP_EOL;
    echo str_repeat('-', 60) . PHP_EOL;
}
