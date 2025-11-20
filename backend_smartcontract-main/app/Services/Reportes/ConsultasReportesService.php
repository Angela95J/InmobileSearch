<?php

namespace App\Services\Reportes;

use App\Models\Contrato;
use App\Models\Pago;
use App\Models\Inmueble;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Servicio para consultas granulares de datos
 *
 * Este servicio responde a consultas específicas solicitadas por la IA
 * Cada método retorna datos estructurados que la IA puede interpretar
 */
class ConsultasReportesService
{
    /**
     * Obtener ingresos de un periodo específico
     *
     * @param int $userId
     * @param string|null $periodo Formato "Y-m" o null para mes actual
     * @return array
     */
    public function obtenerIngresos(int $userId, ?string $periodo = null): array
    {
        $fecha = $periodo ? Carbon::createFromFormat('Y-m', $periodo) : Carbon::now();
        $inicio = $fecha->copy()->startOfMonth();
        $fin = $fecha->copy()->endOfMonth();

        $pagos = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->whereBetween('fecha_pago', [$inicio, $fin])
        ->get();

        $ingresos = [
            'total' => $pagos->sum('monto'),
            'cobrados' => $pagos->where('estado', 'completado')->sum('monto'),
            'pendientes' => $pagos->where('estado', 'pendiente')->sum('monto'),
            'atrasados' => $pagos->where('estado', 'atrasado')->sum('monto'),
        ];

        // Comparación con mes anterior
        $mesAnterior = $fecha->copy()->subMonth();
        $pagosAnterior = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->whereBetween('fecha_pago', [
            $mesAnterior->copy()->startOfMonth(),
            $mesAnterior->copy()->endOfMonth()
        ])
        ->sum('monto');

        $cambio = $pagosAnterior > 0
            ? round((($ingresos['total'] - $pagosAnterior) / $pagosAnterior) * 100, 1)
            : 0;

        return [
            'periodo' => $fecha->format('Y-m'),
            'periodo_texto' => $fecha->locale('es')->isoFormat('MMMM YYYY'),
            'ingresos' => $ingresos,
            'comparacion' => [
                'mes_anterior' => $pagosAnterior,
                'cambio_porcentaje' => $cambio,
                'tendencia' => $cambio > 0 ? 'positiva' : ($cambio < 0 ? 'negativa' : 'estable')
            ],
            'desglose_por_propiedad' => $this->desglosarIngresosPorPropiedad($userId, $inicio, $fin),
            'grafico' => [
                'tipo' => 'bar',
                'data' => [
                    ['label' => 'Cobrados', 'value' => $ingresos['cobrados']],
                    ['label' => 'Pendientes', 'value' => $ingresos['pendientes']],
                    ['label' => 'Atrasados', 'value' => $ingresos['atrasados']]
                ]
            ]
        ];
    }

    /**
     * Obtener estado de ocupación de propiedades
     *
     * @param int $userId
     * @return array
     */
    public function obtenerOcupacion(int $userId): array
    {
        $propiedades = Inmueble::where('user_id', $userId)->get();
        $ocupadas = $propiedades->where('isOcupado', true);
        $desocupadas = $propiedades->where('isOcupado', false);

        $tasa = $propiedades->count() > 0
            ? round(($ocupadas->count() / $propiedades->count()) * 100, 1)
            : 0;

        return [
            'total_propiedades' => $propiedades->count(),
            'ocupadas' => $ocupadas->count(),
            'desocupadas' => $desocupadas->count(),
            'tasa_ocupacion' => $tasa,
            'estado' => $tasa >= 80 ? 'excelente' : ($tasa >= 60 ? 'bueno' : 'necesita_atencion'),
            'propiedades_ocupadas' => $ocupadas->map(function($p) {
                return [
                    'id' => $p->id,
                    'nombre' => $p->nombre,
                    'precio' => $p->precio,
                    'contrato_activo' => $p->contratos()->where('estado', 'activo')->first()?->id
                ];
            })->values(),
            'propiedades_desocupadas' => $desocupadas->map(function($p) {
                return [
                    'id' => $p->id,
                    'nombre' => $p->nombre,
                    'precio' => $p->precio,
                    'dias_desocupada' => $this->calcularDiasDesocupada($p)
                ];
            })->values(),
            'grafico' => [
                'tipo' => 'pie',
                'data' => [
                    ['label' => 'Ocupadas', 'value' => $ocupadas->count(), 'color' => 'green'],
                    ['label' => 'Desocupadas', 'value' => $desocupadas->count(), 'color' => 'orange']
                ]
            ]
        ];
    }

