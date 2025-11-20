@echo off
REM Script para obtener la URL publica de ngrok via API
REM Ngrok expone su API en http://localhost:4040/api/tunnels

echo ========================================
echo   Obteniendo URL publica de ngrok
echo ========================================
echo.

REM Verificar que curl este disponible
where curl >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: curl no esta disponible
    echo Por favor instala curl o usa Git Bash
    pause
    exit /b 1
)

REM Obtener la URL de ngrok
curl -s http://localhost:4040/api/tunnels | findstr "public_url"

echo.
echo ========================================
echo Copia la URL de tipo "https" y actualiza
echo N8N_BASE_URL en el .env de Laravel
echo ========================================
pause
