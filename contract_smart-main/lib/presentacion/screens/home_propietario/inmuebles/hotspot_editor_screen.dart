import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;
import '../../../../negocio/TourVirtualNegocio.dart';
import '../../../../negocio/models/tour_virtual_model.dart';

/// Pantalla para agregar/editar hotspots en una escena 360°
/// Permite al propietario hacer clic en la imagen panorámica para agregar puntos de navegación
class HotspotEditorScreen extends StatefulWidget {
  final TourVirtualModel escena;
  final List<TourVirtualModel> todasLasEscenas;

  const HotspotEditorScreen({
    Key? key,
    required this.escena,
    required this.todasLasEscenas,
  }) : super(key: key);

  @override
  State<HotspotEditorScreen> createState() => _HotspotEditorScreenState();
}

class _HotspotEditorScreenState extends State<HotspotEditorScreen> {
  InAppWebViewController? _webViewController;
  final TourVirtualNegocio _tourNegocio = TourVirtualNegocio();
  bool _isLoading = false;
  List<HotspotModel> _hotspotsTemporales = [];
  String? _imagenBase64;

  @override
  void initState() {
    super.initState();
    // Copiar hotspots existentes
    _hotspotsTemporales = widget.escena.hotspots != null
        ? List<HotspotModel>.from(widget.escena.hotspots!)
        : [];
    _cargarImagenBase64();
  }

