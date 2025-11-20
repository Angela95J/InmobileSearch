<?php
/**
 * Script para generar datos de prueba históricos para ML
 *
 * Ejecutar desde la raíz del proyecto Laravel:
 * php generar_datos_prueba.php
 */

require __DIR__.'/vendor/autoload.php';

$app = require_once __DIR__.'/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

use App\Models\Inmueble;
use App\Models\Contrato;
use App\Models\Pago;
use Carbon\Carbon;

echo "=== GENERADOR DE DATOS DE PRUEBA PARA ML ===\n\n";

$userId = 1;

// Datos históricos (12 meses)
$mesesHistoricos = [
    ['fecha' => '2024-01-01', 'ingresos' => 3795.81, 'contratos' => 7],
    ['fecha' => '2024-02-01', 'ingresos' => 4445.32, 'contratos' => 8],
    ['fecha' => '2024-03-01', 'ingresos' => 3428.84, 'contratos' => 7],
    ['fecha' => '2024-04-01', 'ingresos' => 3770.85, 'contratos' => 7],
    ['fecha' => '2024-05-01', 'ingresos' => 3307.44, 'contratos' => 6],
    ['fecha' => '2024-06-01', 'ingresos' => 3385.42, 'contratos' => 6],
    ['fecha' => '2024-07-01', 'ingresos' => 5007.94, 'contratos' => 8],
    ['fecha' => '2024-08-01', 'ingresos' => 5706.65, 'contratos' => 9],
    ['fecha' => '2024-09-01', 'ingresos' => 5876.09, 'contratos' => 10],
    ['fecha' => '2024-10-01', 'ingresos' => 4280.78, 'contratos' => 7],
    ['fecha' => '2024-11-01', 'ingresos' => 5289.51, 'contratos' => 8],
    ['fecha' => '2024-12-01', 'ingresos' => 5865.72, 'contratos' => 8],
];

echo "Verificando propiedades existentes...\n";
$propiedades = Inmueble::where('user_id', $userId)->get();

if ($propiedades->count() == 0) {
    echo "Creando 11 propiedades...\n";

    $propiedadesData = [
        ['nombre' => 'Departamento A1', 'precio' => 550.00, 'ocupado' => true, 'habitaciones' => '2'],
        ['nombre' => 'Departamento A2', 'precio' => 450.00, 'ocupado' => true, 'habitaciones' => '1'],
        ['nombre' => 'Casa B1', 'precio' => 800.00, 'ocupado' => true, 'habitaciones' => '3'],
        ['nombre' => 'Departamento C1', 'precio' => 600.00, 'ocupado' => true, 'habitaciones' => '2'],
        ['nombre' => 'Departamento C2', 'precio' => 500.00, 'ocupado' => true, 'habitaciones' => '1'],
        ['nombre' => 'Casa D1', 'precio' => 700.00, 'ocupado' => true, 'habitaciones' => '2'],
        ['nombre' => 'Departamento E1', 'precio' => 650.00, 'ocupado' => true, 'habitaciones' => '3'],
        ['nombre' => 'Departamento E2', 'precio' => 580.00, 'ocupado' => true, 'habitaciones' => '2'],
        ['nombre' => 'Casa F1', 'precio' => 950.00, 'ocupado' => true, 'habitaciones' => '4'],
        ['nombre' => 'Departamento G1', 'precio' => 400.00, 'ocupado' => false, 'habitaciones' => '1'],
        ['nombre' => 'Departamento G2', 'precio' => 620.00, 'ocupado' => true, 'habitaciones' => '2'],
    ];

    foreach ($propiedadesData as $prop) {
        Inmueble::create([
            'user_id' => $userId,
            'nombre' => $prop['nombre'],
            'detalle' => 'Propiedad de prueba para ML',
            'precio' => $prop['precio'],
            'isOcupado' => $prop['ocupado'],
            'num_habitacion' => $prop['habitaciones'],
            'num_piso' => '1',
            'tipo_inmueble_id' => 1,
            'created_at' => '2023-06-01',
        ]);
    }

    echo "✓ 11 propiedades creadas\n";
    $propiedades = Inmueble::where('user_id', $userId)->get();
} else {
    echo "✓ Ya existen {$propiedades->count()} propiedades\n";
}

echo "\nCreando contratos...\n";
$propiedadesOcupadas = $propiedades->where('isOcupado', true);
$contratos = [];

foreach ($propiedadesOcupadas as $propiedad) {
    // Verificar si ya tiene contrato
    $contratoExistente = Contrato::where('inmueble_id', $propiedad->id)
        ->where('estado', 'activo')
        ->first();

    if (!$contratoExistente) {
        $contrato = Contrato::create([
            'inmueble_id' => $propiedad->id,
            'user_id' => 2, // Inquilino ficticio
            'fecha_inicio' => '2024-01-01',
            'fecha_fin' => '2025-12-31',
            'fecha_pago' => '2024-01-05',
            'monto' => $propiedad->precio,
            'estado' => 'activo',
            'detalle' => 'Contrato de prueba para ML',
            'created_at' => '2024-01-01',
        ]);
        $contratos[] = $contrato;
    } else {
        $contratos[] = $contratoExistente;
    }
}

echo "✓ " . count($contratos) . " contratos activos\n";

echo "\nGenerando pagos históricos (12 meses)...\n";
$totalPagos = 0;

foreach ($mesesHistoricos as $mes) {
    $fecha = Carbon::parse($mes['fecha']);
    $totalIngresos = $mes['ingresos'];
    $numContratos = $mes['contratos'];

    $montoPorContrato = $totalIngresos / $numContratos;

    // Tomar solo los primeros N contratos
    $contratosDelMes = array_slice($contratos, 0, $numContratos);

    foreach ($contratosDelMes as $contrato) {
        // Verificar si ya existe el pago para este mes
        $pagoExistente = Pago::where('contrato_id', $contrato->id)
            ->whereYear('fecha_pago', $fecha->year)
            ->whereMonth('fecha_pago', $fecha->month)
            ->first();

        if (!$pagoExistente) {
            Pago::create([
                'contrato_id' => $contrato->id,
                'fecha_pago' => $fecha->copy()->addDays(5),
                'monto' => $montoPorContrato,
                'estado' => 'completado',
                'created_at' => $fecha,
            ]);
            $totalPagos++;
        }
    }

    echo "  {$fecha->format('Y-m')}: {$numContratos} contratos, \${$totalIngresos}\n";
}

echo "\n✓ {$totalPagos} pagos insertados\n";

echo "\n=== RESUMEN ===\n";
echo "Propiedades totales: {$propiedades->count()}\n";
echo "Propiedades ocupadas: {$propiedadesOcupadas->count()}\n";
echo "Contratos activos: " . count($contratos) . "\n";
echo "Pagos históricos: {$totalPagos}\n";

echo "\n✓ DATOS DE PRUEBA GENERADOS CORRECTAMENTE\n";
echo "Ahora puedes probar predicciones ML en el chat\n";
