<?php

require __DIR__ . '/vendor/autoload.php';

// Bootstrap Laravel
$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

echo "═══════════════════════════════════════════════════════════\n";
echo "🔍 VERIFICACIÓN SIMPLE DE GANACHE Y ESTADO DEL CONTRATO\n";
echo "═══════════════════════════════════════════════════════════\n\n";

$ganacheUrl = config('blockchain.rpc_url', 'http://127.0.0.1:7545');
$contractAddress = config('blockchain.contract_address');

// 1. CHECK GANACHE CONNECTION
echo "1️⃣  VERIFICANDO CONEXIÓN A GANACHE:\n";
echo "   URL: {$ganacheUrl}\n";

$ch = curl_init($ganacheUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
    'jsonrpc' => '2.0',
    'method' => 'eth_blockNumber',
    'params' => [],
    'id' => 1
]));
curl_setopt($ch, CURLOPT_TIMEOUT, 5);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$error = curl_error($ch);
curl_close($ch);

if ($error) {
    echo "   ❌ ERROR: No se puede conectar a Ganache\n";
    echo "   Mensaje: {$error}\n";
    echo "\n";
    echo "💡 SOLUCIÓN:\n";
    echo "   1. Abre Ganache GUI\n";
    echo "   2. Asegúrate de que esté escuchando en el puerto 7545\n";
    echo "   3. Verifica que RPC Server esté en 127.0.0.1:7545\n";
    exit(1);
}

if ($httpCode !== 200) {
    echo "   ❌ ERROR: Ganache respondió con código HTTP {$httpCode}\n";
    exit(1);
}

$result = json_decode($response, true);
if (isset($result['result'])) {
    $blockNumber = hexdec($result['result']);
    echo "   ✅ Ganache está corriendo\n";
    echo "   Último bloque: {$blockNumber}\n\n";
} else {
    echo "   ❌ Respuesta inválida de Ganache\n";
    echo "   Respuesta: {$response}\n";
    exit(1);
}

// 2. GET CONTRACT INFO FROM DATABASE
echo "2️⃣  INFORMACIÓN DEL CONTRATO 7 (BASE DE DATOS):\n";
$contrato = \App\Models\Contrato::with(['user', 'inmueble.user'])->find(7);

if (!$contrato) {
    echo "   ❌ Contrato ID 7 no encontrado\n";
    exit(1);
}

echo "   ID: {$contrato->id}\n";
echo "   Estado BD: {$contrato->estado}\n";
echo "   Cliente Aprobado BD: " . ($contrato->cliente_aprobado ? 'SI' : 'NO') . "\n";
echo "   TX Hash: {$contrato->blockchain_address}\n";
echo "   Cliente: {$contrato->user->name} ({$contrato->user->wallet_address})\n";
echo "   Propietario: {$contrato->inmueble->user->name} ({$contrato->inmueble->user->wallet_address})\n\n";

// 3. GET TENANT BALANCE
echo "3️⃣  BALANCE DEL CLIENTE:\n";
$tenantWallet = $contrato->user->wallet_address;

$ch = curl_init($ganacheUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
    'jsonrpc' => '2.0',
    'method' => 'eth_getBalance',
    'params' => [$tenantWallet, 'latest'],
    'id' => 1
]));

$response = curl_exec($ch);
curl_close($ch);

$result = json_decode($response, true);
if (isset($result['result'])) {
    $balanceWei = $result['result'];
    // Use gmp for large hex numbers
    $balanceWeiDec = gmp_strval(gmp_init(str_replace('0x', '', $balanceWei), 16), 10);
    $balanceEth = bcdiv($balanceWeiDec, '1000000000000000000', 4);
    echo "   Wallet: {$tenantWallet}\n";
    echo "   Balance: {$balanceEth} ETH\n\n";
} else {
    echo "   ❌ Error al obtener balance\n\n";
}

// 4. GET TENANT NONCE
echo "4️⃣  NONCE DEL CLIENTE:\n";

$ch = curl_init($ganacheUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
    'jsonrpc' => '2.0',
    'method' => 'eth_getTransactionCount',
    'params' => [$tenantWallet, 'latest'],
    'id' => 1
]));

$response = curl_exec($ch);
curl_close($ch);

$result = json_decode($response, true);
if (isset($result['result'])) {
    $nonceHex = $result['result'];
    $nonce = hexdec(str_replace('0x', '', $nonceHex));
    echo "   Nonce actual: {$nonce}\n\n";
} else {
    echo "   ❌ Error al obtener nonce\n\n";
}

