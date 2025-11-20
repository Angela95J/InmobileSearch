import 'package:flutter/material.dart';
import '../../infraestructura/datasource/dashboard_propietario_datasource.dart';
import '../../negocio/models/dashboard_propietario_model.dart';

class DashboardPropietarioProvider extends ChangeNotifier {
  final DashboardPropietarioDatasource _datasource = DashboardPropietarioDatasource();

  DashboardPropietarioModel? _estadisticas;
  bool _isLoading = false;
  String? _error;

  DashboardPropietarioModel? get estadisticas => _estadisticas;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Cargar estadísticas del dashboard
  Future<void> cargarEstadisticas(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _datasource.obtenerEstadisticas(userId);

      if (response.isSuccess && response.data != null) {
        print('📊 [DashboardProvider] Datos recibidos: ${response.data}');
        _estadisticas = DashboardPropietarioModel.fromJson(response.data);
        print('✅ [DashboardProvider] Modelo creado correctamente');
        _error = null;
      } else {
        _error = response.messageError ?? 'Error al cargar estadísticas';
        _estadisticas = null;
        print('❌ [DashboardProvider] Response no exitoso: $_error');
      }
    } catch (e, stackTrace) {
      _error = 'Error al cargar estadísticas: $e';
      _estadisticas = null;
      print('❌ [DashboardProvider] Error: $e');
      print('📍 [DashboardProvider] StackTrace: $stackTrace');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refrescar estadísticas
  Future<void> refrescar(int userId) async {
    return cargarEstadisticas(userId);
  }

  /// Limpiar datos
  void clear() {
    _estadisticas = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
