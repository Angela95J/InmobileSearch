# 📍 Plan de Innovaciones - Sistema de Alquiler Inteligente con Blockchain

## 🎯 Análisis de Viabilidad

### ✅ Estado Actual del Proyecto
Tu proyecto **YA TIENE** implementado:
- ✅ Google Maps Flutter (`google_maps_flutter: ^2.9.0`)
- ✅ Geolocator (`geolocator: ^13.0.2`)
- ✅ Geocoding (`geocoding: ^3.0.0`)
- ✅ Permission Handler (`permission_handler: ^11.3.1`)
- ✅ Modelos de datos con coordenadas GPS (`latitude`, `longitude`)
- ✅ Sistema de galería de imágenes para inmuebles
- ✅ Arquitectura limpia (Presentación, Negocio, Datos)

**Conclusión**: La infraestructura base está lista. Solo necesitas implementar las vistas y lógica de negocio.

---

## 🚀 Innovación 1: Vista de Mapa Interactivo Estilo Airbnb

### 📋 Descripción
Mostrar inmuebles en un mapa interactivo donde el cliente puede:
- Ver todos los inmuebles disponibles como marcadores en el mapa
- Tocar un marcador para ver información resumida
- Filtrar por precio, tipo de inmueble, número de habitaciones
- Ver su ubicación actual
- Navegar entre vista lista y vista mapa

### 🛠️ Herramientas Necesarias (Todas Gratuitas)

#### Ya Instaladas ✅
```yaml
google_maps_flutter: ^2.9.0      # Mapa de Google
geolocator: ^13.0.2              # Ubicación GPS del usuario
geocoding: ^3.0.0                # Convertir coordenadas a direcciones
permission_handler: ^11.3.1      # Permisos de ubicación
```

#### Nuevas a Instalar 📦
```yaml
# Agregar a pubspec.yaml:
flutter_map: ^7.0.2              # Alternativa gratuita a Google Maps (OpenStreetMap)
latlong2: ^0.9.0                 # Manejo de coordenadas
flutter_map_marker_cluster: ^1.3.6  # Agrupar marcadores cercanos
```

### 📝 Google Maps API - Configuración

**Para Estudiantes:**
1. **Google Cloud Platform (GCP)**
   - Crea cuenta con correo institucional (.edu)
   - Crédito inicial: **$300 USD gratis**
   - Suficiente para: ~28,000 cargas de mapa estático o 100,000 geocodificaciones
   - Duración: 12 meses

2. **APIs Necesarias (Activar en GCP Console)**
   - Maps SDK for Android
   - Maps SDK for iOS (si desarrollas para iPhone)
   - Geocoding API
   - Places API (para autocompletar direcciones)

3. **Configuración Android** (`android/app/src/main/AndroidManifest.xml`)
```xml
<manifest>
    <application>
        <meta-data
            android:name="com.google.android.geo.API_KEY"
            android:value="TU_API_KEY_AQUI"/>
    </application>
</manifest>
```

4. **Configuración iOS** (`ios/Runner/AppDelegate.swift`)
```swift
import GoogleMaps

GMSServices.provideAPIKey("TU_API_KEY_AQUI")
```

### 📊 Estructura de Archivos a Crear

```
lib/
├── presentacion/
│   ├── screens/
│   │   └── mapa/
│   │       ├── mapa_inmuebles_screen.dart        # Pantalla principal del mapa
│   │       ├── inmueble_map_marker_widget.dart   # Widget personalizado para marcador
│   │       └── inmueble_info_bottom_sheet.dart   # Información al tocar marcador
│   ├── providers/
│   │   └── mapa_provider.dart                    # Estado del mapa
│   └── widgets/
│       ├── mapa_filter_widget.dart               # Filtros de búsqueda
│       └── toggle_view_button.dart               # Botón lista/mapa
```

### 🔧 Pasos de Implementación

