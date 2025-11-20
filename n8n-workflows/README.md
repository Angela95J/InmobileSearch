# n8n Workflows - Sistema de Reportes Inteligentes

Este directorio contiene los workflows de n8n para el análisis inteligente de reportes inmobiliarios usando IA (OpenAI GPT-4).

## Descripción

Los workflows proporcionan:
- **Análisis financiero inteligente**: Interpreta datos financieros y genera insights profesionales
- **Análisis de tendencias de mercado**: Evalúa el portfolio de propiedades y proporciona recomendaciones
- **Alertas automatizadas**: Detecta métricas críticas y genera alertas

## Workflows Disponibles

### 1. `reporte-financiero-insights.json`
- **Webhook URL**: `http://localhost:5678/webhook/reporte-financiero-insights`
- **Método**: POST
- **Función**: Analiza datos financieros y genera insights con IA
- **Input esperado**:
```json
{
  "periodo": "2025-11",
  "ingresos_totales": 5000,
  "egresos_totales": 2000,
  "utilidad_neta": 3000,
  "margen_utilidad": 60,
  "propiedades_activas": 10,
  "tasa_ocupacion": 85,
  "morosidad": 5,
  "predicciones_ml": {
    "predicciones": [...]
  }
}
```

- **Output**:
```json
{
  "insights_ia": {
    "analisis_situacion": ["punto1", "punto2", ...],
    "interpretacion_predicciones": ["punto1", "punto2"],
    "recomendaciones": ["accion1", "accion2", ...],
    "alertas": ["alerta1", ...],
    "resumen_ejecutivo": "resumen"
  },
  "generado_en": "2025-11-17T...",
  "modelo_ia": "gpt-4"
}
```

### 2. `analisis-tendencias-mercado.json`
- **Webhook URL**: `http://localhost:5678/webhook/analisis-tendencias-mercado`
- **Método**: POST
- **Función**: Analiza portfolio de propiedades y genera insights de mercado
- **Input esperado**:
```json
{
  "propiedades": [
    {
      "id": 1,
      "tipo": "casa",
      "zona": "centro",
      "precio_renta": 500,
      "estado": "ocupada"
    },
    ...
  ],
  "periodo": "2025-11"
}
```

- **Output**:
```json
{
  "insights_mercado": {
    "analisis_mercado": {...},
    "competitividad": {...},
    "proyecciones": {...}
  },
  "estadisticas": {...},
  "periodo": "2025-11",
  "generado_en": "2025-11-17T...",
  "modelo_ia": "gpt-4"
}
```

## Instalación y Configuración

### Opción 1: Instalar n8n (si no lo tienes)

```bash
# Usando npm (recomendado para desarrollo)
npm install -g n8n

# Iniciar n8n
n8n start
```

n8n estará disponible en: `http://localhost:5678`

### Opción 2: Usar instalación existente

Si ya tienes n8n instalado en otro proyecto:
1. Asegúrate de que esté corriendo en el puerto 5678
2. Importa los workflows desde este directorio

### Importar Workflows

1. Abre n8n en `http://localhost:5678`
2. Click en "Workflows" en el menú lateral
3. Click en "Import from File"
4. Selecciona cada archivo JSON de este directorio:
   - `reporte-financiero-insights.json`
   - `analisis-tendencias-mercado.json`
5. Activa cada workflow

### Configurar OpenAI

Para que los workflows funcionen, necesitas configurar tus credenciales de OpenAI:

1. En n8n, ve a "Credentials" en el menú lateral
2. Click en "Add Credential"
3. Busca y selecciona "OpenAi API"
4. Ingresa tu API Key de OpenAI
5. Guarda como "OpenAI Account"

**Importante**: Los workflows ya están configurados para usar esta credential con el ID "openai-credentials".

### Variables de Entorno (Laravel)

Asegúrate de tener estas variables en tu `.env` de Laravel:

