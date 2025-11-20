<?php

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

use App\Services\Blockchain\BlockchainService;

echo "=== VERIFICAR FONDOS DE USUARIOS ===" . PHP_EOL . PHP_EOL;

$blockchain = new BlockchainService();
$users = \App\Models\User::whereNotNull('wallet_address')->get();

foreach ($users as $user) {
    echo "Usuario: {$user->name}" . PHP_EOL;
    echo "Email: {$user->email}" . PHP_EOL;
    echo "Wallet: {$user->wallet_address}" . PHP_EOL;

    try {
        $balanceWei = $blockchain->getBalance($user->wallet_address);
        $balanceEth = $blockchain->weiToEther($balanceWei);

        echo "Balance: " . number_format((float)$balanceEth, 4) . " ETH" . PHP_EOL;

        if ((float)$balanceEth > 10.0) {
            echo "✓ Fondos suficientes" . PHP_EOL;
        } else {
            echo "⚠️  ADVERTENCIA: Fondos bajos" . PHP_EOL;
        }

    } catch (\Exception $e) {
        echo "❌ Error: " . $e->getMessage() . PHP_EOL;
    }

    echo str_repeat('-', 60) . PHP_EOL;
}
