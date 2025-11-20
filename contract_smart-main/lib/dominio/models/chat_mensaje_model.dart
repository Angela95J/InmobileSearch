/// Modelo para mensajes del chat de reportes
class ChatMensajeModel {
  final String id;
  final String rol; // 'usuario' | 'asistente'
  final String contenido;
  final List<String>? puntosClave;
  final List<String>? insights;
  final List<String>? recomendaciones;
  final List<String>? alertas;
  final DatosGraficoModel? datosGrafico;
  final Map<String, dynamic>? datosCompletos;
  final DateTime timestamp;
  final bool esReporte; // Indica si este mensaje es un reporte descargable

  ChatMensajeModel({
    required this.id,
    required this.rol,
    required this.contenido,
    this.puntosClave,
    this.insights,
    this.recomendaciones,
    this.alertas,
    this.datosGrafico,
    this.datosCompletos,
    required this.timestamp,
    this.esReporte = false,
  });

  factory ChatMensajeModel.fromJson(Map<String, dynamic> json) {
    return ChatMensajeModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      rol: json['rol'] ?? 'usuario',
      contenido: json['contenido'] ?? '',
      puntosClave: json['puntos_clave'] != null
          ? List<String>.from(json['puntos_clave'])
          : null,
      insights: json['insights'] != null
          ? List<String>.from(json['insights'])
          : null,
      recomendaciones: json['recomendaciones'] != null
          ? List<String>.from(json['recomendaciones'])
          : null,
      alertas: json['alertas'] != null
          ? List<String>.from(json['alertas'])
          : null,
      datosGrafico: json['datos_grafico'] != null
          ? DatosGraficoModel.fromJson(json['datos_grafico'])
          : null,
      datosCompletos: json['datos_completos'],
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      esReporte: json['es_reporte'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rol': rol,
      'contenido': contenido,
      'puntos_clave': puntosClave,
      'insights': insights,
      'recomendaciones': recomendaciones,
      'alertas': alertas,
      'datos_grafico': datosGrafico?.toJson(),
      'datos_completos': datosCompletos,
      'timestamp': timestamp.toIso8601String(),
      'es_reporte': esReporte,
    };
  }

  bool get esDelUsuario => rol == 'usuario';
  bool get esDelAsistente => rol == 'asistente';
  bool get tieneGrafico => datosGrafico != null;
}

/// Modelo para datos de gráficos dinámicos
class DatosGraficoModel {
  final String tipo; // 'line' | 'bar' | 'pie' | 'bar_horizontal'
  final String? titulo;
  final List<DatoGrafico> data;

  DatosGraficoModel({
    required this.tipo,
    this.titulo,
    required this.data,
  });

  factory DatosGraficoModel.fromJson(Map<String, dynamic> json) {
    return DatosGraficoModel(
      tipo: json['tipo'] ?? 'bar',
      titulo: json['titulo'],
      data: json['data'] != null
          ? (json['data'] as List)
              .map((item) => DatoGrafico.fromJson(item))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo': tipo,
      'titulo': titulo,
      'data': data.map((d) => d.toJson()).toList(),
    };
  }
}

/// Modelo para cada punto de dato en un gráfico
class DatoGrafico {
  final String label;
  final double value;
  final String? color;
  final String? mesNombre; // Para gráficos de tiempo

  DatoGrafico({
    required this.label,
    required this.value,
    this.color,
    this.mesNombre,
  });

  factory DatoGrafico.fromJson(Map<String, dynamic> json) {
    return DatoGrafico(
      label: json['label']?.toString() ?? '',
      value: (json['value'] ?? 0).toDouble(),
      color: json['color'],
      mesNombre: json['mes_nombre'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'value': value,
      'color': color,
      'mes_nombre': mesNombre,
    };
  }
}

/// Modelo para una sesión de chat
class SesionChatModel {
  final String sesionId;
  final int userId;
  final List<ChatMensajeModel> mensajes;
  final DateTime iniciadaEn;
  final DateTime? actualizadaEn;

  SesionChatModel({
    required this.sesionId,
    required this.userId,
    required this.mensajes,
    required this.iniciadaEn,
    this.actualizadaEn,
  });

  factory SesionChatModel.nueva(int userId) {
    return SesionChatModel(
      sesionId: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      mensajes: [],
      iniciadaEn: DateTime.now(),
    );
  }

  SesionChatModel agregarMensaje(ChatMensajeModel mensaje) {
    return SesionChatModel(
      sesionId: sesionId,
      userId: userId,
      mensajes: [...mensajes, mensaje],
      iniciadaEn: iniciadaEn,
      actualizadaEn: DateTime.now(),
    );
  }

  String get tituloResumen {
    if (mensajes.isEmpty) return 'Nueva conversación';
    final primerMensaje = mensajes.first;
    return primerMensaje.contenido.length > 50
        ? '${primerMensaje.contenido.substring(0, 50)}...'
        : primerMensaje.contenido;
  }
}
