<?php

namespace App\Services;

use App\Models\Inmueble;
use App\Models\Contrato;
use App\Models\Pago;
use App\Models\SolicitudAlquilerModel;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Servicio para obtener estadísticas del dashboard del propietario
 */
class DashboardPropietarioService
{
    /**
     * Obtener todas las estadísticas del dashboard
     */
    public function obtenerEstadisticas(int $userId): array
    {
        return [
            'resumen' => $this->obtenerResumenGeneral($userId),
            'ingresos_mensuales' => $this->obtenerIngresosMensuales($userId, 6),
            'ocupacion' => $this->obtenerEstadisticasOcupacion($userId),
            'pagos_recientes' => $this->obtenerPagosRecientes($userId, 5),
            'contratos_activos' => $this->obtenerContratosActivos($userId),
            'solicitudes_pendientes' => $this->obtenerSolicitudesPendientes($userId),
            'ingresos_por_propiedad' => $this->obtenerIngresosPorPropiedad($userId),
            'timestamp' => now()->toIso8601String()
        ];
    }

    /**
     * Resumen general con KPIs principales
     */
    private function obtenerResumenGeneral(int $userId): array
    {
        $inmuebles = Inmueble::where('user_id', $userId)->get();
        $contratosActivos = Contrato::whereHas('inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })->where('estado', 'activo')->count();

        $solicitudesPendientes = SolicitudAlquilerModel::whereHas('inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })->where('estado', 'pendiente')->count();

        // Ingresos del mes actual
        $mesActual = Carbon::now();
        $ingresosMesActual = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->whereBetween('fecha_pago', [$mesActual->copy()->startOfMonth(), $mesActual->copy()->endOfMonth()])
        ->where('estado', '!=', 'cancelado')
        ->sum('monto');

        // Ingresos mes anterior
        $mesAnterior = Carbon::now()->subMonth();
        $ingresosMesAnterior = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->whereBetween('fecha_pago', [$mesAnterior->copy()->startOfMonth(), $mesAnterior->copy()->endOfMonth()])
        ->where('estado', '!=', 'cancelado')
        ->sum('monto');

        $cambioIngresos = $ingresosMesAnterior > 0
            ? round((($ingresosMesActual - $ingresosMesAnterior) / $ingresosMesAnterior) * 100, 1)
            : 0;

        $tasaOcupacion = $inmuebles->count() > 0
            ? round(($inmuebles->where('isOcupado', true)->count() / $inmuebles->count()) * 100, 1)
            : 0;

        return [
            'total_inmuebles' => $inmuebles->count(),
            'inmuebles_ocupados' => $inmuebles->where('isOcupado', true)->count(),
            'inmuebles_disponibles' => $inmuebles->where('isOcupado', false)->count(),
            'tasa_ocupacion' => $tasaOcupacion,
            'contratos_activos' => $contratosActivos,
            'solicitudes_pendientes' => $solicitudesPendientes,
            'ingresos_mes_actual' => floatval($ingresosMesActual),
            'ingresos_mes_anterior' => floatval($ingresosMesAnterior),
            'cambio_ingresos_porcentaje' => $cambioIngresos,
            'tendencia_ingresos' => $cambioIngresos > 0 ? 'positiva' : ($cambioIngresos < 0 ? 'negativa' : 'estable')
        ];
    }

    /**
     * Ingresos mensuales de los últimos N meses
     */
    private function obtenerIngresosMensuales(int $userId, int $meses = 6): array
    {
        $datos = [];
        $fechaActual = Carbon::now();

        for ($i = $meses - 1; $i >= 0; $i--) {
            $mes = $fechaActual->copy()->subMonths($i);
            $inicio = $mes->copy()->startOfMonth();
            $fin = $mes->copy()->endOfMonth();

            $ingresos = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
                $query->where('user_id', $userId);
            })
            ->whereBetween('fecha_pago', [$inicio, $fin])
            ->where('estado', '!=', 'cancelado')
            ->sum('monto');

            $datos[] = [
                'mes' => $mes->locale('es')->isoFormat('MMM YY'),
                'mes_numero' => $mes->format('Y-m'),
                'ingresos' => floatval($ingresos)
            ];
        }

        return $datos;
    }

