class PagoModel{
  int id;
  int contratoId;
  String? blockChainId;
  DateTime fechaPago;
  double monto;
  String estado;
  String? descripcion;
  List<Map<String, dynamic>>? historialAcciones;

  PagoModel({
    this.id = 0,
    this.contratoId = 0,
    this.blockChainId,
    required this.fechaPago,
    this.monto = 0.0,
    this.estado = '',
    this.descripcion,
    this.historialAcciones,
  });

  factory PagoModel.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 [PagoModel] Parseando pago: ${json['id']}');

      // Parse fecha con manejo de errores
      DateTime fechaPago;
      try {
        fechaPago = DateTime.parse(json['fecha_pago']);
      } catch (e) {
        print('⚠️ [PagoModel] Error parseando fecha: ${json['fecha_pago']}, usando fecha actual');
        fechaPago = DateTime.now();
      }

      // Parse historial_acciones con manejo especial
      List<Map<String, dynamic>>? historialAcciones;
      if (json['historial_acciones'] != null) {
        try {
          if (json['historial_acciones'] is String) {
            // Si viene como string JSON, parsearlo
            print('⚠️ [PagoModel] historial_acciones es String, parseando...');
            final decodedJson = json['historial_acciones'];
            // Si ya es una lista válida, usarla directamente
            historialAcciones = null; // Por ahora ignorar si viene como string
          } else if (json['historial_acciones'] is List) {
            // Si viene como lista, usarla directamente
            historialAcciones = List<Map<String, dynamic>>.from(json['historial_acciones']);
          }
        } catch (e) {
          print('⚠️ [PagoModel] Error parseando historial_acciones: $e');
          historialAcciones = null;
        }
      }

      final pago = PagoModel(
        id: int.tryParse(json['id'].toString()) ?? 0,
        contratoId: int.tryParse(json['contrato_id'].toString()) ?? 0,
        blockChainId: json['blockchain_id']?.toString(),
        fechaPago: fechaPago,
        monto: (json['monto'] is num) ? (json['monto'] as num).toDouble() : double.tryParse(json['monto'].toString()) ?? 0.0,
        estado: json['estado']?.toString() ?? '',
        descripcion: json['descripcion']?.toString(),
        historialAcciones: historialAcciones,
      );

      print('✅ [PagoModel] Pago parseado: #${pago.id} - Estado: ${pago.estado}');
      return pago;
    } catch (e, stackTrace) {
      print('❌ [PagoModel] Error parseando pago: $e');
      print('   Stack: $stackTrace');
      print('   JSON: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contrato_id': contratoId,
      'blockchain_id': blockChainId,
      'fecha_pago': fechaPago.toIso8601String(),
      'monto': monto,
      'estado': estado,
      'descripcion': descripcion,
      'historial_acciones': historialAcciones ?? [],
    };
  }
  static List<PagoModel> fromList(dynamic list) {
    try {
      print('🔍 [PagoModel.fromList] Tipo de data: ${list.runtimeType}');
      print('🔍 [PagoModel.fromList] Data: $list');

      if (list is List) {
        print('📋 [PagoModel.fromList] Parseando lista de ${list.length} items');
        final pagos = <PagoModel>[];
        for (var i = 0; i < list.length; i++) {
          try {
            final pago = PagoModel.fromJson(list[i]);
            pagos.add(pago);
          } catch (e) {
            print('❌ [PagoModel.fromList] Error parseando item $i: $e');
          }
        }
        print('✅ [PagoModel.fromList] Parseados ${pagos.length} de ${list.length} pagos');
        return pagos;
      } else if (list is Map<String, dynamic>) {
        print('📋 [PagoModel.fromList] Parseando mapa único');
        return [PagoModel.fromJson(list)];
      } else {
        print('⚠️ [PagoModel.fromList] Tipo no soportado: ${list.runtimeType}');
        return [];
      }
    } catch (e, stackTrace) {
      print('❌ [PagoModel.fromList] Error general: $e');
      print('   Stack: $stackTrace');
      return [];
    }
  }
}
