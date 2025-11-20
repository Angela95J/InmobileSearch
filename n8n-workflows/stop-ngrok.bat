@echo off
REM Script para detener todos los procesos de ngrok

echo ========================================
echo   Deteniendo ngrok
echo ========================================
echo.

echo [1/2] Buscando procesos de ngrok...
tasklist | findstr ngrok

echo.
echo [2/2] Deteniendo todos los procesos de ngrok...
taskkill /IM ngrok.exe /F 2>nul

if %errorlevel% equ 0 (
    echo ✓ ngrok detenido correctamente
) else (
    echo No se encontraron procesos de ngrok activos
)

echo.
echo ========================================
echo   Limpieza completada
echo ========================================
pause
