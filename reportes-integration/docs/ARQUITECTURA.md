# 🏗️ ARQUITECTURA DE MICROSERVICIOS - SISTEMA DE REPORTES INTELIGENTES

## 📐 VISIÓN GENERAL

Este sistema implementa una arquitectura de microservicios donde **ML y n8n son servicios externos** que se integran con el proyecto principal de alquiler inmobiliario SIN modificar su arquitectura interna.

```
┌─────────────────────────────────────────────────────────────────┐
│                    CAPA DE PRESENTACIÓN                         │
│                                                                 │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │              FLUTTER APP (contract_smart-main)            │ │
│  │  • Pantallas de reportes                                 │ │
│  │  • Consumo de API REST                                   │ │
│  │  • NO conoce ML ni n8n directamente                      │ │
│  └────────────────┬──────────────────────────────────────────┘ │
└───────────────────┼──────────────────────────────────────────────┘
                    │ HTTP REST API
                    │
┌───────────────────▼──────────────────────────────────────────────┐
│                    CAPA DE BACKEND                               │
│                                                                  │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │       LARAVEL API (backend_smartcontract-main)            │ │
│  │                                                            │ │
│  │  ┌──────────────────────────────────────────────────────┐ │ │
│  │  │ NUEVOS COMPONENTES (Sin afectar arquitectura)       │ │ │
│  │  │                                                      │ │ │
│  │  │  • ReportesController (API endpoints)              │ │ │
│  │  │  • Reporte Model (Eloquent)                        │ │ │
│  │  │  • ReporteService (Business Logic)                 │ │ │
│  │  │  • Webhook receivers (n8n callbacks)               │ │ │
│  │  └──────────────────────────────────────────────────────┘ │ │
│  │                                                            │ │
│  │  COMPONENTES EXISTENTES (Sin modificar)                   │ │
│  │  • InmuebleController                                     │ │
│  │  • ContratoController                                     │ │
│  │  • PagoController                                         │ │
│  │  • BlockchainController                                   │ │
│  └────────────────┬───────────────────┬───────────────────────┘ │
└───────────────────┼───────────────────┼───────────────────────────┘
                    │                   │
                    │                   │ HTTP API Calls
        ┌───────────┴─────┐            │
        │                 │            │
        │ PostgreSQL      │            │
        │ (Existente)     │            │
        │                 │            │
        └─────────────────┘            │
                                       │
┌──────────────────────────────────────┼───────────────────────────┐
│              CAPA DE SERVICIOS EXTERNOS                          │
│                                      │                           │
│  ┌───────────────────────────────────▼─────────────────────┐    │
│  │            N8N WORKFLOW ENGINE                          │    │
│  │         (n8n-workflows/ - Servicio externo)             │    │
│  │                                                         │    │
│  │  Workflows:                                            │    │
│  │  1. Reporte Financiero con ML                          │    │
│  │  2. Predicción de Renovaciones                         │    │
│  │  3. Optimización de Precios                            │    │
│  │  4. Generación de PDFs                                 │    │
│  │                                                         │    │
│  │  Triggers:                                             │    │
│  │  • Webhook desde Laravel                               │    │
│  │  • Schedule (cron jobs)                                │    │
│  │                                                         │    │
│  │  Conexiones:                                           │    │
│  │  • PostgreSQL (read-only para reportes)               │    │
│  │  • ML Service (HTTP)                                   │    │
│  │  • OpenAI API                                          │    │
│  │  • SendGrid (emails)                                   │    │
│  │  • Cloudinary (PDFs)                                   │    │
│  │  • Laravel API (callbacks)                             │    │
│  └──────────────────┬──────────────────────────────────────┘    │
│                     │                                            │
│  ┌──────────────────▼──────────────────────────────────────┐    │
│  │         ML REPORTES SERVICE                             │    │
│  │      (ml-reportes-service/ - Servicio externo)          │    │
│  │                                                         │    │
│  │  FastAPI + Python                                      │    │
│  │                                                         │    │
│  │  Modelos ML:                                           │    │
│  │  • Predicción de Ingresos (Gradient Boosting)         │    │
│  │  • Probabilidad Renovación (Random Forest)            │    │
│  │  • Precio Óptimo (XGBoost)                            │    │
│  │  • Detección Anomalías (Isolation Forest)             │    │
│  │                                                         │    │
│  │  Endpoints:                                            │    │
│  │  • POST /api/v1/predict/ingresos                      │    │
│  │  • POST /api/v1/predict/renovacion                    │    │
│  │  • POST /api/v1/optimize/precio                       │    │
│  │  • POST /api/v1/train/models                          │    │
│  │                                                         │    │
│  │  Almacenamiento:                                       │    │
│  │  • Modelos entrenados (.pkl)                          │    │
│  │  • Scalers (.pkl)                                     │    │
│  └─────────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────┐
│                    SERVICIOS EXTERNOS                            │
│                                                                  │
│  • OpenAI GPT-4 (insights con IA)                              │
│  • SendGrid (envío de emails)                                   │
│  • Cloudinary (almacenamiento PDFs)                            │
│  • Google Maps API (datos de ubicación)                        │
└──────────────────────────────────────────────────────────────────┘
```

