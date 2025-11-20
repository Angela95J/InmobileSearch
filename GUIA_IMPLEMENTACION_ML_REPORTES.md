# 🚀 GUÍA DE IMPLEMENTACIÓN: SISTEMA DE REPORTES INTELIGENTES CON ML + N8N

**Proyecto:** Sistema de Alquiler Inmobiliario con Blockchain
**Tecnologías:** Laravel + Flutter + Ethereum + n8n + Machine Learning
**Fecha:** Noviembre 2025
**Duración Estimada:** 6-8 semanas

---

## 📋 TABLA DE CONTENIDOS

1. [Requisitos Previos](#requisitos-previos)
2. [Fase 1: Preparación del Entorno](#fase-1-preparación-del-entorno)
3. [Fase 2: Backend - Laravel](#fase-2-backend-laravel)
4. [Fase 3: Instalación y Configuración de n8n](#fase-3-instalación-y-configuración-de-n8n)
5. [Fase 4: Servicio de Machine Learning](#fase-4-servicio-de-machine-learning)
6. [Fase 5: Workflows de n8n](#fase-5-workflows-de-n8n)
7. [Fase 6: Frontend - Flutter](#fase-6-frontend-flutter)
8. [Fase 7: Integración Completa](#fase-7-integración-completa)
9. [Fase 8: Testing y Optimización](#fase-8-testing-y-optimización)
10. [Fase 9: Despliegue a Producción](#fase-9-despliegue-a-producción)
11. [Mantenimiento y Mejora Continua](#mantenimiento-y-mejora-continua)

---

## 📦 REQUISITOS PREVIOS

### Hardware Mínimo
- **Servidor/VPS:** 4GB RAM, 2 CPU cores, 50GB storage
- **Desarrollo:** 8GB RAM recomendado

### Software Base
```bash
✅ PHP 8.2+
✅ PostgreSQL 14+
✅ Node.js 18+ & npm
✅ Python 3.10+
✅ Docker & Docker Compose
✅ Git
✅ Flutter SDK 3.7+
```

### Cuentas de Servicios (Free Tier disponible)
- [ ] OpenAI API Key (GPT-4)
- [ ] SendGrid Account (emails)
- [ ] Cloudinary Account (almacenamiento PDF)
- [ ] n8n Cloud (opcional) o servidor para self-hosted

### Conocimientos Requeridos
- ⭐⭐⭐ Laravel (Eloquent, Migrations, Controllers)
- ⭐⭐☆ Flutter (Provider, HTTP requests)
- ⭐⭐☆ Python (pandas, scikit-learn)
- ⭐⭐☆ SQL (queries complejas)
- ⭐☆☆ Docker (básico)
- ⭐☆☆ n8n (se aprende rápido)

---

## 🔧 FASE 1: PREPARACIÓN DEL ENTORNO

### Semana 1 - Días 1-2: Setup Inicial

#### 1.1 Verificar Estado Actual del Proyecto

```bash
# Navegar al proyecto backend
cd C:\Users\Angela\Documents\msterias_2025\software2\proyFinal\backend_smartcontract-main

# Verificar versiones
php --version  # Debe ser 8.2+
composer --version
php artisan --version  # Laravel 12.24.0

# Verificar base de datos
php artisan migrate:status

# Verificar que el servidor corre
php artisan serve --host=192.168.1.14 --port=8000
```

#### 1.2 Crear Rama de Desarrollo

```bash
# Crear rama específica para reportes ML
git checkout -b feature/reportes-ml-n8n

# Verificar rama actual
git branch
```

#### 1.3 Instalar Dependencias PHP Adicionales

```bash
# En backend_smartcontract-main/
composer require barryvdh/laravel-dompdf  # Generación de PDFs
composer require maatwebsite/excel        # Exportación Excel (opcional)
composer require guzzlehttp/guzzle        # HTTP client para ML service
```

#### 1.4 Preparar Estructura de Directorios

```bash
# Crear nuevos directorios en backend
mkdir -p app/Http/Controllers/Reportes
mkdir -p app/Services/ML
mkdir -p app/Services/Reportes
mkdir -p storage/app/reportes
mkdir -p storage/app/ml_models

# Crear directorio para servicio ML (fuera de Laravel)
cd C:\Users\Angela\Documents\msterias_2025\software2\proyFinal
mkdir ml-service
cd ml-service
```

---

## 🗄️ FASE 2: BACKEND - LARAVEL

### Semana 1 - Días 3-5: Base de Datos y Modelos

#### 2.1 Crear Migración para Tabla de Reportes

```bash
cd backend_smartcontract-main
php artisan make:migration create_reportes_table
```

Editar archivo creado en `database/migrations/xxxx_create_reportes_table.php`:

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reportes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->enum('tipo', [
                'financiero',
                'propiedad',
                'mercado',
                'inquilinos',
                'prediccion',
                'eficiencia'
            ]);
            $table->string('periodo', 20); // "2025-11", "Q4-2025"
            $table->json('datos')->nullable(); // Datos del reporte
            $table->json('predicciones_ml')->nullable(); // Predicciones ML
            $table->string('pdf_url')->nullable(); // URL Cloudinary
            $table->enum('estado', ['generando', 'completado', 'error'])->default('generando');
            $table->text('error_mensaje')->nullable();
            $table->timestamp('generado_en')->nullable();
            $table->timestamps();

            // Índices para búsquedas rápidas
            $table->index(['user_id', 'tipo', 'periodo']);
            $table->index('estado');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reportes');
    }
};
```

Ejecutar migración:
```bash
php artisan migrate
```

#### 2.2 Crear Modelo Reporte

```bash
php artisan make:model Reporte
```

Editar `app/Models/Reporte.php`:

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Reporte extends Model
{
    use HasFactory;

    protected $table = 'reportes';

    protected $fillable = [
        'user_id',
        'tipo',
        'periodo',
        'datos',
        'predicciones_ml',
        'pdf_url',
        'estado',
        'error_mensaje',
        'generado_en'
    ];

    protected $casts = [
        'datos' => 'array',
        'predicciones_ml' => 'array',
        'generado_en' => 'datetime'
    ];

    // Relación con usuario (propietario)
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // Scopes para consultas comunes
    public function scopeCompletados($query)
    {
        return $query->where('estado', 'completado');
    }

    public function scopeTipo($query, $tipo)
    {
        return $query->where('tipo', $tipo);
    }

    public function scopePeriodo($query, $periodo)
    {
        return $query->where('periodo', $periodo);
    }
}
```

#### 2.3 Crear Servicios de Reportes

```bash
# Crear servicio para cálculos de reportes
touch app/Services/Reportes/ReporteFinancieroService.php
touch app/Services/Reportes/ReportePropiedadService.php
touch app/Services/Reportes/ReporteMercadoService.php
```

**Ejemplo: `app/Services/Reportes/ReporteFinancieroService.php`**

```php
<?php

namespace App\Services\Reportes;

use App\Models\Contrato;
use App\Models\Pago;
use App\Models\Inmueble;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class ReporteFinancieroService
{
    /**
     * Generar datos para reporte financiero mensual
     */
    public function generarDatosMensual(int $userId, string $mes): array
    {
        // Parsear periodo (formato: "2025-11")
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
            'graficos' => [
                'ingresos_6_meses' => $this->obtenerIngresos6Meses($userId, $fecha),
                'distribucion_pagos' => [
                    'labels' => ['A tiempo', 'Atrasados', 'Pendientes'],
                    'data' => [
                        $pagos['a_tiempo'],
                        $pagos['atrasados'],
                        $ingresos['pendientes']
                    ]
                ]
            ]
        ];
    }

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

    private function compararConMesAnterior(int $userId, string $mesActual, string $mesAnterior): array
    {
        // Obtener ingresos de ambos meses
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
}
```

#### 2.4 Crear Controladores de API

```bash
php artisan make:controller Api/ReportesController
```

Editar `app/Http/Controllers/Api/ReportesController.php`:

```php
<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Reporte;
use App\Services\Reportes\ReporteFinancieroService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;
use Carbon\Carbon;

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

        // Generar datos del mes actual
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
    }

    /**
     * Obtener reporte financiero completo
     * GET /api/reportes/financiero/{userId}/{mes}
     */
    public function financiero(Request $request, int $userId, string $mes)
    {
        // Verificar si ya existe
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

        // Generar nuevo reporte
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
    }

    /**
     * Generar reporte con ML (trigger workflow n8n)
     * POST /api/reportes/generar-ml
     */
    public function generarConML(Request $request)
    {
        $validated = $request->validate([
            'user_id' => 'required|integer|exists:users,id',
            'tipo' => 'required|in:financiero,propiedad,mercado,inquilinos,prediccion',
            'periodo' => 'required|string',
        ]);

        // Crear registro en estado "generando"
        $reporte = Reporte::create([
            'user_id' => $validated['user_id'],
            'tipo' => $validated['tipo'],
            'periodo' => $validated['periodo'],
            'estado' => 'generando'
        ]);

        // Trigger n8n workflow
        try {
            $n8nWebhookUrl = env('N8N_WEBHOOK_URL') . '/generate-report';

            $response = Http::post($n8nWebhookUrl, [
                'reporte_id' => $reporte->id,
                'user_id' => $validated['user_id'],
                'tipo' => $validated['tipo'],
                'periodo' => $validated['periodo']
            ]);

            if ($response->successful()) {
                return response()->json([
                    'success' => true,
                    'message' => 'Reporte en generación. Recibirás notificación cuando esté listo.',
                    'reporte_id' => $reporte->id
                ]);
            }

            throw new \Exception('Error al contactar servicio n8n');

        } catch (\Exception $e) {
            $reporte->update([
                'estado' => 'error',
                'error_mensaje' => $e->getMessage()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Error al generar reporte',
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
            'pdf_url' => 'nullable|string',
        ]);

        $reporte = Reporte::findOrFail($validated['reporte_id']);

        $reporte->update([
            'predicciones_ml' => $validated['predicciones_ml'] ?? null,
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
    }
}
```

#### 2.5 Agregar Rutas de API

Editar `routes/api.php`:

```php
use App\Http\Controllers\Api\ReportesController;

// Rutas de reportes (protegidas con Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::prefix('reportes')->group(function () {
        Route::get('/dashboard/{userId}', [ReportesController::class, 'dashboard']);
        Route::get('/financiero/{userId}/{mes}', [ReportesController::class, 'financiero']);
        Route::post('/generar-ml', [ReportesController::class, 'generarConML']);
    });
});

// Webhook para n8n (sin auth - proteger con token en header)
Route::post('/webhooks/n8n/reporte-completado', [ReportesController::class, 'reporteCompletado']);
```

#### 2.6 Configurar Variables de Entorno

Editar `.env`:

```env
# n8n Configuration
N8N_WEBHOOK_URL=http://localhost:5678/webhook
N8N_API_KEY=tu_api_key_secreta

# ML Service Configuration
ML_SERVICE_URL=http://localhost:8001
ML_SERVICE_API_KEY=tu_ml_api_key

# OpenAI (para n8n)
OPENAI_API_KEY=sk-...

# Cloudinary (para PDFs)
CLOUDINARY_CLOUD_NAME=tu_cloud_name
CLOUDINARY_API_KEY=tu_api_key
CLOUDINARY_API_SECRET=tu_api_secret
```

---

## 🔌 FASE 3: INSTALACIÓN Y CONFIGURACIÓN DE N8N

### Semana 2 - Días 1-2: Setup de n8n

#### 3.1 Opción A: n8n Cloud (Recomendado para empezar)

1. Ir a https://n8n.io/cloud
2. Crear cuenta (plan gratis disponible)
3. Copiar tu URL de workspace: `https://tu-workspace.app.n8n.cloud`
4. Generar API key desde Settings → API Keys

#### 3.2 Opción B: Self-Hosted con Docker (Producción)

Crear archivo `docker-compose.yml` en la raíz del proyecto:

```yaml
version: '3.8'

services:
  n8n:
    image: n8nio/n8n:latest
    container_name: n8n
    restart: unless-stopped
    ports:
      - "5678:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=admin
      - N8N_BASIC_AUTH_PASSWORD=tu_password_seguro
      - N8N_HOST=0.0.0.0
      - N8N_PORT=5678
      - N8N_PROTOCOL=http
      - NODE_ENV=production
      - WEBHOOK_URL=http://192.168.1.14:5678/
      - GENERIC_TIMEZONE=America/La_Paz
      - N8N_ENCRYPTION_KEY=tu_encryption_key_muy_segura
    volumes:
      - n8n_data:/home/node/.n8n
      - ./n8n-local-files:/files
    networks:
      - n8n-network

  # PostgreSQL para n8n (workflows storage)
  postgres-n8n:
    image: postgres:14
    container_name: postgres-n8n
    restart: unless-stopped
    environment:
      - POSTGRES_USER=n8n
      - POSTGRES_PASSWORD=n8n_password
      - POSTGRES_DB=n8n
    volumes:
      - postgres_n8n_data:/var/lib/postgresql/data
    networks:
      - n8n-network

volumes:
  n8n_data:
  postgres_n8n_data:

networks:
  n8n-network:
    driver: bridge
```

Iniciar n8n:

```bash
docker-compose up -d

# Verificar que está corriendo
docker ps | grep n8n

# Acceder a n8n
# http://localhost:5678
# Usuario: admin
# Contraseña: tu_password_seguro
```

#### 3.3 Instalar Dependencias de Python en n8n

Si usas self-hosted, necesitas agregar librerías Python:

```bash
# Entrar al container
docker exec -it n8n bash

# Instalar pip si no está
apk add --no-cache python3 py3-pip

# Instalar librerías ML
pip3 install scikit-learn pandas numpy joblib

# Salir
exit
```

#### 3.4 Configurar Credenciales en n8n

1. Abrir n8n: http://localhost:5678
2. Ir a **Settings** → **Credentials**
3. Agregar las siguientes credenciales:

**PostgreSQL:**
- Host: `192.168.1.14` (o tu IP)
- Database: `nombre_tu_bd`
- User: `tu_usuario`
- Password: `tu_password`
- Port: `5432`

**OpenAI:**
- API Key: `sk-...`

**HTTP Request (Laravel API):**
- Authentication: None (o Bearer Token si usas)
- Base URL: `http://192.168.1.14:8000/api`

**SendGrid:**
- API Key: `SG....`

---

## 🤖 FASE 4: SERVICIO DE MACHINE LEARNING

### Semana 2 - Días 3-5: Crear Microservicio ML con FastAPI

#### 4.1 Estructura del Proyecto ML

```bash
cd C:\Users\Angela\Documents\msterias_2025\software2\proyFinal\ml-service

# Crear estructura
mkdir -p app/{models,services,schemas,utils}
mkdir -p ml_models/{trained,scalers}
mkdir -p data/{raw,processed}
mkdir -p tests

# Crear archivos
touch app/__init__.py
touch app/main.py
touch app/config.py
touch requirements.txt
touch Dockerfile
touch .env
```

#### 4.2 Dependencias Python

**`requirements.txt`:**

```txt
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
pydantic-settings==2.1.0
scikit-learn==1.3.2
pandas==2.1.3
numpy==1.26.2
joblib==1.3.2
python-dotenv==1.0.0
psycopg2-binary==2.9.9
sqlalchemy==2.0.23
requests==2.31.0
```

Instalar:

```bash
# Crear entorno virtual
python -m venv venv

# Activar (Windows)
.\venv\Scripts\activate

# Activar (Linux/Mac)
source venv/bin/activate

# Instalar dependencias
pip install -r requirements.txt
```

#### 4.3 Configuración

**`app/config.py`:**

```python
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    # API
    API_V1_STR: str = "/api/v1"
    PROJECT_NAME: str = "ML Service - Reportes Inmobiliarios"

    # Database
    DATABASE_URL: str = "postgresql://user:password@192.168.1.14:5432/dbname"

    # ML Models
    MODELS_PATH: str = "./ml_models/trained"
    SCALERS_PATH: str = "./ml_models/scalers"

    # Security
    ML_API_KEY: str = "tu_api_key_secreta"

    class Config:
        env_file = ".env"

settings = Settings()
```

**`.env`:**

```env
DATABASE_URL=postgresql://usuario:password@192.168.1.14:5432/tu_base_datos
ML_API_KEY=mi_api_key_super_secreta_123
```

#### 4.4 Schemas (Pydantic Models)

**`app/schemas/predicciones.py`:**

```python
from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import date

class IngresosHistoricos(BaseModel):
    fecha: date
    ingresos: float
    num_propiedades: int
    num_ocupadas: int
    contratos_activos: int

class PrediccionIngresosRequest(BaseModel):
    user_id: int
    historico: List[IngresosHistoricos] = Field(..., min_length=6, max_length=24)
    meses_predecir: int = Field(default=3, ge=1, le=6)

class PrediccionIngresosMes(BaseModel):
    mes_numero: int
    mes_nombre: str
    ingreso_predicho: float
    confianza: float
    rango_min: float
    rango_max: float

class PrediccionIngresosResponse(BaseModel):
    predicciones: List[PrediccionIngresosMes]
    modelo_accuracy: dict
    feature_importance: dict

class ContratoRenovacion(BaseModel):
    contrato_id: int
    inquilino_nombre: str
    tasa_puntualidad: float  # 0-100
    dias_retraso_promedio: float
    num_pagos_atrasados: int
    num_pagos_totales: int
    duracion_contrato_meses: int
    precio_vs_mercado: float  # % diferencia
    tiempo_permanencia_meses: int
    calidad_propiedad_score: float  # 0-100
    num_mantenimientos: int
    respuesta_propietario_horas: float

class PrediccionRenovacionResponse(BaseModel):
    contrato_id: int
    inquilino_nombre: str
    probabilidad_renovacion: float
    nivel: str  # MUY ALTA, ALTA, MEDIA, BAJA
    accion_recomendada: str
    factores_positivos: List[str]
    factores_negativos: List[str]
```

#### 4.5 Servicio de ML - Predicción de Ingresos

**`app/services/prediccion_ingresos.py`:**

```python
import numpy as np
import pandas as pd
from sklearn.ensemble import GradientBoostingRegressor
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
import joblib
from pathlib import Path
from datetime import datetime, timedelta

class PrediccionIngresosService:
    def __init__(self, models_path: str, scalers_path: str):
        self.models_path = Path(models_path)
        self.scalers_path = Path(scalers_path)
        self.model = None
        self.scaler = None

    def preparar_features(self, df: pd.DataFrame) -> pd.DataFrame:
        """Feature engineering para predicción de ingresos"""
        df = df.copy()

        # Convertir fecha a características temporales
        df['mes'] = pd.to_datetime(df['fecha']).dt.month
        df['trimestre'] = pd.to_datetime(df['fecha']).dt.quarter
        df['es_mes_alto'] = df['mes'].isin([6, 7, 8]).astype(int)  # Jun-Ago

        # Crear lag features (ingresos previos)
        df['ingresos_lag_1'] = df['ingresos'].shift(1)
        df['ingresos_lag_2'] = df['ingresos'].shift(2)
        df['ingresos_lag_3'] = df['ingresos'].shift(3)

        # Rolling statistics
        df['ingresos_promedio_3m'] = df['ingresos'].rolling(3).mean()
        df['ingresos_promedio_6m'] = df['ingresos'].rolling(6).mean()
        df['ingresos_std_3m'] = df['ingresos'].rolling(3).std()

        # Tasa de ocupación
        df['tasa_ocupacion'] = df['num_ocupadas'] / df['num_propiedades']

        # Tendencia (pendiente de regresión lineal últimos 3 meses)
        df['tendencia'] = df['ingresos'].rolling(3).apply(
            lambda x: np.polyfit(range(len(x)), x, 1)[0] if len(x) == 3 else 0
        )

        return df

    def entrenar(self, datos_historicos: list) -> dict:
        """Entrenar modelo con datos históricos"""
        # Convertir a DataFrame
        df = pd.DataFrame(datos_historicos)

        # Feature engineering
        df = self.preparar_features(df)

        # Definir features
        feature_cols = [
            'ingresos_lag_1', 'ingresos_lag_2', 'ingresos_lag_3',
            'ingresos_promedio_3m', 'ingresos_promedio_6m',
            'ingresos_std_3m', 'tasa_ocupacion', 'tendencia',
            'num_propiedades', 'contratos_activos',
            'mes', 'trimestre', 'es_mes_alto'
        ]

        # Remover NaN (de los lags)
        df_clean = df.dropna()

        X = df_clean[feature_cols]
        y = df_clean['ingresos']

        # Split train/test
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=0.2, shuffle=False, random_state=42
        )

        # Normalizar
        self.scaler = StandardScaler()
        X_train_scaled = self.scaler.fit_transform(X_train)
        X_test_scaled = self.scaler.transform(X_test)

        # Entrenar modelo
        self.model = GradientBoostingRegressor(
            n_estimators=100,
            learning_rate=0.1,
            max_depth=5,
            min_samples_split=5,
            random_state=42
        )
        self.model.fit(X_train_scaled, y_train)

        # Evaluar
        train_score = self.model.score(X_train_scaled, y_train)
        test_score = self.model.score(X_test_scaled, y_test)

        y_pred = self.model.predict(X_test_scaled)
        mae = np.mean(np.abs(y_test - y_pred))

        # Guardar modelo y scaler
        self.models_path.mkdir(parents=True, exist_ok=True)
        self.scalers_path.mkdir(parents=True, exist_ok=True)

        joblib.dump(self.model, self.models_path / 'ingresos_model.pkl')
        joblib.dump(self.scaler, self.scalers_path / 'ingresos_scaler.pkl')

        return {
            'train_score': round(train_score, 3),
            'test_score': round(test_score, 3),
            'mae': round(mae, 2),
            'feature_importance': dict(zip(feature_cols, self.model.feature_importances_))
        }

    def cargar_modelo(self):
        """Cargar modelo entrenado"""
        model_path = self.models_path / 'ingresos_model.pkl'
        scaler_path = self.scalers_path / 'ingresos_scaler.pkl'

        if not model_path.exists() or not scaler_path.exists():
            raise FileNotFoundError("Modelo no encontrado. Debe entrenar primero.")

        self.model = joblib.load(model_path)
        self.scaler = joblib.load(scaler_path)

    def predecir(self, datos_historicos: list, meses_predecir: int = 3) -> dict:
        """Predecir ingresos futuros"""
        # Cargar modelo si no está cargado
        if self.model is None:
            self.cargar_modelo()

        # Preparar datos
        df = pd.DataFrame(datos_historicos)
        df = self.preparar_features(df)

        # Obtener últimos valores conocidos
        ultimo_registro = df.iloc[-1]

        predicciones = []
        meses_nombres = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
                        'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic']

        for i in range(1, meses_predecir + 1):
            # Calcular mes futuro
            fecha_actual = pd.to_datetime(ultimo_registro['fecha'])
            fecha_futura = fecha_actual + timedelta(days=30 * i)
            mes = fecha_futura.month

            # Crear features para predicción
            features = {
                'ingresos_lag_1': df['ingresos'].iloc[-1] if i == 1 else predicciones[-1]['ingreso_predicho'],
                'ingresos_lag_2': df['ingresos'].iloc[-2] if i == 1 else df['ingresos'].iloc[-1],
                'ingresos_lag_3': df['ingresos'].iloc[-3] if i == 1 else df['ingresos'].iloc[-2],
                'ingresos_promedio_3m': df['ingresos'].tail(3).mean(),
                'ingresos_promedio_6m': df['ingresos'].tail(6).mean(),
                'ingresos_std_3m': df['ingresos'].tail(3).std(),
                'tasa_ocupacion': ultimo_registro['tasa_ocupacion'],
                'tendencia': ultimo_registro['tendencia'],
                'num_propiedades': ultimo_registro['num_propiedades'],
                'contratos_activos': ultimo_registro['contratos_activos'],
                'mes': mes,
                'trimestre': (mes - 1) // 3 + 1,
                'es_mes_alto': 1 if mes in [6, 7, 8] else 0
            }

            # Predecir
            X_pred = pd.DataFrame([features])
            X_pred_scaled = self.scaler.transform(X_pred)
            prediccion = self.model.predict(X_pred_scaled)[0]

            # Calcular intervalo de confianza (±1 std del error)
            std_error = 200  # Aproximado, calcular del modelo

            predicciones.append({
                'mes_numero': i,
                'mes_nombre': meses_nombres[mes - 1],
                'ingreso_predicho': round(prediccion, 2),
                'confianza': round(self.model.score(
                    self.scaler.transform(df[list(features.keys())].dropna()),
                    df['ingresos'].iloc[len(df) - len(df[list(features.keys())].dropna()):]
                ) * 100, 1),
                'rango_min': round(prediccion - std_error, 2),
                'rango_max': round(prediccion + std_error, 2)
            })

        return {
            'predicciones': predicciones,
            'modelo_accuracy': {
                'r2_score': round(self.model.score(
                    self.scaler.transform(df[list(features.keys())].dropna()),
                    df['ingresos'].iloc[len(df) - len(df[list(features.keys())].dropna()):]
                ), 3)
            },
            'feature_importance': dict(zip(
                list(features.keys()),
                self.model.feature_importances_
            ))
        }
```

#### 4.6 API Principal

**`app/main.py`:**

```python
from fastapi import FastAPI, HTTPException, Header, Depends
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.schemas.predicciones import (
    PrediccionIngresosRequest,
    PrediccionIngresosResponse
)
from app.services.prediccion_ingresos import PrediccionIngresosService
import logging

# Configurar logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Crear app
app = FastAPI(
    title=settings.PROJECT_NAME,
    version="1.0.0",
    openapi_url=f"{settings.API_V1_STR}/openapi.json"
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # En producción: especificar dominios
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Inicializar servicios
servicio_ingresos = PrediccionIngresosService(
    models_path=settings.MODELS_PATH,
    scalers_path=settings.SCALERS_PATH
)

# Dependency para validar API Key
async def verificar_api_key(x_api_key: str = Header(...)):
    if x_api_key != settings.ML_API_KEY:
        raise HTTPException(status_code=403, detail="API Key inválida")
    return x_api_key

@app.get("/")
async def root():
    return {
        "message": "ML Service - Reportes Inmobiliarios",
        "version": "1.0.0",
        "status": "running"
    }

@app.get("/health")
async def health_check():
    return {"status": "healthy"}

@app.post(
    f"{settings.API_V1_STR}/predict/ingresos",
    response_model=PrediccionIngresosResponse,
    dependencies=[Depends(verificar_api_key)]
)
async def predecir_ingresos(request: PrediccionIngresosRequest):
    """
    Predecir ingresos futuros basado en histórico
    """
    try:
        logger.info(f"Prediciendo ingresos para user_id={request.user_id}")

        # Convertir datos a formato dict
        historico = [item.model_dump() for item in request.historico]

        # Predecir
        resultado = servicio_ingresos.predecir(
            datos_historicos=historico,
            meses_predecir=request.meses_predecir
        )

        return resultado

    except Exception as e:
        logger.error(f"Error en predicción: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.post(
    f"{settings.API_V1_STR}/train/ingresos",
    dependencies=[Depends(verificar_api_key)]
)
async def entrenar_modelo_ingresos(request: PrediccionIngresosRequest):
    """
    Entrenar/reentrenar modelo de predicción de ingresos
    """
    try:
        logger.info("Entrenando modelo de ingresos...")

        historico = [item.model_dump() for item in request.historico]

        metricas = servicio_ingresos.entrenar(datos_historicos=historico)

        return {
            "message": "Modelo entrenado exitosamente",
            "metricas": metricas
        }

    except Exception as e:
        logger.error(f"Error al entrenar: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)
```

#### 4.7 Dockerfile para ML Service

**`Dockerfile`:**

```dockerfile
FROM python:3.11-slim

WORKDIR /app

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Copiar requirements
COPY requirements.txt .

# Instalar dependencias Python
RUN pip install --no-cache-dir -r requirements.txt

# Copiar código
COPY ./app ./app
COPY ./ml_models ./ml_models

# Exponer puerto
EXPOSE 8001

# Comando de inicio
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8001"]
```

#### 4.8 Ejecutar ML Service

```bash
# Desarrollo
uvicorn app.main:app --reload --port 8001

# Producción con Docker
docker build -t ml-service .
docker run -d -p 8001:8001 --name ml-service ml-service

# Verificar
curl http://localhost:8001/health
```

---

## ⚙️ FASE 5: WORKFLOWS DE N8N

### Semana 3: Crear Workflows en n8n

#### 5.1 Workflow 1: Reporte Financiero con ML

**Pasos para crear en n8n UI:**

1. Crear nuevo workflow: "Reporte Financiero ML"
2. Agregar nodos en este orden:

**Estructura del Workflow:**

```
[Webhook]
    ↓
[PostgreSQL - Get User Data]
    ↓
[PostgreSQL - Get Ingresos Históricos]
    ↓
[Code - Prepare ML Data]
    ↓
[HTTP Request - ML Service Predict]
    ↓
[OpenAI - Generate Insights]
    ↓
[Code - Build Report Data]
    ↓
[HTTP Request - Save to Laravel]
    ↓
[SendGrid - Email Report]
```

**Configuración de cada nodo:**

**1. Webhook Trigger:**
- Método: POST
- Path: `reporte-financiero`
- Response Mode: "Using 'Respond to Webhook' Node"

**2. PostgreSQL - Get Ingresos Históricos:**
```sql
SELECT
  DATE_TRUNC('month', p.fecha_pago) as fecha,
  SUM(p.monto) as ingresos,
  COUNT(DISTINCT i.id) as num_propiedades,
  COUNT(DISTINCT CASE WHEN i.isOcupado THEN i.id END) as num_ocupadas,
  COUNT(DISTINCT c.id) as contratos_activos
FROM pagos p
JOIN contratos c ON p.contrato_id = c.id
JOIN inmuebles i ON c.inmueble_id = i.id
WHERE i.user_id = {{$json.user_id}}
  AND p.fecha_pago >= NOW() - INTERVAL '12 months'
GROUP BY DATE_TRUNC('month', p.fecha_pago)
ORDER BY fecha ASC
```

**3. Code Node - Prepare ML Data:**
```javascript
// Preparar datos para ML Service
const items = $input.all();

const historico = items.map(item => ({
  fecha: item.json.fecha,
  ingresos: parseFloat(item.json.ingresos),
  num_propiedades: parseInt(item.json.num_propiedades),
  num_ocupadas: parseInt(item.json.num_ocupadas),
  contratos_activos: parseInt(item.json.contratos_activos)
}));

return [{
  json: {
    user_id: $node["Webhook"].json.body.user_id,
    historico: historico,
    meses_predecir: 3
  }
}];
```

**4. HTTP Request - ML Service:**
- Method: POST
- URL: `http://localhost:8001/api/v1/predict/ingresos`
- Headers:
  - `X-API-Key`: `tu_ml_api_key`
  - `Content-Type`: `application/json`
- Body: `{{$json}}`

**5. OpenAI Node - Generate Insights:**
- Model: `gpt-4`
- Prompt:
```
Analiza estos datos financieros de alquiler inmobiliario y genera 3-5 insights accionables:

Predicciones ML:
{{$json.predicciones}}

Histórico:
{{$node["PostgreSQL"].json}}

Genera insights en este formato JSON:
{
  "insights": [
    {
      "tipo": "oportunidad" o "alerta",
      "prioridad": "alta/media/baja",
      "titulo": "título corto",
      "descripcion": "descripción detallada",
      "accion_recomendada": "acción específica",
      "impacto_estimado": "impacto monetario si aplica"
    }
  ]
}
```

**6. Code - Build Report Data:**
```javascript
const prediccionesML = $node["HTTP Request - ML Service"].json;
const insightsIA = JSON.parse($node["OpenAI"].json.choices[0].message.content);

return [{
  json: {
    reporte_id: $node["Webhook"].json.body.reporte_id,
    predicciones_ml: prediccionesML,
    insights_ia: insightsIA.insights
  }
}];
```

**7. HTTP Request - Save to Laravel:**
- Method: POST
- URL: `http://192.168.1.14:8000/api/webhooks/n8n/reporte-completado`
- Body: `{{$json}}`

**8. SendGrid - Email:**
- To: obtener del user
- Subject: `📊 Tu Reporte Financiero está listo - {{$now.format('MMMM YYYY')}}`
- Body: Template HTML con los insights

#### 5.2 Exportar Workflow como JSON

Una vez creado el workflow en n8n, exportarlo:

1. Click en menú "..." → "Download"
2. Guardar como `workflow_reporte_financiero.json`

**Ubicación sugerida:**
```
C:\Users\Angela\Documents\msterias_2025\software2\proyFinal\n8n-workflows\
├── workflow_reporte_financiero.json
├── workflow_renovacion_predictor.json
└── workflow_precio_optimizer.json
```

---

## 📱 FASE 6: FRONTEND - FLUTTER

### Semana 4: Implementar UI de Reportes

#### 6.1 Crear Modelos de Datos

**`contract_smart-main/lib/negocio/models/reporte_model.dart`:**

```dart
class ReporteModel {
  final int id;
  final int userId;
  final String tipo;
  final String periodo;
  final Map<String, dynamic>? datos;
  final Map<String, dynamic>? prediccionesML;
  final String? pdfUrl;
  final String estado;
  final DateTime? generadoEn;

  ReporteModel({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.periodo,
    this.datos,
    this.prediccionesML,
    this.pdfUrl,
    required this.estado,
    this.generadoEn,
  });

  factory ReporteModel.fromJson(Map<String, dynamic> json) {
    return ReporteModel(
      id: json['id'],
      userId: json['user_id'],
      tipo: json['tipo'],
      periodo: json['periodo'],
      datos: json['datos'],
      prediccionesML: json['predicciones_ml'],
      pdfUrl: json['pdf_url'],
      estado: json['estado'],
      generadoEn: json['generado_en'] != null
          ? DateTime.parse(json['generado_en'])
          : null,
    );
  }
}

class InsightIA {
  final String tipo; // 'oportunidad' o 'alerta'
  final String prioridad; // 'alta', 'media', 'baja'
  final String titulo;
  final String descripcion;
  final String accionRecomendada;
  final String? impactoEstimado;

  InsightIA({
    required this.tipo,
    required this.prioridad,
    required this.titulo,
    required this.descripcion,
    required this.accionRecomendada,
    this.impactoEstimado,
  });

  factory InsightIA.fromJson(Map<String, dynamic> json) {
    return InsightIA(
      tipo: json['tipo'],
      prioridad: json['prioridad'],
      titulo: json['titulo'],
      descripcion: json['descripcion'],
      accionRecomendada: json['accion_recomendada'],
      impactoEstimado: json['impacto_estimado'],
    );
  }
}
```

#### 6.2 Crear Service para Reportes

**`contract_smart-main/lib/datos/reportes_api_service.dart`:**

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../negocio/models/reporte_model.dart';

class ReportesApiService {
  final String baseUrl = 'http://192.168.1.14:8000/api';
  final String token;

  ReportesApiService({required this.token});

  Future<Map<String, dynamic>> getDashboard(int userId, {String? mes}) async {
    final mesParam = mes ?? DateTime.now().toString().substring(0, 7);
    final url = Uri.parse('$baseUrl/reportes/dashboard/$userId?mes=$mesParam');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data'];
    } else {
      throw Exception('Error al cargar dashboard');
    }
  }

  Future<ReporteModel> getReporteFinanciero(int userId, String mes) async {
    final url = Uri.parse('$baseUrl/reportes/financiero/$userId/$mes');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ReporteModel.fromJson(data['data']);
    } else {
      throw Exception('Error al cargar reporte');
    }
  }

  Future<Map<String, dynamic>> generarReporteML({
    required int userId,
    required String tipo,
    required String periodo,
  }) async {
    final url = Uri.parse('$baseUrl/reportes/generar-ml');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'user_id': userId,
        'tipo': tipo,
        'periodo': periodo,
      }),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error al generar reporte');
    }
  }
}
```

#### 6.3 Crear Provider

**`contract_smart-main/lib/presentacion/providers/reportes_provider.dart`:**

```dart
import 'package:flutter/material.dart';
import '../../datos/reportes_api_service.dart';
import '../../negocio/models/reporte_model.dart';

class ReportesProvider with ChangeNotifier {
  final ReportesApiService _apiService;

  Map<String, dynamic>? _dashboardData;
  List<InsightIA> _insightsIA = [];
  bool _isLoading = false;
  String? _error;

  ReportesProvider(this._apiService);

  Map<String, dynamic>? get dashboardData => _dashboardData;
  List<InsightIA> get insightsIA => _insightsIA;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> cargarDashboard(int userId, {String? mes}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _dashboardData = await _apiService.getDashboard(userId, mes: mes);

      // Parsear insights de IA si existen
      if (_dashboardData!['insights_ia'] != null) {
        _insightsIA = (_dashboardData!['insights_ia'] as List)
            .map((i) => InsightIA.fromJson(i))
            .toList();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> generarReporte({
    required int userId,
    required String tipo,
    required String periodo,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.generarReporteML(
        userId: userId,
        tipo: tipo,
        periodo: periodo,
      );

      // Recargar dashboard
      await cargarDashboard(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

#### 6.4 Pantalla Principal de Reportes

**`contract_smart-main/lib/presentacion/screens/reportes/reportes_dashboard_screen.dart`:**

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/reportes_provider.dart';
import '../../widgets/reportes/metric_card_widget.dart';
import '../../widgets/reportes/insight_card_widget.dart';

class ReportesDashboardScreen extends StatefulWidget {
  final int userId;

  const ReportesDashboardScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ReportesDashboardScreen> createState() => _ReportesDashboardScreenState();
}

class _ReportesDashboardScreenState extends State<ReportesDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ReportesProvider>(context, listen: false)
          .cargarDashboard(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<ReportesProvider>(context, listen: false)
                  .cargarDashboard(widget.userId);
            },
          ),
        ],
      ),
      body: Consumer<ReportesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  ElevatedButton(
                    onPressed: () {
                      provider.cargarDashboard(widget.userId);
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final data = provider.dashboardData;
          if (data == null) {
            return const Center(child: Text('No hay datos disponibles'));
          }

          final metricas = data['metricas'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título
                Text(
                  '📊 Resumen Ejecutivo - ${data['periodo']}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),

                // Métricas principales
                MetricCardWidget(
                  title: '💰 Ingresos del Mes',
                  value: '\$${metricas['ingresos_total']} USD',
                  change: metricas['ingresos_comparacion'] ?? 0,
                  color: Colors.green,
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: MetricCardWidget(
                        title: '📈 Ocupación',
                        value: '${metricas['ocupacion_porcentaje']}%',
                        change: metricas['ocupacion_comparacion'] ?? 0,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricCardWidget(
                        title: '📉 Morosidad',
                        value: '${metricas['morosidad_porcentaje']}%',
                        change: metricas['morosidad_comparacion'] ?? 0,
                        color: Colors.orange,
                        isInverted: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Insights de IA
                if (provider.insightsIA.isNotEmpty) ...[
                  Text(
                    '💡 Insights de IA',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  ...provider.insightsIA.map((insight) =>
                    InsightCardWidget(insight: insight)
                  ),
                  const SizedBox(height: 24),
                ],

                // Botón generar reporte completo
                ElevatedButton.icon(
                  onPressed: () {
                    provider.generarReporte(
                      userId: widget.userId,
                      tipo: 'financiero',
                      periodo: data['periodo'],
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Generar Reporte Completo con ML'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
```

#### 6.5 Widgets Personalizados

**`contract_smart-main/lib/presentacion/widgets/reportes/metric_card_widget.dart`:**

```dart
import 'package:flutter/material.dart';

class MetricCardWidget extends StatelessWidget {
  final String title;
  final String value;
  final double change; // % cambio vs mes anterior
  final Color color;
  final bool isInverted; // Para métricas donde menos es mejor (morosidad)

  const MetricCardWidget({
    Key? key,
    required this.title,
    required this.value,
    required this.change,
    required this.color,
    this.isInverted = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isPositive = isInverted ? change < 0 : change > 0;
    final changeColor = isPositive ? Colors.green : Colors.red;
    final changeIcon = isPositive ? Icons.arrow_upward : Icons.arrow_downward;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (change != 0)
                  Row(
                    children: [
                      Icon(changeIcon, color: changeColor, size: 16),
                      Text(
                        '${change.abs()}%',
                        style: TextStyle(
                          color: changeColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

**`contract_smart-main/lib/presentacion/widgets/reportes/insight_card_widget.dart`:**

```dart
import 'package:flutter/material.dart';
import '../../../negocio/models/reporte_model.dart';

class InsightCardWidget extends StatelessWidget {
  final InsightIA insight;

  const InsightCardWidget({Key? key, required this.insight}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isOportunidad = insight.tipo == 'oportunidad';
    final color = isOportunidad ? Colors.green : Colors.orange;
    final icon = isOportunidad ? Icons.trending_up : Icons.warning;

    return Card(
      color: color.withOpacity(0.1),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    insight.titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(insight.descripcion),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      insight.accionRecomendada,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            if (insight.impactoEstimado != null) ...[
              const SizedBox(height: 4),
              Text(
                'Impacto: ${insight.impactoEstimado}',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

---

## 🔗 FASE 7: INTEGRACIÓN COMPLETA

### Semana 5: Conectar Todos los Componentes

#### 7.1 Verificar Conectividad

**Test 1: Laravel → PostgreSQL**
```bash
cd backend_smartcontract-main
php artisan tinker

# Ejecutar
\App\Models\Reporte::count();
# Debe retornar 0 o número de reportes
```

**Test 2: ML Service → PostgreSQL**
```bash
cd ml-service
# Crear script de test
python -c "
import psycopg2
conn = psycopg2.connect('postgresql://user:pass@192.168.1.14/db')
cursor = conn.cursor()
cursor.execute('SELECT COUNT(*) FROM pagos')
print(cursor.fetchone())
"
```

**Test 3: n8n → Laravel API**
En n8n, crear workflow de test:
```
HTTP Request → GET http://192.168.1.14:8000/api/reportes/dashboard/1
```

**Test 4: n8n → ML Service**
```
HTTP Request → POST http://localhost:8001/health
```

#### 7.2 Crear Script de Inicialización Completo

**`scripts/init_ml_reportes.sh`:**

```bash
#!/bin/bash

echo "🚀 Inicializando Sistema de Reportes ML..."

# 1. Verificar servicios base
echo "📊 Verificando PostgreSQL..."
pg_isready -h 192.168.1.14 -p 5432

# 2. Migraciones Laravel
echo "🔧 Ejecutando migraciones..."
cd backend_smartcontract-main
php artisan migrate

# 3. Iniciar ML Service
echo "🤖 Iniciando ML Service..."
cd ../ml-service
uvicorn app.main:app --host 0.0.0.0 --port 8001 &
ML_PID=$!

# 4. Iniciar n8n (si self-hosted)
echo "⚙️ Iniciando n8n..."
docker-compose up -d n8n

# 5. Seed de datos de prueba (opcional)
echo "🌱 Generando datos de prueba..."
cd ../backend_smartcontract-main
php artisan db:seed --class=ReportesSeeder

# 6. Entrenar modelos ML con datos iniciales
echo "🎓 Entrenando modelos ML..."
curl -X POST http://localhost:8001/api/v1/train/ingresos \
  -H "X-API-Key: tu_ml_api_key" \
  -H "Content-Type: application/json" \
  -d @scripts/training_data.json

echo "✅ Sistema iniciado correctamente!"
echo "📝 URLs:"
echo "  - Laravel API: http://192.168.1.14:8000"
echo "  - ML Service: http://localhost:8001"
echo "  - n8n: http://localhost:5678"
```

---

## 🧪 FASE 8: TESTING Y OPTIMIZACIÓN

### Semana 6: Pruebas Exhaustivas

#### 8.1 Tests Unitarios Laravel

**`backend_smartcontract-main/tests/Feature/ReportesTest.php`:**

```php
<?php

namespace Tests\Feature;

use Tests\TestCase;
use App\Models\User;
use App\Models\Reporte;
use Illuminate\Foundation\Testing\RefreshDatabase;

class ReportesTest extends TestCase
{
    use RefreshDatabase;

    public function test_puede_obtener_dashboard()
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->getJson("/api/reportes/dashboard/{$user->id}");

        $response->assertStatus(200)
                 ->assertJsonStructure([
                     'success',
                     'data' => [
                         'periodo',
                         'metricas',
                         'graficos'
                     ]
                 ]);
    }

    public function test_puede_generar_reporte_ml()
    {
        $user = User::factory()->create();

        $response = $this->actingAs($user)->postJson('/api/reportes/generar-ml', [
            'user_id' => $user->id,
            'tipo' => 'financiero',
            'periodo' => '2025-11'
        ]);

        $response->assertStatus(200);

        $this->assertDatabaseHas('reportes', [
            'user_id' => $user->id,
            'tipo' => 'financiero',
            'periodo' => '2025-11'
        ]);
    }
}
```

Ejecutar:
```bash
php artisan test --filter ReportesTest
```

#### 8.2 Tests ML Service

**`ml-service/tests/test_prediccion_ingresos.py`:**

```python
import pytest
from app.services.prediccion_ingresos import PrediccionIngresosService
from datetime import date

@pytest.fixture
def servicio():
    return PrediccionIngresosService(
        models_path="./ml_models/trained",
        scalers_path="./ml_models/scalers"
    )

def test_preparar_features(servicio):
    import pandas as pd

    data = pd.DataFrame([
        {'fecha': date(2025, 1, 1), 'ingresos': 5000, 'num_propiedades': 5, 'num_ocupadas': 4, 'contratos_activos': 4},
        {'fecha': date(2025, 2, 1), 'ingresos': 5200, 'num_propiedades': 5, 'num_ocupadas': 5, 'contratos_activos': 5},
    ])

    result = servicio.preparar_features(data)

    assert 'mes' in result.columns
    assert 'tasa_ocupacion' in result.columns

def test_prediccion(servicio):
    # Datos de prueba
    historico = [
        {'fecha': date(2025, i, 1), 'ingresos': 5000 + i*100,
         'num_propiedades': 5, 'num_ocupadas': 4, 'contratos_activos': 4}
        for i in range(1, 13)
    ]

    # Predecir
    resultado = servicio.predecir(historico, meses_predecir=3)

    assert 'predicciones' in resultado
    assert len(resultado['predicciones']) == 3
    assert resultado['predicciones'][0]['ingreso_predicho'] > 0
```

Ejecutar:
```bash
pytest tests/ -v
```

#### 8.3 Tests End-to-End

Crear script de test completo `scripts/test_e2e.sh`:

```bash
#!/bin/bash

echo "🧪 Ejecutando Tests End-to-End..."

USER_ID=1
PERIODO="2025-11"

# 1. Test Laravel API
echo "1️⃣ Testing Laravel API..."
DASHBOARD_RESPONSE=$(curl -s -X GET \
  "http://192.168.1.14:8000/api/reportes/dashboard/$USER_ID?mes=$PERIODO")

if echo "$DASHBOARD_RESPONSE" | grep -q "success"; then
  echo "✅ Laravel API OK"
else
  echo "❌ Laravel API FAIL"
  exit 1
fi

# 2. Test ML Service
echo "2️⃣ Testing ML Service..."
ML_HEALTH=$(curl -s http://localhost:8001/health)

if echo "$ML_HEALTH" | grep -q "healthy"; then
  echo "✅ ML Service OK"
else
  echo "❌ ML Service FAIL"
  exit 1
fi

# 3. Test Generación de Reporte
echo "3️⃣ Testing Generación de Reporte..."
REPORTE_RESPONSE=$(curl -s -X POST \
  "http://192.168.1.14:8000/api/reportes/generar-ml" \
  -H "Content-Type: application/json" \
  -d "{\"user_id\": $USER_ID, \"tipo\": \"financiero\", \"periodo\": \"$PERIODO\"}")

if echo "$REPORTE_RESPONSE" | grep -q "success"; then
  echo "✅ Generación de Reporte OK"
else
  echo "❌ Generación de Reporte FAIL"
  exit 1
fi

echo "🎉 Todos los tests pasaron!"
```

---

## 🚀 FASE 9: DESPLIEGUE A PRODUCCIÓN

### Semana 7-8: Deployment

#### 9.1 Preparar Servidor (VPS/Cloud)

Recomendaciones:
- **DigitalOcean Droplet**: 4GB RAM, 2 CPU ($24/mes)
- **AWS EC2**: t3.medium
- **Heroku**: Dyno Performance-M

#### 9.2 Docker Compose Completo para Producción

**`docker-compose.prod.yml`:**

```yaml
version: '3.8'

services:
  # Laravel API
  laravel:
    build: ./backend_smartcontract-main
    ports:
      - "8000:8000"
    environment:
      - DB_HOST=postgres
      - DB_DATABASE=inmobiliaria
      - N8N_WEBHOOK_URL=http://n8n:5678/webhook
      - ML_SERVICE_URL=http://ml-service:8001
    depends_on:
      - postgres
    networks:
      - app-network

  # ML Service
  ml-service:
    build: ./ml-service
    ports:
      - "8001:8001"
    environment:
      - DATABASE_URL=postgresql://user:pass@postgres:5432/inmobiliaria
    volumes:
      - ml-models:/app/ml_models
    networks:
      - app-network

  # n8n
  n8n:
    image: n8nio/n8n:latest
    ports:
      - "5678:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=${N8N_USER}
      - N8N_BASIC_AUTH_PASSWORD=${N8N_PASSWORD}
      - WEBHOOK_URL=https://tu-dominio.com/webhook
    volumes:
      - n8n_data:/home/node/.n8n
    networks:
      - app-network

  # PostgreSQL
  postgres:
    image: postgres:14
    environment:
      - POSTGRES_DB=inmobiliaria
      - POSTGRES_USER=${DB_USER}
      - POSTGRES_PASSWORD=${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - app-network

  # Nginx (Reverse Proxy)
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - certbot-certs:/etc/letsencrypt
    depends_on:
      - laravel
      - n8n
      - ml-service
    networks:
      - app-network

volumes:
  postgres_data:
  n8n_data:
  ml-models:
  certbot-certs:

networks:
  app-network:
    driver: bridge
```

#### 9.3 Script de Deployment

**`scripts/deploy.sh`:**

```bash
#!/bin/bash

echo "🚀 Iniciando Deployment..."

# 1. Pull latest code
git pull origin main

# 2. Build & restart containers
docker-compose -f docker-compose.prod.yml down
docker-compose -f docker-compose.prod.yml build
docker-compose -f docker-compose.prod.yml up -d

# 3. Migrations
docker-compose -f docker-compose.prod.yml exec laravel php artisan migrate --force

# 4. Verify health
sleep 10
curl -f http://localhost:8000/health || exit 1
curl -f http://localhost:8001/health || exit 1

echo "✅ Deployment completado!"
```

---

## 📈 MANTENIMIENTO Y MEJORA CONTINUA

### Tareas Mensuales

#### 1. Reentrenamiento de Modelos ML
```bash
# Ejecutar el primer día de cada mes
0 0 1 * * /scripts/retrain_ml_models.sh
```

**`scripts/retrain_ml_models.sh`:**
```bash
#!/bin/bash
curl -X POST http://localhost:8001/api/v1/train/ingresos \
  -H "X-API-Key: $ML_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$(psql -h localhost -U user -d inmobiliaria -t -c \
    'SELECT json_agg(row_to_json(t)) FROM (SELECT * FROM ingresos_historicos) t')"
```

#### 2. Monitoreo de Precisión ML
```python
# scripts/monitor_ml_accuracy.py
# Comparar predicciones vs realidad
# Alertar si accuracy < 80%
```

#### 3. Backup de Modelos
```bash
# Cada semana
tar -czf ml_models_backup_$(date +%Y%m%d).tar.gz ml-service/ml_models/
```

---

## 📚 RECURSOS ADICIONALES

### Documentación Oficial
- [Laravel Docs](https://laravel.com/docs)
- [n8n Docs](https://docs.n8n.io)
- [scikit-learn](https://scikit-learn.org/stable/)
- [FastAPI](https://fastapi.tiangolo.com)
- [Flutter](https://flutter.dev/docs)

### Tutoriales Recomendados
- n8n + ML: https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.code/
- Time Series con scikit-learn
- Flutter Charts: fl_chart package

---

## ✅ CHECKLIST FINAL

### Backend
- [ ] Migración `reportes` ejecutada
- [ ] Modelo `Reporte.php` creado
- [ ] Service `ReporteFinancieroService` implementado
- [ ] Controller `ReportesController` funcionando
- [ ] Rutas API agregadas
- [ ] Variables .env configuradas

### ML Service
- [ ] FastAPI corriendo en puerto 8001
- [ ] Endpoint `/predict/ingresos` funcional
- [ ] Modelos entrenados y guardados
- [ ] Tests pasando

### n8n
- [ ] n8n instalado y accesible
- [ ] Credenciales configuradas
- [ ] Workflow importado
- [ ] Webhook testeado

### Flutter
- [ ] Models creados
- [ ] API Service implementado
- [ ] Provider configurado
- [ ] Pantalla de reportes funcional
- [ ] Widgets personalizados

### Integración
- [ ] Laravel → PostgreSQL ✅
- [ ] Laravel → n8n ✅
- [ ] n8n → ML Service ✅
- [ ] n8n → OpenAI ✅
- [ ] Flutter → Laravel ✅

### Producción
- [ ] Docker Compose configurado
- [ ] SSL/HTTPS habilitado
- [ ] Backups automatizados
- [ ] Monitoring configurado

---

## 🆘 TROUBLESHOOTING COMÚN

### Error: "Cannot connect to ML Service"
```bash
# Verificar que el servicio está corriendo
curl http://localhost:8001/health

# Ver logs
docker logs ml-service
```

### Error: "n8n workflow fails"
- Verificar credenciales en n8n
- Revisar execution logs en n8n UI
- Validar que URLs son accesibles desde n8n

### Error: "Modelo no encontrado"
- Entrenar modelo primero: `POST /api/v1/train/ingresos`
- Verificar que directorio `ml_models/trained` existe

---

**¡Listo! Con esta guía tienes todo para implementar el sistema completo de Reportes Inteligentes con ML. 🎉**

**Tiempo estimado total: 6-8 semanas**
**Complejidad: Media-Alta**
**Valor agregado: MÁXIMO 🚀**
