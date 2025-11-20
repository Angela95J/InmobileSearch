import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../negocio/models/inmueble_model.dart';
import '../../../negocio/TourVirtualNegocio.dart';
import '../components/image_carousel_inmueble.dart';
import '../../../core/constants/crypto_constants.dart';
import '../tour_virtual/tour_virtual_screen.dart';

class InmuebleCard extends StatefulWidget {
  final InmuebleModel inmueble;
  final VoidCallback? onContractRequest;
  final bool isRentedByCurrentUser; // ✅ NUEVO: Indica si el usuario actual lo tiene alquilado

  const InmuebleCard({
    Key? key,
    required this.inmueble,
    this.onContractRequest,
    this.isRentedByCurrentUser = false, // Por defecto false
  }) : super(key: key);

  @override
  State<InmuebleCard> createState() => _InmuebleCardState();
}

class _InmuebleCardState extends State<InmuebleCard> {
  final TourVirtualNegocio _tourNegocio = TourVirtualNegocio();
  bool _isLoadingTour = false;
  bool _tieneTour = false;

  @override
  void initState() {
    super.initState();
    _verificarTourVirtual();
  }

  Future<void> _verificarTourVirtual() async {
    setState(() {
      _isLoadingTour = true;
    });

    try {
      print('🔍 [InmuebleCard] Verificando tour para inmueble ${widget.inmueble.id} - ${widget.inmueble.nombre}');
      final response = await _tourNegocio.getToursDeInmueble(widget.inmueble.id);

      print('📡 [InmuebleCard] Response tour - success: ${response.isSuccess}, data: ${response.data}');

      if (mounted) {
        final tieneTour = response.isSuccess &&
                       response.data != null &&
                       (response.data as List).isNotEmpty;

        print('✅ [InmuebleCard] Inmueble ${widget.inmueble.id} tiene tour: $tieneTour');

        setState(() {
          _tieneTour = tieneTour;
          _isLoadingTour = false;
        });
      }
    } catch (e) {
      print('❌ [InmuebleCard] Error verificando tour: $e');
      if (mounted) {
        setState(() {
          _tieneTour = false;
          _isLoadingTour = false;
        });
      }
    }
  }

  void _abrirTourVirtual() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TourVirtualScreen(
          inmuebleId: widget.inmueble.id,
          inmuebleNombre: widget.inmueble.nombre,
        ),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('URL no configurada')),
      );
      return;
    }

    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo abrir: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Property image carousel con badge de tour 360
          Stack(
            children: [
              ImageCarouselInmueble(
                inmuebleId: widget.inmueble.id,
                galeriaInmueble: widget.inmueble.galeria,
                height: 200,
              ),
              // Badge de tour 360° si está disponible
              if (_tieneTour)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.threesixty,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Tour 360°',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.inmueble.nombre,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.inmueble.isOcupado ? Colors.red : Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        widget.inmueble.isOcupado ? 'Ocupado' : 'Disponible',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (widget.inmueble.tipoInmueble != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.home_work, size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        widget.inmueble.tipoInmueble!.nombre,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  widget.inmueble.detalle ?? "Sin descripción",
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.hotel, size: 16),
                    const SizedBox(width: 4),
                    Text('${widget.inmueble.numHabitacion} hab.'),
                    const SizedBox(width: 16),
                    const Icon(Icons.stairs, size: 16),
                    const SizedBox(width: 4),
                    Text('Piso ${widget.inmueble.numPiso}'),
                  ],
                ),
                if (widget.inmueble.direccion != null && widget.inmueble.direccion!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: Colors.red),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.inmueble.direccion!,
                          style: const TextStyle(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.inmueble.precio.toStringAsFixed(2)} ETH/mes',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '≈ ${CryptoConstants.formatUsdFromEth(widget.inmueble.precio)}/mes',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Botones de acción
                Row(
                  children: [
                    // Botón de Tour 360° (solo si tiene tour)
                    if (_tieneTour)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _abrirTourVirtual,
                          icon: const Icon(Icons.threesixty, size: 20),
                          label: const Text('Tour 360°'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    if (_tieneTour) const SizedBox(width: 8),

                    // Botón de Solicitar Contrato o Ver Contrato
                    Expanded(
                      flex: _tieneTour ? 1 : 2,
                      child: ElevatedButton(
                        onPressed: widget.isRentedByCurrentUser
                            ? widget.onContractRequest // Ver Contrato
                            : (widget.inmueble.isOcupado
                                ? null // Deshabilitado si está ocupado por otro
                                : widget.onContractRequest), // Solicitar si está disponible
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: widget.isRentedByCurrentUser
                              ? const Color(0xFF2E7D32)
                              : null,
                          foregroundColor: widget.isRentedByCurrentUser
                              ? Colors.white // ✅ Texto blanco en botón verde
                              : null,
                        ),
                        child: Text(
                          widget.isRentedByCurrentUser
                              ? 'Ver Contrato'
                              : (widget.inmueble.isOcupado ? 'Ocupado' : 'Solicitar'),
                        ),
                      ),
                    ),
                  ],
                ),

                // ✅ NUEVO: Controles IoT (solo si está alquilado por el cliente actual)
                if (widget.isRentedByCurrentUser) ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text(
                    'Control de Dispositivos',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _launchURL(dotenv.env['URL_CONTROL_CHAPA'] ?? '');
                          },
                          icon: const Icon(Icons.lock, color: Colors.white, size: 20),
                          label: const Text('Puerta'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white, // ✅ Texto blanco
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _launchURL(dotenv.env['URL_CONTROL_LUCES'] ?? '');
                          },
                          icon: const Icon(Icons.lightbulb, color: Colors.white, size: 20),
                          label: const Text('Luces'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber[700],
                            foregroundColor: Colors.white, // ✅ Texto blanco
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