  /// Cargar imagen panorámica como base64 para evitar problemas CORS
  Future<void> _cargarImagenBase64() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final url = widget.escena.urlPanoramaCompleta;
      print('📥 Descargando imagen desde: $url');

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final base64Image = base64Encode(response.bodyBytes);
        setState(() {
          _imagenBase64 = 'data:image/jpeg;base64,$base64Image';
          _isLoading = false;
        });
        print('✅ Imagen cargada como base64');
      } else {
        print('❌ Error al descargar imagen: ${response.statusCode}');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error al cargar imagen: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Genera HTML con Pannellum en modo edición
  String _generarHTMLEditor() {
    // Usar imagen base64 si está disponible, sino usar URL
    final panoramaUrl = _imagenBase64 ?? widget.escena.urlPanoramaCompleta;
    print('🖼️ Panorama: ${_imagenBase64 != null ? 'Base64 cargado' : panoramaUrl}');

    // Generar hotspots en formato JavaScript
    String hotspotsJs = _hotspotsTemporales.map((h) {
      return '''{
        pitch: ${h.pitch},
        yaw: ${h.yaw},
        type: "${h.tipo == 'scene' ? 'scene' : 'info'}",
        text: "${h.texto ?? ''}",
        cssClass: "custom-hotspot"
      }''';
    }).join(',');

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Editor de Hotspots</title>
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
    .custom-hotspot {
      background-color: rgba(46, 125, 50, 0.8);
      border: 3px solid #fff;
      border-radius: 50%;
      width: 30px;
      height: 30px;
    }
    .pnlm-hotspot-base {
      cursor: pointer;
    }
    #click-info {
      position: fixed;
      top: 10px;
      left: 10px;
      background: rgba(0,0,0,0.7);
      color: white;
      padding: 10px;
      border-radius: 5px;
      font-family: Arial;
      font-size: 14px;
      z-index: 1000;
    }
  </style>
</head>
<body>
  <div id="click-info">
    Haz clic en la imagen para agregar un hotspot
  </div>
  <div id="panorama"></div>
  <script>
    console.log('🔍 Cargando panorama...');

    // Configuración de Pannellum con imagen base64
    var viewer = pannellum.viewer('panorama', {
      type: 'equirectangular',
      panorama: '$panoramaUrl',
      autoLoad: true,
      showControls: true,
      hotSpots: [$hotspotsJs]
    });

    // Detectar clics en el panorama para agregar hotspots
    viewer.on('mouseup', function(event) {
      var coords = viewer.mouseEventToCoords(event);
      if (coords && coords.length === 2) {
        var pitch = coords[0];
        var yaw = coords[1];

        // Enviar coordenadas a Flutter
        window.flutter_inappwebview.callHandler('onPanoramaClick', {
          pitch: pitch,
          yaw: yaw
        });
      }
    });

    // Log de carga
    viewer.on('load', function() {
      console.log('✅ Panorama cargado correctamente');
    });

    viewer.on('error', function(err) {
      console.error('❌ Error al cargar panorama:', err);
    });
  </script>
</body>
</html>
    ''';
  }

  /// Muestra diálogo para configurar el nuevo hotspot
  Future<void> _mostrarDialogoNuevoHotspot(double pitch, double yaw) async {
    String? tipoSeleccionado = 'scene';
    int? escenaDestinoId;
    String texto = '';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Nuevo Hotspot',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF2E7D32),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Posición:\nPitch: ${pitch.toStringAsFixed(2)}°\nYaw: ${yaw.toStringAsFixed(2)}°',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tipo de Hotspot:',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: tipoSeleccionado,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: 'scene',
                      child: Text('🚪 Navegar a otra escena'),
                    ),
                    DropdownMenuItem(
                      value: 'info',
                      child: Text('ℹ️ Mostrar información'),
                    ),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      tipoSeleccionado = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                if (tipoSeleccionado == 'scene') ...[
                  const Text(
                    'Ir a escena:',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<int>(
                    value: escenaDestinoId,
                    isExpanded: true,
                    hint: const Text('Seleccionar habitación destino'),
                    items: widget.todasLasEscenas
                        .where((e) => e.id != widget.escena.id)
                        .map((escena) => DropdownMenuItem<int>(
                              value: escena.id,
                              child: Text(escena.escenaNombre),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        escenaDestinoId = value;
                      });
                    },
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: tipoSeleccionado == 'scene'
                        ? 'Texto del botón (ej: "Ir a Cocina")'
                        : 'Texto informativo',
                    labelStyle: const TextStyle(color: Colors.white70),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white70),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                    counterStyle: const TextStyle(color: Colors.white70),
                  ),
                  maxLength: 50,
                  onChanged: (value) {
                    texto = value;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (tipoSeleccionado == 'scene' && escenaDestinoId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Debes seleccionar una escena destino'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2E7D32),
              ),
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );

    if (result == true) {
      // Agregar hotspot temporal
      setState(() {
        _hotspotsTemporales.add(HotspotModel(
          tipo: tipoSeleccionado!,
          pitch: pitch,
          yaw: yaw,
          texto: texto.isNotEmpty ? texto : null,
          escenaDestinoId: escenaDestinoId,
        ));
      });

      // Recargar el visor con el nuevo hotspot
      _webViewController?.loadData(data: _generarHTMLEditor());
    }
  }

  /// Guarda todos los hotspots en el backend
  Future<void> _guardarHotspots() async {
    setState(() {
      _isLoading = true;
    });

    // Actualizar la escena con los nuevos hotspots
    final response = await _tourNegocio.actualizarEscenaTour(
      tourId: widget.escena.id,
      hotspots: _hotspotsTemporales
          .map((h) => {
                'tipo': h.tipo,
                'pitch': h.pitch,
                'yaw': h.yaw,
                'texto': h.texto,
                if (h.escenaDestinoId != null)
                  'escena_destino_id': h.escenaDestinoId,
              })
          .toList(),
    );

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      if (response.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hotspots guardados exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Volver con éxito
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.messageError ?? 'Error al guardar hotspots'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Editar: ${widget.escena.escenaNombre}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _hotspotsTemporales.isEmpty
                ? null
                : () {
                    setState(() {
                      _hotspotsTemporales.clear();
                    });
                    _webViewController?.loadData(data: _generarHTMLEditor());
                  },
            tooltip: 'Eliminar todos los hotspots',
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF2E7D32),
                  title: const Text(
                    'Ayuda',
                    style: TextStyle(color: Colors.white),
                  ),
                  content: const SingleChildScrollView(
                    child: Text(
                      '📍 Cómo agregar hotspots:\n\n'
                      '1. Haz clic en cualquier parte de la imagen 360° donde quieras colocar un punto de navegación\n\n'
                      '2. Selecciona el tipo:\n'
                      '   • Navegar a otra escena: Crea un botón para ir a otra habitación\n'
                      '   • Mostrar información: Agrega un punto informativo\n\n'
                      '3. Configura el destino y texto\n\n'
                      '4. Repite para agregar más hotspots\n\n'
                      '5. Guarda todos los cambios al finalizar\n\n'
                      '💡 Tip: Coloca hotspots en puertas, pasillos o zonas de transición entre habitaciones',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Entendido',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
            tooltip: 'Ayuda',
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_imagenBase64 != null)
            InAppWebView(
              key: ValueKey(_imagenBase64), // Forzar recreación cuando cambia la imagen
              initialData: InAppWebViewInitialData(
                data: _generarHTMLEditor(),
                baseUrl: WebUri("http://localhost"),
                encoding: 'utf-8',
              ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              domStorageEnabled: true,
              allowsInlineMediaPlayback: true,
              mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
              allowFileAccessFromFileURLs: true,
              allowUniversalAccessFromFileURLs: true,
              disableContextMenu: false,
              supportZoom: true,
              javaScriptCanOpenWindowsAutomatically: true,
              mediaPlaybackRequiresUserGesture: false,
              // Deshabilitar seguridad web para permitir cargas cross-origin
              disableDefaultErrorPage: true,
            ),
            onWebViewCreated: (controller) {
              _webViewController = controller;

              // Registrar handler para recibir clics del panorama
              controller.addJavaScriptHandler(
                handlerName: 'onPanoramaClick',
                callback: (args) {
                  if (args.isNotEmpty && args[0] is Map) {
                    final data = args[0] as Map;
                    final pitch = (data['pitch'] as num).toDouble();
                    final yaw = (data['yaw'] as num).toDouble();
                    _mostrarDialogoNuevoHotspot(pitch, yaw);
                  }
                },
              );
            },
            onLoadStop: (controller, url) {
              debugPrint('✅ Editor de hotspots cargado');
            },
            onConsoleMessage: (controller, consoleMessage) {
              debugPrint('🌐 Console: ${consoleMessage.message}');
            },
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 16),
                    Text(
                      _imagenBase64 == null ? 'Cargando imagen panorámica...' : 'Guardando hotspots...',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Hotspots: ${_hotspotsTemporales.length}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancelar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _hotspotsTemporales.isEmpty ? null : _guardarHotspots,
                    icon: const Icon(Icons.save, color: Colors.white),
                    label: const Text(
                      'Guardar Hotspots',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
