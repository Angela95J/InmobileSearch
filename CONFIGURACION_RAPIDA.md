# Configuración Rápida del Chat de Reportes IA

## ✅ Archivos Creados (Paso 1 Completado)

Los 3 widgets faltantes han sido creados:
- ✅ `input_chat_widget.dart`
- ✅ `sugerencias_inicio_widget.dart`
- ✅ `grafico_dinamico_widget.dart`

## 🚀 Siguiente: Integrar en Flutter

### Paso 2: Configurar el Provider

Abre `contract_smart-main/lib/main.dart` y busca donde están definidos los providers (busca `MultiProvider` o `ChangeNotifierProvider`).

Agrega el import:
```dart
import 'presentacion/providers/chat_reportes_provider.dart';
```

Y agrega el provider:
```dart
MultiProvider(
  providers: [
    // ... tus otros providers existentes
    ChangeNotifierProvider(create: (_) => ChatReportesProvider()),
  ],
  child: MyApp(),
)
```

### Paso 3: Agregar Ruta en el Menú del Propietario

Busca el archivo del menú del propietario (probablemente algo como `home_propietario_screen.dart` o `menu_propietario.dart`).

Agrega el import:
```dart
import 'reportes/chat_reportes_screen.dart';
```

Agrega una opción en el menú:
```dart
ListTile(
  leading: const Icon(Icons.chat, color: Colors.blue),
  title: const Text('Chat de Reportes IA'),
  subtitle: const Text('Pregunta en lenguaje natural'),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatReportesScreen(
          userId: /* ID del usuario actual */,
        ),
      ),
    );
  },
)
```

O si usas un Card/GridView:
```dart
Card(
  elevation: 3,
  child: InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatReportesScreen(userId: currentUserId),
        ),
      );
    },
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.chat, size: 48, color: Colors.blue),
        SizedBox(height: 8),
        Text('Chat IA', style: TextStyle(fontWeight: FontWeight.bold)),
        Text('Reportes inteligentes', style: TextStyle(fontSize: 11)),
      ],
    ),
  ),
)
```

## 🔧 Paso 4: Configurar Backend (Laravel)

```bash
cd backend_smartcontract-main

# Migrar la base de datos
php artisan migrate

# Limpiar cache
php artisan config:clear
php artisan route:clear

# Verificar que Laravel esté corriendo
php artisan serve --port=8000
```

Verifica que el endpoint esté disponible:
```bash
curl -X POST http://localhost:8000/api/chat-reportes/consulta \
  -H "Content-Type: application/json" \
  -d '{"user_id": 1, "tipo_consulta": "ingresos", "parametros": {}}'
```

## 🤖 Paso 5: Configurar n8n

### 5.1 Importar el Workflow

1. Abre n8n: `http://localhost:5678`
2. Click en "Workflows" → "Import from File"
3. Selecciona: `n8n-workflows/chat-reportes-agente-ia.json`

### 5.2 Configurar API Key de DeepSeek

**Necesitas configurarla en 2 nodos:**

**Nodo 1: "DeepSeek - Interpretar Pregunta"**
1. Click en el nodo
2. En la sección "Headers"
3. Busca el header "Authorization"
4. Cambia de:
   ```
   Bearer REEMPLAZA_CON_TU_API_KEY_DE_DEEPSEEK
   ```
   A:
   ```
   Bearer sk-TU-API-KEY-REAL-DE-DEEPSEEK
   ```

**Nodo 2: "DeepSeek - Generar Respuesta"**
1. Repite el mismo proceso
2. Usa la misma API key

### 5.3 Verificar URL de Laravel

En el nodo **"Laravel - Obtener Datos"**:
- Verifica que la URL sea: `http://localhost:8000/api/chat-reportes/consulta`
- Si tu Laravel corre en otro puerto, ajusta la URL

### 5.4 Activar el Workflow

