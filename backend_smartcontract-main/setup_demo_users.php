<?php

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

echo "=== CONFIGURAR USUARIOS DE DEMO ===" . PHP_EOL . PHP_EOL;

// Obtener wallets configuradas
$ganacheWallets = config('blockchain.ganache_wallets', []);

// Filtrar solo wallets válidas
$validWallets = array_filter($ganacheWallets, function($wallet) {
    return !str_contains($wallet['address'], 'YOUR_GANACHE');
});

if (count($validWallets) < 2) {
    echo "❌ ERROR: Necesitas al menos 2 wallets configuradas correctamente" . PHP_EOL;
    echo "Por favor, edita config/blockchain.php y agrega tus wallets reales de Ganache" . PHP_EOL;
    echo "Consulta GUIA_CONFIGURAR_WALLETS.md para más información" . PHP_EOL;
    exit(1);
}

$validWallets = array_values($validWallets);

echo "Wallets válidas encontradas: " . count($validWallets) . PHP_EOL;
echo str_repeat('=', 80) . PHP_EOL . PHP_EOL;

// USUARIO 1: PROPIETARIO (Angela)
echo "PROPIETARIO (Usuario para demostración):" . PHP_EOL;
echo str_repeat('-', 80) . PHP_EOL;

$propietario = \App\Models\User::find(1); // Angela
if ($propietario) {
    echo "Usuario encontrado: {$propietario->name} ({$propietario->email})" . PHP_EOL;
    echo "Wallet anterior: " . ($propietario->wallet_address ?? 'SIN WALLET') . PHP_EOL;

    // Asignar Wallet 1
    $propietario->wallet_address = $validWallets[0]['address'];
    $propietario->wallet_private_key = str_replace('0x', '', $validWallets[0]['private_key']);
    $propietario->save();

    echo "✓ Nueva wallet asignada: " . $validWallets[0]['address'] . PHP_EOL;
} else {
    echo "❌ No se encontró usuario con ID 1" . PHP_EOL;
}

echo PHP_EOL;

// USUARIO 2: CLIENTE
echo "CLIENTE (Usuario para demostración):" . PHP_EOL;
echo str_repeat('-', 80) . PHP_EOL;

// Intentar encontrar un usuario cliente (ID 3 o 6)
$cliente = \App\Models\User::find(3); // Test User 2
if (!$cliente) {
    $cliente = \App\Models\User::find(6); // Camila
}

if ($cliente) {
    echo "Usuario encontrado: {$cliente->name} ({$cliente->email})" . PHP_EOL;
    echo "Wallet anterior: " . ($cliente->wallet_address ?? 'SIN WALLET') . PHP_EOL;

    // Asignar Wallet 2
    $cliente->wallet_address = $validWallets[1]['address'];
    $cliente->wallet_private_key = str_replace('0x', '', $validWallets[1]['private_key']);
    $cliente->save();

    echo "✓ Nueva wallet asignada: " . $validWallets[1]['address'] . PHP_EOL;
} else {
    echo "❌ No se encontró usuario cliente (IDs 3 o 6)" . PHP_EOL;
}

echo PHP_EOL;
echo str_repeat('=', 80) . PHP_EOL;
echo "RESUMEN DE CONFIGURACIÓN:" . PHP_EOL;
echo str_repeat('=', 80) . PHP_EOL . PHP_EOL;

// Verificar todos los usuarios
$allUsers = \App\Models\User::all();

foreach ($allUsers as $user) {
    $role = ($user->id === 1) ? '👨‍💼 PROPIETARIO (DEMO)' :
            (($user->id === 3 || $user->id === 6) ? '👤 CLIENTE (DEMO)' : '👥 Otro usuario');

    echo "{$role}" . PHP_EOL;
    echo "  ID: {$user->id}" . PHP_EOL;
    echo "  Nombre: {$user->name}" . PHP_EOL;
    echo "  Email: {$user->email}" . PHP_EOL;
    echo "  Wallet: " . ($user->wallet_address ?? 'SIN WALLET') . PHP_EOL;
    echo PHP_EOL;
}

echo str_repeat('=', 80) . PHP_EOL;
echo "SIGUIENTE PASO:" . PHP_EOL;
echo "  1. Ejecuta: php check_balances.php" . PHP_EOL;
echo "  2. Verifica que los usuarios de demo tengan fondos (100 ETH cada uno)" . PHP_EOL;
echo "  3. Prueba crear un contrato desde Flutter" . PHP_EOL;
echo str_repeat('=', 80) . PHP_EOL;
