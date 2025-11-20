<?php

require __DIR__ . '/vendor/autoload.php';

// Bootstrap Laravel
$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

echo "═══════════════════════════════════════════════════════════\n";
echo "🔧 REVERTIR ESTADO DE SOLICITUD DE ALQUILER\n";
echo "═══════════════════════════════════════════════════════════\n\n";

// Find contract 7 to get the solicitud_alquiler_id
$contrato = \App\Models\Contrato::find(7);

if (!$contrato || !$contrato->solicitud_alquiler_id) {
    echo "❌ No se encontró la solicitud asociada al contrato 7\n";
    exit(1);
}

$solicitudId = $contrato->solicitud_alquiler_id;
$solicitud = \App\Models\SolicitudAlquilerModel::find($solicitudId);

if (!$solicitud) {
    echo "❌ Solicitud #{$solicitudId} no encontrada\n";
    exit(1);
}

echo "📄 INFORMACIÓN DE LA SOLICITUD:\n";
echo "   ID: {$solicitud->id}\n";
echo "   Estado actual: {$solicitud->estado}\n";
echo "   Cliente: {$solicitud->user->name}\n";
echo "   Inmueble: {$solicitud->inmueble->nombre}\n\n";

if ($solicitud->estado !== 'contrato_generado') {
    echo "⚠️  La solicitud NO está en estado 'contrato_generado'\n";
    echo "   Estado actual: {$solicitud->estado}\n";
    echo "   No es necesario revertir\n";
    exit(0);
}

// Revert to pendiente
$solicitud->estado = 'pendiente';
$solicitud->save();

echo "✅ ESTADO REVERTIDO EXITOSAMENTE\n\n";

echo "═══════════════════════════════════════════════════════════\n";
echo "📋 AHORA PUEDES:\n";
echo "═══════════════════════════════════════════════════════════\n\n";
echo "1. Ir a la app móvil como propietario (Angela)\n";
echo "2. Ir a 'Solicitudes de Alquiler'\n";
echo "3. Buscar la solicitud en la pestaña 'Pendientes'\n";
echo "4. Hacer clic en 'Crear Contrato'\n";
echo "5. Completar el formulario y crear el nuevo contrato\n\n";

echo "✅ La solicitud ahora aparecerá como PENDIENTE\n";
echo "✅ Podrás crear un nuevo contrato con la wallet actual de Camila\n";
