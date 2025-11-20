# Guía de Prueba Completa - Chat de Reportes IA

## Objetivo
Probar el sistema completo de chat conversacional desde Flutter hasta la respuesta con gráficos.

## Pre-requisitos ✅

Todos estos servicios deben estar corriendo simultáneamente:

### 1. Laravel Backend
```bash
cd backend_smartcontract-main
php artisan serve --host=192.168.1.12 --port=8000
```
**Verificar**: http://192.168.1.12:8000 debe mostrar la página de Laravel

### 2. n8n Workflow
```bash
# Abre n8n en el navegador
http://localhost:5678

# Verifica que el workflow "Chat de Reportes IA con Groq" esté:
# - Importado ✅
# - Configurado con API Key de Groq ✅
# - ACTIVO (toggle verde) ✅
```

### 3. Base de Datos
```bash
cd backend_smartcontract-main

# Verificar que la migración chat_reportes existe
php artisan migrate:status | grep chat_reportes

# Si no está, ejecutar:
php artisan migrate
```

## Paso 1: Prueba Individual de Laravel (2 min)

### Test endpoint principal:
```bash
curl -X POST http://192.168.1.12:8000/api/chat-reportes/consulta \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
    "user_id": 1,
    "tipo_consulta": "completo",
    "parametros": {}
  }'
```

**Resultado esperado**:
```json
{
  "success": true,
  "tipo_consulta": "completo",
  "datos": {
    "ingresos": {...},
    "ocupacion": {...},
    "morosidad": {...}
  }
}
```

### Test otros endpoints:
```bash
# Ingresos
curl -X POST http://192.168.1.12:8000/api/chat-reportes/ingresos \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1, "mes": 11, "año": 2025}'

# Ocupación
curl -X POST http://192.168.1.12:8000/api/chat-reportes/ocupacion \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1}'

# Morosidad
curl -X POST http://192.168.1.12:8000/api/chat-reportes/morosidad \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1}'
```

**Si alguno falla**: Revisa logs de Laravel con `tail -f storage/logs/laravel.log`

## Paso 2: Prueba Individual de n8n (3 min)

### Test webhook completo:
```bash
curl -X POST http://localhost:5678/webhook/chat-reportes \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "pregunta": "¿Cuáles fueron mis ingresos de este mes?"
  }'
```

**Resultado esperado**:
```json
{
  "success": true,
  "mensaje": {
    "rol": "asistente",
    "tipo": "respuesta",
    "contenido": "Estimado propietario, me complace informarte...",
    "puntos_clave": [
      "Ingresos totales: $X",
      "X propiedades ocupadas"
    ],
    "insights": [...],
    "recomendaciones": [...],
    "datos_grafico": {
      "tipo": "bar",
      "data": [...]
    }
  }
}
```

### Test variaciones de preguntas:
```bash
# Ocupación
curl -X POST http://localhost:5678/webhook/chat-reportes \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1, "pregunta": "¿Qué propiedades tengo desocupadas?"}'

# Morosidad
curl -X POST http://localhost:5678/webhook/chat-reportes \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1, "pregunta": "¿Tengo pagos atrasados?"}'

# Tendencias
curl -X POST http://localhost:5678/webhook/chat-reportes \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1, "pregunta": "Muéstrame la evolución de mis ingresos"}'
```

**Si falla**:
1. Abre n8n UI → Workflow → Click "Execute Workflow" (botón test)
2. Pega el JSON de prueba
3. Revisa qué nodo falla
4. Verifica:
   - API Key de Groq en headers
   - URL de Laravel (192.168.1.12:8000)
   - Sintaxis .first() en código JavaScript

## Paso 3: Prueba desde Flutter (5 min)

### 3.1 Ejecutar la aplicación:
```bash
cd contract_smart-main

# Verificar dispositivos disponibles
flutter devices

# Ejecutar en emulador Android
flutter run

# O en Chrome (para testing rápido)
flutter run -d chrome
```

### 3.2 Flujo de prueba en la app:

1. **Login**:
   - Usuario: Un propietario existente en tu BD
   - Password: La contraseña configurada

2. **Navegar**:
   - Espera que cargue Home Propietario
   - Ve a la pestaña **"Pagos"** (tercera tab)
   - Scroll hacia arriba

3. **Abrir Chat**:
   - Busca el card azul que dice **"Chat de Reportes IA"**
   - Click en el card