// 5. GET CONTRACT STATE FROM BLOCKCHAIN
echo "5️⃣  ESTADO DEL CONTRATO EN BLOCKCHAIN:\n";

// Load ABI
$abiPath = __DIR__ . '/blockchain-deployment/build/contracts/RentalContract.json';
if (!file_exists($abiPath)) {
    echo "   ❌ ABI no encontrado: {$abiPath}\n";
    exit(1);
}

$contractJson = json_decode(file_get_contents($abiPath), true);
$abi = $contractJson['abi'];

// Find getContractDetails function signature
$getContractDetailsFunc = null;
foreach ($abi as $item) {
    if ($item['type'] === 'function' && $item['name'] === 'getContractDetails') {
        $getContractDetailsFunc = $item;
        break;
    }
}

if (!$getContractDetailsFunc) {
    echo "   ❌ Función getContractDetails no encontrada en ABI\n";
    exit(1);
}

// Encode function call manually
// getContractDetails(uint256) - keccak256 hash
$functionSignature = '0x' . substr(hash('sha3-256', 'getContractDetails(uint256)'), 0, 8);
$contractIdHex = str_pad(dechex($contrato->id), 64, '0', STR_PAD_LEFT);
$data = $functionSignature . $contractIdHex;

echo "   Function Call Data: {$data}\n";
echo "   Contract Address: {$contractAddress}\n";

$ch = curl_init($ganacheUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
    'jsonrpc' => '2.0',
    'method' => 'eth_call',
    'params' => [
        [
            'to' => $contractAddress,
            'data' => $data
        ],
        'latest'
    ],
    'id' => 1
]));

$response = curl_exec($ch);
curl_close($ch);

$result = json_decode($response, true);

if (isset($result['result']) && $result['result'] !== '0x') {
    $returnData = $result['result'];
    echo "   ✅ Datos obtenidos del contrato\n";
    echo "   Raw data: {$returnData}\n";

    // Decode the state (8th parameter in the return)
    // Each parameter is 32 bytes (64 hex chars)
    $stateHex = substr($returnData, 2 + (64 * 8), 64);
    $stateNum = hexdec($stateHex);

    $states = ['Pending', 'Approved', 'Active', 'Terminated', 'Expired'];
    $stateName = $states[$stateNum] ?? "Unknown ({$stateNum})";

    echo "\n";
    echo "   📊 ESTADO BLOCKCHAIN: {$stateName} ({$stateNum})\n\n";

    // CRITICAL ANALYSIS
    echo "═══════════════════════════════════════════════════════════\n";
    echo "🔍 ANÁLISIS DEL PROBLEMA:\n";
    echo "═══════════════════════════════════════════════════════════\n\n";

    if ($stateNum === 0) {
        echo "✅ El contrato está en estado PENDING\n";
        echo "   → Es correcto que el cliente intente aprobar\n";
        echo "   → El error 'Failed to send transaction' tiene otra causa\n\n";
        echo "💡 POSIBLES CAUSAS:\n";
        echo "   1. Problema con la firma de la transacción\n";
        echo "   2. Gas insuficiente (aunque el balance parece suficiente)\n";
        echo "   3. Nonce incorrecto\n";
        echo "   4. Private key incorrecta o corrupta\n";
    } elseif ($stateNum === 1) {
        echo "⚠️  EL CONTRATO YA ESTÁ APROBADO EN BLOCKCHAIN\n";
        echo "   → El cliente NO PUEDE aprobar un contrato ya aprobado\n";
        echo "   → Esto explica el error 'Failed to send transaction'\n";
        echo "   → El smart contract rechaza la transacción en línea 82:\n";
        echo "      require(agreement.state == ContractState.Pending, ...)\n\n";
        echo "💡 SOLUCIÓN:\n";
        echo "   1. Actualizar cliente_aprobado=true en la BD\n";
        echo "   2. El cliente debe proceder a HACER EL PAGO (makePayment)\n";
        echo "   3. NO intentar aprobar nuevamente\n";
    } elseif ($stateNum === 2) {
        echo "⚠️  El contrato ya está ACTIVO\n";
        echo "   → Ya se realizó el primer pago\n";
    }

} else {
    echo "   ❌ Error al obtener estado del contrato desde blockchain\n";
    if (isset($result['error'])) {
        echo "   Error: " . json_encode($result['error'], JSON_PRETTY_PRINT) . "\n";
    }
}

echo "\n";
