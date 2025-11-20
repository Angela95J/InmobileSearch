# 🤖 ML REPORTES SERVICE

**Servicio independiente de Machine Learning para predicciones en reportes inmobiliarios**

---

## 📋 DESCRIPCIÓN

Este servicio es un **microservicio FastAPI independiente** que NO forma parte del código Laravel principal.

**Responsabilidades:**
- ✅ Predicción de ingresos futuros
- ✅ Probabilidad de renovación de contratos
- ✅ Optimización de precios de renta
- ✅ Detección de anomalías en pagos
- ✅ Entrenamiento y actualización de modelos ML

**NO hace:**
- ❌ Gestión de base de datos (solo lectura)
- ❌ Autenticación de usuarios (confía en Laravel)
- ❌ Lógica de negocio inmobiliaria

---

## 🏗️ ARQUITECTURA

```
ml-reportes-service/
├── app/
│   ├── __init__.py
│   ├── main.py                    # FastAPI app principal
│   ├── config.py                  # Configuración
│   ├── dependencies.py            # Validación API Key
│   │
│   ├── models/                    # Pydantic models (schemas)
│   │   ├── __init__.py
│   │   ├── prediccion_ingresos.py
│   │   ├── prediccion_renovacion.py
│   │   └── optimizacion_precio.py
│   │
│   ├── services/                  # Lógica ML
│   │   ├── __init__.py
│   │   ├── ingresos_predictor.py
│   │   ├── renovacion_predictor.py
│   │   └── precio_optimizer.py
│   │
│   └── utils/                     # Utilidades
│       ├── __init__.py
│       ├── db_connector.py        # PostgreSQL read-only
│       └── feature_engineering.py
│
├── models/                        # Modelos ML entrenados
│   ├── trained/
│   │   ├── ingresos_model.pkl
│   │   └── renovacion_model.pkl
│   └── scalers/
│       ├── ingresos_scaler.pkl
│       └── renovacion_scaler.pkl
│
├── data/                          # Datos de entrenamiento
│   ├── raw/
│   └── processed/
│
├── tests/                         # Tests unitarios
│   ├── test_ingresos.py
│   └── test_renovacion.py
│
├── scripts/                       # Scripts de utilidad
│   ├── train_models.py
│   └── evaluate_models.py
│
├── requirements.txt
├── .env.example
├── Dockerfile                     # Para futura containerización
└── README.md
```

---

## 🚀 INSTALACIÓN

### Requisitos

- Python 3.10+
- pip
- PostgreSQL client libraries

### Setup Local

```bash
# 1. Navegar al directorio
cd ml-reportes-service

# 2. Crear entorno virtual
python -m venv venv

# 3. Activar entorno virtual
# Windows
venv\Scripts\activate

# Linux/Mac
source venv/bin/activate

# 4. Instalar dependencias
pip install -r requirements.txt

# 5. Configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales

# 6. Verificar instalación
python -c "import sklearn, pandas, fastapi; print('OK')"
```

---

## ⚙️ CONFIGURACIÓN

### Archivo `.env`

```env
# Database (Read-Only)
DATABASE_URL=postgresql://readonly_user:password@192.168.1.14:5432/inmobiliaria

# API Security
ML_API_KEY=tu_api_key_super_secreta_123

# ML Models
MODELS_PATH=./models/trained
SCALERS_PATH=./models/scalers

# Environment
ENVIRONMENT=development  # development, production
LOG_LEVEL=INFO
```

### Crear Usuario Read-Only en PostgreSQL

```sql
-- Ejecutar en PostgreSQL
CREATE USER ml_readonly WITH PASSWORD 'secure_password';
GRANT CONNECT ON DATABASE inmobiliaria TO ml_readonly;
GRANT USAGE ON SCHEMA public TO ml_readonly;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO ml_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO ml_readonly;
```

---

## 🎯 USO

### Iniciar Servidor

```bash
# Desarrollo (con hot-reload)
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001

# Producción
uvicorn app.main:app --host 0.0.0.0 --port 8001 --workers 4
```

### Verificar Health

```bash
curl http://localhost:8001/health
```

**Response:**
```json
{
  "status": "healthy",
  "service": "ML Reportes Service",
  "version": "1.0.0"
}
```

---

## 📡 API ENDPOINTS

### 1. Predicción de Ingresos

**Endpoint:** `POST /api/v1/predict/ingresos`