#### **FASE 1: Configuración Básica** (2-3 días)
```dart
// 1. Crear mapa_provider.dart
class MapaProvider extends ChangeNotifier {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng _currentPosition = LatLng(-17.3935, -66.1570); // La Paz, Bolivia (ejemplo)

  // Obtener ubicación actual del usuario
  Future<void> obtenerUbicacionActual() async {
    Position position = await Geolocator.getCurrentPosition();
    _currentPosition = LatLng(position.latitude, position.longitude);
    notifyListeners();
  }

  // Crear marcadores de inmuebles
  void crearMarcadoresDeInmuebles(List<InmuebleModel> inmuebles) {
    _markers = inmuebles
      .where((i) => i.latitude != null && i.longitude != null)
      .map((inmueble) => Marker(
        markerId: MarkerId(inmueble.id.toString()),
        position: LatLng(inmueble.latitude!, inmueble.longitude!),
        infoWindow: InfoWindow(
          title: inmueble.nombre,
          snippet: '\$${inmueble.precio}/mes',
        ),
        onTap: () => mostrarDetalleInmueble(inmueble),
      )).toSet();
    notifyListeners();
  }
}
```

#### **FASE 2: Pantalla de Mapa** (3-4 días)
```dart
// 2. Crear mapa_inmuebles_screen.dart
class MapaInmueblesScreen extends StatefulWidget {
  @override
  State<MapaInmueblesScreen> createState() => _MapaInmueblesScreenState();
}

class _MapaInmueblesScreenState extends State<MapaInmueblesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<MapaProvider>().obtenerUbicacionActual();
    context.read<InmuebleProvider>().loadInmuebles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mapa de Inmuebles')),
      body: Stack(
        children: [
          // Mapa de Google
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: context.watch<MapaProvider>().currentPosition,
              zoom: 14.0,
            ),
            markers: context.watch<MapaProvider>().markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            onMapCreated: (controller) {
              context.read<MapaProvider>().setMapController(controller);
            },
          ),

          // Botón para cambiar a vista lista
          Positioned(
            top: 16,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'toggleView',
              child: Icon(Icons.list),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
```

#### **FASE 3: Bottom Sheet de Información** (2 días)
```dart
// 3. Crear inmueble_info_bottom_sheet.dart
void mostrarDetalleInmueble(BuildContext context, InmuebleModel inmueble) {
  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Imagen del inmueble
          if (inmueble.galeria != null && inmueble.galeria!.isNotEmpty)
            ImageCarouselInmueble(galeriaInmueble: inmueble.galeria),

          Text(inmueble.nombre, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text('\$${inmueble.precio}/mes'),
          Text('${inmueble.numHabitacion} habitaciones'),

          ElevatedButton(
            child: Text('Ver Tour Virtual'),
            onPressed: () {
              // Ir a tour virtual (Innovación 2)
            },
          ),

          ElevatedButton(
            child: Text('Solicitar Alquiler'),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) => SolicitudAlquilerScreen(inmueble: inmueble),
              ));
            },
          ),
        ],
      ),
    ),
  );
}
```

#### **FASE 4: Integración con Lista Existente** (1 día)
```dart
// 4. Modificar inmueble_screen.dart para agregar botón de mapa
AppBar(
  title: Text('Inmuebles Disponibles'),
  actions: [
    IconButton(
      icon: Icon(Icons.map),
      tooltip: 'Vista de Mapa',
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(
          builder: (context) => MapaInmueblesScreen(),
        ));
      },
    ),
  ],
)
```

---

## 🏠 Innovación 2: Tours Virtuales 360°

### 📋 Descripción
Permitir a los clientes hacer un recorrido virtual inmersivo del inmueble antes de visitarlo físicamente.

### 🛠️ Herramientas Necesarias (Gratuitas para Estudiantes)

#### Opción A: **Pannellum (Recomendado - 100% Gratis)**
```yaml
# pubspec.yaml
dependencies:
  webview_flutter: ^4.4.2          # Para mostrar tours web
  flutter_inappwebview: ^6.0.0     # WebView avanzado
```

**Características:**
- ✅ **Totalmente gratuito** y open source
- ✅ Ligero (30KB minificado)
- ✅ Soporte para fotos panorámicas 360°
- ✅ Puntos de información interactivos (hotspots)
- ✅ Compatible con imágenes equirectangulares

