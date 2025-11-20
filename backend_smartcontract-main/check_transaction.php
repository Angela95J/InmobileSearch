<?php

require __DIR__ . '/vendor/autoload.php';

// Bootstrap Laravel
$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

echo "═══════════════════════════════════════════════════════════\n";
echo "🔍 VERIFICACIÓN DE TRANSACCIÓN DEL CONTRATO 7\n";
echo "═══════════════════════════════════════════════════════════\n\n";

$ganacheUrl = config('blockchain.rpc_url');
$txHash = '0x1a2cfbdd207a0e46ebe228401258fea2b9474f5c633b9e8526602fe96b067dda';

echo "1️⃣  VERIFICANDO TRANSACCIÓN:\n";
echo "   TX Hash: {$txHash}\n\n";

// Get transaction receipt
$ch = curl_init($ganacheUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode([
    'jsonrpc' => '2.0',
    'method' => 'eth_getTransactionReceipt',
    'params' => [$txHash],
    'id' => 1
]));

$response = curl_exec($ch);
curl_close($ch);

$result = json_decode($response, true);

if (isset($result['result']) && $result['result'] !== null) {
    $receipt = $result['result'];

    echo "✅ TRANSACCIÓN ENCONTRADA:\n";
    echo "   Block Number: " . hexdec(str_replace('0x', '', $receipt['blockNumber'])) . "\n";
    echo "   From: {$receipt['from']}\n";
    echo "   To: {$receipt['to']}\n";
    echo "   Gas Used: " . hexdec(str_replace('0x', '', $receipt['gasUsed'])) . "\n";
    echo "   Status: " . ($receipt['status'] === '0x1' ? '✅ SUCCESS' : '❌ FAILED') . "\n\n";

    if (isset($receipt['logs']) && count($receipt['logs']) > 0) {
        echo "📋 EVENTOS EMITIDOS:\n";
        foreach ($receipt['logs'] as $i => $log) {
            echo "   Log #{$i}:\n";
            echo "     Address: {$log['address']}\n";
            echo "     Topics: " . count($log['topics']) . "\n";
            if (isset($log['topics'][0])) {
                echo "       Topic 0 (Event Signature): {$log['topics'][0]}\n";
            }

            // ContractCreated event signature
            $contractCreatedSig = '0x' . hash('sha3-256', 'ContractCreated(uint256,address,address)');
            if (substr($contractCreatedSig, 0, 10) === substr($log['topics'][0], 0, 10)) {
                echo "       ✅ Esto es un evento ContractCreated\n";

                if (isset($log['topics'][1])) {
                    $contractIdHex = $log['topics'][1];
                    $contractId = hexdec(str_replace('0x', '', $contractIdHex));
                    echo "       Contract ID: {$contractId}\n";
                }
                if (isset($log['topics'][2])) {
                    $landlord = '0x' . substr($log['topics'][2], -40);
                    echo "       Landlord: {$landlord}\n";
                }
                if (isset($log['topics'][3])) {
                    $tenant = '0x' . substr($log['topics'][3], -40);
                    echo "       Tenant (REGISTRADO EN BLOCKCHAIN): {$tenant}\n";
                }
            }
            echo "\n";
        }
    }

    echo "═══════════════════════════════════════════════════════════\n";
    echo "🔍 ANÁLISIS:\n";
    echo "═══════════════════════════════════════════════════════════\n\n";

    if ($receipt['status'] === '0x1') {
        echo "✅ La transacción fue exitosa\n";
        echo "✅ El contrato SÍ se creó en blockchain\n";
        echo "✅ Revisar el Tenant registrado arriba\n\n";

        echo "⚠️  PROBLEMA IDENTIFICADO:\n";
        echo "   La wallet del cliente Camila cambió después de crear el contrato.\n";
        echo "   El smart contract solo permite que el TENANT ORIGINAL apruebe.\n\n";

        echo "💡 SOLUCIONES:\n";
        echo "   1. Revertir la wallet de Camila a la original\n";
        echo "   2. Crear un nuevo contrato con la wallet actual\n";
        echo "   3. Modificar el smart contract para permitir cambio de tenant (complejo)\n";
    } else {
        echo "❌ La transacción FALLÓ\n";
        echo "   El contrato NO se creó en blockchain\n";
    }

} else {
    echo "❌ TRANSACCIÓN NO ENCONTRADA\n";
    echo "   Esto puede significar que:\n";
    echo "   1. Ganache fue reiniciado y perdió el historial\n";
    echo "   2. El TX hash es incorrecto\n";
    echo "   3. La transacción nunca se minó\n";
}

echo "\n";
