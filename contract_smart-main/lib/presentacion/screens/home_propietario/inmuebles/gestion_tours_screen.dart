import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../negocio/TourVirtualNegocio.dart';
import '../../../../negocio/models/inmueble_model.dart';
import '../../../../negocio/models/tour_virtual_model.dart';
import '../../tour_virtual/tour_virtual_screen.dart';
import '../../components/Loading.dart';
import 'hotspot_editor_screen.dart';

class GestionToursScreen extends StatefulWidget {
  final InmuebleModel inmueble;

  const GestionToursScreen({
    Key? key,
    required this.inmueble,
  }) : super(key: key);

  @override
  State<GestionToursScreen> createState() => _GestionToursScreenState();
}

class _GestionToursScreenState extends State<GestionToursScreen> {
  final TourVirtualNegocio _tourNegocio = TourVirtualNegocio();
  List<TourVirtualModel> _tours = [];
  bool _isLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _cargarTours();
  }

  Future<void> _cargarTours() async {
    setState(() {
      _isLoading = true;
    });

    final response = await _tourNegocio.getToursDeInmueble(widget.inmueble.id);

    if (response.isSuccess && mounted) {
      setState(() {
        _tours = response.data as List<TourVirtualModel>;
        _isLoading = false;
      });
    } else {
      if (mounted) {
        setState(() {
          _tours = [];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _agregarNuevaEscena() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _DialogoNuevaEscena(
        ordenSugerido: _tours.length,
        esLaPrimeraEscena: _tours.isEmpty,
      ),
    );

    if (result != null) {
      setState(() {
        _isUploading = true;
      });

      final response = await _tourNegocio.crearEscenaTour(
        inmuebleId: widget.inmueble.id,
        escenaNombre: result['nombre'],
        imagenPanorama: result['imagen'],
        orden: result['orden'],
        esEscenaInicial: result['esInicial'],
        descripcion: result['descripcion'],
      );

      setState(() {
        _isUploading = false;
      });

      if (mounted) {
        if (response.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Escena agregada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          _cargarTours();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.messageError ?? 'Error al agregar escena'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _eliminarEscena(TourVirtualModel tour) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de que deseas eliminar la escena "${tour.escenaNombre}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      setState(() {
        _isLoading = true;
      });

      final response = await _tourNegocio.eliminarEscenaTour(tour.id);

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        if (response.isSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Escena eliminada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          _cargarTours();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.messageError ?? 'Error al eliminar escena'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _previsualizarTour() {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tours Virtuales - ${widget.inmueble.nombre}'),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          if (_tours.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.visibility),
              onPressed: _previsualizarTour,
              tooltip: 'Previsualizar Tour',
            ),
        ],
      ),
      body: _isLoading
          ? Loading(title: 'Cargando tours virtuales...')
          : _isUploading
              ? Loading(title: 'Subiendo escena...')
              : _buildBody(),
      floatingActionButton: _isLoading || _isUploading
          ? null
          : FloatingActionButton.extended(
              onPressed: _agregarNuevaEscena,
              icon: const Icon(Icons.add_a_photo, color: Colors.white),
              label: const Text(
                'Agregar Escena',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: const Color(0xFF2E7D32),
            ),
    );
  }

  Widget _buildBody() {
    if (_tours.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.panorama, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 24),
              const Text(
                'No hay escenas de tour virtual',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Agrega imágenes panorámicas 360° para crear un tour virtual inmersivo de tu inmueble',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _agregarNuevaEscena,
                icon: const Icon(Icons.add_a_photo, color: Colors.white),
                label: const Text(
                  'Agregar Primera Escena',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Información
        Card(
          color: Colors.blue.shade50,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tienes ${_tours.length} escena${_tours.length != 1 ? 's' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Los clientes podrán explorar tu inmueble en 360°',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Lista de escenas
        ..._tours.asMap().entries.map((entry) {
          int index = entry.key;
          TourVirtualModel tour = entry.value;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: tour.esEscenaInicial
                    ? const Color(0xFF2E7D32)
                    : Colors.grey,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                tour.escenaNombre,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tour.descripcion != null && tour.descripcion!.isNotEmpty)
                    Text(tour.descripcion!),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (tour.esEscenaInicial)
                        const Chip(
                          label: Text(
                            'Escena Inicial',
                            style: TextStyle(fontSize: 10, color: Colors.white),
                          ),
                          backgroundColor: Color(0xFF2E7D32),
                          padding: EdgeInsets.symmetric(horizontal: 4),
                        ),
                      const SizedBox(width: 8),
                      Text(
                        'Orden: ${tour.orden}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'editar_hotspots',
                    child: Row(
                      children: [
                        Icon(Icons.add_location, color: Color(0xFF2E7D32)),
                        SizedBox(width: 8),
                        Text('Editar Hotspots'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'eliminar',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Eliminar'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 'editar_hotspots') {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HotspotEditorScreen(
                          escena: tour,
                          todasLasEscenas: _tours,
                        ),
                      ),
                    );
                    if (result == true) {
                      _cargarTours(); // Recargar tours si hubo cambios
                    }
                  } else if (value == 'eliminar') {
                    _eliminarEscena(tour);
                  }
                },
              ),
            ),
          );
        }),
      ],
    );
  }
}

// Diálogo para agregar nueva escena
class _DialogoNuevaEscena extends StatefulWidget {
  final int ordenSugerido;
  final bool esLaPrimeraEscena;

  const _DialogoNuevaEscena({
    required this.ordenSugerido,
    required this.esLaPrimeraEscena,
  });

  @override
  State<_DialogoNuevaEscena> createState() => _DialogoNuevaEscenaState();
}

class _DialogoNuevaEscenaState extends State<_DialogoNuevaEscena> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  File? _imagenSeleccionada;
  bool _esInicial = false;
  int _orden = 0;

  @override
  void initState() {
    super.initState();
    _orden = widget.ordenSugerido;
    _esInicial = widget.esLaPrimeraEscena;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarImagen() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _imagenSeleccionada = File(image.path);
      });
    }
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      if (_imagenSeleccionada == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona una imagen panorámica'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      Navigator.pop(context, {
        'nombre': _nombreController.text,
        'descripcion': _descripcionController.text,
        'imagen': _imagenSeleccionada!,
        'orden': _orden,
        'esInicial': _esInicial,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva Escena 360°'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selector de imagen
              InkWell(
                onTap: _seleccionarImagen,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[100],
                  ),
                  child: _imagenSeleccionada != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _imagenSeleccionada!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.panorama, size: 48, color: Colors.grey[400]),
                            const SizedBox(height: 8),
                            const Text('Toca para seleccionar imagen 360°'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Nombre de la escena
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la escena *',
                  hintText: 'Ej: Sala Principal, Cocina, Dormitorio',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa un nombre para la escena';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Descripción
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  hintText: 'Describe esta área del inmueble',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Escena inicial
              CheckboxListTile(
                title: const Text('Escena inicial'),
                subtitle: const Text('Esta será la primera escena al abrir el tour'),
                value: _esInicial,
                onChanged: (value) {
                  setState(() {
                    _esInicial = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _guardar,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
          ),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
