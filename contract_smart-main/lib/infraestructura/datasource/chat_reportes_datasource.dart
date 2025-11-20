import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../dominio/models/chat_mensaje_model.dart';
import '../../datos/ApiService.dart';

/// Datasource para comunicación con n8n (agente IA conversacional)
class ChatReportesDatasource {
  final String baseUrlN8n;
  final http.Client client;
  final ApiService _apiService = ApiService.getInstance();

  ChatReportesDatasource({
    this.baseUrlN8n = 'http://192.168.1.33:5678',
    http.Client? client,
  }) : client = client ?? http.Client();

  /// Enviar pregunta al agente IA
  ///
  /// Envía la pregunta del usuario a n8n, que procesará con Groq
  /// y retornará una respuesta conversacional con datos y gráficos
  /// Soporta predicciones ML para consultas futuras
  Future<ChatMensajeModel> enviarPregunta({
    required int userId,
    required String pregunta,
    String? sesionId,
    List<ChatMensajeModel>? historial,
  }) async {
    try {
      final url = Uri.parse('$baseUrlN8n/webhook/chat-reportes-ml');

      final body = {
        'user_id': userId,
        'pregunta': pregunta,
        'sesion_id': sesionId,
        'historial': historial
            ?.map((m) => {
                  'rol': m.rol,
                  'contenido': m.contenido,
                })
            .toList(),
      };

      print('Enviando pregunta a n8n: $pregunta');

      final response = await client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      ).timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw Exception('Timeout esperando respuesta del servidor'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true && data['mensaje'] != null) {
          var mensaje = ChatMensajeModel.fromJson(data['mensaje']);

          // Detectar si es un reporte (tiene puntos clave, insights, o recomendaciones)
          final esReporte = (mensaje.puntosClave != null && mensaje.puntosClave!.isNotEmpty) ||
              (mensaje.insights != null && mensaje.insights!.isNotEmpty) ||
              (mensaje.recomendaciones != null && mensaje.recomendaciones!.isNotEmpty) ||
              (mensaje.datosGrafico != null);

          // Si es un reporte, reconstruir con la bandera activada
          if (esReporte && !mensaje.esReporte) {
            mensaje = ChatMensajeModel(
              id: mensaje.id,
              rol: mensaje.rol,
              contenido: mensaje.contenido,
              puntosClave: mensaje.puntosClave,
              insights: mensaje.insights,
              recomendaciones: mensaje.recomendaciones,
              alertas: mensaje.alertas,
              datosGrafico: mensaje.datosGrafico,
              datosCompletos: mensaje.datosCompletos,
              timestamp: mensaje.timestamp,
              esReporte: true,
            );
          }

          return mensaje;
        } else {
          throw Exception('Respuesta inválida del servidor');
        }
      } else {
        throw Exception(
          'Error del servidor: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Error en enviarPregunta: $e');
      rethrow;
    }
  }

  /// Descargar PDF de un reporte
  ///
  /// Envía los datos del mensaje al backend Laravel para generar PDF
  Future<List<int>> descargarReportePdf({
    required int userId,
    required ChatMensajeModel mensaje,
    String? titulo,
  }) async {
    try {
      print('📄 Generando PDF para reporte...');

      // Construir URL correcta (la ruta está en /api/chat-reportes, no /api/app)
      final baseUrl = _apiService.baseUrl;
      // baseUrl es http://IP:8000/api/app/, necesitamos http://IP:8000/api/
      final apiBase = baseUrl.replaceAll('/api/app/', '/api/');
      final url = Uri.parse('${apiBase}chat-reportes/generar-pdf');

      print('🔗 URL del PDF: $url');

      // Preparar datos para enviar al backend
      final body = {
        'user_id': userId,
        'titulo': titulo ?? 'Reporte de Gestión',
        'contenido': mensaje.contenido,
        'puntos_clave': mensaje.puntosClave,
        'insights': mensaje.insights,
        'recomendaciones': mensaje.recomendaciones,
        'alertas': mensaje.alertas,
        'datos_completos': mensaje.datosCompletos,
        'datos_grafico': mensaje.datosGrafico?.toJson(),
      };

      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/pdf',
        },
        body: json.encode(body),
      ).timeout(
        const Duration(seconds: 30),
      );

      if (response.statusCode == 200) {
        print('✅ PDF generado exitosamente (${response.bodyBytes.length} bytes)');
        return response.bodyBytes;
      } else {
        throw Exception('Error al generar PDF: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error al descargar PDF: $e');
      rethrow;
    }
  }

  /// Obtener historial de sesiones de un usuario (futuro)
  Future<List<String>> obtenerSesiones(int userId) async {
    // TODO: Implementar cuando Laravel tenga endpoint de historial
    return [];
  }

  /// Obtener mensajes de una sesión específica (futuro)
  Future<List<ChatMensajeModel>> obtenerMensajesDeSesion(String sesionId) async {
    // TODO: Implementar cuando Laravel tenga endpoint de historial
    return [];
  }

  /// Limpiar recursos
  void dispose() {
    client.close();
  }
}