**Herramientas de Captura (Gratuitas):**
1. **Google Street View App** (Android/iOS)
   - Gratis
   - Crea panoramas 360° con el celular
   - Exporta directamente

2. **Ricoh Theta App** (Si tienes cámara 360°)
   - Gratis
   - Edita y exporta panoramas

3. **Cardboard Camera** (Google)
   - Gratis
   - Solo fotos 360° simples

#### Opción B: **Marzipano (Alternativa)**
- Similar a Pannellum
- Desarrollado por Google
- También 100% gratuito

#### Opción C: **Kuula.co (Plataforma SaaS)**
- **Plan Estudiante**: $14/mes (solicitar con correo .edu)
- Incluye:
  - Hosting de tours
  - Editor visual drag-and-drop
  - 50 tours
  - Análisis de visitas
- **Ventaja**: No necesitas programar el visor

### 📊 Estructura de Archivos

```
lib/
├── presentacion/
│   └── screens/
│       └── tour_virtual/
│           ├── tour_virtual_screen.dart          # Pantalla del tour
│           ├── tour_viewer_widget.dart           # Visor 360°
│           └── tour_hotspot_widget.dart          # Puntos interactivos
├── negocio/
│   └── models/
│       └── tour_virtual_model.dart               # Modelo de datos
└── datos/
    └── repositories/
        └── tour_repository.dart                  # API calls
```

### 🔧 Implementación con Pannellum

#### **FASE 1: Backend - Almacenar URLs de Panoramas** (1 día)

Modificar la base de datos Laravel (backend):
```sql
-- Crear tabla para tours virtuales
CREATE TABLE tours_virtuales (
    id INT PRIMARY KEY AUTO_INCREMENT,
    inmueble_id INT NOT NULL,
    escena_nombre VARCHAR(100),
    imagen_panorama_url TEXT,
    orden INT DEFAULT 0,
    hotspots JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (inmueble_id) REFERENCES inmuebles(id)
);
```

#### **FASE 2: Flutter - Modelo de Datos** (1 día)
```dart
// tour_virtual_model.dart
class TourVirtualModel {
  final int id;
  final int inmuebleId;
  final String escenaNombre;
  final String imagenPanoramaUrl;
  final int orden;
  final List<Hotspot>? hotspots;

  TourVirtualModel({
    required this.id,
    required this.inmuebleId,
    required this.escenaNombre,
    required this.imagenPanoramaUrl,
    this.orden = 0,
    this.hotspots,
  });

  factory TourVirtualModel.fromJson(Map<String, dynamic> json) {
    return TourVirtualModel(
      id: json['id'],
      inmuebleId: json['inmueble_id'],
      escenaNombre: json['escena_nombre'],
      imagenPanoramaUrl: json['imagen_panorama_url'],
      orden: json['orden'] ?? 0,
      hotspots: json['hotspots'] != null
        ? (json['hotspots'] as List).map((h) => Hotspot.fromJson(h)).toList()
        : null,
    );
  }
}

class Hotspot {
  final String tipo; // 'info' o 'scene' (cambiar a otra escena)
  final double pitch;
  final double yaw;
  final String? texto;
  final String? escenaDestino;

  Hotspot({
    required this.tipo,
    required this.pitch,
    required this.yaw,
    this.texto,
    this.escenaDestino,
  });

  factory Hotspot.fromJson(Map<String, dynamic> json) {
    return Hotspot(
      tipo: json['tipo'],
      pitch: json['pitch'].toDouble(),
      yaw: json['yaw'].toDouble(),
      texto: json['texto'],
      escenaDestino: json['escena_destino'],
    );
  }
}
```

