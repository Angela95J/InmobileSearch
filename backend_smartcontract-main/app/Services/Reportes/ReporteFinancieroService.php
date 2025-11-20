<?php

namespace App\Services\Reportes;

use App\Models\Contrato;
use App\Models\Pago;
use App\Models\Inmueble;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Servicio para generar datos de reportes financieros
 *
 * Este servicio NO hace ML, solo calcula métricas básicas.
 * Las predicciones ML vienen del servicio externo ml-reportes-service.
 */
class ReporteFinancieroService
{
    /**
     * Generar datos para reporte financiero mensual
     *
     * @param int $userId ID del propietario
     * @param string $mes Periodo en formato "Y-m" (ej: "2025-11")
     * @return array Datos del reporte
     */
    public function generarDatosMensual(int $userId, string $mes): array
    {
        // Parsear periodo
        $fecha = Carbon::createFromFormat('Y-m', $mes);
        $mesInicio = $fecha->copy()->startOfMonth();
        $mesFin = $fecha->copy()->endOfMonth();

        // 1. INGRESOS DEL MES
        $ingresos = $this->calcularIngresos($userId, $mesInicio, $mesFin);

        // 2. TASA DE OCUPACIÓN
        $ocupacion = $this->calcularOcupacion($userId, $mesInicio, $mesFin);

        // 3. ANÁLISIS DE PAGOS
        $pagos = $this->analizarPagos($userId, $mesInicio, $mesFin);

        // 4. COMPARACIÓN CON MES ANTERIOR
        $mesAnterior = $fecha->copy()->subMonth();
        $comparacion = $this->compararConMesAnterior($userId, $mes, $mesAnterior->format('Y-m'));

        // 5. PROPIEDADES ACTIVAS
        $propiedades = $this->obtenerPropiedades($userId);

        // 6. GRÁFICOS
        $graficos = [
            'ingresos_6_meses' => $this->obtenerIngresos6Meses($userId, $fecha),
            'distribucion_pagos' => [
                'labels' => ['A tiempo', 'Atrasados', 'Pendientes'],
                'data' => [
                    $pagos['a_tiempo'],
                    $pagos['atrasados'],
                    $ingresos['pendientes']
                ]
            ]
        ];

        return [
            'periodo' => $mes,
            'metricas' => [
                'ingresos_total' => $ingresos['total'],
                'ingresos_cobrados' => $ingresos['cobrados'],
                'ingresos_pendientes' => $ingresos['pendientes'],
                'ingresos_atrasados' => $ingresos['atrasados'],
                'ocupacion_porcentaje' => $ocupacion['porcentaje'],
                'ocupacion_propiedades' => $ocupacion['ocupadas'],
                'ocupacion_total' => $ocupacion['total'],
                'morosidad_porcentaje' => $pagos['morosidad'],
                'pagos_a_tiempo' => $pagos['a_tiempo'],
                'pagos_atrasados' => $pagos['atrasados'],
            ],
            'comparacion_mes_anterior' => $comparacion,
            'propiedades' => $propiedades,
            'graficos' => $graficos
        ];
    }

    /**
     * Calcular ingresos del periodo
     */
    private function calcularIngresos(int $userId, Carbon $inicio, Carbon $fin): array
    {
        $pagos = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->whereBetween('fecha_pago', [$inicio, $fin])
        ->get();

        return [
            'total' => $pagos->sum('monto'),
            'cobrados' => $pagos->where('estado', 'completado')->sum('monto'),
            'pendientes' => $pagos->where('estado', 'pendiente')->sum('monto'),
            'atrasados' => $pagos->where('estado', 'atrasado')->sum('monto'),
        ];
    }

    /**
     * Calcular tasa de ocupación
     */
    private function calcularOcupacion(int $userId, Carbon $inicio, Carbon $fin): array
    {
        $propiedades = Inmueble::where('user_id', $userId)->get();
        $ocupadas = $propiedades->where('isOcupado', true)->count();

        return [
            'total' => $propiedades->count(),
            'ocupadas' => $ocupadas,
            'porcentaje' => $propiedades->count() > 0
                ? round(($ocupadas / $propiedades->count()) * 100, 1)
                : 0
        ];
    }

