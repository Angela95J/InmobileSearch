import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationPickerWidget extends StatefulWidget {
  final LatLng? initialLocation;
  final String? initialAddress;
  final Function(LatLng location, String address, String city, String country) onLocationSelected;
  final bool isRequired;

  const LocationPickerWidget({
    Key? key,
    this.initialLocation,
    this.initialAddress,
    required this.onLocationSelected,
    this.isRequired = true,
  }) : super(key: key);

  @override
  State<LocationPickerWidget> createState() => _LocationPickerWidgetState();
}

class _LocationPickerWidgetState extends State<LocationPickerWidget> {
  late LatLng _selectedLocation;
  String _displayAddress = '';
  bool _isLoadingLocation = false;
  bool _isMapReady = false;
  bool _mapLoadError = false;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    // Default location: La Paz, Bolivia
    _selectedLocation = widget.initialLocation ?? const LatLng(-16.5000, -68.1500);
    _displayAddress = widget.initialAddress ?? '';
    debugPrint('📍 LocationPickerWidget initialized with location: ${_selectedLocation.latitude}, ${_selectedLocation.longitude}');
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      await _getCurrentLocation();
    } else if (status.isDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Se requiere permiso de ubicación para usar esta función'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } else if (status.isPermanentlyDenied) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Permiso de ubicación denegado permanentemente. Habilítalo en configuración.'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Abrir Configuración',
              onPressed: () => openAppSettings(),
            ),
          ),
        );
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      // Verificar si el servicio de ubicación está habilitado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor, habilita el servicio de ubicación en tu dispositivo'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() {
          _isLoadingLocation = false;
        });
        return;
      }

      // Obtener ubicación actual
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
      });

      // Mover la cámara del mapa
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_selectedLocation, 16),
      );

      // Obtener dirección mediante reverse geocoding
      await _getAddressFromCoordinates(_selectedLocation);
    } catch (e) {
      debugPrint('Error al obtener ubicación: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al obtener ubicación: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  Future<void> _getAddressFromCoordinates(LatLng location) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        String street = place.street ?? '';
        String locality = place.locality ?? place.subAdministrativeArea ?? '';
        String country = place.country ?? 'Bolivia';

        String fullAddress = '';
        if (street.isNotEmpty) {
          fullAddress = street;
        }
        if (locality.isNotEmpty) {
          fullAddress = fullAddress.isEmpty ? locality : '$fullAddress, $locality';
        }

        setState(() {
          _displayAddress = fullAddress.isNotEmpty ? fullAddress : 'Ubicación seleccionada';
        });

        // Notificar al widget padre
        widget.onLocationSelected(
          location,
          fullAddress.isNotEmpty ? fullAddress : 'Dirección no disponible',
          locality,
          country,
        );
      }
    } catch (e) {
      debugPrint('Error en reverse geocoding: $e');
      setState(() {
        _displayAddress = 'Lat: ${location.latitude.toStringAsFixed(6)}, Lng: ${location.longitude.toStringAsFixed(6)}';
      });

      // Notificar aunque no tengamos dirección completa
      widget.onLocationSelected(
        location,
        _displayAddress,
        '',
        'Bolivia',
      );
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
    });
    _getAddressFromCoordinates(location);
  }

  void _showMapPicker() {
    debugPrint('🗺️ Opening map picker screen...');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _MapPickerScreen(
          initialLocation: _selectedLocation,
          onLocationSelected: (location, address, city, country) {
            setState(() {
              _selectedLocation = location;
              _displayAddress = address.isNotEmpty ? address : 'Ubicación seleccionada';
            });
            widget.onLocationSelected(location, address, city, country);
          },
        ),
      ),
    );
  }

  void _showMapPickerOLD() {
    debugPrint('🗺️ Opening map picker modal...');
    // Reset map ready state
    setState(() {
      _isMapReady = false;
      _mapLoadError = false;
    });

    // Set timeout for map loading
    Future.delayed(const Duration(seconds: 10), () {
      if (!_isMapReady && mounted) {
        debugPrint('❌ Map failed to load after 10 seconds timeout');
        setState(() {
          _mapLoadError = true;
        });
      }
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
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
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Selecciona la ubicación del inmueble',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: _isLoadingLocation
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.my_location, color: Colors.white),
                    onPressed: _isLoadingLocation ? null : _requestLocationPermission,
                    tooltip: 'Mi ubicación actual',
                  ),
                ],
              ),
            ),

            // Map
            Expanded(
              child: Stack(
                children: [
                  ClipRect(
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: _selectedLocation,
                        zoom: 16,
                      ),
                      onMapCreated: (controller) {
                        debugPrint('✅ GoogleMap onMapCreated callback triggered!');
                        _mapController = controller;
                        // Marcar el mapa como listo
                        if (mounted) {
                          setState(() {
                            _isMapReady = true;
                          });
                          debugPrint('✅ Map marked as ready, _isMapReady = true');
                        }
                        // Forzar actualización del mapa después de crearlo
                        Future.delayed(const Duration(milliseconds: 300), () {
                          if (mounted) {
                            controller.animateCamera(
                              CameraUpdate.newLatLngZoom(_selectedLocation, 16),
                            );
                            debugPrint('📍 Camera moved to: ${_selectedLocation.latitude}, ${_selectedLocation.longitude}');
                          }
                        });
                      },
                      onTap: _onMapTap,
                      markers: {
                        Marker(
                          markerId: const MarkerId('selected_location'),
                          position: _selectedLocation,
                          draggable: true,
                          onDragEnd: (newPosition) {
                            setState(() {
                              _selectedLocation = newPosition;
                            });
                            _getAddressFromCoordinates(newPosition);
                          },
                          icon: BitmapDescriptor.defaultMarkerWithHue(
                            BitmapDescriptor.hueGreen,
                          ),
                        ),
                      },
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: true,
                      mapType: MapType.normal,
                      compassEnabled: true,
                      rotateGesturesEnabled: true,
                      scrollGesturesEnabled: true,
                      tiltGesturesEnabled: true,
                      zoomGesturesEnabled: true,
                      liteModeEnabled: false,
                      buildingsEnabled: true,
                      trafficEnabled: false,
                    ),
                  ),

                  // Indicador de carga mientras el mapa se inicializa
                  if (!_isMapReady)
                    Container(
                      color: Colors.white,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!_mapLoadError) ...[
                              const CircularProgressIndicator(
                                color: Color(0xFF2E7D32),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Cargando mapa...',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            ] else ...[
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Error al cargar el mapa',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 32),
                                child: Text(
                                  'Verifica tu conexión a Internet y que la API Key de Google Maps esté configurada correctamente.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                icon: const Icon(Icons.close),
                                label: const Text('Cerrar'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                  // Instrucciones
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: const [
                            Icon(Icons.info_outline, color: Color(0xFF2E7D32)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Toca en el mapa o arrastra el marcador para seleccionar la ubicación exacta',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Address display and confirm button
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_displayAddress.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFF2E7D32)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _displayAddress,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lat: ${_selectedLocation.latitude.toStringAsFixed(6)}, Lng: ${_selectedLocation.longitude.toStringAsFixed(6)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {});
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Confirmar Ubicación',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ubicación del Inmueble${widget.isRequired ? ' *' : ''}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _showMapPicker,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: widget.isRequired && _displayAddress.isEmpty
                    ? Colors.red
                    : Colors.grey,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: _displayAddress.isNotEmpty
                      ? const Color(0xFF2E7D32)
                      : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _displayAddress.isNotEmpty
                            ? _displayAddress
                            : 'Seleccionar ubicación en el mapa',
                        style: TextStyle(
                          fontSize: 14,
                          color: _displayAddress.isNotEmpty
                              ? Colors.black
                              : Colors.grey,
                        ),
                      ),
                      if (_displayAddress.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Lat: ${_selectedLocation.latitude.toStringAsFixed(6)}, Lng: ${_selectedLocation.longitude.toStringAsFixed(6)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
        if (widget.isRequired && _displayAddress.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Text(
              'La ubicación GPS es obligatoria',
              style: TextStyle(
                color: Colors.red[700],
                fontSize: 12,
              ),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isLoadingLocation ? null : _requestLocationPermission,
                icon: _isLoadingLocation
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  _isLoadingLocation
                      ? 'Obteniendo ubicación...'
                      : 'Usar mi ubicación actual',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2E7D32),
                  side: const BorderSide(color: Color(0xFF2E7D32)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Puedes tocar en el mapa para seleccionar la ubicación exacta o usar tu ubicación actual',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

// Nueva pantalla completa para seleccionar ubicación
class _MapPickerScreen extends StatefulWidget {
  final LatLng initialLocation;
  final Function(LatLng location, String address, String city, String country) onLocationSelected;

  const _MapPickerScreen({
    required this.initialLocation,
    required this.onLocationSelected,
  });

  @override
  State<_MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<_MapPickerScreen> {
  late LatLng _selectedLocation;
  String _displayAddress = '';
  bool _isLoadingAddress = false;
  bool _isLoadingLocation = false;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
    debugPrint('📍 MapPickerScreen initialized with: ${_selectedLocation.latitude}, ${_selectedLocation.longitude}');
  }

  Future<void> _getAddressFromCoordinates(LatLng location) async {
    setState(() {
      _isLoadingAddress = true;
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        String street = place.street ?? '';
        String locality = place.locality ?? place.subAdministrativeArea ?? '';
        String country = place.country ?? 'Bolivia';

        String fullAddress = '';
        if (street.isNotEmpty) {
          fullAddress = street;
        }
        if (locality.isNotEmpty) {
          fullAddress = fullAddress.isEmpty ? locality : '$fullAddress, $locality';
        }

        setState(() {
          _displayAddress = fullAddress.isNotEmpty ? fullAddress : 'Ubicación seleccionada';
          _isLoadingAddress = false;
        });
      }
    } catch (e) {
      debugPrint('Error en reverse geocoding: $e');
      setState(() {
        _displayAddress = 'Lat: ${location.latitude.toStringAsFixed(6)}, Lng: ${location.longitude.toStringAsFixed(6)}';
        _isLoadingAddress = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor, habilita el servicio de ubicación'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() {
          _isLoadingLocation = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_selectedLocation, 16),
      );

      await _getAddressFromCoordinates(_selectedLocation);
    } catch (e) {
      debugPrint('Error al obtener ubicación: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al obtener ubicación: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  void _onMapTap(LatLng location) {
    setState(() {
      _selectedLocation = location;
    });
    _getAddressFromCoordinates(location);
  }

  void _confirmLocation() {
    String street = _displayAddress;
    String city = '';
    String country = 'Bolivia';

    widget.onLocationSelected(_selectedLocation, street, city, country);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar Ubicación'),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          IconButton(
            icon: _isLoadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.my_location),
            onPressed: _isLoadingLocation ? null : _getCurrentLocation,
            tooltip: 'Mi ubicación actual',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Mapa
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedLocation,
              zoom: 16,
            ),
            onMapCreated: (controller) {
              debugPrint('✅ GoogleMap created in full screen!');
              _mapController = controller;
              _getAddressFromCoordinates(_selectedLocation);
            },
            onTap: _onMapTap,
            markers: {
              Marker(
                markerId: const MarkerId('selected_location'),
                position: _selectedLocation,
                draggable: true,
                onDragEnd: (newPosition) {
                  setState(() {
                    _selectedLocation = newPosition;
                  });
                  _getAddressFromCoordinates(newPosition);
                },
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueGreen,
                ),
              ),
            },
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: true,
            mapType: MapType.normal,
          ),

          // Instrucciones en la parte superior
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: const [
                    Icon(Icons.info_outline, color: Color(0xFF2E7D32)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Toca en el mapa o arrastra el marcador',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Información de la ubicación y botón de confirmar en la parte inferior
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isLoadingAddress)
                    const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Obteniendo dirección...'),
                      ],
                    )
                  else if (_displayAddress.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFF2E7D32)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _displayAddress,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lat: ${_selectedLocation.latitude.toStringAsFixed(6)}, Lng: ${_selectedLocation.longitude.toStringAsFixed(6)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _confirmLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Confirmar Ubicación',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