```env
# n8n Workflow Engine
N8N_BASE_URL=http://localhost:5678
N8N_WEBHOOK_URL=http://localhost:5678/webhook
N8N_WEBHOOK_SECRET=n8n_secret_key_456
```

## Arquitectura de Integración

```
┌─────────────┐      ┌──────────────┐      ┌─────────┐
│   Laravel   │─────▶│  ML Service  │      │         │
│  (Backend)  │      │  (FastAPI)   │      │         │
└──────┬──────┘      └──────────────┘      │         │
       │                                     │  n8n    │
       │             ┌──────────────┐       │ Engine  │
       └────────────▶│ n8n Webhooks │──────▶│         │
                     └──────────────┘       │         │
                            │                │         │
                            ▼                │         │
                     ┌──────────────┐       │         │
                     │   OpenAI     │◀──────│         │
                     │   GPT-4      │       │         │
                     └──────────────┘       └─────────┘
```

## Flujo de Trabajo

1. **Laravel** genera datos del reporte (datos financieros, propiedades, etc.)
2. **ML Service** proporciona predicciones basadas en Machine Learning
3. **Laravel** combina datos y predicciones
4. **Laravel** envía datos formateados a **n8n** vía webhook
5. **n8n** procesa los datos y llama a **OpenAI GPT-4**
6. **OpenAI** genera insights inteligentes
7. **n8n** formatea la respuesta y la envía de vuelta a **Laravel**
8. **Laravel** guarda los insights en la base de datos junto con el reporte

## Testing

### Probar webhook de Insights Financieros

```bash
curl -X POST http://localhost:5678/webhook/reporte-financiero-insights \
  -H "Content-Type: application/json" \
  -d '{
    "periodo": "2025-11",
    "ingresos_totales": 5000,
    "egresos_totales": 2000,
    "utilidad_neta": 3000,
    "margen_utilidad": 60,
    "propiedades_activas": 10,
    "tasa_ocupacion": 85,
    "morosidad": 5,
    "predicciones_ml": {
      "predicciones": [
        {"mes_nombre": "Dic", "ingreso_predicho": 5200}
      ]
    }
  }'
```

### Probar webhook de Análisis de Mercado

```bash
curl -X POST http://localhost:5678/webhook/analisis-tendencias-mercado \
  -H "Content-Type: application/json" \
  -d '{
    "propiedades": [
      {"id": 1, "tipo": "casa", "zona": "centro", "precio_renta": 500, "estado": "ocupada"},
      {"id": 2, "tipo": "departamento", "zona": "norte", "precio_renta": 400, "estado": "disponible"}
    ],
    "periodo": "2025-11"
  }'
```

## Notas Importantes

1. **Sin Docker (Fase Actual)**: Esta implementación NO usa Docker. n8n se ejecuta directamente en tu máquina.

2. **OpenAI API Key**: Necesitas una cuenta de OpenAI y créditos disponibles para usar GPT-4.

3. **Fallback Gracioso**: Si n8n no está disponible, Laravel continúa funcionando sin insights IA.

4. **Logs**: Revisa los logs de Laravel para debugging de integraciones:
   ```bash
   tail -f storage/logs/laravel.log
   ```

5. **Performance**: Los análisis IA pueden tomar 5-15 segundos dependiendo de la complejidad.

## Troubleshooting

### n8n no inicia
```bash
# Verificar si el puerto 5678 está ocupado
netstat -ano | findstr :5678

# Matar proceso si es necesario (Windows)
taskkill /PID <PID> /F
```

### Workflow no responde
- Verifica que el workflow esté activado (toggle verde)
- Revisa los logs de ejecución en n8n
- Verifica que las credenciales de OpenAI estén configuradas

### OpenAI API Error
- Verifica que tu API Key sea válida
- Verifica que tengas créditos disponibles
- Revisa los límites de rate limiting

## Próximos Pasos

- Fase 5: Implementar frontend Flutter para visualizar reportes con insights IA
- Fase 6: Testing de integración completa
- Fase 7: Optimización y caché
- Fase 8: Deployment