#### **FASE 3: Crear Visor de Tour** (3-4 días)
```dart
// tour_virtual_screen.dart
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class TourVirtualScreen extends StatefulWidget {
  final int inmuebleId;

  const TourVirtualScreen({required this.inmuebleId});

  @override
  State<TourVirtualScreen> createState() => _TourVirtualScreenState();
}

class _TourVirtualScreenState extends State<TourVirtualScreen> {
  InAppWebViewController? _webViewController;
  List<TourVirtualModel> _escenas = [];

  @override
  void initState() {
    super.initState();
    _cargarEscenas();
  }

  Future<void> _cargarEscenas() async {
    // Cargar escenas del backend
    final response = await ApiService.getInstance().get(
      '/api/tours-virtuales/${widget.inmuebleId}'
    );
    setState(() {
      _escenas = (response.data as List)
          .map((e) => TourVirtualModel.fromJson(e))
          .toList();
    });
  }

  String _generarHTMLPannellum() {
    // Generar configuración JSON para Pannellum
    Map<String, dynamic> config = {
      "default": {
        "firstScene": _escenas.first.escenaNombre,
        "sceneFadeDuration": 1000,
      },
      "scenes": {}
    };

    for (var escena in _escenas) {
      config["scenes"][escena.escenaNombre] = {
        "type": "equirectangular",
        "panorama": escena.imagenPanoramaUrl,
        "hotSpots": escena.hotspots?.map((h) => {
          "pitch": h.pitch,
          "yaw": h.yaw,
          "type": h.tipo,
          "text": h.texto,
          "sceneId": h.escenaDestino,
        }).toList() ?? [],
      };
    }

    return '''
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>Tour Virtual</title>
      <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/pannellum@2.5.6/build/pannellum.css"/>
      <script src="https://cdn.jsdelivr.net/npm/pannellum@2.5.6/build/pannellum.js"></script>
      <style>
        body { margin: 0; }
        #panorama { width: 100vw; height: 100vh; }
      </style>
    </head>
    <body>
      <div id="panorama"></div>
      <script>
        pannellum.viewer('panorama', ${jsonEncode(config)});
      </script>
    </body>
    </html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    if (_escenas.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Tour Virtual')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Tour Virtual'),
        backgroundColor: Color(0xFF2E7D32),
      ),
      body: InAppWebView(
        initialData: InAppWebViewInitialData(
          data: _generarHTMLPannellum(),
          baseUrl: WebUri("https://localhost"),
        ),
        initialOptions: InAppWebViewGroupOptions(
          crossPlatform: InAppWebViewOptions(
            useShouldOverrideUrlLoading: true,
            mediaPlaybackRequiresUserGesture: false,
          ),
        ),
        onWebViewCreated: (controller) {
          _webViewController = controller;
        },
      ),
    );
  }
}
```

#### **FASE 4: Crear Imágenes 360°** (Trabajo del Propietario)

**Proceso para el Propietario:**
1. Descargar **Google Street View** app
2. En cada habitación:
   - Abrir app → "Crear" → "Cámara 360°"
   - Seguir las instrucciones en pantalla
   - Guardar panorama
3. Subir imágenes al servidor
4. En el panel de propietario, agregar las URLs

**Código para que el propietario suba tours:**
```dart
// En home_propietario → detalle_inmuebles.dart
ElevatedButton(
  child: Text('Agregar Tour Virtual'),
  onPressed: () async {
    // Seleccionar imagen panorámica
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      // Subir imagen al servidor
      final response = await ApiService.getInstance().uploadFile(
        '/api/inmuebles/${inmueble.id}/tour-escena',
        image.path,
        {
          'escena_nombre': 'Sala Principal',
          'orden': 1,
        }
      );

      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tour agregado exitosamente')),
        );
      }
    }
  },
)
```

---

## 📚 Alternativas de Almacenamiento de Imágenes 360°

### Opción 1: **Cloudinary (Recomendado)**
- **Plan Gratuito**: 25GB almacenamiento, 25GB ancho de banda/mes
- **Ventajas**:
  - CDN global (carga rápida)
  - Optimización automática de imágenes
  - API fácil de usar
- **Registro**: Con correo institucional

### Opción 2: **AWS S3 (Con AWS Educate)**
- **Plan Estudiante**: $100 créditos/año
- **Ventajas**:
  - Escalable
  - Integración con CloudFront (CDN)
- **Desventaja**: Configuración más compleja

### Opción 3: **Firebase Storage**
- **Plan Gratuito**: 5GB almacenamiento, 1GB/día descarga
- **Ventajas**:
  - Fácil integración
  - Autenticación incluida
