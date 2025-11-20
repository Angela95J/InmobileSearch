#!/bin/bash
# Script para obtener la URL publica de ngrok via API
# Ngrok expone su API en http://localhost:4040/api/tunnels

echo "========================================"
echo "   Obteniendo URL publica de ngrok"
echo "========================================"
echo ""

# Verificar que curl este disponible
if ! command -v curl &> /dev/null; then
    echo "ERROR: curl no esta disponible"
    echo "Por favor instala curl"
    exit 1
fi

# Verificar que jq este disponible (opcional, para mejor formato)
if command -v jq &> /dev/null; then
    echo "URL publica de n8n (HTTPS):"
    curl -s http://localhost:4040/api/tunnels | jq -r '.tunnels[] | select(.proto == "https") | .public_url'
    echo ""
else
    echo "URLs disponibles:"
    curl -s http://localhost:4040/api/tunnels | grep -o '"public_url":"[^"]*"'
    echo ""
    echo "Nota: Instala 'jq' para mejor formato: npm install -g jq"
fi

echo "========================================"
echo "Copia la URL de tipo HTTPS y actualiza"
echo "N8N_BASE_URL en el .env de Laravel"
echo "========================================"
