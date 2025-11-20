"""
Dependencias de FastAPI
"""

from fastapi import Header, HTTPException, status
from app.config import settings


async def verify_api_key(x_api_key: str = Header(..., description="API Key para autenticación")):
    """
    Dependency para verificar API Key en cada request

    Args:
        x_api_key: API Key del header

    Raises:
        HTTPException: Si la API key es inválida

    Returns:
        str: API key válida
    """
    if x_api_key != settings.ML_API_KEY:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="API Key inválida"
        )
    return x_api_key
