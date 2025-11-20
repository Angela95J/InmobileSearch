import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;
import '../../../negocio/models/tour_virtual_model.dart';
import '../../../datos/ApiService.dart';

class TourVirtualScreen extends StatefulWidget {
  final int inmuebleId;
  final String? inmuebleNombre;

  const TourVirtualScreen({
    Key? key,
    required this.inmuebleId,
    this.inmuebleNombre,
  }) : super(key: key);

  @override
  State<TourVirtualScreen> createState() => _TourVirtualScreenState();
}

class _TourVirtualScreenState extends State<TourVirtualScreen> {
  InAppWebViewController? _webViewController;
  List<TourVirtualModel> _escenas = [];
  bool _isLoading = true;
  String? _errorMessage;
  Map<int, String> _imagenesBase64 = {}; // Mapa de ID de escena -> imagen base64

  @override
  void initState() {
    super.initState();
    _cargarEscenas();
  }

  Future<void> _cargarEscenas() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getInstance().get(
        'tours-virtuales/inmueble/${widget.inmuebleId}',
      );

      if (response.isSuccess) {
        final escenas = TourVirtualModel.fromList(response.data);

        // Cargar todas las imágenes como base64
        await _cargarImagenesBase64(escenas);

        setState(() {
          _escenas = escenas;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.messageError ?? 'Error al cargar tours virtuales';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar tours virtuales: $e';
        _isLoading = false;
      });
    }
  }

  /// Cargar todas las imágenes panorámicas como base64
  Future<void> _cargarImagenesBase64(List<TourVirtualModel> escenas) async {
    for (var escena in escenas) {
      try {
        final url = escena.urlPanoramaCompleta;
        print('📥 [Tour360] Descargando imagen de escena ${escena.id}');
        print('   URL: $url');

        final response = await http.get(
          Uri.parse(url),
          headers: {
            'Accept': 'image/jpeg,image/png,image/*',
          },
        ).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            print('⏱️ [Tour360] Timeout al descargar escena ${escena.id}');
            throw Exception('Timeout al descargar imagen');
          },
        );

        if (response.statusCode == 200) {
          final base64Image = base64Encode(response.bodyBytes);
          _imagenesBase64[escena.id] = 'data:image/jpeg;base64,$base64Image';
          print('✅ [Tour360] Escena ${escena.id} cargada (${response.bodyBytes.length} bytes)');
        } else {
          print('❌ [Tour360] Error HTTP ${response.statusCode} al descargar escena ${escena.id}');
          print('   Response: ${response.body}');
        }
      } catch (e) {
        print('❌ [Tour360] Error al cargar imagen de escena ${escena.id}: $e');
        print('   Tipo de error: ${e.runtimeType}');
      }
    }

    print('📊 [Tour360] Resumen: ${_imagenesBase64.length}/${escenas.length} imágenes cargadas');
  }

  String _generarHTMLPannellum() {
    if (_escenas.isEmpty) {
      return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Tour Virtual</title>
</head>
<body style="margin: 0; display: flex; justify-content: center; align-items: center; height: 100vh; font-family: Arial;">
  <p style="color: #666;">No hay escenas disponibles para este inmueble</p>
</body>
</html>
      ''';
    }

    // Encontrar escena inicial o usar la primera
    TourVirtualModel escenaInicial = _escenas.firstWhere(
      (e) => e.esEscenaInicial,
      orElse: () => _escenas.first,
    );

    // Generar configuración JSON para Pannellum
    Map<String, dynamic> config = {
      "default": {
        "firstScene": "escena_${escenaInicial.id}",
        "sceneFadeDuration": 1000,
        "autoLoad": true,
      },
      "scenes": {}
    };

    for (var escena in _escenas) {
      List<Map<String, dynamic>> hotspots = [];

      // Agregar SOLO los hotspots personalizados creados por el propietario
      if (escena.hotspots != null && escena.hotspots!.isNotEmpty) {
        for (var hotspot in escena.hotspots!) {
          Map<String, dynamic> hotspotData = {
            "pitch": hotspot.pitch,
            "yaw": hotspot.yaw,
            "type": hotspot.tipo == 'scene' ? "scene" : "info",
          };

          if (hotspot.tipo == 'scene' && hotspot.escenaDestinoId != null) {
            hotspotData["sceneId"] = "escena_${hotspot.escenaDestinoId}";
            hotspotData["text"] = hotspot.texto ?? "Ir a otra escena";
          } else if (hotspot.tipo == 'info') {
            hotspotData["text"] = hotspot.texto ?? "Información";
          }

          hotspots.add(hotspotData);
        }
      }

      // ✅ ELIMINADO: Ya no agregamos botones automáticos de navegación
      // El propietario debe crear sus propios hotspots manualmente para evitar duplicados

      config["scenes"]["escena_${escena.id}"] = {
        "type": "equirectangular",
        "panorama": _imagenesBase64[escena.id] ?? escena.urlPanoramaCompleta,
        "hotSpots": hotspots,
        "title": escena.escenaNombre,
        "text": escena.descripcion,
      };
    }

    String configJson = jsonEncode(config);

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Tour Virtual - ${widget.inmuebleNombre ?? 'Inmueble'}</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/pannellum@2.5.6/build/pannellum.css"/>
  <script src="https://cdn.jsdelivr.net/npm/pannellum@2.5.6/build/pannellum.js"></script>
  <style>
    body {
      margin: 0;
      padding: 0;
      overflow: hidden;
    }
    #panorama {
      width: 100vw;
      height: 100vh;
    }
    .pnlm-title-box {
      background-color: rgba(46, 125, 50, 0.8) !important;
    }
    .pnlm-hotspot {
      background-color: rgba(46, 125, 50, 0.8) !important;
      border: 2px solid #fff !important;
    }
    .pnlm-hotspot:hover {
      background-color: rgba(46, 125, 50, 1) !important;
    }
  </style>
</head>
<body>
  <div id="panorama"></div>
  <script>
    try {
      const config = $configJson;
      const viewer = pannellum.viewer('panorama', config);

      // Manejar errores de carga de imágenes
      viewer.on('error', function(err) {
        console.error('Error al cargar panorama:', err);
        document.getElementById('panorama').innerHTML =
          '<div style="display: flex; justify-content: center; align-items: center; height: 100vh; color: #666; font-family: Arial;">' +
          '<p>Error al cargar la imagen panorámica. Verifica la conexión.</p>' +
          '</div>';
      });

      // Log cuando se carga correctamente
      viewer.on('load', function() {
        console.log('Panorama cargado exitosamente');
      });
    } catch (e) {
      console.error('Error al inicializar Pannellum:', e);
      document.getElementById('panorama').innerHTML =
        '<div style="display: flex; justify-content: center; align-items: center; height: 100vh; color: #666; font-family: Arial;">' +
        '<p>Error al inicializar el tour virtual</p>' +
        '</div>';
    }
  </script>
</body>
</html>
    ''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.inmuebleNombre != null
            ? 'Tour Virtual - ${widget.inmuebleNombre}'
            : 'Tour Virtual'),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          if (!_isLoading && _escenas.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                _webViewController?.reload();
              },
              tooltip: 'Recargar',
            ),
          if (!_isLoading && _escenas.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () {
                _mostrarInformacionEscenas();
              },
              tooltip: 'Información',
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando tour virtual...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _cargarEscenas,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_escenas.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.panorama, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text(
                'Este inmueble no tiene tours virtuales disponibles',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver'),
              ),
            ],
          ),
        ),
      );
    }

    return InAppWebView(
      initialData: InAppWebViewInitialData(
        data: _generarHTMLPannellum(),
        baseUrl: WebUri("https://localhost"),
        encoding: 'utf-8',
      ),
      initialSettings: InAppWebViewSettings(
        useShouldOverrideUrlLoading: true,
        mediaPlaybackRequiresUserGesture: false,
        allowsInlineMediaPlayback: true,
        javaScriptEnabled: true,
        domStorageEnabled: true,
        databaseEnabled: true,
        useHybridComposition: true,
      ),
      onWebViewCreated: (controller) {
        _webViewController = controller;
      },
      onLoadStart: (controller, url) {
        debugPrint('🔄 Tour Virtual: Iniciando carga...');
      },
      onLoadStop: (controller, url) {
        debugPrint('✅ Tour Virtual: Cargado correctamente');
      },
      onConsoleMessage: (controller, consoleMessage) {
        debugPrint('🌐 Console: ${consoleMessage.message}');
      },
      onReceivedError: (controller, request, error) {
        debugPrint('❌ [Tour360] Error WebView: ${error.description}');
        debugPrint('   Request URL: ${request.url}');
        debugPrint('   Error type: ${error.type}');

        // Mostrar SnackBar al usuario
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al cargar recurso: ${error.description}'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      },
      onReceivedHttpError: (controller, request, errorResponse) {
        debugPrint('❌ [Tour360] Error HTTP en WebView');
        debugPrint('   URL: ${request.url}');
        debugPrint('   Status: ${errorResponse.statusCode}');
      },
    );
  }

  void _mostrarInformacionEscenas() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Escenas del Tour'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total de escenas: ${_escenas.length}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ..._escenas.asMap().entries.map((entry) {
                int index = entry.key;
                TourVirtualModel escena = entry.value;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: escena.esEscenaInicial
                        ? const Color(0xFF2E7D32)
                        : Colors.grey,
                    child: Text('${index + 1}'),
                  ),
                  title: Text(escena.escenaNombre),
                  subtitle: escena.descripcion != null
                      ? Text(escena.descripcion!)
                      : null,
                  trailing: escena.esEscenaInicial
                      ? const Chip(
                          label: Text('Inicial', style: TextStyle(fontSize: 10)),
                          backgroundColor: Color(0xFF2E7D32),
                          labelStyle: TextStyle(color: Colors.white),
                        )
                      : null,
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
