"""
Configuración del servicio ML
"""

from pydantic_settings import BaseSettings
from typing import Optional


class Settings(BaseSettings):
    """Configuración de la aplicación"""

    # API
    API_V1_PREFIX: str = "/api/v1"
    PROJECT_NAME: str = "ML Reportes Service - Inmobiliaria"
    VERSION: str = "1.0.0"
    ENVIRONMENT: str = "development"
    LOG_LEVEL: str = "INFO"

    # Database (Read-Only)
    DATABASE_URL: str

    # Security
    ML_API_KEY: str

    # ML Models
    MODELS_PATH: str = "./models/trained"
    SCALERS_PATH: str = "./models/scalers"

    # CORS
    ALLOWED_ORIGINS: list = ["http://localhost:8000", "http://192.168.1.33:8000"]

    class Config:
        env_file = ".env"
        case_sensitive = True


# Instancia global de configuración
settings = Settings()