---

## 🔌 FLUJO DE DATOS

### Flujo 1: Generación de Reporte con ML

```
1. USUARIO solicita reporte desde Flutter
   ↓
2. Flutter → POST /api/reportes/generar-ml
   {user_id, tipo, periodo}
   ↓
3. Laravel (ReportesController):
   • Crea registro en DB (estado: 'generando')
   • NO hace cálculos ML directamente
   • Trigger n8n via webhook
   ↓
4. n8n recibe webhook:
   • Query PostgreSQL (datos históricos)
   • Llama ML Service (HTTP)
   ↓
5. ML Service:
   • Recibe datos
   • Ejecuta modelo ML
   • Retorna predicciones JSON
   ↓
6. n8n recibe predicciones:
   • Llama OpenAI (generar insights)
   • Genera PDF (Chart.js + HTML)
   • Sube PDF a Cloudinary
   • Callback a Laravel con resultados
   ↓
7. Laravel recibe callback:
   • Actualiza DB (estado: 'completado')
   • Guarda predicciones_ml
   • Guarda pdf_url
   • (Opcional) Notifica usuario via WebSocket
   ↓
8. Flutter consulta estado:
   • GET /api/reportes/{id}
   • Muestra reporte con predicciones
```

---

## 📡 CONTRATOS DE API (Interfaces)

### Laravel → ML Service

**Endpoint:** `POST http://localhost:8001/api/v1/predict/ingresos`

**Request:**
```json
{
  "user_id": 123,
  "historico": [
    {
      "fecha": "2025-01-01",
      "ingresos": 5000,
      "num_propiedades": 5,
      "num_ocupadas": 4,
      "contratos_activos": 4
    }
  ],
  "meses_predecir": 3
}
```

**Response:**
```json
{
  "predicciones": [
    {
      "mes_numero": 1,
      "mes_nombre": "Dic",
      "ingreso_predicho": 7800,
      "confianza": 92,
      "rango_min": 7600,
      "rango_max": 8000
    }
  ],
  "modelo_accuracy": {
    "r2_score": 0.89,
    "mae": 240
  }
}
```

### Laravel → n8n

**Endpoint:** `POST http://localhost:5678/webhook/reporte-financiero`

**Request:**
```json
{
  "reporte_id": 456,
  "user_id": 123,
  "tipo": "financiero",
  "periodo": "2025-11"
}
```

### n8n → Laravel (Callback)

**Endpoint:** `POST http://192.168.1.14:8000/api/webhooks/n8n/reporte-completado`

**Request:**
```json
{
  "reporte_id": 456,
  "predicciones_ml": { ... },
  "insights_ia": [ ... ],
  "pdf_url": "https://res.cloudinary.com/..."
}
```

---

## 🗄️ MODELO DE DATOS

### Tabla: `reportes` (Nueva en Laravel)

```sql
CREATE TABLE reportes (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    tipo VARCHAR(20) NOT NULL, -- 'financiero', 'propiedad', 'mercado', etc.
    periodo VARCHAR(20) NOT NULL, -- '2025-11', 'Q4-2025'
    datos JSONB, -- Datos calculados por Laravel
    predicciones_ml JSONB, -- Datos de ML Service
    insights_ia JSONB, -- Datos de OpenAI via n8n
    pdf_url VARCHAR(255),
    estado VARCHAR(20) DEFAULT 'generando', -- 'generando', 'completado', 'error'
    error_mensaje TEXT,
    generado_en TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_reportes_user_tipo_periodo ON reportes(user_id, tipo, periodo);
CREATE INDEX idx_reportes_estado ON reportes(estado);
```