    /**
     * Analizar comportamiento de pagos
     */
    private function analizarPagos(int $userId, Carbon $inicio, Carbon $fin): array
    {
        $pagos = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->whereBetween('created_at', [$inicio, $fin])
        ->get();

        $total = $pagos->count();
        $aTiempo = $pagos->where('estado', 'completado')->count();
        $atrasados = $pagos->where('estado', 'atrasado')->count();

        return [
            'total' => $total,
            'a_tiempo' => $aTiempo,
            'atrasados' => $atrasados,
            'morosidad' => $total > 0 ? round(($atrasados / $total) * 100, 1) : 0
        ];
    }

    /**
     * Comparar con mes anterior
     */
    private function compararConMesAnterior(int $userId, string $mesActual, string $mesAnterior): array
    {
        $fechaActual = Carbon::createFromFormat('Y-m', $mesActual);
        $fechaAnterior = Carbon::createFromFormat('Y-m', $mesAnterior);

        $ingresosActual = $this->calcularIngresos(
            $userId,
            $fechaActual->copy()->startOfMonth(),
            $fechaActual->copy()->endOfMonth()
        );

        $ingresosAnterior = $this->calcularIngresos(
            $userId,
            $fechaAnterior->copy()->startOfMonth(),
            $fechaAnterior->copy()->endOfMonth()
        );

        $cambio = $ingresosAnterior['total'] > 0
            ? round((($ingresosActual['total'] - $ingresosAnterior['total']) / $ingresosAnterior['total']) * 100, 1)
            : 0;

        return [
            'ingresos_cambio' => $cambio,
            'ocupacion_cambio' => 0, // Implementar si se guarda histórico
            'morosidad_cambio' => 0,  // Implementar si se guarda histórico
        ];
    }

    /**
     * Obtener lista de propiedades
     */
    private function obtenerPropiedades(int $userId): array
    {
        return Inmueble::where('user_id', $userId)
            ->with(['contratos' => function($query) {
                $query->where('estado', 'activo')->latest();
            }])
            ->get()
            ->map(function($inmueble) {
                return [
                    'id' => $inmueble->id,
                    'nombre' => $inmueble->nombre,
                    'precio' => $inmueble->precio,
                    'ocupado' => $inmueble->isOcupado,
                    'contrato_activo' => $inmueble->contratos->first()?->id,
                ];
            })
            ->toArray();
    }

    /**
     * Obtener ingresos de últimos 6 meses para gráfico
     */
    private function obtenerIngresos6Meses(int $userId, Carbon $fechaReferencia): array
    {
        $labels = [];
        $data = [];

        for ($i = 5; $i >= 0; $i--) {
            $mes = $fechaReferencia->copy()->subMonths($i);
            $labels[] = $mes->format('M');

            $ingresos = $this->calcularIngresos(
                $userId,
                $mes->copy()->startOfMonth(),
                $mes->copy()->endOfMonth()
            );

            $data[] = $ingresos['total'];
        }

        return [
            'labels' => $labels,
            'data' => $data
        ];
    }

    /**
     * Preparar datos para enviar al ML Service
     * Retorna datos históricos en formato esperado por el microservicio ML
     */
    public function prepararDatosParaML(int $userId, int $meses = 12): array
    {
        $historico = [];
        $fechaActual = Carbon::now();

        for ($i = $meses - 1; $i >= 0; $i--) {
            $mes = $fechaActual->copy()->subMonths($i);
            $mesInicio = $mes->copy()->startOfMonth();
            $mesFin = $mes->copy()->endOfMonth();

            $ingresos = $this->calcularIngresos($userId, $mesInicio, $mesFin);
            $ocupacion = $this->calcularOcupacion($userId, $mesInicio, $mesFin);

            $contratos = Contrato::whereHas('inmueble', function($query) use ($userId) {
                $query->where('user_id', $userId);
            })
            ->where('estado', 'activo')
            ->whereBetween('created_at', [$mesInicio, $mesFin])
            ->count();

            $historico[] = [
                'fecha' => $mes->format('Y-m-d'),
                'ingresos' => $ingresos['total'],
                'num_propiedades' => $ocupacion['total'],
                'num_ocupadas' => $ocupacion['ocupadas'],
                'contratos_activos' => $contratos
            ];
        }

        return $historico;
    }
}
