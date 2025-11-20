import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import '../../negocio/models/inmueble_model.dart';

class MapaProvider extends ChangeNotifier {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng _currentPosition = const LatLng(-16.5000, -68.1500); // La Paz, Bolivia (default)
  bool _isLoadingLocation = false;
  List<InmuebleModel> _inmuebles = [];
  InmuebleModel? _selectedInmueble;
  double _currentZoom = 14.0;
  bool _clusteringEnabled = true;
  bool _heatmapEnabled = false;
  Set<Circle> _heatmapCircles = {};
  String? _errorMessage;

  // Filtros
  double? _precioMinimo;
  double? _precioMaximo;
  int? _numHabitaciones;
  String? _ciudad;

  // Getters
  GoogleMapController? get mapController => _mapController;
  Set<Marker> get markers => _markers;
  LatLng get currentPosition => _currentPosition;
  bool get isLoadingLocation => _isLoadingLocation;
  List<InmuebleModel> get inmuebles => _inmuebles;
  InmuebleModel? get selectedInmueble => _selectedInmueble;
  double? get precioMinimo => _precioMinimo;
  double? get precioMaximo => _precioMaximo;
  int? get numHabitaciones => _numHabitaciones;
  String? get ciudad => _ciudad;
  bool get clusteringEnabled => _clusteringEnabled;
  bool get heatmapEnabled => _heatmapEnabled;
  Set<Circle> get heatmapCircles => _heatmapCircles;
  String? get errorMessage => _errorMessage;

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
    notifyListeners();
  }

  void setCurrentZoom(double zoom) {
    _currentZoom = zoom;
    // Recrear marcadores con nuevo nivel de zoom para clustering
    if (_clusteringEnabled) {
      _crearMarcadores();
    }
  }

  void toggleClustering() {
    _clusteringEnabled = !_clusteringEnabled;
    _crearMarcadores();
  }

  void toggleHeatmap() {
    _heatmapEnabled = !_heatmapEnabled;
    if (_heatmapEnabled) {
      _generarHeatmap();
    } else {
      _heatmapCircles.clear();
    }
    notifyListeners();
  }

  /// Obtener ubicación actual del usuario
  Future<bool> obtenerUbicacionActual() async {
    _isLoadingLocation = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Verificar si el servicio de ubicación está habilitado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _errorMessage = 'El GPS está desactivado. Por favor, activa la ubicación en tu dispositivo.';
        _isLoadingLocation = false;
        notifyListeners();
        return false;
      }

      // Verificar permisos
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _errorMessage = 'Permiso de ubicación denegado. Por favor, permite el acceso a tu ubicación.';
          _isLoadingLocation = false;
          notifyListeners();
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _errorMessage = 'Permiso de ubicación denegado permanentemente. Ve a Configuración > Aplicaciones > Permisos para habilitarlo.';
        _isLoadingLocation = false;
        notifyListeners();
        return false;
      }

      // Obtener ubicación actual
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );

      _currentPosition = LatLng(position.latitude, position.longitude);

      // Mover la cámara a la ubicación actual
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition, 14),
      );

      _errorMessage = null;
      _isLoadingLocation = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error al obtener ubicación: $e');
      _errorMessage = 'No se pudo obtener tu ubicación. Verifica tu conexión GPS e intenta nuevamente.';
      _isLoadingLocation = false;
      notifyListeners();
      return false;
    }
  }

  /// Cargar inmuebles y crear marcadores en el mapa
  void cargarInmueblesEnMapa(List<InmuebleModel> inmuebles) {
    _inmuebles = inmuebles;
    _crearMarcadores();

    // Si hay inmuebles, ajustar la cámara para mostrarlos todos
    if (_inmuebles.isNotEmpty) {
      _ajustarCamaraParaMostrarTodosLosMarcadores();
    }
  }

  /// Crear marcadores de inmuebles en el mapa
  void _crearMarcadores() async {
    _markers.clear();

    // Filtrar inmuebles según criterios
    List<InmuebleModel> inmueblesParaMostrar = _aplicarFiltros(_inmuebles);

    if (_clusteringEnabled && _currentZoom < 15) {
      // Aplicar clustering para zooms bajos
      await _crearMarcadoresConClustering(inmueblesParaMostrar);
    } else {
      // Mostrar marcadores individuales para zooms altos
      await _crearMarcadoresIndividuales(inmueblesParaMostrar);
    }

    notifyListeners();
  }

  /// Crear marcadores individuales (sin clustering)
  Future<void> _crearMarcadoresIndividuales(List<InmuebleModel> inmuebles) async {
    for (var inmueble in inmuebles) {
      // Solo agregar si tiene coordenadas GPS
      if (inmueble.latitude != null && inmueble.longitude != null) {
        _markers.add(
          Marker(
            markerId: MarkerId('inmueble_${inmueble.id}'),
            position: LatLng(inmueble.latitude!, inmueble.longitude!),
            infoWindow: InfoWindow(
              title: inmueble.nombre,
              snippet: '${inmueble.precio} ETH/mes - ${inmueble.numHabitacion} hab.',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              inmueble.isOcupado
                  ? BitmapDescriptor.hueRed
                  : BitmapDescriptor.hueGreen,
            ),
            onTap: () => seleccionarInmueble(inmueble),
          ),
        );
      }
    }
  }

  /// Crear marcadores con clustering
  Future<void> _crearMarcadoresConClustering(List<InmuebleModel> inmuebles) async {
    // Calcular tamaño de celda según zoom
    double gridSize = _calcularTamanoCelda(_currentZoom);

    // Agrupar inmuebles en clusters
    Map<String, List<InmuebleModel>> clusters = {};

    for (var inmueble in inmuebles) {
      if (inmueble.latitude == null || inmueble.longitude == null) continue;

      // Calcular celda del grid
      String celdaKey = _obtenerCeldaKey(
        inmueble.latitude!,
        inmueble.longitude!,
        gridSize,
      );

      if (!clusters.containsKey(celdaKey)) {
        clusters[celdaKey] = [];
      }
      clusters[celdaKey]!.add(inmueble);
    }

    // Crear marcadores para cada cluster
    for (var entry in clusters.entries) {
      List<InmuebleModel> inmueblesEnCluster = entry.value;

      if (inmueblesEnCluster.length == 1) {
        // Si solo hay 1 inmueble, mostrar marcador normal
        var inmueble = inmueblesEnCluster.first;
        _markers.add(
          Marker(
            markerId: MarkerId('inmueble_${inmueble.id}'),
            position: LatLng(inmueble.latitude!, inmueble.longitude!),
            infoWindow: InfoWindow(
              title: inmueble.nombre,
              snippet: '${inmueble.precio} ETH/mes',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueGreen,
            ),
            onTap: () => seleccionarInmueble(inmueble),
          ),
        );
      } else {
        // Si hay múltiples inmuebles, crear cluster
        LatLng centroCluster = _calcularCentroCluster(inmueblesEnCluster);

        // Crear icono de cluster personalizado
        BitmapDescriptor clusterIcon = await _crearIconoCluster(
          inmueblesEnCluster.length,
        );

        _markers.add(
          Marker(
            markerId: MarkerId('cluster_${entry.key}'),
            position: centroCluster,
            icon: clusterIcon,
            infoWindow: InfoWindow(
              title: '${inmueblesEnCluster.length} inmuebles',
              snippet: 'Toca para acercarte',
            ),
            onTap: () {
              // Hacer zoom al cluster
              _mapController?.animateCamera(
                CameraUpdate.newLatLngZoom(centroCluster, _currentZoom + 2),
              );
            },
          ),
        );
      }
    }
  }

  /// Calcular tamaño de celda del grid según zoom
  double _calcularTamanoCelda(double zoom) {
    // Cuanto mayor el zoom, menor la celda (menos agrupación)
    if (zoom < 10) return 1.0; // Celdas grandes
    if (zoom < 12) return 0.5;
    if (zoom < 14) return 0.2;
    return 0.1; // Celdas pequeñas
  }

  /// Obtener key de celda para un punto
  String _obtenerCeldaKey(double lat, double lng, double gridSize) {
    int latGrid = (lat / gridSize).floor();
    int lngGrid = (lng / gridSize).floor();
    return '${latGrid}_$lngGrid';
  }

  /// Calcular centro geográfico de un cluster
  LatLng _calcularCentroCluster(List<InmuebleModel> inmuebles) {
    double sumLat = 0;
    double sumLng = 0;

    for (var inmueble in inmuebles) {
      sumLat += inmueble.latitude!;
      sumLng += inmueble.longitude!;
    }

    return LatLng(
      sumLat / inmuebles.length,
      sumLng / inmuebles.length,
    );
  }

  /// Crear icono personalizado para cluster
  Future<BitmapDescriptor> _crearIconoCluster(int cantidad) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint = Paint()..color = const Color(0xFF2E7D32);

    // Tamaño del icono según cantidad
    double size = 80.0 + (cantidad > 10 ? 20.0 : 0);

    // Dibujar círculo
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2,
      paint,
    );

    // Dibujar borde blanco
    paint
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2,
      paint,
    );

    // Dibujar texto con cantidad
    final textPainter = TextPainter(
      text: TextSpan(
        text: cantidad.toString(),
        style: TextStyle(
          color: Colors.white,
          fontSize: size / 3,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
    );

    final img = await pictureRecorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List bytes = data!.buffer.asUint8List();

    return BitmapDescriptor.bytes(bytes);
  }

  /// Aplicar filtros a la lista de inmuebles
  List<InmuebleModel> _aplicarFiltros(List<InmuebleModel> inmuebles) {
    List<InmuebleModel> filtrados = List.from(inmuebles);

    // Filtrar por precio mínimo
    if (_precioMinimo != null) {
      filtrados = filtrados.where((i) => i.precio >= _precioMinimo!).toList();
    }

    // Filtrar por precio máximo
    if (_precioMaximo != null) {
      filtrados = filtrados.where((i) => i.precio <= _precioMaximo!).toList();
    }

    // Filtrar por número de habitaciones
    if (_numHabitaciones != null) {
      filtrados = filtrados.where((i) {
        int? numHab = int.tryParse(i.numHabitacion);
        return numHab != null && numHab >= _numHabitaciones!;
      }).toList();
    }

    // Filtrar por ciudad (búsqueda parcial y flexible)
    if (_ciudad != null && _ciudad!.isNotEmpty) {
      final ciudadBusqueda = _ciudad!.toLowerCase();
      filtrados = filtrados.where((i) {
        final ciudadInmueble = (i.ciudad ?? '').toLowerCase();
        // Permitir coincidencias parciales
        return ciudadInmueble.contains(ciudadBusqueda) || ciudadBusqueda.contains(ciudadInmueble);
      }).toList();
    }

    // Solo mostrar inmuebles no ocupados
    filtrados = filtrados.where((i) => !i.isOcupado).toList();

    return filtrados;
  }

  /// Seleccionar un inmueble (para mostrar bottom sheet)
  void seleccionarInmueble(InmuebleModel inmueble) {
    _selectedInmueble = inmueble;

    // Centrar el mapa en el inmueble seleccionado
    if (inmueble.latitude != null && inmueble.longitude != null) {
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(inmueble.latitude!, inmueble.longitude!),
          16,
        ),
      );
    }

    notifyListeners();
  }

  /// Limpiar selección
  void limpiarSeleccion() {
    _selectedInmueble = null;
    notifyListeners();
  }

  /// Aplicar filtros
  void aplicarFiltros({
    double? precioMinimo,
    double? precioMaximo,
    int? numHabitaciones,
    String? ciudad,
  }) {
    _precioMinimo = precioMinimo;
    _precioMaximo = precioMaximo;
    _numHabitaciones = numHabitaciones;
    _ciudad = ciudad;

    // Recrear marcadores con filtros aplicados
    _crearMarcadores();
  }

  /// Limpiar filtros
  void limpiarFiltros() {
    _precioMinimo = null;
    _precioMaximo = null;
    _numHabitaciones = null;
    _ciudad = null;

    _crearMarcadores();
  }

  /// Ajustar cámara para mostrar todos los marcadores
  void _ajustarCamaraParaMostrarTodosLosMarcadores() {
    if (_markers.isEmpty || _mapController == null) return;

    // Calcular límites (bounds) de todos los marcadores
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;

    for (var marker in _markers) {
      if (marker.position.latitude < minLat) minLat = marker.position.latitude;
      if (marker.position.latitude > maxLat) maxLat = marker.position.latitude;
      if (marker.position.longitude < minLng) minLng = marker.position.longitude;
      if (marker.position.longitude > maxLng) maxLng = marker.position.longitude;
    }

    // Crear LatLngBounds
    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    // Animar cámara para mostrar todos los marcadores
    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50), // 50 = padding
    );
  }

  /// Mover cámara a una posición específica
  void moverCamaraA(LatLng position, {double zoom = 14}) {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(position, zoom),
    );
  }

  /// Buscar inmuebles cercanos a una ubicación
  List<InmuebleModel> buscarInmueblesCercanos(LatLng ubicacion, {double radioKm = 5}) {
    List<InmuebleModel> cercanos = [];

    for (var inmueble in _inmuebles) {
      if (inmueble.latitude != null && inmueble.longitude != null) {
        double distancia = Geolocator.distanceBetween(
          ubicacion.latitude,
          ubicacion.longitude,
          inmueble.latitude!,
          inmueble.longitude!,
        ) / 1000; // Convertir de metros a kilómetros

        if (distancia <= radioKm) {
          cercanos.add(inmueble);
        }
      }
    }

    // Ordenar por distancia (más cercano primero)
    cercanos.sort((a, b) {
      double distanciaA = Geolocator.distanceBetween(
        ubicacion.latitude,
        ubicacion.longitude,
        a.latitude!,
        a.longitude!,
      );
      double distanciaB = Geolocator.distanceBetween(
        ubicacion.latitude,
        ubicacion.longitude,
        b.latitude!,
        b.longitude!,
      );
      return distanciaA.compareTo(distanciaB);
    });

    return cercanos;
  }

  /// Generar heatmap de precios
  void _generarHeatmap() {
    _heatmapCircles.clear();

    // Filtrar inmuebles
    List<InmuebleModel> inmueblesParaMostrar = _aplicarFiltros(_inmuebles);

    if (inmueblesParaMostrar.isEmpty) {
      notifyListeners();
      return;
    }

    // Calcular precio máximo y mínimo
    double precioMin = inmueblesParaMostrar
        .map((i) => i.precio)
        .reduce((a, b) => a < b ? a : b);
    double precioMax = inmueblesParaMostrar
        .map((i) => i.precio)
        .reduce((a, b) => a > b ? a : b);

    // Crear círculos para cada inmueble
    for (var inmueble in inmueblesParaMostrar) {
      if (inmueble.latitude == null || inmueble.longitude == null) continue;

      // Normalizar precio (0 a 1)
      double precioNormalizado = precioMax > precioMin
          ? (inmueble.precio - precioMin) / (precioMax - precioMin)
          : 0.5;

      // Obtener color según precio (gradiente verde -> amarillo -> rojo)
      Color color = _obtenerColorPorPrecio(precioNormalizado);

      // Radio del círculo según zoom
      double radio = _calcularRadioHeatmap(_currentZoom);

      // Opacidad según densidad
      double opacidad = 0.3;

      _heatmapCircles.add(
        Circle(
          circleId: CircleId('heatmap_${inmueble.id}'),
          center: LatLng(inmueble.latitude!, inmueble.longitude!),
          radius: radio,
          fillColor: color.withValues(alpha: opacidad),
          strokeColor: color.withValues(alpha: opacidad * 0.5),
          strokeWidth: 2,
        ),
      );
    }

    notifyListeners();
  }

  /// Obtener color según precio normalizado (0-1)
  Color _obtenerColorPorPrecio(double precioNormalizado) {
    // Gradiente: Verde (barato) -> Amarillo (medio) -> Rojo (caro)

    if (precioNormalizado < 0.33) {
      // Verde a Amarillo
      double t = precioNormalizado / 0.33;
      return Color.lerp(
        const Color(0xFF4CAF50), // Verde
        const Color(0xFFFFEB3B), // Amarillo
        t,
      )!;
    } else if (precioNormalizado < 0.67) {
      // Amarillo a Naranja
      double t = (precioNormalizado - 0.33) / 0.34;
      return Color.lerp(
        const Color(0xFFFFEB3B), // Amarillo
        const Color(0xFFFF9800), // Naranja
        t,
      )!;
    } else {
      // Naranja a Rojo
      double t = (precioNormalizado - 0.67) / 0.33;
      return Color.lerp(
        const Color(0xFFFF9800), // Naranja
        const Color(0xFFF44336), // Rojo
        t,
      )!;
    }
  }

  /// Calcular radio del círculo del heatmap según zoom
  double _calcularRadioHeatmap(double zoom) {
    // Radio en metros según nivel de zoom
    if (zoom < 10) return 2000; // 2km
    if (zoom < 12) return 1000; // 1km
    if (zoom < 14) return 500;  // 500m
    if (zoom < 16) return 250;  // 250m
    return 150; // 150m
  }

  /// Obtener rango de precios actual
  Map<String, double> getRangosPrecios() {
    List<InmuebleModel> inmueblesParaMostrar = _aplicarFiltros(_inmuebles);

    if (inmueblesParaMostrar.isEmpty) {
      return {'min': 0, 'max': 0, 'avg': 0};
    }

    double precioMin = inmueblesParaMostrar
        .map((i) => i.precio)
        .reduce((a, b) => a < b ? a : b);
    double precioMax = inmueblesParaMostrar
        .map((i) => i.precio)
        .reduce((a, b) => a > b ? a : b);

    double sumPrecios = 0;
    for (var inmueble in inmueblesParaMostrar) {
      sumPrecios += inmueble.precio;
    }
    double precioPromedio = inmueblesParaMostrar.isNotEmpty
        ? sumPrecios / inmueblesParaMostrar.length
        : 0;

    return {
      'min': precioMin,
      'max': precioMax,
      'avg': precioPromedio,
    };
  }

  /// Limpiar mensaje de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
