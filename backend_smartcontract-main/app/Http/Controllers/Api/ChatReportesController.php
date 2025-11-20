<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\Reportes\ConsultasReportesService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Barryvdh\DomPDF\Facade\Pdf;

/**
 * Controlador para chat conversacional de reportes
 *
 * Estos endpoints son llamados por n8n según las preguntas del usuario
 */
class ChatReportesController extends Controller
{
    protected ConsultasReportesService $consultasService;

    public function __construct(ConsultasReportesService $consultasService)
    {
        $this->consultasService = $consultasService;
    }

    /**
     * Endpoint genérico que interpreta la consulta y retorna datos
     *
     * POST /api/chat-reportes/consulta
     * Body: {
     *   "user_id": 1,
     *   "tipo_consulta": "ingresos|ocupacion|morosidad|completo|historico|ranking",
     *   "parametros": {
     *     "periodo": "2025-11",
     *     "meses": 6
     *   }
     * }
     */
    public function consulta(Request $request)
    {
        try {
            $validated = $request->validate([
                'user_id' => 'required|integer',
                'tipo_consulta' => 'required|string',
                'parametros' => 'sometimes|array'
            ]);

            $userId = $validated['user_id'];
            $tipoConsulta = $validated['tipo_consulta'];
            $parametros = $validated['parametros'] ?? [];

            Log::info("Chat Reportes - Consulta recibida", [
                'user_id' => $userId,
                'tipo' => $tipoConsulta,
                'params' => $parametros
            ]);

            $resultado = match($tipoConsulta) {
                'ingresos' => $this->consultasService->obtenerIngresos(
                    $userId,
                    $parametros['periodo'] ?? null
                ),
                'ocupacion' => $this->consultasService->obtenerOcupacion($userId),
                'morosidad' => $this->consultasService->obtenerMorosidad($userId),
                'egresos' => $this->consultasService->obtenerEgresos(
                    $userId,
                    $parametros['periodo'] ?? null
                ),
                'completo' => $this->consultasService->obtenerReporteCompleto(
                    $userId,
                    $parametros['periodo'] ?? null
                ),
                'historico' => $this->consultasService->obtenerHistoricoIngresos(
                    $userId,
                    $parametros['meses'] ?? 6
                ),
                'ranking' => $this->consultasService->obtenerRankingPropiedades($userId),
                default => [
                    'error' => 'Tipo de consulta no reconocido',
                    'tipos_validos' => [
                        'ingresos', 'ocupacion', 'morosidad', 'egresos',
                        'completo', 'historico', 'ranking'
                    ]
                ]
            };

            return response()->json([
                'success' => true,
                'tipo_consulta' => $tipoConsulta,
                'datos' => $resultado,
                'timestamp' => now()->toIso8601String()
            ]);

        } catch (\Exception $e) {
            Log::error("Error en consulta de chat reportes", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'success' => false,
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Endpoints específicos (alternativa a usar el genérico)
     */

    public function ingresos(Request $request)
    {
        $userId = $request->user_id;
        $periodo = $request->periodo;

        return response()->json([
            'success' => true,
            'datos' => $this->consultasService->obtenerIngresos($userId, $periodo)
        ]);
    }

    public function ocupacion(Request $request)
    {
        $userId = $request->user_id;

        return response()->json([
            'success' => true,
            'datos' => $this->consultasService->obtenerOcupacion($userId)
        ]);
    }

    public function morosidad(Request $request)
    {
        $userId = $request->user_id;

        return response()->json([
            'success' => true,
            'datos' => $this->consultasService->obtenerMorosidad($userId)
        ]);
    }

    public function reporteCompleto(Request $request)
    {
        $userId = $request->user_id;
        $periodo = $request->periodo;

        return response()->json([
            'success' => true,
            'datos' => $this->consultasService->obtenerReporteCompleto($userId, $periodo)
        ]);
    }

    public function historico(Request $request)
    {
        $userId = $request->user_id;
        $mesesHistorico = $request->meses_historico ?? 12;

        return response()->json([
            'success' => true,
            'datos' => $this->consultasService->obtenerHistoricoParaML($userId, $mesesHistorico)
        ]);
    }

    public function ranking(Request $request)
    {
        $userId = $request->user_id;

        return response()->json([
            'success' => true,
            'datos' => $this->consultasService->obtenerRankingPropiedades($userId)
        ]);
    }

    /**
     * Generar PDF de un reporte basado en los datos del chat
     *
     * POST /api/chat-reportes/generar-pdf
     * Body: {
     *   "user_id": 1,
     *   "titulo": "Reporte de Ingresos Noviembre 2025",
     *   "contenido": "texto del mensaje principal",
     *   "puntos_clave": ["punto 1", "punto 2"],
     *   "insights": ["insight 1"],
     *   "recomendaciones": ["rec 1"],
     *   "alertas": ["alerta 1"],
     *   "datos_completos": { ... datos adicionales ... }
     * }
     */
    public function generarPdf(Request $request)
    {
        try {
            $validated = $request->validate([
                'user_id' => 'required|integer',
                'titulo' => 'nullable|string',
                'contenido' => 'required|string',
                'puntos_clave' => 'nullable|array',
                'insights' => 'nullable|array',
                'recomendaciones' => 'nullable|array',
                'alertas' => 'nullable|array',
                'datos_completos' => 'nullable|array',
                'datos_grafico' => 'nullable|array',
            ]);

            $userId = $validated['user_id'];

            // Log raw data types before processing
            Log::info('📋 Raw data types before sanitization:', [
                'contenido_type' => gettype($validated['contenido'] ?? null),
                'contenido_is_string' => is_string($validated['contenido'] ?? null),
                'contenido_sample' => is_string($validated['contenido'] ?? null)
                    ? substr($validated['contenido'], 0, 100)
                    : json_encode($validated['contenido']),
                'puntos_clave_type' => gettype($validated['puntos_clave'] ?? null),
                'puntos_clave_count' => is_array($validated['puntos_clave'] ?? null)
                    ? count($validated['puntos_clave'])
                    : 0,
                'puntos_clave_sample' => isset($validated['puntos_clave'][0])
                    ? gettype($validated['puntos_clave'][0]) . ': ' . json_encode($validated['puntos_clave'][0])
                    : 'empty',
                'insights_type' => gettype($validated['insights'] ?? null),
                'insights_count' => is_array($validated['insights'] ?? null)
                    ? count($validated['insights'])
                    : 0,
                'recomendaciones_type' => gettype($validated['recomendaciones'] ?? null),
                'alertas_type' => gettype($validated['alertas'] ?? null),
            ]);

            // Obtener nombre de usuario (opcional)
            $usuario = \App\Models\User::find($userId)?->name ?? 'Usuario #' . $userId;

            // Función helper para sanitizar PROFUNDAMENTE
            $sanitize = function($value) {
                if (is_null($value)) {
                    return [];
                }
                if (is_array($value)) {
                    return array_map(function($item) {
                        if (is_string($item)) {
                            return $item;
                        } elseif (is_array($item) || is_object($item)) {
                            return json_encode($item, JSON_UNESCAPED_UNICODE);
                        } else {
                            return strval($item);
                        }
                    }, $value);
                }
                if (is_string($value)) {
                    return $value;
                }
                // Si es objeto u otro tipo, convertir a string
                return json_encode($value, JSON_UNESCAPED_UNICODE);
            };

            // Generar URL de imagen del gráfico si hay datos
            $graficoUrl = null;
            if (isset($validated['datos_grafico']) && !empty($validated['datos_grafico'])) {
                $graficoUrl = $this->generarUrlGrafico($validated['datos_grafico']);
            }

            // Preparar datos para la vista (todos sanitizados)
            $data = [
                'titulo' => $validated['titulo'] ?? 'Reporte de Gestión Inmobiliaria',
                'usuario' => $usuario,
                'contenido' => is_string($validated['contenido'] ?? '')
                    ? $validated['contenido']
                    : json_encode($validated['contenido'], JSON_UNESCAPED_UNICODE),
                'puntosClave' => $sanitize($validated['puntos_clave'] ?? []),
                'insights' => $sanitize($validated['insights'] ?? []),
                'recomendaciones' => $sanitize($validated['recomendaciones'] ?? []),
                'alertas' => $sanitize($validated['alertas'] ?? []),
                'datosAdicionales' => $validated['datos_completos'] ?? [],
                'tipoReporte' => $request->tipo_consulta ?? 'Consulta general',
                'periodo' => $request->periodo ?? now()->format('Y-m'),
                'graficoUrl' => $graficoUrl,
            ];

            // Log sanitized data types
            Log::info('✅ Sanitized data types:', [
                'contenido_type' => gettype($data['contenido']),
                'puntosClave_type' => gettype($data['puntosClave']),
                'puntosClave_count' => count($data['puntosClave']),
                'puntosClave_sample' => !empty($data['puntosClave'])
                    ? gettype($data['puntosClave'][0]) . ': ' . $data['puntosClave'][0]
                    : 'empty',
                'insights_count' => count($data['insights']),
                'recomendaciones_count' => count($data['recomendaciones']),
                'alertas_count' => count($data['alertas']),
            ]);

            // Generar PDF
            $pdf = Pdf::loadView('pdf.reporte', $data)
                ->setPaper('a4', 'portrait')
                ->setOption('margin-top', 10)
                ->setOption('margin-right', 10)
                ->setOption('margin-bottom', 10)
                ->setOption('margin-left', 10);

            // Nombre del archivo
            $filename = 'reporte_' . $userId . '_' . now()->format('Ymd_His') . '.pdf';

            Log::info("PDF generado exitosamente", [
                'user_id' => $userId,
                'filename' => $filename
            ]);

            // Retornar PDF como descarga
            return $pdf->download($filename);

        } catch (\Exception $e) {
            Log::error("Error al generar PDF", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'success' => false,
                'error' => 'Error al generar el PDF: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Generar imagen del gráfico en base64 usando QuickChart
     */
    private function generarUrlGrafico(array $datosGrafico): string
    {
        try {
            // Convertir formato Flutter a formato Chart.js
            $labels = [];
            $values = [];
            $backgroundColors = [];

            if (isset($datosGrafico['data']) && is_array($datosGrafico['data'])) {
                foreach ($datosGrafico['data'] as $item) {
                    $labels[] = $item['label'] ?? '';
                    $values[] = $item['value'] ?? 0;
                    $backgroundColors[] = $item['color'] ?? 'rgba(54, 162, 235, 0.8)';
                }
            }

            // Si hay labels y datasets directos (formato Chart.js), usarlos
            if (isset($datosGrafico['labels'])) {
                $labels = $datosGrafico['labels'];
            }

            $datasets = isset($datosGrafico['datasets'])
                ? $datosGrafico['datasets']
                : [[
                    'label' => $datosGrafico['titulo'] ?? 'Datos',
                    'data' => $values,
                    'backgroundColor' => $backgroundColors,
                    'borderColor' => 'rgba(54, 162, 235, 1)',
                    'borderWidth' => 1,
                ]];

            // Construir configuración de Chart.js
            $chartConfig = [
                'type' => $datosGrafico['tipo'] ?? 'bar',
                'data' => [
                    'labels' => $labels,
                    'datasets' => $datasets,
                ],
                'options' => [
                    'plugins' => [
                        'legend' => [
                            'display' => true,
                            'position' => 'bottom',
                        ],
                    ],
                    'scales' => [
                        'y' => [
                            'beginAtZero' => true,
                        ],
                    ],
                ],
            ];

            // Codificar como JSON y URL-encode
            $chartJson = json_encode($chartConfig);
            $chartEncoded = urlencode($chartJson);

            // Generar URL de QuickChart
            $quickChartUrl = "https://quickchart.io/chart?c={$chartEncoded}&width=600&height=300&backgroundColor=white";

            Log::info('📊 QuickChart URL generada', ['url' => substr($quickChartUrl, 0, 200)]);

            // Descargar la imagen desde QuickChart usando cURL para mejor control
            $ch = curl_init($quickChartUrl);
            curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
            curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);
            curl_setopt($ch, CURLOPT_TIMEOUT, 15); // 15 segundos timeout
            curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false); // Para desarrollo

            $imageData = curl_exec($ch);
            $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
            $curlError = curl_error($ch);
            curl_close($ch);

            if ($imageData === false || $httpCode !== 200) {
                Log::error('❌ No se pudo descargar imagen de QuickChart', [
                    'http_code' => $httpCode,
                    'curl_error' => $curlError,
                    'url_length' => strlen($quickChartUrl)
                ]);
                return '';
            }

            // Convertir a base64 para embeber en el PDF
            $base64Image = base64_encode($imageData);
            $dataUri = "data:image/png;base64,{$base64Image}";

            Log::info('✅ Imagen del gráfico generada correctamente', [
                'size' => strlen($imageData) . ' bytes',
                'base64_size' => strlen($base64Image) . ' bytes'
            ]);

            return $dataUri;

        } catch (\Exception $e) {
            Log::error('Error al generar gráfico', ['error' => $e->getMessage()]);
            return '';
        }
    }
}
