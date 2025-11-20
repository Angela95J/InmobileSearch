import 'package:flutter/material.dart';
import '../../dominio/models/chat_mensaje_model.dart';
import '../../infraestructura/datasource/chat_reportes_datasource.dart';

/// Provider para manejar el estado del chat de reportes IA
class ChatReportesProvider with ChangeNotifier {
  final ChatReportesDatasource _datasource;

  SesionChatModel? _sesionActual;
  bool _isLoading = false;
  String? _error;
  bool _esperandoRespuesta = false;

  ChatReportesProvider({
    ChatReportesDatasource? datasource,
  }) : _datasource = datasource ?? ChatReportesDatasource();

  // Getters
  SesionChatModel? get sesionActual => _sesionActual;
  List<ChatMensajeModel> get mensajes => _sesionActual?.mensajes ?? [];
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get esperandoRespuesta => _esperandoRespuesta;
  bool get tieneMensajes => mensajes.isNotEmpty;

  /// Iniciar nueva sesión de chat
  void iniciarNuevaSesion(int userId) {
    _sesionActual = SesionChatModel.nueva(userId);
    _error = null;
    notifyListeners();
  }

  /// Enviar mensaje del usuario
  Future<void> enviarMensaje(int userId, String pregunta) async {
    if (pregunta.trim().isEmpty) return;

    // Si no hay sesión, crear una nueva
    if (_sesionActual == null) {
      iniciarNuevaSesion(userId);
    }

    // Agregar mensaje del usuario
    final mensajeUsuario = ChatMensajeModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      rol: 'usuario',
      contenido: pregunta.trim(),
      timestamp: DateTime.now(),
    );

    _sesionActual = _sesionActual!.agregarMensaje(mensajeUsuario);
    _esperandoRespuesta = true;
    _error = null;
    notifyListeners();

    try {
      // Enviar a n8n y obtener respuesta
      final respuesta = await _datasource.enviarPregunta(
        userId: userId,
        pregunta: pregunta.trim(),
        sesionId: _sesionActual!.sesionId,
        historial: _obtenerHistorialPrevio(),
      );

      // Agregar respuesta del asistente
      _sesionActual = _sesionActual!.agregarMensaje(respuesta);
      _esperandoRespuesta = false;
      _error = null;
    } catch (e) {
      _error = _formatearError(e);
      _esperandoRespuesta = false;

      // Agregar mensaje de error al chat
      final mensajeError = ChatMensajeModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        rol: 'asistente',
        contenido: 'Lo siento, hubo un error al procesar tu pregunta: $_error',
        timestamp: DateTime.now(),
      );
      _sesionActual = _sesionActual!.agregarMensaje(mensajeError);
    } finally {
      notifyListeners();
    }
  }

  /// Limpiar chat actual
  void limpiarChat() {
    _sesionActual = null;
    _error = null;
    _esperandoRespuesta = false;
    notifyListeners();
  }

  /// Obtener historial previo para contexto (últimos 5 mensajes)
  List<ChatMensajeModel> _obtenerHistorialPrevio() {
    if (_sesionActual == null || _sesionActual!.mensajes.isEmpty) {
      return [];
    }

    final mensajes = _sesionActual!.mensajes;
    final inicio = mensajes.length > 5 ? mensajes.length - 5 : 0;
    return mensajes.sublist(inicio);
  }

  /// Formatear mensaje de error
  String _formatearError(dynamic error) {
    if (error.toString().contains('Timeout')) {
      return 'El servidor está tardando mucho en responder. Por favor, intenta de nuevo.';
    } else if (error.toString().contains('SocketException')) {
      return 'No se pudo conectar al servidor. Verifica tu conexión a internet.';
    } else if (error.toString().contains('404')) {
      return 'Servicio no encontrado. Asegúrate de que n8n esté corriendo.';
    } else if (error.toString().contains('500')) {
      return 'Error interno del servidor. Por favor, intenta más tarde.';
    } else {
      return error.toString();
    }
  }

  @override
  void dispose() {
    _datasource.dispose();
    super.dispose();
  }
}