    /**
     * Estadísticas de ocupación
     */
    private function obtenerEstadisticasOcupacion(int $userId): array
    {
        $inmuebles = Inmueble::where('user_id', $userId)->get();
        $ocupados = $inmuebles->where('isOcupado', true)->count();
        $disponibles = $inmuebles->where('isOcupado', false)->count();

        return [
            'total' => $inmuebles->count(),
            'ocupados' => $ocupados,
            'disponibles' => $disponibles,
            'porcentaje_ocupacion' => $inmuebles->count() > 0
                ? round(($ocupados / $inmuebles->count()) * 100, 1)
                : 0
        ];
    }

    /**
     * Últimos pagos recibidos
     */
    private function obtenerPagosRecientes(int $userId, int $limite = 5): array
    {
        $pagos = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->with(['contrato.inmueble'])
        ->orderBy('fecha_pago', 'desc')
        ->limit($limite)
        ->get();

        return $pagos->map(function($pago) {
            return [
                'id' => $pago->id,
                'monto' => floatval($pago->monto),
                'fecha' => $pago->fecha_pago,
                'estado' => $pago->estado,
                'inmueble' => $pago->contrato->inmueble->nombre,
                'dias_desde_pago' => Carbon::parse($pago->fecha_pago)->diffInDays(now())
            ];
        })->toArray();
    }

    /**
     * Contratos activos
     */
    private function obtenerContratosActivos(int $userId): array
    {
        $contratos = Contrato::whereHas('inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->where('estado', 'activo')
        ->with(['inmueble'])
        ->get();

        return [
            'total' => $contratos->count(),
            'contratos' => $contratos->map(function($contrato) {
                return [
                    'id' => $contrato->id,
                    'inmueble' => $contrato->inmueble->nombre,
                    'monto' => floatval($contrato->monto),
                    'fecha_inicio' => $contrato->fecha_inicio,
                    'fecha_fin' => $contrato->fecha_fin,
                    'dias_restantes' => Carbon::parse($contrato->fecha_fin)->diffInDays(now())
                ];
            })->toArray()
        ];
    }

    /**
     * Solicitudes pendientes
     */
    private function obtenerSolicitudesPendientes(int $userId): array
    {
        $solicitudes = SolicitudAlquilerModel::whereHas('inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->where('estado', 'pendiente')
        ->with(['inmueble', 'user'])
        ->get();

        return [
            'total' => $solicitudes->count(),
            'solicitudes' => $solicitudes->map(function($solicitud) {
                return [
                    'id' => $solicitud->id,
                    'inmueble' => $solicitud->inmueble->nombre,
                    'cliente' => $solicitud->user->name ?? 'Sin nombre',
                    'fecha_solicitud' => $solicitud->fecha_solicitud,
                    'dias_pendiente' => Carbon::parse($solicitud->fecha_solicitud)->diffInDays(now())
                ];
            })->toArray()
        ];
    }

    /**
     * Ingresos por propiedad (top propiedades)
     */
    private function obtenerIngresosPorPropiedad(int $userId): array
    {
        $propiedades = Inmueble::where('user_id', $userId)
            ->with(['contratos.pagos' => function($query) {
                $query->where('estado', '!=', 'cancelado');
            }])
            ->get();

        $datos = $propiedades->map(function($propiedad) {
            $totalIngresos = $propiedad->contratos->sum(function($contrato) {
                return $contrato->pagos->sum('monto');
            });

            return [
                'inmueble' => $propiedad->nombre,
                'ingresos_totales' => floatval($totalIngresos),
                'estado' => $propiedad->isOcupado ? 'Ocupado' : 'Disponible'
            ];
        })
        ->sortByDesc('ingresos_totales')
        ->values()
        ->toArray();

        return $datos;
    }
}