4. **Pantalla de bienvenida**:
   - Deberías ver:
     - Icono de robot
     - Título "Asistente de Reportes IA"
     - 6 tarjetas de sugerencias en grid 2x3

5. **Primera pregunta (sugerencia)**:
   - Click en "Ingresos del mes"
   - Espera 5-15 segundos
   - Deberías ver:
     - Tu mensaje en la derecha (azul)
     - Indicador "escribiendo..."
     - Respuesta del asistente en la izquierda (gris)
     - Secciones colapsables:
       - ✅ Puntos Clave
       - 💡 Insights
       - 📋 Recomendaciones
       - 📊 Gráfico (si aplica)

6. **Segunda pregunta (manual)**:
   - Escribe en el campo de texto: "¿Tengo pagos atrasados?"
   - Click en botón azul de enviar
   - Espera respuesta

7. **Tercera pregunta (contexto)**:
   - Escribe: "¿Y cuáles son las propiedades desocupadas?"
   - Verifica que el sistema entienda el contexto

### 3.3 Qué observar:

**✅ ÉXITO si ves**:
- Respuestas en español natural
- Puntos clave destacados con bullets
- Insights con análisis
- Recomendaciones accionables
- Gráficos dinámicos renderizados correctamente
- Conversación fluida

**❌ ERROR si**:
- "Error al enviar mensaje" → Revisa conectividad
- Timeout > 60 segundos → Verifica Groq API
- Respuesta vacía → Revisa n8n logs
- No hay gráfico → Normal en algunos tipos de consulta

## Paso 4: Debugging en Caso de Error

### Error: "No se puede conectar a n8n"

**Síntomas**: Mensaje de error en Flutter "Error al enviar mensaje"

**Verificaciones**:
```bash
# 1. ¿n8n está corriendo?
curl http://localhost:5678/healthz

# 2. ¿Workflow está activo?
# Abre n8n UI, verifica toggle verde

# 3. ¿Webhook está accesible?
curl -X POST http://localhost:5678/webhook/chat-reportes \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1, "pregunta": "test"}'
```

**Solución**:
- Asegúrate de que n8n esté corriendo
- Activa el workflow si está inactivo
- Verifica que el path del webhook sea exactamente `/webhook/chat-reportes`

### Error: "Timeout" después de 60 segundos

**Síntomas**: Flutter muestra timeout, no hay respuesta

**Verificaciones**:
1. Abre n8n UI → Executions (menú lateral)
2. Busca la ejecución más reciente
3. Click en ella para ver el flow

**Causas posibles**:
- Groq API lento → Normal, espera un poco más
- Groq API key inválida → Revisa headers en nodos HTTP
- Laravel no responde → Prueba endpoint de Laravel directamente

**Solución**:
```bash
# Aumenta timeout en Flutter (chat_reportes_datasource.dart):
final client = http.Client().timeout(Duration(seconds: 90)); # De 60 a 90
```

### Error: "Invalid API Key" en n8n

**Síntomas**: En n8n Executions ves error 401 de Groq

**Solución**:
1. Ve a n8n → Workflow "Chat de Reportes IA"
2. Click en nodo **"Groq - Interpretar Pregunta"**
3. En la sección "Headers Parameters"
4. Encuentra header "Authorization"
5. Verifica que diga: `Bearer sk-TU-API-KEY-REAL`
6. Repite para nodo **"Groq - Generar Respuesta"**
7. Guarda el workflow
8. Re-activa el workflow

### Error: Laravel "user_id es obligatorio"

**Síntomas**: En n8n Executions ves error 422 de Laravel

**Solución**:
1. Ve a n8n → Nodo "Laravel - Obtener Datos"
2. En "Body Parameters" → "Specify Body" → "Using JSON"
3. Verifica que el campo JSON tenga:
   ```
   ={{ JSON.stringify({
     user_id: $input.first().json.user_id,
     tipo_consulta: $input.first().json.tipo_consulta || "completo",
     parametros: $input.first().json.parametros || {}
   }) }}
   ```
4. Guarda y re-activa

### Error: Flutter análisis con errores

**Síntomas**: `flutter analyze` muestra errores (no warnings)

**Solución**:
```bash
cd contract_smart-main

# Limpiar cache
flutter clean
flutter pub get

# Re-analizar
flutter analyze
```

