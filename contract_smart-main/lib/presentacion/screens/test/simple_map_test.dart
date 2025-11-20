import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Pantalla de prueba simple para verificar que Google Maps funciona
class SimpleMapTest extends StatefulWidget {
  const SimpleMapTest({Key? key}) : super(key: key);

  @override
  State<SimpleMapTest> createState() => _SimpleMapTestState();
}

class _SimpleMapTestState extends State<SimpleMapTest> {
  GoogleMapController? _controller;
  bool _mapCreated = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test de Google Maps'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          // Indicador de estado
          Container(
            padding: const EdgeInsets.all(16),
            color: _mapCreated ? Colors.green[100] : Colors.orange[100],
            child: Row(
              children: [
                Icon(
                  _mapCreated ? Icons.check_circle : Icons.pending,
                  color: _mapCreated ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  _mapCreated
                    ? '✅ Mapa cargado correctamente'
                    : '⏳ Esperando que el mapa cargue...',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // Mapa con altura fija
          Expanded(
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(-16.5000, -68.1500), // La Paz, Bolivia
                zoom: 14,
              ),
              onMapCreated: (GoogleMapController controller) {
                debugPrint('🎉 ¡MAPA CREADO! onMapCreated fue llamado');
                setState(() {
                  _controller = controller;
                  _mapCreated = true;
                });
              },
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: true,
              mapType: MapType.normal,
              markers: {
                const Marker(
                  markerId: MarkerId('test_marker'),
                  position: LatLng(-16.5000, -68.1500),
                  infoWindow: InfoWindow(
                    title: 'La Paz, Bolivia',
                    snippet: 'Ubicación de prueba',
                  ),
                ),
              },
            ),
          ),

          // Información de debug
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Debug Info:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Estado del mapa: ${_mapCreated ? "CREADO ✅" : "NO CREADO ❌"}'),
                Text('Controller: ${_controller != null ? "EXISTE ✅" : "NULL ❌"}'),
                const SizedBox(height: 8),
                const Text(
                  'Si el mapa no aparece después de 10 segundos:',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
                const Text(
                  '• Verifica tu conexión a Internet',
                  style: TextStyle(fontSize: 11),
                ),
                const Text(
                  '• Revisa los logs en la consola',
                  style: TextStyle(fontSize: 11),
                ),
                const Text(
                  '• Verifica que la API Key esté correcta',
                  style: TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
