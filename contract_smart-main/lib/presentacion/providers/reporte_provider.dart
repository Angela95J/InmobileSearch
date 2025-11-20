import 'package:flutter/foundation.dart';
import '../../dominio/models/reporte_model.dart';
import '../../infraestructura/datasource/reporte_datasource.dart';

class ReporteProvider with ChangeNotifier {
  final ReporteDatasource _datasource;

  ReporteProvider(this._datasource);

  // Estado
  bool _isLoading = false;
  String? _error;
  ReporteModel? _reporteActual;
  List<ReporteModel> _reportes = [];
  Map<String, dynamic>? _dashboard;
  bool _mlDisponible = false;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  ReporteModel? get reporteActual => _reporteActual;
  List<ReporteModel> get reportes => _reportes;
  Map<String, dynamic>? get dashboard => _dashboard;
  bool get mlDisponible => _mlDisponible;

  /// Cargar dashboard de reportes
  Future<void> cargarDashboard(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _dashboard = await _datasource.getDashboard(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Generar reporte simple (sin ML)
  Future<bool> generarReporteSinML({
    required int userId,
    required String tipo,
    required String periodo,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reporteActual = await _datasource.generarReporteSinML(
        userId: userId,
        tipo: tipo,
        periodo: periodo,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al generar reporte: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Generar reporte completo (con ML e IA)
  Future<bool> generarReporteConML({
    required int userId,
    required String tipo,
    required String periodo,
    Function(String)? onProgress,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      onProgress?.call('Analizando datos...');

      _reporteActual = await _datasource.generarReporteConML(
        userId: userId,
        tipo: tipo,
        periodo: periodo,
      );

      onProgress?.call('Reporte generado exitosamente');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al generar reporte con ML: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cargar un reporte específico
  Future<void> cargarReporte(int reporteId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reporteActual = await _datasource.getReporte(reporteId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al cargar reporte: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Listar reportes del usuario
  Future<void> listarReportes({
    required int userId,
    String? tipo,
    int? limite,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reportes = await _datasource.listarReportes(
        userId: userId,
        tipo: tipo,
        limite: limite,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error al listar reportes: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Verificar disponibilidad del servicio ML
  Future<void> verificarML() async {
    try {
      final estado = await _datasource.verificarEstadoML();
      _mlDisponible = estado['disponible'] == true;
      notifyListeners();
    } catch (e) {
      _mlDisponible = false;
      notifyListeners();
    }
  }

  /// Eliminar reporte
  Future<bool> eliminarReporte(int reporteId) async {
    try {
      final success = await _datasource.eliminarReporte(reporteId);

      if (success) {
        _reportes.removeWhere((r) => r.id == reporteId);
        if (_reporteActual?.id == reporteId) {
          _reporteActual = null;
        }
        notifyListeners();
      }

      return success;
    } catch (e) {
      _error = 'Error al eliminar reporte: $e';
      notifyListeners();
      return false;
    }
  }

  /// Exportar reporte a PDF
  Future<String?> exportarPDF(int reporteId) async {
    try {
      final pdfUrl = await _datasource.exportarPDF(reporteId);
      return pdfUrl;
    } catch (e) {
      _error = 'Error al exportar PDF: $e';
      notifyListeners();
      return null;
    }
  }

  /// Limpiar reporte actual
  void limpiarReporteActual() {
    _reporteActual = null;
    notifyListeners();
  }

  /// Limpiar errores
  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  /// Obtener estadísticas rápidas del dashboard
  Map<String, dynamic>? get estadisticasRapidas {
    if (_dashboard == null) return null;

    return {
      'ingresos_mes': _dashboard!['ingresos_mes_actual'] ?? 0.0,
      'tasa_ocupacion': _dashboard!['tasa_ocupacion'] ?? 0.0,
      'utilidad_neta': _dashboard!['utilidad_neta'] ?? 0.0,
      'morosidad': _dashboard!['porcentaje_morosidad'] ?? 0.0,
    };
  }

  /// Verificar si hay insights IA disponibles
  bool get tieneInsightsIA {
    return _reporteActual?.insightsIA != null;
  }

  /// Verificar si hay predicciones ML disponibles
  bool get tienePrediccionesML {
    return _reporteActual?.prediccionesML != null;
  }
}