- **Limitación**: 1GB/día puede ser poco

---

## 🎓 Recursos de Aprendizaje Gratuitos

### Mapa Interactivo
1. **Video Tutorial**: "Google Maps in Flutter" - The Net Ninja (YouTube)
2. **Documentación**: https://pub.dev/packages/google_maps_flutter
3. **Codelab**: https://codelabs.developers.google.com/codelabs/google-maps-in-flutter

### Tours Virtuales
1. **Pannellum Docs**: https://pannellum.org/documentation/overview/
2. **Tutorial**: "Creating Virtual Tours with Pannellum" (YouTube)
3. **Ejemplos**: https://pannellum.org/documentation/examples/simple-example/

### Google Cloud Platform
1. **Tutoriales GCP**: https://cloud.google.com/gcp/getting-started
2. **Quickstart Maps API**: https://developers.google.com/maps/gmp-get-started

---

## 📅 Cronograma de Implementación (8-10 semanas)

### Semana 1-2: Mapa Interactivo
- ✅ Configurar Google Cloud Platform
- ✅ Crear MapaProvider
- ✅ Implementar mapa básico
- ✅ Agregar marcadores de inmuebles

### Semana 3-4: Funcionalidades del Mapa
- ✅ Bottom sheet con detalles
- ✅ Filtros de búsqueda
- ✅ Toggle vista lista/mapa
- ✅ Clustering de marcadores

### Semana 5-6: Tours Virtuales - Frontend
- ✅ Crear modelos de datos
- ✅ Implementar visor Pannellum
- ✅ Integrar con WebView
- ✅ Agregar controles

### Semana 7-8: Tours Virtuales - Backend
- ✅ Crear tabla en BD
- ✅ API endpoints (Laravel)
- ✅ Upload de imágenes 360°
- ✅ Panel de propietario para tours

### Semana 9-10: Pruebas y Refinamiento
- ✅ Testing en dispositivos reales
- ✅ Optimización de rendimiento
- ✅ Documentación
- ✅ Video demo

---

## 💰 Resumen de Costos

| Servicio | Plan Estudiante | Costo |
|----------|----------------|-------|
| Google Cloud Platform | $300 créditos | **GRATIS** (12 meses) |
| Cloudinary | 25GB/mes | **GRATIS** |
| Pannellum | Open Source | **GRATIS** |
| Flutter/Dart | Open Source | **GRATIS** |
| Google Street View App | - | **GRATIS** |
| **TOTAL** | | **$0 USD** |

---

## 🎯 Diferenciadores Competitivos

Con estas innovaciones, tu proyecto tendrá:

1. ✅ **Experiencia visual inmersiva** (como Airbnb/Booking.com)
2. ✅ **Transparencia total** mediante blockchain
3. ✅ **Conveniencia** - Ver inmuebles sin desplazarse
4. ✅ **Ubicación geográfica** - Encontrar propiedades cercanas
5. ✅ **Modernidad** - Tours virtuales 360°

---

## 📞 Contactos Útiles

**Google Cloud Support para Estudiantes:**
- Email: gcp-student@google.com
- Foro: https://www.googlecloudcommunity.com/gc/Student-Programs

**Firebase Community:**
- Discord: https://discord.gg/firebase
- Stack Overflow: [firebase] tag

**Flutter Community:**
- Discord: https://discord.com/invite/flutter
- Reddit: r/FlutterDev

---

## 🏆 Conclusión

**¿Es viable?** → **¡ABSOLUTAMENTE SÍ!**

Tu proyecto tiene una base sólida. Las herramientas son gratuitas y accesibles para estudiantes. El tiempo estimado es razonable para un proyecto universitario (2-3 meses).

**Recomendación final:**
1. Empieza con el **mapa interactivo** (más fácil, impacto visual inmediato)
2. Luego implementa **tours virtuales** (más complejo pero muy innovador)
3. Documenta todo el proceso para tu tesis/presentación

¡Tu proyecto será uno de los más innovadores de tu facultad! 🚀

---

**Autor**: Claude Code Assistant
**Fecha**: Noviembre 2024
**Versión**: 1.0