    /**
     * Obtener análisis de morosidad
     *
     * @param int $userId
     * @return array
     */
    public function obtenerMorosidad(int $userId): array
    {
        $contratosMorosos = Contrato::whereHas('inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->where('estado', 'activo')
        ->whereHas('pagos', function($query) {
            $query->where('estado', 'atrasado');
        })
        ->with(['inmueble', 'pagos' => function($query) {
            $query->where('estado', 'atrasado');
        }])
        ->get();

        $totalContratos = Contrato::whereHas('inmueble', function($query) use ($userId) {
            $query->where('user_id', $userId);
        })
        ->where('estado', 'activo')
        ->count();

        $porcentajeMorosidad = $totalContratos > 0
            ? round(($contratosMorosos->count() / $totalContratos) * 100, 1)
            : 0;

        $montoTotal = 0;
        $detalleMorosos = $contratosMorosos->map(function($contrato) use (&$montoTotal) {
            $pagosAtrasados = $contrato->pagos;
            $monto = $pagosAtrasados->sum('monto');
            $montoTotal += $monto;

            return [
                'contrato_id' => $contrato->id,
                'propiedad' => $contrato->inmueble->nombre,
                'inquilino' => $contrato->inquilino_id,
                'monto_adeudado' => $monto,
                'pagos_atrasados' => $pagosAtrasados->count(),
                'dias_atraso' => $this->calcularDiasAtraso($pagosAtrasados->first())
            ];
        });

        return [
            'total_contratos' => $totalContratos,
            'contratos_morosos' => $contratosMorosos->count(),
            'porcentaje_morosidad' => $porcentajeMorosidad,
            'monto_total_adeudado' => $montoTotal,
            'nivel_riesgo' => $porcentajeMorosidad <= 5 ? 'bajo' : ($porcentajeMorosidad <= 15 ? 'medio' : 'alto'),
            'detalle_morosos' => $detalleMorosos,
            'grafico' => [
                'tipo' => 'bar',
                'data' => [
                    ['label' => 'Al día', 'value' => $totalContratos - $contratosMorosos->count(), 'color' => 'green'],
                    ['label' => 'Morosos', 'value' => $contratosMorosos->count(), 'color' => 'red']
                ]
            ]
        ];
    }

    /**
     * Obtener análisis de egresos
     *
     * @param int $userId
     * @param string|null $periodo
     * @return array
     */
    public function obtenerEgresos(int $userId, ?string $periodo = null): array
    {
        $fecha = $periodo ? Carbon::createFromFormat('Y-m', $periodo) : Carbon::now();

        // Nota: Asumiendo que tienes un modelo de Gastos/Egresos
        // Si no lo tienes, este es un placeholder
        return [
            'periodo' => $fecha->format('Y-m'),
            'periodo_texto' => $fecha->locale('es')->isoFormat('MMMM YYYY'),
            'egresos' => [
                'mantenimiento' => 0,
                'servicios' => 0,
                'impuestos' => 0,
                'otros' => 0,
                'total' => 0
            ],
            'mensaje' => 'Sistema de egresos pendiente de implementación',
            'grafico' => [
                'tipo' => 'pie',
                'data' => []
            ]
        ];
    }

    /**
     * Obtener reporte completo (usado para "dame un reporte general")
     *
     * @param int $userId
     * @param string|null $periodo
     * @return array
     */
    public function obtenerReporteCompleto(int $userId, ?string $periodo = null): array
    {
        return [
            'ingresos' => $this->obtenerIngresos($userId, $periodo),
            'ocupacion' => $this->obtenerOcupacion($userId),
            'morosidad' => $this->obtenerMorosidad($userId),
            'egresos' => $this->obtenerEgresos($userId, $periodo),
            'resumen_ejecutivo' => $this->generarResumenEjecutivo($userId, $periodo)
        ];
    }

    /**
     * Obtener histórico de ingresos (para gráficos de tendencias)
     *
     * @param int $userId
     * @param int $meses Cantidad de meses hacia atrás
     * @return array
     */
    public function obtenerHistoricoIngresos(int $userId, int $meses = 6): array
    {
        $datos = [];
        $fechaActual = Carbon::now();

        for ($i = $meses - 1; $i >= 0; $i--) {
            $mes = $fechaActual->copy()->subMonths($i);
            $inicio = $mes->copy()->startOfMonth();
            $fin = $mes->copy()->endOfMonth();

            $total = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
                $query->where('user_id', $userId);
            })
            ->whereBetween('fecha_pago', [$inicio, $fin])
            ->where('estado', 'completado')
            ->sum('monto');

            $datos[] = [
                'mes' => $mes->format('Y-m'),
                'mes_nombre' => $mes->locale('es')->isoFormat('MMM YY'),
                'ingreso' => $total
            ];
        }

