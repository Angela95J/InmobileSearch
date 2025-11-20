/// Modelo de Reporte con ML e Insights IA
class ReporteModel {
  final int id;
  final int userId;
  final String tipo;
  final String periodo;
  final DatosReporte? datos;
  final PrediccionesML? prediccionesML;
  final InsightsIA? insightsIA;
  final String? pdfUrl;
  final String estado;
  final DateTime? generadoEn;

  ReporteModel({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.periodo,
    this.datos,
    this.prediccionesML,
    this.insightsIA,
    this.pdfUrl,
    required this.estado,
    this.generadoEn,
  });

  factory ReporteModel.fromJson(Map<String, dynamic> json) {
    return ReporteModel(
      id: json['id'],
      userId: json['user_id'],
      tipo: json['tipo'],
      periodo: json['periodo'],
      datos: json['datos'] != null ? DatosReporte.fromJson(json['datos']) : null,
      prediccionesML: json['predicciones_ml'] != null
          ? PrediccionesML.fromJson(json['predicciones_ml'])
          : null,
      insightsIA: json['insights_ia'] != null
          ? InsightsIA.fromJson(json['insights_ia'])
          : null,
      pdfUrl: json['pdf_url'],
      estado: json['estado'],
      generadoEn: json['generado_en'] != null
          ? DateTime.parse(json['generado_en'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'tipo': tipo,
      'periodo': periodo,
      'datos': datos?.toJson(),
      'predicciones_ml': prediccionesML?.toJson(),
      'insights_ia': insightsIA?.toJson(),
      'pdf_url': pdfUrl,
      'estado': estado,
      'generado_en': generadoEn?.toIso8601String(),
    };
  }
}

/// Datos del reporte financiero (estructura simplificada)
/// Los datos ahora se almacenan como Map<String, dynamic> directamente
/// Compatible con la estructura de Laravel backend
class DatosReporte {
  final Map<String, dynamic> data;

  DatosReporte({required this.data});

  factory DatosReporte.fromJson(Map<String, dynamic> json) {
    return DatosReporte(data: json);
  }

  Map<String, dynamic> toJson() {
    return data;
  }
}

/// Predicciones de Machine Learning
class PrediccionesML {
  final List<PrediccionMes> predicciones;
  final ModeloAccuracy modeloAccuracy;
  final Map<String, double>? featureImportance;

  PrediccionesML({
    required this.predicciones,
    required this.modeloAccuracy,
    this.featureImportance,
  });

  factory PrediccionesML.fromJson(Map<String, dynamic> json) {
    return PrediccionesML(
      predicciones: (json['predicciones'] as List)
          .map((p) => PrediccionMes.fromJson(p))
          .toList(),
      modeloAccuracy: ModeloAccuracy.fromJson(json['modelo_accuracy']),
      featureImportance: json['feature_importance'] != null
          ? Map<String, double>.from(
              json['feature_importance'].map(
                (k, v) => MapEntry(k, (v ?? 0).toDouble()),
              ),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'predicciones': predicciones.map((p) => p.toJson()).toList(),
      'modelo_accuracy': modeloAccuracy.toJson(),
      'feature_importance': featureImportance,
    };
  }
}

class PrediccionMes {
  final int mesNumero;
  final String mesNombre;
  final double ingresoPredicho;
  final double confianza;
  final double rangoMin;
  final double rangoMax;

  PrediccionMes({
    required this.mesNumero,
    required this.mesNombre,
    required this.ingresoPredicho,
    required this.confianza,
    required this.rangoMin,
    required this.rangoMax,
  });

  factory PrediccionMes.fromJson(Map<String, dynamic> json) {
    return PrediccionMes(
      mesNumero: json['mes_numero'],
      mesNombre: json['mes_nombre'],
      ingresoPredicho: (json['ingreso_predicho'] ?? 0).toDouble(),
      confianza: (json['confianza'] ?? 0).toDouble(),
      rangoMin: (json['rango_min'] ?? 0).toDouble(),
      rangoMax: (json['rango_max'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mes_numero': mesNumero,
      'mes_nombre': mesNombre,
      'ingreso_predicho': ingresoPredicho,
      'confianza': confianza,
      'rango_min': rangoMin,
      'rango_max': rangoMax,
    };
  }
}

class ModeloAccuracy {
  final double r2Score;

  ModeloAccuracy({required this.r2Score});

  factory ModeloAccuracy.fromJson(Map<String, dynamic> json) {
    return ModeloAccuracy(
      r2Score: (json['r2_score'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'r2_score': r2Score,
    };
  }
}

/// Insights generados por IA (n8n + OpenAI)
class InsightsIA {
  final List<String> analisisSituacion;
  final List<String> interpretacionPredicciones;
  final List<String> recomendaciones;
  final List<String> alertas;
  final String resumenEjecutivo;

  InsightsIA({
    required this.analisisSituacion,
    required this.interpretacionPredicciones,
    required this.recomendaciones,
    required this.alertas,
    required this.resumenEjecutivo,
  });

  factory InsightsIA.fromJson(Map<String, dynamic> json) {
    return InsightsIA(
      analisisSituacion: List<String>.from(json['analisis_situacion'] ?? []),
      interpretacionPredicciones:
          List<String>.from(json['interpretacion_predicciones'] ?? []),
      recomendaciones: List<String>.from(json['recomendaciones'] ?? []),
      alertas: List<String>.from(json['alertas'] ?? []),
      resumenEjecutivo: json['resumen_ejecutivo'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'analisis_situacion': analisisSituacion,
      'interpretacion_predicciones': interpretacionPredicciones,
      'recomendaciones': recomendaciones,
      'alertas': alertas,
      'resumen_ejecutivo': resumenEjecutivo,
    };
  }
}
