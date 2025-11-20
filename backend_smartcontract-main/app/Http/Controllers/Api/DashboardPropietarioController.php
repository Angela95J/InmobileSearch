<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\DashboardPropietarioService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

/**
 * Controlador para el dashboard del propietario
 */
class DashboardPropietarioController extends Controller
{
    protected DashboardPropietarioService $dashboardService;

    public function __construct(DashboardPropietarioService $dashboardService)
    {
        $this->dashboardService = $dashboardService;
    }

    /**
     * Obtener todas las estadísticas del dashboard
     *
     * GET /api/dashboard/propietario/{userId}
     */
    public function index(Request $request, int $userId)
    {
        try {
            $estadisticas = $this->dashboardService->obtenerEstadisticas($userId);

            return response()->json([
                'success' => true,
                'data' => $estadisticas
            ]);

        } catch (\Exception $e) {
            Log::error("Error al obtener dashboard del propietario", [
                'user_id' => $userId,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'success' => false,
                'error' => 'Error al cargar estadísticas del dashboard'
            ], 500);
        }
    }
}
