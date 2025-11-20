import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../negocio/models/inmueble_model.dart';
import '../../providers/mapa_provider.dart';
import '../inmueble/solicitud_alquiler_screen.dart';
import '../tour_virtual/tour_virtual_screen.dart';
import '../components/image_carousel_inmueble.dart';
import '../../../core/constants/crypto_constants.dart';

class InmuebleInfoBottomSheet extends StatelessWidget {
  final InmuebleModel inmueble;

  const InmuebleInfoBottomSheet({
    Key? key,
    required this.inmueble,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final usdEquivalent = CryptoConstants.formatUsdFromEth(inmueble.precio);

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Contenido scrollable
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Galería de imágenes
                      if (inmueble.galeria != null && inmueble.galeria!.isNotEmpty)
                        SizedBox(
                          height: 250,
                          child: ImageCarouselInmueble(
                            galeriaInmueble: inmueble.galeria!,
                            height: 250,
                          ),
                        )
                      else
                        Container(
                          height: 200,
                          color: Colors.grey[200],
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.home, size: 64, color: Colors.grey),
                                SizedBox(height: 8),
                                Text(
                                  'Sin imágenes disponibles',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nombre del inmueble
                            Text(
                              inmueble.nombre,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Precio
                            Row(
                              children: [
                                Text(
                                  '${inmueble.precio} ETH/mes',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '≈ $usdEquivalent USD',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Ubicación
                            if (inmueble.direccion != null && inmueble.direccion!.isNotEmpty) ...[
                              Row(
                                children: [
                                  const Icon(Icons.location_on, color: Color(0xFF2E7D32)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${inmueble.direccion}, ${inmueble.ciudad ?? ""}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Características
                            Row(
                              children: [
                                _buildFeatureChip(
                                  Icons.bedroom_parent,
                                  '${inmueble.numHabitacion} habitaciones',
                                ),
                                const SizedBox(width: 8),
                                _buildFeatureChip(
                                  Icons.layers,
                                  'Piso ${inmueble.numPiso}',
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Tipo de inmueble
                            if (inmueble.tipoInmueble != null) ...[
                              Row(
                                children: [
                                  const Icon(Icons.category, size: 20, color: Colors.grey),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Tipo: ${inmueble.tipoInmueble!.nombre}',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Servicios básicos
                            if (inmueble.servicios_basicos != null && inmueble.servicios_basicos!.isNotEmpty) ...[
                              const Text(
                                'Servicios Básicos:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: inmueble.servicios_basicos!.map((servicio) {
                                  return Chip(
                                    label: Text(servicio.nombre),
                                    backgroundColor: Colors.blue.shade50,
                                    avatar: const Icon(
                                      Icons.check_circle,
                                      color: Colors.blue,
                                      size: 18,
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Detalles/Descripción
                            if (inmueble.detalle != null && inmueble.detalle!.isNotEmpty) ...[
                              const Text(
                                'Descripción:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                inmueble.detalle!,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Información del propietario
                            if (inmueble.propietario != null) ...[
                              const Divider(),
                              const SizedBox(height: 8),
                              const Text(
                                'Propietario:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFF2E7D32),
                                    child: Text(
                                      inmueble.propietario!.name[0].toUpperCase(),
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        inmueble.propietario!.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        inmueble.propietario!.email,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Botón de Tour Virtual
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => TourVirtualScreen(
                                        inmuebleId: inmueble.id,
                                        inmuebleNombre: inmueble.nombre,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.panorama),
                                label: const Text('Ver Tour Virtual 360°'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF2E7D32),
                                  side: const BorderSide(color: Color(0xFF2E7D32)),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Botones de acción
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      context.read<MapaProvider>().limpiarSeleccion();
                                    },
                                    icon: const Icon(Icons.close),
                                    label: const Text('Cerrar'),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => SolicitudAlquilerScreen(
                                            inmueble: inmueble,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.send),
                                    label: const Text('Solicitar Alquiler'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2E7D32),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeatureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
