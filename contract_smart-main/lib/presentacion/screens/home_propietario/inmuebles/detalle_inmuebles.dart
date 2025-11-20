import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rentals/negocio/models/servicio_basico_model.dart';
import '../../../../datos/ApiService.dart';
import '../../../../negocio/models/inmueble_model.dart';
import '../../../../negocio/models/galeria_inmueble_model.dart';
import '../../../providers/inmueble_provider.dart';
import '../../../widgets/location_picker_widget.dart';
import '../../components/Loading.dart';
import '../../components/image_carousel_inmueble.dart';
import 'my_inmuebles_screen.dart';
import 'gestion_tours_screen.dart';
import '../../../../core/constants/crypto_constants.dart';

class DetalleInmueblesScreen extends StatefulWidget {
  final bool isEditing;
  final InmuebleModel? inmueble;

  const DetalleInmueblesScreen({
    Key? key,
    required this.isEditing,
    this.inmueble,
  }) : super(key: key);

  @override
  State<DetalleInmueblesScreen> createState() => _DetalleInmueblesScreenState();
}

class _DetalleInmueblesScreenState extends State<DetalleInmueblesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _detalleController = TextEditingController();
  final _numHabitacionController = TextEditingController();
  final _numPisoController = TextEditingController();
  final _precioController = TextEditingController();
  final _direccionController = TextEditingController();
  final _ciudadController = TextEditingController();
  bool _isOcupado = false;
  int _tipoInmuebleId = 1; // Default value
  List<ServicioBasicoModel> _selectedServices = [];
  List<XFile> _selectedImages = [];
  List<GaleriaInmuebleModel> _existingImages = [];
  bool _isUploading = false;
  String _usdEquivalent = ''; // Para mostrar conversión en tiempo real

  // Campos de ubicación GPS
  double? _latitude;
  double? _longitude;
  String _pais = 'Bolivia';

  @override
  void initState() {
    super.initState();
    _existingImages.clear();
    if (widget.isEditing && widget.inmueble != null) {
      _nombreController.text = widget.inmueble!.nombre;
      _detalleController.text = widget.inmueble!.detalle ?? '';
      _numHabitacionController.text = widget.inmueble!.numHabitacion;
      _numPisoController.text = widget.inmueble!.numPiso;
      _precioController.text = widget.inmueble!.precio.toString();
      _isOcupado = widget.inmueble!.isOcupado;
      _tipoInmuebleId = widget.inmueble!.tipoInmuebleId;

      // Inicializar datos de ubicación GPS
      _latitude = widget.inmueble!.latitude;
      _longitude = widget.inmueble!.longitude;
      _direccionController.text = widget.inmueble!.direccion ?? '';
      _ciudadController.text = widget.inmueble!.ciudad ?? '';
      _pais = widget.inmueble!.pais ?? 'Bolivia';

      // Inicializar conversión USD
      _usdEquivalent = CryptoConstants.formatUsdFromEth(
        widget.inmueble!.precio,
      );

      // Inicializar los servicios seleccionados si existen
      if (widget.inmueble!.servicios_basicos != null) {
        _selectedServices =
            widget.inmueble!.servicios_basicos!
                .map(
                  (servicio) => ServicioBasicoModel(
                    id: servicio.id,
                    nombre: servicio.nombre,
                    descripcion: servicio.descripcion,
                  ),
                )
                .toList();
      }

      // Cargar imágenes existentes después de construir el árbol de widgets
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadExistingImages();
        _loadGaleriaInmueble();
      });
    }
    // Initialize provider and load property types and basic services
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print('🚀 INICIANDO DetalleInmueblesScreen');
      print('   - isEditing: ${widget.isEditing}');

      final provider = context.read<InmuebleProvider>();
      print('   - Provider isInitialized: ${provider.isInitialized}');
      print(
        '   - CurrentUser antes: ${provider.currentUser != null ? "EXISTE (ID: ${provider.currentUser!.id})" : "NULL"}',
      );

      // Inicializar provider si no está inicializado (carga el usuario actual)
      if (!provider.isInitialized) {
        print('⏳ Inicializando provider...');
        await provider.initialize();
        print(
          '✅ Provider inicializado. CurrentUser: ${provider.currentUser != null ? "EXISTE (ID: ${provider.currentUser!.id})" : "NULL"}',
        );
      } else {
        print('✅ Provider ya estaba inicializado');
      }

      // Luego cargar tipos y servicios
      await _loadTipoInmuebles();
      await _loadServiciosBasicos();
    });
  }

  Future<void> _loadTipoInmuebles() async {
    await context.read<InmuebleProvider>().loadTipoInmueble();
    // Si no estamos editando y se cargaron tipos de inmueble, usar el primero
    if (!widget.isEditing && mounted) {
      final tipoInmuebles = context.read<InmuebleProvider>().tipoInmuebles;
      if (tipoInmuebles.isNotEmpty) {
        setState(() {
          _tipoInmuebleId = tipoInmuebles.first.id;
        });
      }
    }
  }

  Future<void> _loadServiciosBasicos() async {
    await context.read<InmuebleProvider>().loadServiciosBasicos();
  }

  Future<void> _loadExistingImages() async {
    if (widget.inmueble != null) {
      await context.read<InmuebleProvider>().loadInmuebleGaleria(
        widget.inmueble!.id,
      );
    }
  }

  Future<void> _loadGaleriaInmueble() async {
    if (mounted) {
      if (widget.inmueble == null) return;
      await context.read<InmuebleProvider>().loadInmuebleGaleria(
        widget.inmueble!.id,
      );
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _detalleController.dispose();
    _numHabitacionController.dispose();
    _numPisoController.dispose();
    _precioController.dispose();
    _direccionController.dispose();
    _ciudadController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();

    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  Future<void> _takePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      setState(() {
        _selectedImages.add(photo);
      });
    }
  }

  Future<File?> _compressImage(XFile image) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(
        tempDir.path,
        '${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        image.path,
        targetPath,
        quality: 70,
        minWidth: 1024,
        minHeight: 1024,
      );

      return compressedFile != null ? File(compressedFile.path) : null;
    } catch (e) {
      debugPrint('Error al comprimir la imagen: $e');
      return null;
    }
  }

  Future<void> _saveInmueble() async {
    debugPrint('🔵 BOTÓN GUARDAR PRESIONADO!');

    debugPrint('🔍 Validando formulario...');
    if (!_formKey.currentState!.validate()) {
      debugPrint('❌ VALIDACIÓN DEL FORMULARIO FALLÓ!');
      return;
    }

    debugPrint('✅ Formulario validado correctamente');

    final provider = context.read<InmuebleProvider>();

    // 🔍 DEBUG: Verificar estado del provider antes de crear inmueble
    print('═══════════════════════════════════════════════════════');
    print('🏗️ INICIANDO CREACIÓN/EDICIÓN DE INMUEBLE');
    print('📋 Provider isInitialized: ${provider.isInitialized}');
    print(
      '👤 CurrentUser: ${provider.currentUser != null ? "CARGADO (ID: ${provider.currentUser!.id})" : "❌ NULL"}',
    );
    print('✏️ Modo edición: ${widget.isEditing}');

    provider.isLoading = true;

    debugPrint('🗺️ Verificando ubicación GPS...');
    debugPrint('   Latitude: $_latitude');
    debugPrint('   Longitude: $_longitude');

    // Validar que se haya seleccionado una ubicación GPS
    if (_latitude == null || _longitude == null) {
      debugPrint('❌ ERROR: Ubicación GPS no seleccionada!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Por favor, selecciona la ubicación del inmueble en el mapa',
          ),
          backgroundColor: Colors.red,
        ),
      );
      provider.isLoading = false;
      return;
    }

    debugPrint('✅ Ubicación GPS válida: $_latitude, $_longitude');

    // Create or update the property
    InmuebleModel inmueble = InmuebleModel(
      id: widget.isEditing ? widget.inmueble!.id : 0,
      userId: provider.currentUser?.id ?? 0,
      nombre: _nombreController.text,
      detalle: _detalleController.text,
      numHabitacion: _numHabitacionController.text,
      numPiso: _numPisoController.text,
      precio: double.tryParse(_precioController.text) ?? 0.0,
      isOcupado: _isOcupado,
      servicios_basicos: _selectedServices,
      tipoInmuebleId: _tipoInmuebleId,
      latitude: _latitude,
      longitude: _longitude,
      direccion: _direccionController.text,
      ciudad: _ciudadController.text,
      pais: _pais,
    );

    print('📦 Inmueble creado:');
    print('   - ID: ${inmueble.id}');
    print(
      '   - User ID: ${inmueble.userId} ${inmueble.userId == 0 ? "⚠️ CERO!" : "✅"}',
    );
    print('   - Nombre: ${inmueble.nombre}');
    print('   - Tipo Inmueble ID: ${inmueble.tipoInmuebleId}');
    print('═══════════════════════════════════════════════════════');

    bool success;
    if (widget.isEditing) {
      success = await provider.updateInmueble(inmueble);
    } else {
      success = await provider.createInmueble(inmueble);
    }

    if (success && _selectedImages.isNotEmpty) {
      setState(() {
        _isUploading = true;
      });

      // Upload images
      final inmuebleId = provider.selectedInmueble?.id ?? 0;
      if (inmuebleId > 0) {
        for (var image in _selectedImages) {
          // Compress image before uploading
          final compressedImage = await _compressImage(image);
          if (compressedImage != null) {
            await provider.uploadInmuebleImage(
              inmuebleId,
              compressedImage.path,
            );
          }
        }
      }

      setState(() {
        _isUploading = false;
      });
    }

    provider.isLoading = false;

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing
                  ? 'Inmueble actualizado exitosamente'
                  : 'Inmueble creado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Navegar de regreso al home del propietario
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/homePropietario',
          (route) => false,
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.message ?? 'Error al guardar el inmueble'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteImage(int index) async {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _deleteExistingImage(GaleriaInmuebleModel image) async {
    if (widget.inmueble != null) {
      context.read<InmuebleProvider>().isLoading = true;
      final success = await context
          .read<InmuebleProvider>()
          .deleteInmuebleImage(image.id, widget.inmueble!.id);

      if (success) {
        setState(() {
          _existingImages.removeWhere((item) => item.id == image.id);
        });
      }
      context.read<InmuebleProvider>().isLoading = false;
    }
  }

  Widget _buildImageList(List<dynamic> images, bool isExisting) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) {
          final image = images[index];
          // String imagePath = '${ApiService.getInstance().baseUrlImage}/${image.photoPath}';
          final String imagePath =
              isExisting
                  ? '${ApiService.getInstance().baseUrlImage}/${image.photoPath}'
                  : image.path;
          print('Image path: $imagePath');
          return Stack(
            children: [
              Container(
                margin: const EdgeInsets.only(right: 8),
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      isExisting
                          ? Image.network(
                            imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(Icons.error, color: Colors.red),
                              );
                            },
                          )
                          : Image.file(File(image.path), fit: BoxFit.cover),
                ),
              ),
              Positioned(
                top: 4,
                right: 12,
                child: GestureDetector(
                  onTap:
                      () =>
                          isExisting
                              ? _deleteExistingImage(image)
                              : _deleteImage(index),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use select() to listen only to isLoading changes
    final isLoading = context.select<InmuebleProvider, bool>(
      (provider) => provider.isLoading,
    );
    final provider = context.read<InmuebleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar Inmueble' : 'Crear Inmueble'),
        actions: [
          if (!isLoading && !_isUploading)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveInmueble,
              tooltip: 'Guardar',
            ),
        ],
      ),
      body:
          isLoading
              ? Loading(title: 'Guardando inmueble...')
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Property details form
                      TextFormField(
                        controller: _nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del inmueble',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese un nombre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _detalleController,
                        decoration: const InputDecoration(
                          labelText: 'Detalles',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _numHabitacionController,
                              decoration: const InputDecoration(
                                labelText: 'Número de habitaciones',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Requerido';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Debe ser un número válido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _numPisoController,
                              decoration: const InputDecoration(
                                labelText: 'Número de piso',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Requerido';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Debe ser un número válido';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _precioController,
                        decoration: const InputDecoration(
                          labelText: 'Precio Mensual (ETH)',
                          border: OutlineInputBorder(),
                          hintText: '2.0',
                          helperText: 'Rango recomendado: 0.2 - 10 ETH',
                          suffixText: 'ETH',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (value) {
                          final eth = double.tryParse(value);
                          if (eth != null && eth > 0) {
                            setState(() {
                              _usdEquivalent = CryptoConstants.formatUsdFromEth(
                                eth,
                              );
                            });
                          } else {
                            setState(() {
                              _usdEquivalent = '';
                            });
                          }
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese un precio en ETH';
                          }
                          final eth = double.tryParse(value);
                          if (eth == null) {
                            return 'Por favor ingrese un número válido';
                          }
                          if (eth <= 0) {
                            return 'El precio debe ser mayor a 0';
                          }
                          if (eth > 100) {
                            return 'Precio muy alto. Usar rango 0.2 - 10 ETH';
                          }
                          return null;
                        },
                      ),
                      if (_usdEquivalent.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            '≈ $_usdEquivalent USD/mes',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Consumer<InmuebleProvider>(
                        builder: (context, provider, child) {
                          final tipoInmuebles = provider.tipoInmuebles;

                          // Si no hay tipos de inmueble, mostrar mensaje
                          if (tipoInmuebles.isEmpty) {
                            return TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Tipo de Inmueble',
                                border: OutlineInputBorder(),
                                helperText: 'Cargando tipos de inmueble...',
                              ),
                              enabled: false,
                            );
                          }

                          // Verificar si el valor actual existe en la lista
                          final valueExists = tipoInmuebles.any(
                            (t) => t.id == _tipoInmuebleId,
                          );

                          return DropdownButtonFormField<int>(
                            decoration: const InputDecoration(
                              labelText: 'Tipo de Inmueble',
                              border: OutlineInputBorder(),
                            ),
                            value:
                                valueExists
                                    ? _tipoInmuebleId
                                    : tipoInmuebles.first.id,
                            items:
                                tipoInmuebles.map((tipo) {
                                  return DropdownMenuItem<int>(
                                    value: tipo.id,
                                    child: Text(tipo.nombre),
                                  );
                                }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _tipoInmuebleId =
                                    value ?? tipoInmuebles.first.id;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Por favor seleccione un tipo de inmueble';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Checkbox(
                            value: _isOcupado,
                            onChanged: (value) {
                              setState(() {
                                _isOcupado = value ?? false;
                              });
                            },
                          ),
                          const Text('¿Está ocupado?'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Widget de selección de ubicación GPS
                      const Text(
                        'Ubicación del Inmueble',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Selecciona la ubicación exacta del inmueble en el mapa. Este dato es obligatorio.',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      LocationPickerWidget(
                        initialLocation:
                            _latitude != null && _longitude != null
                                ? LatLng(_latitude!, _longitude!)
                                : null,
                        initialAddress: _direccionController.text,
                        isRequired: true,
                        onLocationSelected: (location, address, city, country) {
                          setState(() {
                            _latitude = location.latitude;
                            _longitude = location.longitude;
                            _direccionController.text = address;
                            _ciudadController.text = city;
                            _pais = country;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      // Campos editables para Dirección y Ciudad
                      TextFormField(
                        controller: _direccionController,
                        decoration: const InputDecoration(
                          labelText: 'Dirección *',
                          hintText: 'Ej: Av. El Trompillo 281',
                          prefixIcon: Icon(Icons.location_on),
                          border: OutlineInputBorder(),
                          helperText: 'Puedes editar la dirección obtenida por GPS',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'La dirección es obligatoria';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _ciudadController,
                        decoration: const InputDecoration(
                          labelText: 'Ciudad *',
                          hintText: 'Ej: Santa Cruz de la Sierra',
                          prefixIcon: Icon(Icons.location_city),
                          border: OutlineInputBorder(),
                          helperText: 'Puedes editar la ciudad obtenida por GPS',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'La ciudad es obligatoria';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Servicios Básicos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Selecciona los servicios básicos que ofrece este inmueble',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children:
                            context
                                .watch<InmuebleProvider>()
                                .serviciosBasicos
                                .map((servicio) {
                                  bool isSelected = _selectedServices.any(
                                    (s) => s.id == servicio.id,
                                  );
                                  return FilterChip(
                                    label: Text(servicio.nombre),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) {
                                          ServicioBasicoModel
                                          servicioSeleccionado =
                                              ServicioBasicoModel(
                                                id: servicio.id,
                                                nombre: servicio.nombre,
                                                descripcion:
                                                    servicio.descripcion,
                                              );
                                          _selectedServices.add(
                                            servicioSeleccionado,
                                          );
                                        } else {
                                          _selectedServices.removeWhere(
                                            (s) => s.id == servicio.id,
                                          );
                                        }
                                      });
                                    },
                                    selectedColor: Colors.blue.shade100,
                                    checkmarkColor: Colors.blue,
                                  );
                                })
                                .toList(),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Imágenes del inmueble',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Puedes subir múltiples imágenes. Cada imagen será reducida a menos de 1MB.',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      // Existing images carousel
                      if (provider.galeriaInmueble.isNotEmpty) ...[
                        const Text(
                          'Imágenes existentes:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Stack(
                          children: [
                            ImageCarouselInmueble(
                              galeriaInmueble: provider.galeriaInmueble,
                              height: 200,
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${provider.galeriaInmueble.length} imagen${provider.galeriaInmueble.length > 1 ? 'es' : ''}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Desliza para ver todas las imágenes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        _buildImageList(provider.galeriaInmueble, true),
                        const SizedBox(height: 16),
                      ],
                      // Selected images
                      if (_selectedImages.isNotEmpty) ...[
                        const Text(
                          'Imágenes seleccionadas:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildImageList(_selectedImages, false),
                        const SizedBox(height: 16),
                      ],
                      // Image selection buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _isUploading ? null : _pickImages,
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Galería'),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: _isUploading ? null : _takePicture,
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Cámara'),
                          ),
                        ],
                      ),
                      if (_isUploading) ...[
                        const SizedBox(height: 16),
                        const Center(
                          child: Column(
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 8),
                              Text('Subiendo imágenes...'),
                            ],
                          ),
                        ),
                      ],

                      // Sección de Tours Virtuales (solo si está editando)
                      if (widget.isEditing && widget.inmueble != null) ...[
                        const SizedBox(height: 32),
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text(
                          'Tours Virtuales 360°',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Crea experiencias inmersivas para que los clientes exploren tu inmueble',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          color: const Color(0xFF2E7D32),
                          elevation: 2,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => GestionToursScreen(
                                        inmueble: widget.inmueble!,
                                      ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.panorama,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Gestionar Tours Virtuales',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Agrega imágenes panorámicas 360° de tu inmueble',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed:
                              isLoading || _isUploading ? null : _saveInmueble,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey,
                          ),
                          child:
                              isLoading || _isUploading
                                  ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'Guardando...',
                                        style: TextStyle(fontSize: 16),
                                      ),
                                    ],
                                  )
                                  : Text(
                                    widget.isEditing
                                        ? 'Actualizar Inmueble'
                                        : 'Crear Inmueble',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }
}