**Headers:**
```
X-API-Key: tu_api_key_super_secreta_123
Content-Type: application/json
```

**Request Body:**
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
    },
    {
      "fecha": "2025-02-01",
      "ingresos": 5200,
      "num_propiedades": 5,
      "num_ocupadas": 5,
      "contratos_activos": 5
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
      "confianza": 92.5,
      "rango_min": 7600,
      "rango_max": 8000
    }
  ],
  "modelo_accuracy": {
    "r2_score": 0.89,
    "mae": 240
  },
  "feature_importance": {
    "ingresos_lag_1": 0.35,
    "tasa_ocupacion": 0.22
  }
}
```

**Ejemplo cURL:**
```bash
curl -X POST http://localhost:8001/api/v1/predict/ingresos \
  -H "X-API-Key: tu_api_key_super_secreta_123" \
  -H "Content-Type: application/json" \
  -d @data/ejemplo_request.json
```

---

### 2. Predicción de Renovación

**Endpoint:** `POST /api/v1/predict/renovacion`

**Request Body:**
```json
{
  "contratos": [
    {
      "contrato_id": 45,
      "inquilino_nombre": "Juan Pérez",
      "tasa_puntualidad": 95.5,
      "dias_retraso_promedio": 2.3,
      "num_pagos_atrasados": 1,
      "num_pagos_totales": 12,
      "duracion_contrato_meses": 12,
      "precio_vs_mercado": -5.0,
      "tiempo_permanencia_meses": 18
    }
  ]
}
```

**Response:**
```json
{
  "predicciones": [
    {
      "contrato_id": 45,
      "inquilino_nombre": "Juan Pérez",
      "probabilidad_renovacion": 92.3,
      "nivel": "MUY ALTA",
      "accion_recomendada": "Enviar oferta de renovación con descuento por pago anticipado",
      "factores_positivos": [
        "Puntualidad excelente: 95.5%",
        "Tiempo en propiedad: 18 meses"
      ],
      "factores_negativos": []
    }
  ]
}
```

---

### 3. Optimización de Precio

**Endpoint:** `POST /api/v1/optimize/precio`

**Request Body:**
```json
{
  "propiedad_id": 301,
  "num_habitaciones": 2,
  "num_banos": 1,
  "area_m2": 65,
  "latitude": -17.3935,
  "longitude": -66.1570,
  "precio_actual": 600,
  "precio_mercado": 650
}
```

**Response:**
```json
{
  "precio_actual": 600,
  "precio_optimo_recomendado": 650,
  "diferencia_porcentaje": 8.3,
  "impacto_anual_estimado": 550,
  "escenarios": [
    {
      "precio_mensual": 600,
      "dias_vacancia_estimados": 12,
      "tasa_ocupacion": 96.7,
      "ingreso_anual_estimado": 6960
    },
    {
      "precio_mensual": 650,
      "dias_vacancia_estimados": 18,
      "tasa_ocupacion": 95.1,
      "ingreso_anual_estimado": 7410
    }
  ]
}
```

---

### 4. Entrenar Modelos

**Endpoint:** `POST /api/v1/train/ingresos`

**Descripción:** Re-entrena el modelo con datos actualizados. Solo llamar cuando hay datos nuevos significativos (ej: mensualmente).

**Request Body:**
```json
{
  "user_id": 123,
  "historico": [
    // Mínimo 12 meses de datos
  ]
}
```

**Response:**
```json
{
  "message": "Modelo entrenado exitosamente",
  "metricas": {
    "train_score": 0.92,
    "test_score": 0.89,
    "mae": 240,
    "mse": 98500
  },
  "modelo_guardado_en": "./models/trained/ingresos_model.pkl"
}
```

---

## 🧪 TESTING

### Ejecutar Tests

```bash
# Todos los tests
pytest

# Tests específicos
pytest tests/test_ingresos.py -v

