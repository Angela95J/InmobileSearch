# Implementación de Reportes Inteligentes en Flutter

Este documento describe la implementación del módulo de Reportes Inteligentes con ML e IA en la aplicación Flutter.

## Estructura de Archivos

```
lib/
├── dominio/
│   └── models/
│       └── reporte_model.dart          # Modelos de datos para reportes
├── infraestructura/
│   └── datasource/
│       └── reporte_datasource.dart     # Cliente API para reportes
├── presentacion/
│   ├── providers/
│   │   └── reporte_provider.dart       # State management con Provider
│   └── screens/
│       └── home_propietario/
│           └── reportes/
│               ├── reportes_dashboard_screen.dart    # Pantalla principal
│               └── detalle_reporte_screen.dart       # Detalle de reporte
```

## Modelos de Datos

### ReporteModel
Modelo principal que representa un reporte completo con:
- Datos financieros (ingresos, egresos, utilidad, ocupación, morosidad)
- Predicciones ML (predicciones mensuales, accuracy del modelo)
- Insights IA (análisis, recomendaciones, alertas generadas por GPT-4)

**Submodelos incluidos:**
- `DatosReporte`: Datos financieros del mes
- `PrediccionesML`: Predicciones generadas por ML Service
- `InsightsIA`: Análisis generado por n8n + OpenAI

### Ejemplo de uso:
```dart
final reporte = ReporteModel.fromJson(jsonData);

// Acceder a datos financieros
print(reporte.datos?.ingresos.total);

// Acceder a predicciones ML
if (reporte.prediccionesML != null) {
  for (var pred in reporte.prediccionesML!.predicciones) {
    print('${pred.mesNombre}: \$${pred.ingresoPredicho}');
  }
}

// Acceder a insights IA
if (reporte.insightsIA != null) {
  print(reporte.insightsIA!.resumenEjecutivo);
}
```

## Datasource (API Client)

### ReporteDatasource
Cliente HTTP para comunicarse con el backend Laravel.

**Métodos principales:**

1. **getDashboard(userId)**: Obtiene estadísticas rápidas del dashboard
2. **generarReporteSinML()**: Genera reporte simple (solo datos Laravel)
3. **generarReporteConML()**: Genera reporte completo (ML + IA)
4. **getReporte(reporteId)**: Obtiene un reporte específico por ID
5. **listarReportes()**: Lista reportes del usuario
6. **verificarEstadoML()**: Verifica si ML Service está disponible
7. **exportarPDF()**: Exporta reporte a PDF

### Configuración:
```dart
final datasource = ReporteDatasource(
  baseUrl: 'http://192.168.1.14:8000',  // URL de tu backend Laravel
  token: userToken,  // Token de autenticación
);
```

## Provider (State Management)

### ReporteProvider
Maneja el estado de los reportes usando Provider pattern.

**Estado manejado:**
- `isLoading`: Indica si hay una operación en progreso
- `error`: Mensaje de error si algo falla
- `reporteActual`: Reporte actualmente seleccionado
- `reportes`: Lista de reportes del usuario
- `dashboard`: Datos del dashboard
- `mlDisponible`: Estado del servicio ML

**Uso:**
```dart
// En tu widget
final reporteProvider = context.watch<ReporteProvider>();

// Generar reporte con ML
await reporteProvider.generarReporteConML(
  userId: userId,
  tipo: 'financiero',
  periodo: '2025-11',
);

// Verificar si ML está disponible
if (reporteProvider.mlDisponible) {
  // Mostrar opción de generar con ML
}
```

## Pantallas

### 1. ReportesDashboardScreen
Pantalla principal del módulo de reportes.

**Características:**
- Muestra estadísticas rápidas (ingresos, ocupación, utilidad, morosidad)
- Indicador de estado del servicio ML
- Botones para generar reportes (simple o con IA)
- Lista de reportes recientes
- Pull-to-refresh

**Componentes clave:**
- `_buildEstadisticasRapidas()`: Cards con métricas principales
- `_buildBotonesAccion()`: Botones para generar reportes
- `_buildSeccionML()`: Información sobre funcionalidades IA
- `_buildReportesRecientes()`: Lista de reportes generados

### 2. DetalleReporteScreen
Pantalla de detalle de un reporte específico.

**Secciones:**
1. **Header**: Información básica del reporte (tipo, periodo, estado)
2. **Datos Financieros**: Ingresos, egresos, utilidad, ocupación, morosidad
3. **Predicciones ML**: Predicciones mensuales con rangos de confianza
4. **Insights IA**: Análisis profesional generado por GPT-4

**Características visuales:**
- Color coding para métricas (verde = bueno, rojo = alerta)
- Badges para indicar si tiene ML/IA
- Secciones colapsables
- Formato profesional de datos financieros

## Integración con el Backend

### Configuración Necesaria

