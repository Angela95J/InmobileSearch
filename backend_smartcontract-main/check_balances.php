<?php

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

use App\Services\Blockchain\BlockchainService;

echo "=== VERIFICAR FONDOS EN GANACHE ===" . PHP_EOL . PHP_EOL;

$blockchain = new BlockchainService();

// Verificar conexión
try {
    echo "Probando conexión a Ganache..." . PHP_EOL;
    $connection = $blockchain->checkConnection();
    if ($connection['connected']) {
        echo "✓ Conectado a Ganache" . PHP_EOL;
        echo "  Network ID: " . $connection['network_id'] . PHP_EOL;
        echo "  Block Number: " . $connection['block_number'] . PHP_EOL;
    } else {
        echo "✗ No conectado: " . ($connection['error'] ?? 'Unknown error') . PHP_EOL;
        exit(1);
    }
    echo str_repeat('=', 80) . PHP_EOL . PHP_EOL;
} catch (\Exception $e) {
    echo "✗ Error de conexión: " . $e->getMessage() . PHP_EOL;
    exit(1);
}

// Obtener wallets configuradas
$ganacheWallets = config('blockchain.ganache_wallets', []);

// Filtrar solo wallets válidas
$validWallets = array_filter($ganacheWallets, function($wallet) {
    return !str_contains($wallet['address'], 'YOUR_GANACHE');
});

echo "Verificando fondos de wallets configuradas:" . PHP_EOL;
echo str_repeat('-', 80) . PHP_EOL;

foreach ($validWallets as $index => $wallet) {
    $address = $wallet['address'];

    try {
        $balanceWei = $blockchain->getBalance($address);
        $balanceEth = $blockchain->weiToEther($balanceWei);

        echo "Wallet " . ($index + 1) . ": " . $address . PHP_EOL;
        echo "  Balance: " . number_format($balanceEth, 4) . " ETH" . PHP_EOL;
        echo "  Wei: " . $balanceWei . PHP_EOL;

        if ($balanceEth < 1.0) {
            echo "  ⚠️  ADVERTENCIA: Fondos bajos (menos de 1 ETH)" . PHP_EOL;
        } else {
            echo "  ✓ Fondos suficientes" . PHP_EOL;
        }
        echo PHP_EOL;

    } catch (\Exception $e) {
        echo "Wallet " . ($index + 1) . ": " . $address . PHP_EOL;
        echo "  ✗ Error al obtener balance: " . $e->getMessage() . PHP_EOL;
        echo PHP_EOL;
    }
}

echo str_repeat('=', 80) . PHP_EOL;
echo "USUARIOS Y SUS WALLETS:" . PHP_EOL;
echo str_repeat('-', 80) . PHP_EOL;

$users = \App\Models\User::whereNotNull('wallet_address')->get();

foreach ($users as $user) {
    echo PHP_EOL . "Usuario: {$user->name} ({$user->email})" . PHP_EOL;
    echo "  Wallet: " . $user->wallet_address . PHP_EOL;

    try {
        $balanceWei = $blockchain->getBalance($user->wallet_address);
        $balanceEth = $blockchain->weiToEther($balanceWei);

        echo "  Balance: " . number_format($balanceEth, 4) . " ETH" . PHP_EOL;

        if ($balanceEth < 1.0) {
            echo "  ⚠️  ADVERTENCIA: Fondos bajos" . PHP_EOL;
        } else {
            echo "  ✓ Fondos suficientes" . PHP_EOL;
        }

    } catch (\Exception $e) {
        echo "  ✗ Error: " . $e->getMessage() . PHP_EOL;
    }
}

echo PHP_EOL . str_repeat('=', 80) . PHP_EOL;
