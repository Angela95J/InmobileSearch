@echo off
REM Script para reiniciar n8n con ngrok (detiene servicios existentes primero)

echo ========================================
echo   Reiniciando n8n con ngrok
echo ========================================
echo.

echo [1/4] Deteniendo procesos existentes...
taskkill /F /FI "WINDOWTITLE eq n8n Server*" 2>nul
taskkill /IM ngrok.exe /F 2>nul
timeout /t 2 /nobreak >nul

echo [2/4] Verificando instalaciones...
where n8n >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: n8n no esta instalado
    pause
    exit /b 1
)

where ngrok >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: ngrok no esta instalado
    pause
    exit /b 1
)

echo [3/4] Iniciando n8n...
start "n8n Server" cmd /c "n8n start"
timeout /t 15 /nobreak >nul

echo [4/4] Iniciando ngrok...
echo.
echo ========================================
echo   Servicios iniciados
echo ========================================
echo.
echo n8n: http://localhost:5678
echo ngrok Web UI: http://localhost:4040
echo.
echo IMPORTANTE:
echo 1. Copia la URL publica HTTPS de abajo
echo 2. Actualiza N8N_BASE_URL en .env de Laravel
echo.
echo Presiona Ctrl+C para detener
echo ========================================
echo.

ngrok http 5678
