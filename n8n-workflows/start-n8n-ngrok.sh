#!/bin/bash
# Script para iniciar n8n con ngrok (Linux/Mac/Git Bash)
# Este script inicia n8n en el puerto 5678 y expone el servicio via ngrok

echo "========================================"
echo "   Iniciando n8n con ngrok"
echo "========================================"
echo ""

# Verificar que n8n este instalado
if ! command -v n8n &> /dev/null; then
    echo "ERROR: n8n no esta instalado"
    echo "Por favor instala n8n con: npm install -g n8n"
    exit 1
fi

# Verificar que ngrok este instalado
if ! command -v ngrok &> /dev/null; then
    echo "ERROR: ngrok no esta instalado"
    echo "Por favor instala ngrok desde: https://ngrok.com/download"
    exit 1
fi

echo "[1/3] Iniciando n8n en segundo plano..."
n8n start > /dev/null 2>&1 &
N8N_PID=$!

echo "[2/3] Esperando a que n8n inicie (15 segundos)..."
sleep 15

echo "[3/3] Iniciando ngrok para exponer n8n..."
echo ""
echo "========================================"
echo "   n8n esta corriendo en: http://localhost:5678"
echo "   Ngrok proporcionara una URL publica"
echo "========================================"
echo ""
echo "IMPORTANTE:"
echo "1. Copia la URL de ngrok que aparece abajo (ej: https://abc123.ngrok.io)"
echo "2. Actualiza N8N_BASE_URL en el archivo .env de Laravel"
echo "3. NO cierres esta ventana mientras uses n8n"
echo ""
echo "Presiona Ctrl+C para detener ambos servicios"
echo "========================================"
echo ""

# Funcion para limpiar al salir
cleanup() {
    echo ""
    echo "Deteniendo servicios..."
    kill $N8N_PID 2>/dev/null
    pkill -f ngrok 2>/dev/null
    echo "Servicios detenidos"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Iniciar ngrok (esto mantendra el script corriendo)
ngrok http 5678

# Si ngrok termina, detener n8n tambien
cleanup
