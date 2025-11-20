<?php

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

echo "=== ACTUALIZAR WALLETS DE USUARIOS ===" . PHP_EOL . PHP_EOL;

// Obtener wallets configuradas en Ganache
$ganacheWallets = config('blockchain.ganache_wallets', []);

echo "Wallets disponibles en configuración: " . count($ganacheWallets) . PHP_EOL;
echo str_repeat('=', 80) . PHP_EOL;

// Filtrar solo wallets válidas (no placeholders)
$validWallets = array_filter($ganacheWallets, function($wallet) {
    return !str_contains($wallet['address'], 'YOUR_GANACHE');
});

echo "Wallets válidas (sin placeholders): " . count($validWallets) . PHP_EOL;
foreach ($validWallets as $index => $wallet) {
    echo "  " . ($index + 1) . ". " . $wallet['address'] . PHP_EOL;
}
echo str_repeat('=', 80) . PHP_EOL . PHP_EOL;

// Obtener usuarios
$users = \App\Models\User::all();

echo "Usuarios en base de datos: " . $users->count() . PHP_EOL;
echo str_repeat('-', 80) . PHP_EOL;

$walletIndex = 0;
foreach ($users as $user) {
    echo PHP_EOL . "Usuario ID {$user->id}: {$user->name} ({$user->email})" . PHP_EOL;
    echo "  Wallet actual: " . ($user->wallet_address ?? 'SIN WALLET') . PHP_EOL;

    if ($walletIndex < count($validWallets)) {
        $newWallet = array_values($validWallets)[$walletIndex];

        // Actualizar usuario con nueva wallet
        $user->wallet_address = $newWallet['address'];
        $user->wallet_private_key = str_replace('0x', '', $newWallet['private_key']);
        $user->save();

        echo "  ✓ ACTUALIZADO a: " . $newWallet['address'] . PHP_EOL;
        $walletIndex++;
    } else {
        echo "  ✗ No hay más wallets disponibles para asignar" . PHP_EOL;
    }
}

echo PHP_EOL . str_repeat('=', 80) . PHP_EOL;
echo "RESUMEN:" . PHP_EOL;
echo "  - Usuarios actualizados: " . $walletIndex . PHP_EOL;
echo "  - Wallets restantes: " . (count($validWallets) - $walletIndex) . PHP_EOL;
echo str_repeat('=', 80) . PHP_EOL;
