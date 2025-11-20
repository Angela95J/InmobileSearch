<?php

require __DIR__ . '/vendor/autoload.php';

use Illuminate\Support\Facades\DB;

// Bootstrap Laravel
$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

echo "═══════════════════════════════════════════════════════════\n";
echo "🔍 DIAGNÓSTICO DE ERROR DE APROBACIÓN DE CONTRATO\n";
echo "═══════════════════════════════════════════════════════════\n\n";

// Get contract ID 7
$contrato = \App\Models\Contrato::with(['user', 'inmueble.user'])->find(7);

if (!$contrato) {
    echo "❌ Contrato ID 7 no encontrado en la base de datos\n";
    exit(1);
}

echo "📄 INFORMACIÓN DEL CONTRATO (BD):\n";
echo "   ID: {$contrato->id}\n";
echo "   Estado BD: {$contrato->estado}\n";
echo "   Cliente Aprobado (BD): " . ($contrato->cliente_aprobado ? 'SI' : 'NO') . "\n";
echo "   Blockchain Address: {$contrato->blockchain_address}\n";
echo "   Cliente: {$contrato->user->name} (ID: {$contrato->user->id})\n";
echo "   Cliente Wallet: {$contrato->user->wallet_address}\n";
echo "   Propietario: {$contrato->inmueble->user->name} (ID: {$contrato->inmueble->user->id})\n";
echo "   Propietario Wallet: {$contrato->inmueble->user->wallet_address}\n\n";

// Connect to Ganache
$ganacheUrl = config('blockchain.ganache_url', 'http://127.0.0.1:7545');
$contractAddress = config('blockchain.contract_address');

echo "🔗 CONEXIÓN BLOCKCHAIN:\n";
echo "   Ganache URL: {$ganacheUrl}\n";
echo "   Contract Address: {$contractAddress}\n\n";

$web3 = new \Web3\Web3(new \Web3\Providers\HttpProvider(new \Web3\RequestManagers\HttpRequestManager($ganacheUrl)));

// Get tenant balance
echo "💰 BALANCE DEL CLIENTE (Camila):\n";
$tenantWallet = $contrato->user->wallet_address;
$web3->eth->getBalance($tenantWallet, function ($err, $balance) use ($tenantWallet) {
    if ($err) {
        echo "   ❌ Error al obtener balance: {$err->getMessage()}\n";
        return;
    }
    $balanceEth = bcdiv($balance->toString(), '1000000000000000000', 6);
    echo "   Wallet: {$tenantWallet}\n";
    echo "   Balance: {$balanceEth} ETH\n";
});

echo "\n";

// Get transaction count (nonce)
echo "🔢 NONCE DEL CLIENTE:\n";
$web3->eth->getTransactionCount($tenantWallet, 'latest', function ($err, $nonce) use ($tenantWallet) {
    if ($err) {
        echo "   ❌ Error al obtener nonce: {$err->getMessage()}\n";
        return;
    }
    echo "   Wallet: {$tenantWallet}\n";
    echo "   Nonce actual: {$nonce->toString()}\n";
});

echo "\n";

// Load contract ABI
$abiPath = __DIR__ . '/blockchain-deployment/build/contracts/RentalContract.json';
if (!file_exists($abiPath)) {
    echo "❌ ABI no encontrado en: {$abiPath}\n";
    exit(1);
}

$contractJson = json_decode(file_get_contents($abiPath), true);
$abi = json_encode($contractJson['abi']);

echo "📋 ESTADO DEL CONTRATO EN BLOCKCHAIN:\n";

// Create contract instance
$contract = new \Web3\Contract($web3->provider, $abi);
$contract->at($contractAddress);

// Get contract details from blockchain
$contract->call('getContractDetails', $contrato->id, function ($err, $result) use ($contrato) {
    if ($err) {
        echo "   ❌ Error al obtener detalles del contrato desde blockchain: {$err->getMessage()}\n";
        return;
    }

    echo "   Contract ID: {$contrato->id}\n";
    echo "   Landlord: {$result['landlord']}\n";
    echo "   Tenant: {$result['tenant']}\n";
    echo "   Rent Amount (Wei): {$result['rentAmount']->toString()}\n";

    // Convert state number to name
    $stateNum = (int)$result['state']->toString();
    $states = ['Pending', 'Approved', 'Active', 'Terminated', 'Expired'];
    $stateName = $states[$stateNum] ?? "Unknown ({$stateNum})";

    echo "   Estado Blockchain: {$stateName}\n";

    // ANÁLISIS CRÍTICO
    echo "\n";
    echo "═══════════════════════════════════════════════════════════\n";
    echo "🔍 ANÁLISIS:\n";
    echo "═══════════════════════════════════════════════════════════\n";

    if ($stateNum === 0) {
        echo "✅ Estado correcto: Pending (esperando aprobación del cliente)\n";
    } elseif ($stateNum === 1) {
        echo "⚠️  El contrato YA ESTÁ APROBADO en blockchain\n";
        echo "   → El cliente no puede aprobar un contrato ya aprobado\n";
        echo "   → El cliente debe proceder a HACER EL PAGO (makePayment)\n";
    } elseif ($stateNum === 2) {
        echo "⚠️  El contrato ya está ACTIVO en blockchain\n";
        echo "   → Ya se realizó el pago inicial\n";
    } else {
        echo "⚠️  Estado inesperado: {$stateName}\n";
    }
});

echo "\n";

// Wait for async calls to complete
sleep(2);

echo "\n═══════════════════════════════════════════════════════════\n";
echo "💡 RECOMENDACIONES:\n";
echo "═══════════════════════════════════════════════════════════\n";
echo "1. Verificar que el contrato esté en estado 'Pending' en blockchain\n";
echo "2. Si está en 'Approved', el cliente debe PAGAR, no aprobar\n";
echo "3. Revisar que la wallet del cliente tenga suficiente gas (~0.06 ETH)\n";
echo "4. Verificar que el nonce sea correcto\n";
echo "5. Revisar logs de Ganache para ver el error exacto\n";
echo "\n";
