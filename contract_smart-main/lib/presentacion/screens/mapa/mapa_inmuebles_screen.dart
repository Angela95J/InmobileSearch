import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../providers/mapa_provider.dart';
import '../../providers/inmueble_provider.dart';
import '../inmueble/solicitud_alquiler_screen.dart';
import '../../widgets/mapa_filter_widget.dart';
import '../../widgets/mapa_heatmap_legend_widget.dart';
import 'inmueble_info_bottom_sheet.dart';

class MapaInmueblesScreen extends StatefulWidget {
  const MapaInmueblesScreen({Key? key}) : super(key: key);

  @override
  State<MapaInmueblesScreen> createState() => _MapaInmueblesScreenState();
}

class _MapaInmueblesScreenState extends State<MapaInmueblesScreen> {
  bool _bottomSheetShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _inicializarMapa();
    });
  }

  Future<void> _inicializarMapa() async {
    final mapaProvider = context.read<MapaProvider>();
    final inmuebleProvider = context.read<InmuebleProvider>();

    // Cargar inmuebles si no están cargados
    if (inmuebleProvider.inmuebles.isEmpty) {
      await inmuebleProvider.loadInmuebles();
    }

    // Cargar inmuebles en el mapa
    mapaProvider.cargarInmueblesEnMapa(inmuebleProvider.inmuebles);

    // Obtener ubicación actual
    await mapaProvider.obtenerUbicacionActual();
  }

  void _mostrarDetalleInmueble(BuildContext context) {
    final mapaProvider = context.read<MapaProvider>();
    final inmueble = mapaProvider.selectedInmueble;

    // Solo mostrar si hay un inmueble seleccionado y no hay bottom sheet abierto
    if (inmueble != null && !_bottomSheetShown && mounted) {
      _bottomSheetShown = true;

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        isDismissible: true,
        enableDrag: true,
        builder: (context) => InmuebleInfoBottomSheet(inmueble: inmueble),
      ).then((_) {
        // Cuando se cierra el bottom sheet (de cualquier forma), limpiar
        if (mounted) {
          setState(() {
            _bottomSheetShown = false;
          });
          mapaProvider.limpiarSeleccion();
        }
      });
    }
  }

  void _mostrarFiltros() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const MapaFilterWidget(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Inmuebles'),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          // Botón de filtros
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtros',
            onPressed: _mostrarFiltros,
          ),
          // Botón para volver a vista de lista
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: 'Vista de Lista',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Consumer<MapaProvider>(
        builder: (context, mapaProvider, child) {
          return Stack(
            children: [
              // Mapa de Google
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: mapaProvider.currentPosition,
                  zoom: 14.0,
                ),
                markers: mapaProvider.markers,
                circles: mapaProvider.heatmapCircles,
                myLocationEnabled: true,
                myLocationButtonEnabled: false, // Usaremos nuestro propio botón
                zoomControlsEnabled: true,
                mapToolbarEnabled: false,
                onMapCreated: (controller) {
                  mapaProvider.setMapController(controller);
                },
                onCameraMove: (CameraPosition position) {
                  // Actualizar zoom para clustering y heatmap
                  mapaProvider.setCurrentZoom(position.zoom);
                  if (mapaProvider.heatmapEnabled) {
                    mapaProvider.toggleHeatmap();
                    mapaProvider.toggleHeatmap();
                  }
                },
                onTap: (_) {
                  // Cerrar bottom sheet si está abierto
                  if (_bottomSheetShown && mounted) {
                    Navigator.of(context).pop(); // Cerrar el bottom sheet modal
                  }
                  mapaProvider.limpiarSeleccion();
                },
              ),

              // Indicador de carga de ubicación
              if (mapaProvider.isLoadingLocation)
                Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('Obteniendo tu ubicación...'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Contador de inmuebles encontrados
              Positioned(
                top: 16,
                left: 16,
                child: Card(
                  color: const Color(0xFF2E7D32),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.home, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '${mapaProvider.markers.length} inmuebles disponibles',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Leyenda del heatmap
              if (mapaProvider.heatmapEnabled && mapaProvider.markers.isNotEmpty)
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: MapaHeatmapLegendWidget(
                    minPrice: mapaProvider.getRangosPrecios()['min']!,
                    maxPrice: mapaProvider.getRangosPrecios()['max']!,
                    avgPrice: mapaProvider.getRangosPrecios()['avg']!,
                  ),
                ),

              // Botón de mi ubicación
              Positioned(
                bottom: 120,
                right: 16,
                child: FloatingActionButton(
                  heroTag: 'myLocation',
                  backgroundColor: Colors.white,
                  onPressed: () async {
                    bool success = await mapaProvider.obtenerUbicacionActual();
                    if (!success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            mapaProvider.errorMessage ?? 'No se pudo obtener tu ubicación.',
                          ),
                          backgroundColor: Colors.red,
                          duration: const Duration(seconds: 4),
                          action: SnackBarAction(
                            label: 'Cerrar',
                            textColor: Colors.white,
                            onPressed: () {},
                          ),
                        ),
                      );
                    } else if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ubicación actualizada correctamente'),
                          backgroundColor: Color(0xFF2E7D32),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                  child: const Icon(Icons.my_location, color: Color(0xFF2E7D32)),
                ),
              ),

              // Botón de mostrar todos los inmuebles
              Positioned(
                bottom: 60,
                right: 16,
                child: FloatingActionButton(
                  heroTag: 'showAll',
                  backgroundColor: Colors.white,
                  onPressed: () {
                    // Recargar inmuebles en el mapa (ajustará la cámara)
                    final inmuebleProvider = context.read<InmuebleProvider>();

                    if (inmuebleProvider.inmuebles.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No hay inmuebles disponibles para mostrar'),
                          backgroundColor: Colors.orange,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }

                    // Filtrar solo inmuebles con GPS
                    final inmueblesConGPS = inmuebleProvider.inmuebles
                        .where((i) => i.latitude != null && i.longitude != null)
                        .toList();

                    if (inmueblesConGPS.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No hay inmuebles con ubicación GPS disponibles'),
                          backgroundColor: Colors.orange,
                          duration: Duration(seconds: 3),
                        ),
                      );
                      return;
                    }

                    mapaProvider.cargarInmueblesEnMapa(inmuebleProvider.inmuebles);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Mostrando ${mapaProvider.markers.length} inmuebles'),
                        backgroundColor: const Color(0xFF2E7D32),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Icon(Icons.zoom_out_map, color: Color(0xFF2E7D32)),
                ),
              ),

              // Botón de toggle heatmap
              Positioned(
                bottom: 240,
                right: 16,
                child: FloatingActionButton(
                  heroTag: 'toggleHeatmap',
                  backgroundColor: mapaProvider.heatmapEnabled
                      ? const Color(0xFF2E7D32)
                      : Colors.white,
                  onPressed: () {
                    if (mapaProvider.markers.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No hay inmuebles para mostrar el mapa de calor'),
                          backgroundColor: Colors.orange,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }

                    mapaProvider.toggleHeatmap();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          mapaProvider.heatmapEnabled
                              ? 'Mapa de calor de precios activado'
                              : 'Mapa de calor de precios desactivado',
                        ),
                        backgroundColor: const Color(0xFF2E7D32),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.gradient,
                    color: mapaProvider.heatmapEnabled
                        ? Colors.white
                        : const Color(0xFF2E7D32),
                  ),
                ),
              ),

              // Botón de toggle clustering
              Positioned(
                bottom: 180,
                right: 16,
                child: FloatingActionButton(
                  heroTag: 'toggleClustering',
                  backgroundColor: mapaProvider.clusteringEnabled
                      ? const Color(0xFF2E7D32)
                      : Colors.white,
                  onPressed: () {
                    if (mapaProvider.markers.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('No hay inmuebles para agrupar'),
                          backgroundColor: Colors.orange,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }

                    mapaProvider.toggleClustering();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          mapaProvider.clusteringEnabled
                              ? 'Agrupación de marcadores activada'
                              : 'Agrupación de marcadores desactivada',
                        ),
                        backgroundColor: const Color(0xFF2E7D32),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.bubble_chart,
                    color: mapaProvider.clusteringEnabled
                        ? Colors.white
                        : const Color(0xFF2E7D32),
                  ),
                ),
              ),

              // Instrucciones iniciales
              if (mapaProvider.markers.isEmpty && !mapaProvider.isLoadingLocation)
                Positioned(
                  top: 80,
                  left: 16,
                  right: 16,
                  child: Card(
                    color: Colors.orange,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline, color: Colors.white),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No hay inmuebles disponibles en este momento con ubicación GPS',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),

      // Bottom sheet automático cuando se selecciona un inmueble
      bottomSheet: Consumer<MapaProvider>(
        builder: (context, mapaProvider, child) {
          if (mapaProvider.selectedInmueble != null) {
            // Mostrar bottom sheet automáticamente
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _mostrarDetalleInmueble(context);
            });
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
