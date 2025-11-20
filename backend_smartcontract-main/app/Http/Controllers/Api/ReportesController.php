<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Reporte;
use App\Services\Reportes\ReporteFinancieroService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Carbon\Carbon;

/**
 * Controller para endpoints de reportes
 *
 * Este controller NO hace ML directamente.
 * Se integra con el servicio externo ml-reportes-service via HTTP.
 */
class ReportesController extends Controller
{
    protected $reporteFinancieroService;

    public function __construct(ReporteFinancieroService $reporteFinancieroService)
    {
        $this->reporteFinancieroService = $reporteFinancieroService;
    }

    /**
     * Dashboard principal de reportes
     * GET /api/reportes/dashboard/{userId}
     */
    public function dashboard(Request $request, int $userId)
    {
        $mes = $request->input('mes', Carbon::now()->format('Y-m'));

        try {
            // Generar datos del mes actual (sin ML)
            $datos = $this->reporteFinancieroService->generarDatosMensual($userId, $mes);

            // Obtener reportes disponibles
            $reportesDisponibles = Reporte::where('user_id', $userId)
                ->completados()
                ->latest()
                ->take(10)
                ->get(['id', 'tipo', 'periodo', 'pdf_url', 'generado_en']);

            return response()->json([
                'success' => true,
                'data' => [
                    'periodo' => $mes,
                    'metricas' => $datos['metricas'],
                    'graficos' => $datos['graficos'],
                    'reportes_disponibles' => $reportesDisponibles,
                    // Los insights de IA se agregan después desde n8n
                    'insights_ia' => []
                ]
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al generar dashboard',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Obtener reporte financiero completo
     * GET /api/reportes/financiero/{userId}/{mes}
     */
    public function financiero(Request $request, int $userId, string $mes)
    {
        try {
            // Verificar si ya existe reporte completado
            $reporteExistente = Reporte::where('user_id', $userId)
                ->tipo('financiero')
                ->periodo($mes)
                ->completados()
                ->first();

            if ($reporteExistente) {
                return response()->json([
                    'success' => true,
                    'data' => $reporteExistente,
                    'from_cache' => true
                ]);
            }

            // Generar nuevo reporte (sin ML)
            $datos = $this->reporteFinancieroService->generarDatosMensual($userId, $mes);

            // Guardar en DB
            $reporte = Reporte::create([
                'user_id' => $userId,
                'tipo' => 'financiero',
                'periodo' => $mes,
                'datos' => $datos,
                'estado' => 'completado',
                'generado_en' => now()
            ]);

            return response()->json([
                'success' => true,
                'data' => $reporte,
                'from_cache' => false
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al generar reporte',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Generar reporte CON ML (integración con ml-reportes-service)
     * POST /api/reportes/generar-ml
     */
    public function generarConML(Request $request)
    {
        $validated = $request->validate([
            'user_id' => 'required|integer|exists:users,id',
            'tipo' => 'required|in:financiero,propiedad,mercado,inquilinos,prediccion',
            'periodo' => 'required|string',
        ]);

        try {
            // 1. Crear registro en DB (estado: generando)
            $reporte = Reporte::create([
                'user_id' => $validated['user_id'],
                'tipo' => $validated['tipo'],
                'periodo' => $validated['periodo'],
                'estado' => 'generando'
            ]);

            // 2. Preparar datos para ML Service
            $datosHistoricos = $this->reporteFinancieroService->prepararDatosParaML(
                $validated['user_id'],
                12 // 12 meses de histórico
            );

            // 3. Llamar ML Service para predicciones
            $mlServiceUrl = env('ML_SERVICE_URL', 'http://localhost:8001');
            $mlApiKey = env('ML_SERVICE_API_KEY');

            $response = Http::withHeaders([
                'X-API-Key' => $mlApiKey,
                'Content-Type' => 'application/json'
            ])->timeout(30)->post("$mlServiceUrl/api/v1/predict/ingresos", [
                'user_id' => $validated['user_id'],
                'historico' => $datosHistoricos,
                'meses_predecir' => 3
            ]);

            if ($response->successful()) {
                $prediccionesML = $response->json();

                // 4. Generar datos del reporte actual
                $datosReporte = $this->reporteFinancieroService->generarDatosMensual(
                    $validated['user_id'],
                    $validated['periodo']
                );

                // 5. Integrar con n8n para insights IA (opcional)
                $insightsIA = null;
                try {
                    $n8nService = app(\App\Services\Reportes\N8nIntegrationService::class);

                    // Formatear datos para n8n
                    $datosParaN8n = $n8nService->formatearDatosReporte($datosReporte, $prediccionesML);

                    // Obtener insights de n8n
                    $resultadoN8n = $n8nService->analizarReporteFinanciero($datosParaN8n);

                    if ($resultadoN8n && $resultadoN8n['success']) {
                        $insightsIA = $resultadoN8n['insights_ia'];
                    }
                } catch (\Exception $e) {
                    // Si n8n falla, continuar sin insights IA
                    \Log::warning('n8n no disponible, continuando sin insights IA', [
                        'error' => $e->getMessage()
                    ]);
                }

                // 6. Actualizar reporte con predicciones ML e insights IA
                $reporte->update([
                    'datos' => $datosReporte,
                    'predicciones_ml' => $prediccionesML,
                    'insights_ia' => $insightsIA,
                    'estado' => 'completado',
                    'generado_en' => now()
                ]);

                return response()->json([
                    'success' => true,
                    'message' => 'Reporte con ML e IA generado exitosamente',
                    'reporte_id' => $reporte->id,
                    'data' => $reporte,
                    'tiene_insights_ia' => $insightsIA !== null
                ]);
            }

            // Si ML Service falló
            $reporte->update([
                'estado' => 'error',
                'error_mensaje' => 'ML Service no disponible: ' . $response->body()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Error en ML Service',
                'error' => $response->body()
            ], 500);

        } catch (\Exception $e) {
            if (isset($reporte)) {
                $reporte->update([
                    'estado' => 'error',
                    'error_mensaje' => $e->getMessage()
                ]);
            }

            return response()->json([
                'success' => false,
                'message' => 'Error al generar reporte con ML',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Webhook para n8n - Actualizar reporte completado
     * POST /api/webhooks/n8n/reporte-completado
     */
    public function reporteCompletado(Request $request)
    {
        $validated = $request->validate([
            'reporte_id' => 'required|integer|exists:reportes,id',
            'predicciones_ml' => 'nullable|array',
            'insights_ia' => 'nullable|array',
            'pdf_url' => 'nullable|string',
        ]);

        try {
            $reporte = Reporte::findOrFail($validated['reporte_id']);

            $reporte->update([
                'predicciones_ml' => $validated['predicciones_ml'] ?? $reporte->predicciones_ml,
                'insights_ia' => $validated['insights_ia'] ?? null,
                'pdf_url' => $validated['pdf_url'] ?? null,
                'estado' => 'completado',
                'generado_en' => now()
            ]);

            // Aquí se puede agregar notificación push al usuario
            // broadcast(new ReporteGenerado($reporte))->toOthers();

            return response()->json([
                'success' => true,
                'message' => 'Reporte actualizado correctamente'
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al actualizar reporte',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Obtener un reporte específico
     * GET /api/reportes/{id}
     */
    public function show(int $id)
    {
        try {
            $reporte = Reporte::with('user')->findOrFail($id);

            return response()->json([
                'success' => true,
                'data' => $reporte
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Reporte no encontrado',
                'error' => $e->getMessage()
            ], 404);
        }
    }

    /**
     * Listar reportes de un usuario
     * GET /api/reportes/usuario/{userId}
     */
    public function listarPorUsuario(int $userId)
    {
        try {
            $reportes = Reporte::where('user_id', $userId)
                ->orderBy('created_at', 'desc')
                ->paginate(15);

            return response()->json([
                'success' => true,
                'data' => $reportes
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al listar reportes',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}
