"""
Schemas para predicción de ingresos
"""

from pydantic import BaseModel, Field
from typing import List
from datetime import date


class DatoHistorico(BaseModel):
    """Dato histórico de un mes"""
    fecha: str  # "2025-01-01"
    ingresos: float
    num_propiedades: int
    num_ocupadas: int
    contratos_activos: int


class PrediccionIngresosRequest(BaseModel):
    """Request para predecir ingresos futuros"""
    user_id: int
    historico: List[DatoHistorico] = Field(..., min_length=6, max_length=24)
    meses_predecir: int = Field(default=3, ge=1, le=6)


class PrediccionIngresosMes(BaseModel):
    """Predicción para un mes específico"""
    mes_numero: int
    mes_nombre: str
    ingreso_predicho: float
    confianza: float
    rango_min: float
    rango_max: float


class PrediccionIngresosResponse(BaseModel):
    """Response con predicciones de ingresos"""
    predicciones: List[PrediccionIngresosMes]
    modelo_accuracy: dict
    feature_importance: dict = {}