1. **Agregar dependencias** en `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0
  provider: ^6.0.0
```

2. **Registrar provider** en `main.dart`:
```dart
MultiProvider(
  providers: [
    // ... otros providers
    ChangeNotifierProvider(
      create: (_) => ReporteProvider(
        ReporteDatasource(
          baseUrl: 'http://tu-backend-url',
          token: null,  // Se actualizará después del login
        ),
      ),
    ),
  ],
  child: MyApp(),
)
```

3. **Actualizar token después del login**:
```dart
// En tu login screen
final reporteDatasource = ReporteDatasource(
  baseUrl: baseUrl,
  token: authToken,
);
context.read<ReporteProvider>().updateDatasource(reporteDatasource);
```

### Flujo de Generación de Reporte

1. Usuario presiona "Generar Reporte con IA"
2. Flutter llama a `generarReporteConML()` del provider
3. Provider llama a datasource que hace POST a Laravel
4. Laravel:
   - Genera datos financieros
   - Llama a ML Service para predicciones
   - Llama a n8n para insights IA
   - Guarda en DB
5. Laravel responde a Flutter con reporte completo
6. Provider actualiza estado
7. UI muestra reporte con todos los datos

### Diagrama de Flujo

```
┌─────────────┐
│   Flutter   │
│   (Usuario) │
└──────┬──────┘
       │
       │ HTTP POST /api/reportes/generar-ml
       ▼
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
                            │
                            ▼
                     ┌──────────────┐
                     │   Response   │
                     │   to Flutter │
                     └──────────────┘
```

## Casos de Uso

### Caso 1: Ver Dashboard de Reportes
```dart
// En initState o onRefresh
await context.read<ReporteProvider>().cargarDashboard(userId);

// Acceder a datos
final stats = context.read<ReporteProvider>().estadisticasRapidas;
print('Ingresos del mes: \$${stats['ingresos_mes']}');
```

### Caso 2: Generar Reporte Simple
```dart
final success = await context.read<ReporteProvider>().generarReporteSinML(
  userId: userId,
  tipo: 'financiero',
  periodo: '2025-11',
);

if (success) {
  // Navegar a detalle
  final reporte = context.read<ReporteProvider>().reporteActual;
  Navigator.push(context, MaterialPageRoute(
    builder: (_) => DetalleReporteScreen(reporte: reporte!),
  ));
}
```

### Caso 3: Generar Reporte con ML e IA
```dart
// Con callback de progreso
final success = await context.read<ReporteProvider>().generarReporteConML(
  userId: userId,
  tipo: 'financiero',
  periodo: '2025-11',
  onProgress: (mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  },
);
```

### Caso 4: Verificar Disponibilidad de ML
```dart
await context.read<ReporteProvider>().verificarML();

if (context.read<ReporteProvider>().mlDisponible) {
  // Mostrar opción de generar con IA
} else {
  // Mostrar mensaje que ML no está disponible
}
```

## Manejo de Errores

El provider maneja errores automáticamente y los expone a través de la propiedad `error`:

```dart
Consumer<ReporteProvider>(
  builder: (context, provider, _) {
    if (provider.error != null) {
      return ErrorWidget(error: provider.error!);
    }
    return ReportesList();
  },
)
```

## Próximas Mejoras

1. **Gráficas con fl_chart**: Agregar visualizaciones de tendencias
2. **Cache local**: Guardar reportes en SQLite para acceso offline
3. **Exportar PDF**: Implementar descarga de PDFs
4. **Compartir reportes**: Funcionalidad de compartir vía email/WhatsApp
5. **Filtros avanzados**: Filtrar por fecha, tipo, etc.
6. **Notificaciones**: Alertar cuando haya insights importantes

## Testing

### Unit Tests (Ejemplo)
```dart
void main() {
  group('ReporteProvider Tests', () {
    test('Genera reporte correctamente', () async {
      final datasource = MockReporteDatasource();
      final provider = ReporteProvider(datasource);

      final success = await provider.generarReporteSinML(
        userId: 1,
        tipo: 'financiero',
        periodo: '2025-11',
      );

      expect(success, true);
      expect(provider.reporteActual, isNotNull);
      expect(provider.error, isNull);
    });
  });
}
```

## Notas Importantes

1. **Sin Docker**: Esta fase NO usa Docker, todo se ejecuta localmente
2. **Separación de Servicios**: Flutter → Laravel → ML Service/n8n
3. **Fallback Gracioso**: Si ML/n8n fallan, la app continúa funcionando
4. **Performance**: Los reportes con IA pueden tomar 10-20 segundos
5. **Seguridad**: Siempre usar HTTPS en producción y validar tokens

## Soporte

Para problemas o preguntas sobre la implementación:
- Revisar logs de Flutter: `flutter logs`
- Revisar logs de Laravel: `tail -f storage/logs/laravel.log`
- Verificar conexión a backend con curl/Postman