**Campos clave:**
- `datos`: Cálculos normales de Laravel (ingresos, ocupación, etc.)
- `predicciones_ml`: JSON que viene del ML Service
- `insights_ia`: JSON que viene de n8n (OpenAI)

**Separación clara:** Laravel NO conoce detalles de ML, solo almacena resultados.

---

## 🔐 SEGURIDAD

### API Keys

**ML Service:**
```env
# ml-reportes-service/.env
ML_API_KEY=ml_secret_key_12345
DATABASE_URL=postgresql://readonly_user:pass@192.168.1.14:5432/db
```

**n8n:**
```env
# n8n usa credenciales internas
# No expone API key, usa webhooks públicos
```

**Laravel:**
```env
# backend_smartcontract-main/.env
N8N_WEBHOOK_URL=http://localhost:5678/webhook
ML_SERVICE_URL=http://localhost:8001
ML_SERVICE_API_KEY=ml_secret_key_12345
```

### Validación de Callbacks

```php
// Laravel - Webhook Controller
public function reporteCompletado(Request $request)
{
    // Validar que viene de n8n (opcional: shared secret)
    $secret = $request->header('X-N8N-Secret');
    if ($secret !== env('N8N_WEBHOOK_SECRET')) {
        abort(403, 'Invalid webhook secret');
    }

    // Procesar...
}
```

---

## 📦 DESPLIEGUE INDEPENDIENTE

### Opción 1: Desarrollo Local (Sin Docker)

```bash
# Terminal 1: Laravel (existente)
cd backend_smartcontract-main
php artisan serve --host=192.168.1.14 --port=8000

# Terminal 2: ML Service
cd ml-reportes-service
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8001

# Terminal 3: n8n (si tienes instalado)
n8n start

# Terminal 4: Flutter (existente)
cd contract_smart-main
flutter run
```

### Opción 2: Producción (Futura - con Docker)

Cada servicio tendrá su propio contenedor:
- `laravel-api` (puerto 8000)
- `ml-service` (puerto 8001)
- `n8n` (puerto 5678)
- `postgres` (puerto 5432)

---

## 🧪 TESTING

### Test de Integración

```bash
# Test: Laravel puede alcanzar ML Service
curl http://localhost:8001/health

# Test: n8n puede alcanzar Laravel
curl -X POST http://192.168.1.14:8000/api/webhooks/n8n/reporte-completado \
  -H "Content-Type: application/json" \
  -d '{"reporte_id": 1, "predicciones_ml": {}}'

# Test: Laravel puede alcanzar n8n
curl -X POST http://localhost:5678/webhook/test
```

---

## 🔄 ESCALABILIDAD

### Ventajas de esta Arquitectura

✅ **Independencia:** ML Service puede actualizarse sin tocar Laravel
✅ **Escalabilidad:** Cada servicio escala por separado
✅ **Mantenibilidad:** Código separado, responsabilidades claras
✅ **Reusabilidad:** ML Service puede usarse en otros proyectos
✅ **Testing:** Tests unitarios por servicio

### Limitaciones Actuales

⚠️ **Single Point of Failure:** Si ML Service cae, reportes con ML no funcionan
⚠️ **Latencia:** Múltiples llamadas HTTP aumentan tiempo de respuesta
⚠️ **Complejidad:** Más componentes = más puntos de monitoreo

### Mejoras Futuras

- Agregar cola de mensajes (RabbitMQ/Redis) para procesamiento asíncrono
- Implementar circuit breaker para ML Service
- Cache de predicciones frecuentes
- Health checks automáticos

---

## 📚 DOCUMENTACIÓN DE REFERENCIA

- **Laravel API:** `backend_smartcontract-main/routes/api.php`
- **ML Service API:** `ml-reportes-service/README.md`
- **n8n Workflows:** `n8n-workflows/workflows/README.md`
- **Postman Collection:** `reportes-integration/postman/`

---

## 🎯 PRINCIPIOS DE DISEÑO

1. **Separation of Concerns:** Cada servicio tiene una responsabilidad única
2. **API First:** Comunicación solo via APIs REST documentadas
3. **Database per Service:** ML Service tiene acceso read-only a PostgreSQL
4. **Loose Coupling:** Servicios independientes, fallan de forma aislada
5. **Observable:** Logs y métricas en cada servicio

---

**Última actualización:** 2025-11-17
**Versión:** 1.0.0
