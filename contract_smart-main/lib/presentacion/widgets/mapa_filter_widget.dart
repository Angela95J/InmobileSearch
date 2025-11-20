import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/mapa_provider.dart';

class MapaFilterWidget extends StatefulWidget {
  const MapaFilterWidget({Key? key}) : super(key: key);

  @override
  State<MapaFilterWidget> createState() => _MapaFilterWidgetState();
}

class _MapaFilterWidgetState extends State<MapaFilterWidget> {
  final _precioMinimoController = TextEditingController();
  final _precioMaximoController = TextEditingController();
  int? _numHabitaciones;
  final _ciudadController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final mapaProvider = context.read<MapaProvider>();

    // Inicializar con valores actuales
    if (mapaProvider.precioMinimo != null) {
      _precioMinimoController.text = mapaProvider.precioMinimo.toString();
    }
    if (mapaProvider.precioMaximo != null) {
      _precioMaximoController.text = mapaProvider.precioMaximo.toString();
    }
    _numHabitaciones = mapaProvider.numHabitaciones;
    if (mapaProvider.ciudad != null) {
      _ciudadController.text = mapaProvider.ciudad!;
    }
  }

  @override
  void dispose() {
    _precioMinimoController.dispose();
    _precioMaximoController.dispose();
    _ciudadController.dispose();
    super.dispose();
  }

  void _aplicarFiltros() {
    final mapaProvider = context.read<MapaProvider>();

    mapaProvider.aplicarFiltros(
      precioMinimo: _precioMinimoController.text.isNotEmpty
          ? double.tryParse(_precioMinimoController.text)
          : null,
      precioMaximo: _precioMaximoController.text.isNotEmpty
          ? double.tryParse(_precioMaximoController.text)
          : null,
      numHabitaciones: _numHabitaciones,
      ciudad: _ciudadController.text.isNotEmpty ? _ciudadController.text : null,
    );

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Filtros aplicados: ${mapaProvider.markers.length} inmuebles encontrados'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
    );
  }

  void _limpiarFiltros() {
    setState(() {
      _precioMinimoController.clear();
      _precioMaximoController.clear();
      _numHabitaciones = null;
      _ciudadController.clear();
    });

    context.read<MapaProvider>().limpiarFiltros();

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filtros eliminados'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2E7D32),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.filter_list, color: Colors.white),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Filtros de Búsqueda',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Contenido
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Precio
                  const Text(
                    'Rango de Precio (ETH/mes)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _precioMinimoController,
                          decoration: const InputDecoration(
                            labelText: 'Precio mínimo',
                            border: OutlineInputBorder(),
                            prefixText: 'ETH ',
                            hintText: '0.5',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Text('-'),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _precioMaximoController,
                          decoration: const InputDecoration(
                            labelText: 'Precio máximo',
                            border: OutlineInputBorder(),
                            prefixText: 'ETH ',
                            hintText: '10.0',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Número de habitaciones
                  const Text(
                    'Número mínimo de habitaciones',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [1, 2, 3, 4, 5].map((num) {
                      return ChoiceChip(
                        label: Text('$num+'),
                        selected: _numHabitaciones == num,
                        onSelected: (selected) {
                          setState(() {
                            _numHabitaciones = selected ? num : null;
                          });
                        },
                        selectedColor: const Color(0xFF2E7D32),
                        labelStyle: TextStyle(
                          color: _numHabitaciones == num
                              ? Colors.white
                              : Colors.black,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Ciudad
                  const Text(
                    'Ciudad',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ciudadController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la ciudad',
                      border: OutlineInputBorder(),
                      hintText: 'Ej: La Paz, Cochabamba, Santa Cruz',
                      prefixIcon: Icon(Icons.location_city),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Ciudades sugeridas (ciudades principales de Bolivia)
                  const Text(
                    'Ciudades sugeridas:',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Santa Cruz de la Sierra',
                      'Santa Cruz',
                      'La Paz',
                      'Cochabamba',
                      'Sucre',
                      'Oruro',
                      'Potosí',
                      'Tarija',
                      'Beni',
                      'Pando',
                    ].map((ciudad) {
                      return ActionChip(
                        label: Text(ciudad),
                        onPressed: () {
                          setState(() {
                            _ciudadController.text = ciudad;
                          });
                        },
                        backgroundColor: Colors.grey[100],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Botones de acción
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _limpiarFiltros,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.grey),
                    ),
                    child: const Text('Limpiar Filtros'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _aplicarFiltros,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Aplicar Filtros'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
