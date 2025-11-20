<?php

namespace App\Services\Reportes;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class N8nIntegrationService
{
    protected string $n8nBaseUrl;
    protected int $timeout;

    public function __construct()
    {
        $this->n8nBaseUrl = env('N8N_BASE_URL', 'http://localhost:5678');
        $this->timeout = 60; // 60 segundos timeout
    }

    /**
     * Enviar datos de reporte financiero para análisis IA
     */
    public function analizarReporteFinanciero(array $datosReporte): ?array
    {
        try {
            Log::info('Enviando datos a n8n para análisis financiero', [
                'periodo' => $datosReporte['periodo'] ?? 'N/A'
            ]);

            $response = Http::timeout($this->timeout)
                ->post("{$this->n8nBaseUrl}/webhook/reporte-financiero-insights", $datosReporte);

            if ($response->successful()) {
                $insights = $response->json();

                Log::info('Insights recibidos de n8n', [
                    'tiene_insights' => isset($insights['insights_ia'])
                ]);

                return [
                    'success' => true,
                    'insights_ia' => $insights['insights_ia'] ?? null,
                    'generado_en' => $insights['generado_en'] ?? now()->toISOString(),
                    'modelo_ia' => $insights['modelo_ia'] ?? 'gpt-4'
                ];
            }

            Log::warning('n8n respondió con error', [
                'status' => $response->status(),
                'body' => $response->body()
            ]);

            return null;

        } catch (\Exception $e) {
            Log::error('Error al conectar con n8n para análisis financiero', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return null;
        }
    }

    /**
     * Analizar tendencias del mercado inmobiliario
     */
    public function analizarTendenciasMercado(array $propiedades, string $periodo): ?array
    {
        try {
            Log::info('Enviando datos a n8n para análisis de mercado', [
                'total_propiedades' => count($propiedades),
                'periodo' => $periodo
            ]);

            $payload = [
                'propiedades' => $propiedades,
                'periodo' => $periodo
            ];

            $response = Http::timeout($this->timeout)
                ->post("{$this->n8nBaseUrl}/webhook/analisis-tendencias-mercado", $payload);

            if ($response->successful()) {
                $analisis = $response->json();

                Log::info('Análisis de mercado recibido de n8n');

                return [
                    'success' => true,
                    'insights_mercado' => $analisis['insights_mercado'] ?? null,
                    'estadisticas' => $analisis['estadisticas'] ?? null,
                    'generado_en' => $analisis['generado_en'] ?? now()->toISOString(),
                    'modelo_ia' => $analisis['modelo_ia'] ?? 'gpt-4'
                ];
            }

            Log::warning('n8n respondió con error en análisis de mercado', [
                'status' => $response->status()
            ]);

            return null;

        } catch (\Exception $e) {
            Log::error('Error al conectar con n8n para análisis de mercado', [
                'error' => $e->getMessage()
            ]);

            return null;
        }
    }

    /**
     * Generar recomendaciones personalizadas para un inquilino
     */
    public function generarRecomendacionesInquilino(array $perfilInquilino): ?array
    {
        try {
            Log::info('Generando recomendaciones para inquilino', [
                'inquilino_id' => $perfilInquilino['id'] ?? 'N/A'
            ]);

            $prompt = $this->construirPromptInquilino($perfilInquilino);

            $payload = [
                'perfil' => $perfilInquilino,
                'prompt' => $prompt
            ];

            $response = Http::timeout($this->timeout)
                ->post("{$this->n8nBaseUrl}/webhook/recomendaciones-inquilino", $payload);

            if ($response->successful()) {
                return [
                    'success' => true,
                    'recomendaciones' => $response->json()
                ];
            }

            return null;

        } catch (\Exception $e) {
            Log::error('Error al generar recomendaciones de inquilino', [
                'error' => $e->getMessage()
            ]);

            return null;
        }
    }

    /**
     * Verificar conexión con n8n
     */
    public function verificarConexion(): bool
    {
        try {
            $response = Http::timeout(5)->get("{$this->n8nBaseUrl}/healthz");
            return $response->successful();
        } catch (\Exception $e) {
            Log::error('n8n no está disponible', ['error' => $e->getMessage()]);
            return false;
        }
    }

    /**
     * Construir prompt personalizado para análisis de inquilino
     */
    protected function construirPromptInquilino(array $perfil): string
    {
        $historialPagos = $perfil['historial_pagos'] ?? 'Sin historial';
        $tiempoContrato = $perfil['meses_contrato'] ?? 0;
        $incidencias = $perfil['incidencias'] ?? 0;

        return "Analiza el perfil del siguiente inquilino y proporciona recomendaciones:\n\n" .
               "- Tiempo en contrato: {$tiempoContrato} meses\n" .
               "- Historial de pagos: {$historialPagos}\n" .
               "- Incidencias registradas: {$incidencias}\n\n" .
               "Proporciona:\n" .
               "1. Evaluación de riesgo (bajo/medio/alto)\n" .
               "2. Recomendaciones para mantener buena relación\n" .
               "3. Sugerencias de incentivos si aplica";
    }

    /**
     * Formatear datos de reporte para n8n
     */
    public function formatearDatosReporte(array $datos, ?array $prediccionesML = null): array
    {
        return [
            'periodo' => $datos['periodo'] ?? now()->format('Y-m'),
            'ingresos_totales' => $datos['metricas']['ingresos_total'] ?? 0,
            'ingresos_cobrados' => $datos['metricas']['ingresos_cobrados'] ?? 0,
            'ingresos_pendientes' => $datos['metricas']['ingresos_pendientes'] ?? 0,
            'ingresos_atrasados' => $datos['metricas']['ingresos_atrasados'] ?? 0,
            'propiedades_activas' => $datos['metricas']['ocupacion_total'] ?? 0,
            'propiedades_ocupadas' => $datos['metricas']['ocupacion_propiedades'] ?? 0,
            'tasa_ocupacion' => $datos['metricas']['ocupacion_porcentaje'] ?? 0,
            'morosidad' => $datos['metricas']['morosidad_porcentaje'] ?? 0,
            'pagos_a_tiempo' => $datos['metricas']['pagos_a_tiempo'] ?? 0,
            'pagos_atrasados' => $datos['metricas']['pagos_atrasados'] ?? 0,
            'comparacion_mes_anterior' => $datos['comparacion_mes_anterior'] ?? null,
            'graficos' => $datos['graficos'] ?? null,
            'predicciones_ml' => $prediccionesML ?? null
        ];
    }
}
