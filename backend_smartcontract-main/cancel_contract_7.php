<?php

require __DIR__ . '/vendor/autoload.php';

// Bootstrap Laravel
$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

echo "═══════════════════════════════════════════════════════════\n";
echo "🔧 CANCELANDO CONTRATO #7\n";
echo "═══════════════════════════════════════════════════════════\n\n";

// Find contract 7
$contrato = \App\Models\Contrato::find(7);

if (!$contrato) {
    echo "❌ Contrato #7 no encontrado\n";
    exit(1);
}

echo "📄 INFORMACIÓN DEL CONTRATO ANTES DE CANCELAR:\n";
echo "   ID: {$contrato->id}\n";
echo "   Estado actual: {$contrato->estado}\n";
echo "   Cliente: {$contrato->user->name}\n";
echo "   Inmueble: {$contrato->inmueble->nombre}\n";
echo "   Blockchain TX: {$contrato->blockchain_address}\n\n";

echo "⚠️  MOTIVO DE CANCELACIÓN:\n";
echo "   Inconsistencia entre wallet en blockchain y wallet actual del cliente\n";
echo "   Wallet en blockchain: 0x54A93cCF5B76Ed4A1311A76EBF06cF6fD9E8938E\n";
echo "   Wallet actual: {$contrato->user->wallet_address}\n\n";

// Cancel the contract
$contrato->estado = 'cancelado';
$contrato->save();

echo "✅ CONTRATO CANCELADO EXITOSAMENTE\n\n";

echo "═══════════════════════════════════════════════════════════\n";
echo "📋 PRÓXIMOS PASOS:\n";
echo "═══════════════════════════════════════════════════════════\n\n";
echo "1. Desde la app móvil (usuario propietario Angela):\n";
echo "   - Ir a la solicitud de alquiler\n";
echo "   - Crear un NUEVO contrato\n\n";
echo "2. El nuevo contrato usará automáticamente:\n";
echo "   - Wallet de Camila: {$contrato->user->wallet_address}\n";
echo "   - Esta wallet tiene 99.9988 ETH (suficiente)\n\n";
echo "3. El flujo completo será:\n";
echo "   - Propietario crea contrato → Estado: Pending\n";
echo "   - Cliente aprueba → Estado: Approved ✅\n";
echo "   - Cliente paga → Estado: Active ✅\n\n";

echo "✅ TODO LISTO PARA CREAR EL NUEVO CONTRATO\n";
