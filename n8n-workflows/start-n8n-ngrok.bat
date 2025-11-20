@echo off
REM Script para iniciar n8n con ngrok
REM Este script inicia n8n en el puerto 5678 y expone el servicio via ngrok

echo ========================================
echo   Iniciando n8n con ngrok
echo ========================================
echo.

REM Verificar que n8n este instalado
where n8n >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: n8n no esta instalado
    echo Por favor instala n8n con: npm install -g n8n
    pause
    exit /b 1
)

REM Verificar que ngrok este instalado
where ngrok >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: ngrok no esta instalado
    echo Por favor instala ngrok desde: https://ngrok.com/download
    pause
    exit /b 1
)

echo [1/3] Iniciando n8n en segundo plano...
start "n8n Server" cmd /c "n8n start"

echo [2/3] Esperando a que n8n inicie (15 segundos)...
timeout /t 15 /nobreak >nul

echo [3/3] Iniciando ngrok para exponer n8n...
echo.
echo ========================================
echo   n8n esta corriendo en: http://localhost:5678
echo   Ngrok proporcionara una URL publica
echo ========================================
echo.
echo IMPORTANTE:
echo 1. Copia la URL de ngrok que aparece abajo (ej: https://abc123.ngrok.io)
echo 2. Actualiza N8N_BASE_URL en el archivo .env de Laravel
echo 3. NO cierres esta ventana mientras uses n8n
echo.
echo Presiona Ctrl+C para detener ambos servicios
echo ========================================
echo.

REM Iniciar ngrok (esto mantendra la ventana abierta)
ngrok http 5678