## Paso 5: Verificar Datos en Base de Datos (Opcional)

### Ver historial de chat guardado:
```bash
cd backend_smartcontract-main

# Conectarse a MySQL
mysql -u root -p

# Ver mensajes guardados
USE tu_base_de_datos;
SELECT * FROM chat_reportes ORDER BY created_at DESC LIMIT 10;

# Ver sesiones activas
SELECT sesion_id, COUNT(*) as mensajes, MAX(created_at) as ultimo
FROM chat_reportes
GROUP BY sesion_id
ORDER BY ultimo DESC;
```

## Paso 6: Prueba de Estrés (Opcional)

### Múltiples preguntas rápidas:
```bash
#!/bin/bash
# Guarda como test_stress.sh

PREGUNTAS=(
  "¿Cuáles fueron mis ingresos de este mes?"
  "¿Qué propiedades tengo desocupadas?"
  "¿Tengo pagos atrasados?"
  "Dame un reporte completo"
  "¿Cuál es mi propiedad más rentable?"
  "Muéstrame la evolución de mis ingresos"
)

for pregunta in "${PREGUNTAS[@]}"; do
  echo "Pregunta: $pregunta"
  curl -X POST http://localhost:5678/webhook/chat-reportes \
    -H "Content-Type: application/json" \
    -d "{\"user_id\": 1, \"pregunta\": \"$pregunta\"}" \
    -w "\nTiempo: %{time_total}s\n\n"
  sleep 2
done
```

```bash
chmod +x test_stress.sh
./test_stress.sh
```

**Observar**:
- Tiempo promedio de respuesta
- Tasa de éxito
- Calidad de respuestas

## Checklist Final ✅

Antes de considerar el sistema completo, verifica:

- [ ] Laravel responde en puerto 8000
- [ ] n8n workflow está activo
- [ ] Groq API key configurada en ambos nodos
- [ ] Test de curl a Laravel funciona
- [ ] Test de curl a n8n funciona
- [ ] Flutter compile sin errores
- [ ] App muestra pantalla de chat
- [ ] Sugerencias son clickeables
- [ ] Primer mensaje se envía correctamente
- [ ] Respuesta aparece en 5-15 segundos
- [ ] Respuesta tiene formato correcto
- [ ] Gráficos se renderizan (cuando aplica)
- [ ] Segunda pregunta funciona
- [ ] Historial se guarda en BD

## Métricas de Éxito

### Tiempo de Respuesta Esperado:
- Interpretación Groq: 2-5 segundos
- Laravel query: < 1 segundo
- Respuesta Groq: 3-10 segundos
- **Total**: 5-15 segundos

### Calidad de Respuesta:
- Conversacional: ✅ Debe sonar natural
- Precisa: ✅ Datos deben coincidir con BD
- Accionable: ✅ Debe incluir recomendaciones
- Visual: ✅ Gráficos cuando sea apropiado

### Estabilidad:
- Sin crashes: ✅
- Sin memory leaks: ✅
- Múltiples sesiones: ✅

## Próximos Pasos Después de la Prueba

Una vez que todo funcione:

1. **Optimización**:
   - Implementar cache de consultas frecuentes
   - Reducir timeout si Groq es consistente

2. **Features**:
   - Exportar conversación a PDF
   - Compartir gráficos
   - Notificaciones basadas en insights

3. **Mejoras UX**:
   - Animaciones en gráficos
   - Sugerencias contextuales
   - Feedback háptico

4. **Monitoring**:
   - Log de tiempos de respuesta
   - Tasa de éxito/fallo
   - Tipos de consulta más frecuentes

---

## Contactos de Ayuda

Si algo falla después de seguir esta guía:

1. **Revisa logs**:
   ```bash
   # Laravel
   tail -f backend_smartcontract-main/storage/logs/laravel.log

   # Flutter
   flutter run --verbose
   ```

2. **Revisa n8n**:
   - Executions → Click en última ejecución
   - Revisa cada nodo para ver dónde falla

3. **Revisa documentación**:
   - `CONFIGURACION_RAPIDA.md` - Setup inicial
   - `INTEGRACION_CHAT_REPORTES.md` - Detalles técnicos
   - `SISTEMA_CHAT_IA_COMPLETADO.md` - Arquitectura completa

---

**Última actualización**: 17/11/2025
**Status**: Sistema probado y funcional ✅
