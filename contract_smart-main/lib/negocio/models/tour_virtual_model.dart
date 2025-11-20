class HotspotModel {
  final String tipo; // 'info' o 'scene'
  final double pitch;
  final double yaw;
  final String? texto;
  final int? escenaDestinoId;

  HotspotModel({
    required this.tipo,
    required this.pitch,
    required this.yaw,
    this.texto,
    this.escenaDestinoId,
  });

  factory HotspotModel.fromJson(Map<String, dynamic> json) {
    return HotspotModel(
      tipo: json['tipo'] ?? 'info',
      pitch: (json['pitch'] as num).toDouble(),
      yaw: (json['yaw'] as num).toDouble(),
      texto: json['texto'],
      escenaDestinoId: json['escena_destino_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tipo': tipo,
      'pitch': pitch,
      'yaw': yaw,
      'texto': texto,
      'escena_destino_id': escenaDestinoId,
    };
  }
}

class TourVirtualModel {
  final int id;
  final int inmuebleId;
  final String escenaNombre;
  final String imagenPanoramaUrl;
  final int orden;
  final List<HotspotModel>? hotspots;
  final bool esEscenaInicial;
  final String? descripcion;
  final String? imagenPanoramaUrlCompleto;

  TourVirtualModel({
    required this.id,
    required this.inmuebleId,
    required this.escenaNombre,
    required this.imagenPanoramaUrl,
    this.orden = 0,
    this.hotspots,
    this.esEscenaInicial = false,
    this.descripcion,
    this.imagenPanoramaUrlCompleto,
  });

  factory TourVirtualModel.fromJson(Map<String, dynamic> json) {
    List<HotspotModel>? hotspotsList;
    if (json['hotspots'] != null && json['hotspots'] is List) {
      hotspotsList = (json['hotspots'] as List)
          .map((h) => HotspotModel.fromJson(h as Map<String, dynamic>))
          .toList();
    }

    return TourVirtualModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      inmuebleId: json['inmueble_id'] is int ? json['inmueble_id'] : int.tryParse(json['inmueble_id']?.toString() ?? '0') ?? 0,
      escenaNombre: json['escena_nombre'] ?? '',
      imagenPanoramaUrl: json['imagen_panorama_url'] ?? '',
      orden: json['orden'] is int ? json['orden'] : int.tryParse(json['orden']?.toString() ?? '0') ?? 0,
      hotspots: hotspotsList,
      esEscenaInicial: json['es_escena_inicial'] is bool
          ? json['es_escena_inicial']
          : (json['es_escena_inicial'] == 1 || json['es_escena_inicial'] == '1' || json['es_escena_inicial'] == true),
      descripcion: json['descripcion'],
      imagenPanoramaUrlCompleto: json['imagen_panorama_url_completo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inmueble_id': inmuebleId,
      'escena_nombre': escenaNombre,
      'imagen_panorama_url': imagenPanoramaUrl,
      'orden': orden,
      'hotspots': hotspots?.map((h) => h.toJson()).toList(),
      'es_escena_inicial': esEscenaInicial,
      'descripcion': descripcion,
    };
  }

  static List<TourVirtualModel> fromList(dynamic data) {
    if (data is List) {
      return data
          .map((item) => TourVirtualModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (data is Map<String, dynamic>) {
      return [TourVirtualModel.fromJson(data)];
    } else {
      return [];
    }
  }

  /// Obtener la URL completa de la imagen panorámica
  String get urlPanoramaCompleta {
    // Si ya tenemos la URL completa del backend, usarla
    if (imagenPanoramaUrlCompleto != null && imagenPanoramaUrlCompleto!.isNotEmpty) {
      return imagenPanoramaUrlCompleto!;
    }

    // Si la URL ya es completa (empieza con http), retornarla tal cual
    if (imagenPanoramaUrl.startsWith('http')) {
      return imagenPanoramaUrl;
    }

    // Usar storage directo (el symlink ya está configurado)
    return 'http://192.168.1.33:8000/storage/$imagenPanoramaUrl';
  }
}