        return [
            'periodo' => "Últimos $meses meses",
            'datos' => $datos,
            'grafico' => [
                'tipo' => 'line',
                'data' => $datos
            ]
        ];
    }

    /**
     * Obtener ranking de propiedades por rentabilidad
     *
     * @param int $userId
     * @return array
     */
    public function obtenerRankingPropiedades(int $userId): array
    {
        $propiedades = Inmueble::where('user_id', $userId)
            ->with(['contratos' => function($query) {
                $query->where('estado', 'activo')
                    ->with(['pagos' => function($q) {
                        $q->where('estado', 'completado')
                          ->whereBetween('fecha_pago', [
                              Carbon::now()->subMonths(3),
                              Carbon::now()
                          ]);
                    }]);
            }])
            ->get();

        $ranking = $propiedades->map(function($propiedad) {
            $ingresos = $propiedad->contratos->sum(function($contrato) {
                return $contrato->pagos->sum('monto');
            });

            return [
                'id' => $propiedad->id,
                'nombre' => $propiedad->nombre,
                'precio_renta' => $propiedad->precio,
                'ingresos_3_meses' => $ingresos,
                'ocupada' => $propiedad->isOcupado,
                'rentabilidad' => $ingresos
            ];
        })
        ->sortByDesc('rentabilidad')
        ->values();

        return [
            'ranking' => $ranking,
            'mejor_propiedad' => $ranking->first(),
            'peor_propiedad' => $ranking->last(),
            'grafico' => [
                'tipo' => 'bar_horizontal',
                'data' => $ranking->map(function($p) {
                    return [
                        'label' => $p['nombre'],
                        'value' => $p['ingresos_3_meses']
                    ];
                })
            ]
        ];
    }

    /**
     * Obtener histórico para predicciones ML
     *
     * Formato específico para el servicio de Machine Learning
     *
     * @param int $userId
     * @param int $mesesHistorico Cantidad de meses hacia atrás (mínimo 6, recomendado 12)
     * @return array
     */
    public function obtenerHistoricoParaML(int $userId, int $mesesHistorico = 12): array
    {
        $historico = [];
        $fechaActual = Carbon::now();

        for ($i = $mesesHistorico - 1; $i >= 0; $i--) {
            $mes = $fechaActual->copy()->subMonths($i);
            $inicio = $mes->copy()->startOfMonth();
            $fin = $mes->copy()->endOfMonth();

            // Obtener ingresos del mes (incluye todos los estados excepto 'cancelado')
            $ingresos = Pago::whereHas('contrato.inmueble', function($query) use ($userId) {
                $query->where('user_id', $userId);
            })
            ->whereBetween('fecha_pago', [$inicio, $fin])
            ->where('estado', '!=', 'cancelado') // Excluir solo pagos cancelados
            ->sum('monto');

            // Obtener total de propiedades del usuario en ese momento
            $numPropiedades = Inmueble::where('user_id', $userId)
                ->where('created_at', '<=', $fin)
                ->count();

            // Obtener propiedades ocupadas en ese periodo
            $numOcupadas = Contrato::whereHas('inmueble', function($query) use ($userId) {
                $query->where('user_id', $userId);
            })
            ->where('estado', 'activo')
            ->where('fecha_inicio', '<=', $fin)
            ->where(function($query) use ($inicio) {
                $query->whereNull('fecha_fin')
                      ->orWhere('fecha_fin', '>=', $inicio);
            })
            ->distinct('inmueble_id')
            ->count('inmueble_id');

            // Obtener contratos activos en ese periodo
            $contratosActivos = Contrato::whereHas('inmueble', function($query) use ($userId) {
                $query->where('user_id', $userId);
            })
            ->where('estado', 'activo')
            ->where('fecha_inicio', '<=', $fin)
            ->where(function($query) use ($inicio) {
                $query->whereNull('fecha_fin')
                      ->orWhere('fecha_fin', '>=', $inicio);
            })
            ->count();

            $historico[] = [
                'fecha' => $inicio->format('Y-m-d'),
                'ingresos' => floatval($ingresos),
                'num_propiedades' => intval($numPropiedades),
                'num_ocupadas' => intval($numOcupadas),
                'contratos_activos' => intval($contratosActivos)
            ];
        }

        return [
            'historico' => $historico,
            'periodo_inicio' => $fechaActual->copy()->subMonths($mesesHistorico - 1)->format('Y-m'),
            'periodo_fin' => $fechaActual->format('Y-m'),
            'total_meses' => count($historico),
            'apto_para_ml' => count($historico) >= 6,
            'mensaje' => count($historico) >= 12
                ? 'Datos suficientes para predicción ML óptima'
                : (count($historico) >= 6
                    ? 'Datos suficientes para predicción ML básica'
                    : 'Datos insuficientes, se requieren al menos 6 meses')
        ];
    }

    // === MÉTODOS AUXILIARES ===

    private function desglosarIngresosPorPropiedad(int $userId, Carbon $inicio, Carbon $fin): array
    {
        $propiedades = Inmueble::where('user_id', $userId)
            ->with(['contratos.pagos' => function($query) use ($inicio, $fin) {
                $query->whereBetween('fecha_pago', [$inicio, $fin])
                      ->where('estado', 'completado');
            }])
            ->get();

        return $propiedades->map(function($propiedad) {
            $total = $propiedad->contratos->sum(function($contrato) {
                return $contrato->pagos->sum('monto');
            });

            return [
                'propiedad' => $propiedad->nombre,
                'ingreso' => $total
            ];
        })
        ->filter(fn($p) => $p['ingreso'] > 0)
        ->values()
        ->toArray();
    }

    private function calcularDiasDesocupada(Inmueble $inmueble): int
    {
        $ultimoContrato = $inmueble->contratos()
            ->orderBy('fecha_fin', 'desc')
            ->first();

        if (!$ultimoContrato || !$ultimoContrato->fecha_fin) {
            return 0;
        }

        return Carbon::parse($ultimoContrato->fecha_fin)->diffInDays(Carbon::now());
    }

    private function calcularDiasAtraso($pago): int
    {
        if (!$pago || !$pago->fecha_pago) {
            return 0;
        }

        $fechaPago = Carbon::parse($pago->fecha_pago);
        return $fechaPago->isPast() ? $fechaPago->diffInDays(Carbon::now()) : 0;
    }

    private function generarResumenEjecutivo(int $userId, ?string $periodo): array
    {
        $ingresos = $this->obtenerIngresos($userId, $periodo);
        $ocupacion = $this->obtenerOcupacion($userId);
        $morosidad = $this->obtenerMorosidad($userId);

        return [
            'estado_general' => $this->determinarEstadoGeneral($ingresos, $ocupacion, $morosidad),
            'indicadores_clave' => [
                'ingresos_totales' => $ingresos['ingresos']['total'],
                'tasa_ocupacion' => $ocupacion['tasa_ocupacion'],
                'morosidad' => $morosidad['porcentaje_morosidad'],
                'propiedades_activas' => $ocupacion['total_propiedades']
            ]
        ];
    }

    private function determinarEstadoGeneral($ingresos, $ocupacion, $morosidad): string
    {
        $puntaje = 0;

        // Evaluar ingresos
        if ($ingresos['comparacion']['tendencia'] === 'positiva') $puntaje += 2;
        elseif ($ingresos['comparacion']['tendencia'] === 'estable') $puntaje += 1;

        // Evaluar ocupación
        if ($ocupacion['tasa_ocupacion'] >= 80) $puntaje += 2;
        elseif ($ocupacion['tasa_ocupacion'] >= 60) $puntaje += 1;

        // Evaluar morosidad
        if ($morosidad['porcentaje_morosidad'] <= 5) $puntaje += 2;
        elseif ($morosidad['porcentaje_morosidad'] <= 15) $puntaje += 1;

        if ($puntaje >= 5) return 'excelente';
        if ($puntaje >= 3) return 'bueno';
        return 'necesita_atencion';
    }
}
