"""
API Principal del ML Reportes Service

Este servicio NO forma parte del código Laravel.
Es un microservicio independiente que expone endpoints ML via HTTP.
"""

from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import logging

from app.config import settings
from app.dependencies import verify_api_key

# Configurar logging
logging.basicConfig(
    level=getattr(logging, settings.LOG_LEVEL),
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Crear aplicación FastAPI
app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description="Microservicio de Machine Learning para reportes inmobiliarios",
    openapi_url=f"{settings.API_V1_PREFIX}/openapi.json",
    docs_url="/docs",
    redoc_url="/redoc"
)

# CORS Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ============================================================
# ENDPOINTS PÚBLICOS (Sin autenticación)
# ============================================================

@app.get("/")
async def root():
    """Endpoint raíz - información del servicio"""
    return {
        "service": settings.PROJECT_NAME,
        "version": settings.VERSION,
        "status": "running",
        "environment": settings.ENVIRONMENT,
        "docs": "/docs",
        "health": "/health"
    }


@app.get("/health")
async def health_check():
    """Health check endpoint para monitoring"""
    return {
        "status": "healthy",
        "service": settings.PROJECT_NAME,
        "version": settings.VERSION
    }


# ============================================================
# ENDPOINTS PROTEGIDOS (Requieren API Key)
# ============================================================

@app.get(
    f"{settings.API_V1_PREFIX}/test",
    dependencies=[Depends(verify_api_key)]
)
async def test_protected():
    """Endpoint de prueba protegido con API Key"""
    return {
        "message": "API Key válida",
        "authenticated": True
    }


# ============================================================
# ENDPOINTS DE ML (A implementar en próximos pasos)
# ============================================================

@app.post(
    f"{settings.API_V1_PREFIX}/predict/ingresos",
    dependencies=[Depends(verify_api_key)],
    tags=["Predicciones"],
    response_model=None
)
async def predict_ingresos(request: dict):
    """
    Predecir ingresos futuros usando ML
    """
    try:
        from app.services.ingresos_predictor import IngresosPredictor

        predictor = IngresosPredictor(
            models_path=settings.MODELS_PATH,
            scalers_path=settings.SCALERS_PATH
        )

        # Extraer datos del request
        historico = request.get('historico', [])
        meses_predecir = request.get('meses_predecir', 3)

        # Validar datos mínimos
        if len(historico) < 6:
            return JSONResponse(
                status_code=400,
                content={
                    "detail": "Se requieren mínimo 6 meses de datos históricos"
                }
            )

        # Predecir
        resultado = predictor.predecir(historico, meses_predecir)

        return resultado

    except FileNotFoundError as e:
        logger.warning(f"Modelo no encontrado: {str(e)}")
        return JSONResponse(
            status_code=503,
            content={
                "detail": "Modelo no entrenado. Use POST /api/v1/train/ingresos primero",
                "error": str(e)
            }
        )
    except Exception as e:
        logger.error(f"Error en predicción: {str(e)}", exc_info=True)
        return JSONResponse(
            status_code=500,
            content={
                "detail": "Error al predecir ingresos",
                "error": str(e)
            }
        )



@app.post(
    f"{settings.API_V1_PREFIX}/predict/renovacion",
    dependencies=[Depends(verify_api_key)],
    tags=["Predicciones"]
)
async def predict_renovacion():
    """
    Predecir probabilidad de renovación de contratos

    PENDIENTE: Implementar en siguiente fase
    """
    return JSONResponse(
        status_code=501,
        content={
            "message": "Endpoint en desarrollo",
            "status": "not_implemented"
        }
    )


@app.post(
    f"{settings.API_V1_PREFIX}/optimize/precio",
    dependencies=[Depends(verify_api_key)],
    tags=["Optimización"]
)
async def optimize_precio():
    """
    Optimizar precio de renta

    PENDIENTE: Implementar en siguiente fase
    """
    return JSONResponse(
        status_code=501,
        content={
            "message": "Endpoint en desarrollo",
            "status": "not_implemented"
        }
    )


@app.post(
    f"{settings.API_V1_PREFIX}/train/ingresos",
    dependencies=[Depends(verify_api_key)],
    tags=["Entrenamiento"]
)
async def train_ingresos_model(request: dict):
    """
    Entrenar/reentrenar modelo de predicción de ingresos
    """
    try:
        from app.services.ingresos_predictor import IngresosPredictor

        predictor = IngresosPredictor(
            models_path=settings.MODELS_PATH,
            scalers_path=settings.SCALERS_PATH
        )

        # Extraer datos del request
        historico = request.get('historico', [])

        # Validar datos mínimos para entrenar
        if len(historico) < 12:
            return JSONResponse(
                status_code=400,
                content={
                    "detail": "Se requieren mínimo 12 meses de datos para entrenar el modelo"
                }
            )

        logger.info(f"Iniciando entrenamiento con {len(historico)} registros")

        # Entrenar
        metricas = predictor.entrenar(historico)

        return {
            "message": "Modelo entrenado exitosamente",
            "metricas": metricas,
            "modelo_guardado_en": str(predictor.models_path / 'ingresos_model.pkl')
        }

    except Exception as e:
        logger.error(f"Error al entrenar modelo: {str(e)}", exc_info=True)
        return JSONResponse(
            status_code=500,
            content={
                "detail": "Error al entrenar modelo",
                "error": str(e)
            }
        )



# ============================================================
# ERROR HANDLERS
# ============================================================

@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    """Manejador global de excepciones"""
    logger.error(f"Error no manejado: {str(exc)}", exc_info=True)
    return JSONResponse(
        status_code=500,
        content={
            "detail": "Error interno del servidor",
            "error": str(exc) if settings.ENVIRONMENT == "development" else "Internal server error"
        }
    )


# ============================================================
# STARTUP/SHUTDOWN EVENTS
# ============================================================

@app.on_event("startup")
async def startup_event():
    """Ejecutar al iniciar el servicio"""
    logger.info(f"🚀 {settings.PROJECT_NAME} v{settings.VERSION} iniciado")
    logger.info(f"📊 Entorno: {settings.ENVIRONMENT}")
    logger.info(f"🔗 API Docs: http://localhost:8001/docs")


@app.on_event("shutdown")
async def shutdown_event():
    """Ejecutar al detener el servicio"""
    logger.info(f"👋 {settings.PROJECT_NAME} detenido")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8001,
        reload=settings.ENVIRONMENT == "development"
    )
