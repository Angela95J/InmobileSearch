import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:open_filex/open_filex.dart';
import '../../../dominio/models/chat_mensaje_model.dart';
import '../../../infraestructura/datasource/chat_reportes_datasource.dart';
import '../../providers/user_global_provider.dart';
import 'grafico_dinamico_widget.dart';

/// Widget para mostrar un mensaje del chat
class MensajeChatWidget extends StatelessWidget {
  final ChatMensajeModel mensaje;

  const MensajeChatWidget({
    Key? key,
    required this.mensaje,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: mensaje.esDelUsuario
          ? _buildMensajeUsuario(context)
          : _buildMensajeAsistente(context),
    );
  }

  Widget _buildMensajeUsuario(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              mensaje.contenido,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const CircleAvatar(
          backgroundColor: Colors.blue,
          child: Icon(Icons.person, color: Colors.white, size: 20),
        ),
      ],
    );
  }

  Widget _buildMensajeAsistente(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.smart_toy, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mensaje principal
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  mensaje.contenido,
                  style: const TextStyle(color: Colors.black87),
                ),
              ),

              // Puntos clave
              if (mensaje.puntosClave != null && mensaje.puntosClave!.isNotEmpty)
                _buildSeccion(
                  'Puntos Clave',
                  Icons.check_circle_outline,
                  Colors.blue,
                  mensaje.puntosClave!,
                ),

              // Insights
              if (mensaje.insights != null && mensaje.insights!.isNotEmpty)
                _buildSeccion(
                  'Insights',
                  Icons.lightbulb_outline,
                  Colors.orange,
                  mensaje.insights!,
                ),

              // Recomendaciones
              if (mensaje.recomendaciones != null &&
                  mensaje.recomendaciones!.isNotEmpty)
                _buildSeccion(
                  'Recomendaciones',
                  Icons.recommend,
                  Colors.green,
                  mensaje.recomendaciones!,
                ),

              // Alertas
              if (mensaje.alertas != null && mensaje.alertas!.isNotEmpty)
                _buildSeccion(
                  'Alertas',
                  Icons.warning_amber_rounded,
                  Colors.red,
                  mensaje.alertas!,
                ),

              // Gráfico
              if (mensaje.tieneGrafico)
                Card(
                  margin: const EdgeInsets.only(top: 8),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: GraficoDinamicoWidget(
                      datosGrafico: mensaje.datosGrafico!,
                    ),
                  ),
                ),

              // Botón de descarga PDF (solo si es un reporte)
              if (mensaje.esReporte)
                Card(
                  margin: const EdgeInsets.only(top: 12),
                  elevation: 2,
                  color: Colors.green[50],
                  child: InkWell(
                    onTap: () => _descargarPdf(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.picture_as_pdf, color: Colors.green[700]),
                          const SizedBox(width: 8),
                          Text(
                            'Descargar PDF',
                            style: TextStyle(
                              color: Colors.green[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.download, color: Colors.green[700], size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Instancia de notificaciones (inicializada una sola vez)
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static bool _notificationsInitialized = false;

  /// Inicializar sistema de notificaciones
  static Future<void> _initNotifications() async {
    if (_notificationsInitialized) return;

    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Abrir el archivo cuando se toca la notificación
        if (response.payload != null && response.payload!.isNotEmpty) {
          await OpenFilex.open(response.payload!);
        }
      },
    );

    _notificationsInitialized = true;
  }

  /// Mostrar notificación de descarga completada
  Future<void> _mostrarNotificacionDescarga(String fileName, String filePath) async {
    await _initNotifications();

    const androidDetails = AndroidNotificationDetails(
      'downloads_channel',
      'Descargas',
      channelDescription: 'Notificaciones de descargas de PDF',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'open_file',
          'Abrir PDF',
          showsUserInterface: true,
        ),
      ],
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // ID único
      'Descarga completada',
      fileName,
      notificationDetails,
      payload: filePath, // Pasar la ruta del archivo
    );
  }

  /// Descargar el reporte como PDF
  Future<void> _descargarPdf(BuildContext context) async {
    try {
      // Solicitar permisos de almacenamiento en Android
      if (Platform.isAndroid) {
        // Verificar si ya tiene permiso
        bool hasPermission = await Permission.storage.isGranted;

        if (!hasPermission) {
          // Solicitar permiso
          final status = await Permission.storage.request();

          if (status.isDenied) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Se requiere permiso de almacenamiento para guardar el PDF',
                  ),
                  backgroundColor: Colors.orange,
                  duration: const Duration(seconds: 4),
                ),
              );
            }
            return;
          }

          if (status.isPermanentlyDenied) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Permiso denegado permanentemente. Por favor habilítalo en Configuración.',
                  ),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'ABRIR CONFIG',
                    textColor: Colors.white,
                    onPressed: () => openAppSettings(),
                  ),
                  duration: const Duration(seconds: 6),
                ),
              );
            }
            return;
          }
        }

        // Solicitar permiso de notificaciones
        await Permission.notification.request();
      }

      // Mostrar indicador de carga
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Generando PDF...'),
                ],
              ),
            ),
          ),
        ),
      );

      // Obtener userId
      final userId = context.read<UserGlobalProvider>().currentUser?.id;
      if (userId == null) {
        throw Exception('Usuario no autenticado');
      }

      // Generar PDF
      final datasource = ChatReportesDatasource();
      final pdfBytes = await datasource.descargarReportePdf(
        userId: userId,
        mensaje: mensaje,
        titulo: 'Reporte - ${DateTime.now().toString().substring(0, 16)}',
      );

      // Guardar PDF en carpeta accesible
      final fileName = 'Reporte_${DateTime.now().millisecondsSinceEpoch}.pdf';
      String filePath;

      if (Platform.isAndroid) {
        // Usar almacenamiento externo de la app (no requiere permisos especiales)
        // El archivo estará en: Android/data/[package]/files/Download
        final directory = await getExternalStorageDirectory();
        if (directory != null) {
          // Crear carpeta Download dentro del almacenamiento de la app
          final downloadDir = Directory('${directory.path}/Download');
          if (!await downloadDir.exists()) {
            await downloadDir.create(recursive: true);
          }
          filePath = '${downloadDir.path}/$fileName';
        } else {
          // Fallback: directorio interno
          final docDir = await getApplicationDocumentsDirectory();
          filePath = '${docDir.path}/$fileName';
        }
      } else {
        // En iOS, usar directorio de documentos
        final directory = await getApplicationDocumentsDirectory();
        filePath = '${directory.path}/$fileName';
      }

      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      print('✅ PDF guardado en: $filePath');

      // Cerrar indicador de carga
      if (context.mounted) Navigator.pop(context);

      // Mostrar notificación del sistema
      await _mostrarNotificacionDescarga(fileName, filePath);

      // Mostrar mensaje de éxito con botón para abrir
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.download_done, color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    const Text(
                      'PDF descargado',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  fileName,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'ABRIR',
              textColor: Colors.white,
              onPressed: () async {
                await OpenFilex.open(filePath);
              },
            ),
          ),
        );
      }
    } catch (e) {
      // Cerrar indicador de carga si está abierto
      if (context.mounted) Navigator.pop(context);

      // Mostrar error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al generar PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildSeccion(
    String titulo,
    IconData icono,
    Color color,
    List<String> items,
  ) {
    return Card(
      margin: const EdgeInsets.only(top: 8),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• ',
                        style: TextStyle(color: color),
                      ),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