# Con coverage
pytest --cov=app tests/
```

### Test Manual

```bash
# Test de predicción con datos de ejemplo
python scripts/test_prediction.py
```

---

## 📊 MODELOS ML IMPLEMENTADOS

### 1. Predicción de Ingresos
- **Algoritmo:** Gradient Boosting Regressor
- **Features:** 13 variables (ingresos históricos, ocupación, estacionalidad)
- **Accuracy esperado:** R² > 0.85
- **Reentrenamiento:** Mensual

### 2. Probabilidad de Renovación
- **Algoritmo:** Random Forest Classifier
- **Features:** 9 variables (comportamiento de pago, duración, precio)
- **Accuracy esperado:** 82-88%
- **Reentrenamiento:** Bimestral

### 3. Optimización de Precio
- **Algoritmo:** XGBoost + Optimization
- **Features:** 15 variables (ubicación, amenidades, mercado)
- **Accuracy esperado:** 87%
- **Reentrenamiento:** Trimestral

---

## 🔒 SEGURIDAD

### Autenticación

Todos los endpoints requieren API Key en header:

```
X-API-Key: tu_api_key_super_secreta_123
```

**Ejemplo Python:**
```python
import requests

headers = {
    'X-API-Key': 'tu_api_key_super_secreta_123',
    'Content-Type': 'application/json'
}

response = requests.post(
    'http://localhost:8001/api/v1/predict/ingresos',
    headers=headers,
    json=payload
)
```

### Rate Limiting

- Producción: 100 requests/minuto por IP
- Desarrollo: Sin límite

---

## 📈 MONITOREO

### Logs

```bash
# Ver logs en tiempo real
tail -f logs/ml-service.log
```

### Métricas

Endpoint de métricas:
```bash
curl http://localhost:8001/metrics
```

**Response:**
```json
{
  "total_predictions": 1523,
  "avg_response_time_ms": 245,
  "model_accuracy": {
    "ingresos": 0.89,
    "renovacion": 0.85
  },
  "last_training": "2025-11-01T10:30:00Z"
}
```

---

## 🐛 TROUBLESHOOTING

### Error: "Model not found"

```bash
# Entrenar modelo
python scripts/train_models.py
```

### Error: "Database connection failed"

Verificar:
1. PostgreSQL está corriendo
2. Credenciales en `.env` son correctas
3. Usuario tiene permisos SELECT

```bash
# Test manual de conexión
python -c "
import psycopg2
conn = psycopg2.connect('postgresql://user:pass@192.168.1.14/db')
print('Conexión OK')
"
```

### Error: "API Key invalid"

Verificar que `X-API-Key` en request coincide con `ML_API_KEY` en `.env`

---

## 📚 RECURSOS

### Documentación Interactiva (Swagger)

Una vez iniciado el servidor:
- **Swagger UI:** http://localhost:8001/docs
- **ReDoc:** http://localhost:8001/redoc

### Ejemplos

Ver carpeta `examples/` para:
- Requests de ejemplo
- Scripts de integración
- Notebooks de Jupyter con análisis

---

## 🤝 INTEGRACIÓN CON LARAVEL

### Desde Laravel (PHP)

```php
use Illuminate\Support\Facades\Http;

$response = Http::withHeaders([
    'X-API-Key' => env('ML_SERVICE_API_KEY')
])->post(env('ML_SERVICE_URL') . '/api/v1/predict/ingresos', [
    'user_id' => 123,
    'historico' => $historico,
    'meses_predecir' => 3
]);

if ($response->successful()) {
    $predicciones = $response->json();
    // Guardar en DB
    Reporte::where('id', $reporteId)->update([
        'predicciones_ml' => $predicciones
    ]);
}
```

### Desde n8n

Agregar nodo **HTTP Request:**
- Method: POST
- URL: `http://localhost:8001/api/v1/predict/ingresos`
- Headers: `X-API-Key: {{$credentials.mlApiKey}}`
- Body: JSON con datos

---

## 🔄 ACTUALIZACIÓN DE MODELOS

### Estrategia

1. **Entrenamiento inicial:** Con datos históricos (mínimo 6 meses)
2. **Reentrenamiento mensual:** Automático via cron
3. **Validación:** Comparar accuracy antes de reemplazar modelo
4. **Rollback:** Mantener versión anterior si accuracy baja

### Script Automático

```bash
# Agregar a crontab
0 2 1 * * cd /path/to/ml-service && python scripts/retrain_models.py
```

---

## 🐳 DOCKER (Futuro)

```bash
# Build
docker build -t ml-reportes-service .

# Run
docker run -d -p 8001:8001 \
  --env-file .env \
  --name ml-service \
  ml-reportes-service
```

---

## 📞 SOPORTE

**Problemas?**
- Check logs: `logs/ml-service.log`
- Health endpoint: http://localhost:8001/health
- Documentación: http://localhost:8001/docs

---

**Versión:** 1.0.0
**Última actualización:** 2025-11-17
**Mantenedor:** Equipo de Desarrollo