1. Guarda todos los cambios
2. Click en el toggle "Active" (esquina superior derecha)
3. El webhook estará disponible en:
   ```
   http://localhost:5678/webhook/chat-reportes
   ```

## 🧪 Paso 6: Probar el Sistema

### Test Manual del Workflow

```bash
curl -X POST http://localhost:5678/webhook/chat-reportes \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "pregunta": "¿Cuáles fueron mis ingresos de este mes?"
  }'
```

**Deberías recibir:**
```json
{
  "success": true,
  "mensaje": {
    "rol": "asistente",
    "contenido": "Tus ingresos de noviembre fueron...",
    "puntos_clave": [...],
    "insights": [...],
    "recomendaciones": [...],
    "datos_grafico": {
      "tipo": "bar",
      "data": [...]
    }
  }
}
```

### Test desde Flutter

1. Ejecuta la app Flutter
2. Ve al menú del propietario
3. Click en "Chat de Reportes IA"
4. Deberías ver la pantalla con sugerencias
5. Click en una sugerencia o escribe: "¿Cuáles fueron mis ingresos?"
6. Espera la respuesta (puede tardar 5-15 segundos)

## 📝 Estructura de Carpetas Final

```
contract_smart-main/
├── lib/
│   ├── dominio/
│   │   └── models/
│   │       └── chat_mensaje_model.dart ✅
│   ├── infraestructura/
│   │   └── datasource/
│   │       └── chat_reportes_datasource.dart ✅
│   └── presentacion/
│       ├── providers/
│       │   └── chat_reportes_provider.dart ✅
│       ├── screens/
│       │   └── home_propietario/
│       │       └── reportes/
│       │           └── chat_reportes_screen.dart ✅
│       └── widgets/
│           └── chat/
│               ├── mensaje_chat_widget.dart ✅
│               ├── input_chat_widget.dart ✅ (NUEVO)
│               ├── sugerencias_inicio_widget.dart ✅ (NUEVO)
│               └── grafico_dinamico_widget.dart ✅ (NUEVO)
```

## ❓ Troubleshooting

### Error: "No se puede conectar a n8n"
- Verifica que n8n esté corriendo: `http://localhost:5678`
- Verifica que el workflow esté activo
- Revisa el URL en `chat_reportes_datasource.dart` (línea ~8)

### Error: "Invalid API Key" en n8n
- Verifica tu API key de DeepSeek
- Debe incluir "Bearer " al inicio
- Debe estar en ambos nodos HTTP Request

### Error: "Connection refused" a Laravel
- Verifica que Laravel esté corriendo: `php artisan serve`
- Debe estar en el puerto 8000
- Prueba: `curl http://localhost:8000/api/chat-reportes/consulta`

### La IA responde lento
- Es normal, DeepSeek puede tardar 5-15 segundos
- El timeout está configurado a 60 segundos
- Si supera 60 segundos, verifica tu conexión a internet

### Los gráficos no se muestran
- Verifica que `fl_chart` esté en `pubspec.yaml`
- Ejecuta: `flutter pub get`
- Los datos del gráfico deben venir en el formato correcto

## 🎯 Ejemplos de Preguntas que Funcionan

✅ "¿Cuánto gané este mes?"
✅ "Muéstrame mis propiedades desocupadas"
✅ "¿Tengo pagos atrasados?"
✅ "¿Cómo ha evolucionado mi negocio?"
✅ "Dame un análisis de morosidad"
✅ "¿Cuál es mi propiedad más rentable?"
✅ "Quiero ver un reporte general"
✅ "Muéstrame los ingresos de octubre"
✅ "¿Cuántas propiedades tengo rentadas?"

## ✨ ¡Listo!

Una vez completados estos pasos, tu sistema de chat conversacional con IA estará funcionando completamente.

El propietario podrá hacer preguntas en lenguaje natural y recibir respuestas inteligentes con gráficos dinámicos.

---

**Documentación completa en**: `INTEGRACION_CHAT_REPORTES.md`
