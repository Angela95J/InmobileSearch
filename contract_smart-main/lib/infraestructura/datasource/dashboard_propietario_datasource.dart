import '../../datos/ApiService.dart';
import '../../negocio/models/response_model.dart';

class DashboardPropietarioDatasource {
  final ApiService _apiService = ApiService.getInstance();

  /// Obtener estadísticas del dashboard
  Future<ResponseModel> obtenerEstadisticas(int userId) async {
    try {
      print('📊 [DashboardDatasource] Obteniendo estadísticas para user $userId');

      final response = await _apiService.get(
        'dashboard/propietario/$userId',
      );

      print('🔍 [DashboardDatasource] response.isSuccess: ${response.isSuccess}');
      print('🔍 [DashboardDatasource] response.data: ${response.data}');
      print('🔍 [DashboardDatasource] response.data type: ${response.data.runtimeType}');

      if (response.isSuccess && response.data != null) {
        print('✅ [DashboardDatasource] Estadísticas obtenidas');

        // Verificar si response.data ya es el objeto de datos o si tiene una clave 'data'
        final datos = response.data is Map && response.data.containsKey('data')
            ? response.data['data']
            : response.data;

        print('🔍 [DashboardDatasource] datos finales: $datos');

        return ResponseModel(
          statusCode: 200,
          isSuccess: true,
          isRequest: true,
          isMessageError: false,
          data: datos,
        );
      } else {
        print('❌ [DashboardDatasource] Error: ${response.messageError}');
        return ResponseModel(
          statusCode: 500,
          isSuccess: false,
          isRequest: true,
          isMessageError: true,
          messageError: response.messageError ?? 'Error al obtener estadísticas',
        );
      }
    } catch (e) {
      print('❌ [DashboardDatasource] Exception: $e');
      return ResponseModel(
        statusCode: 500,
        isSuccess: false,
        isRequest: true,
        isMessageError: true,
        messageError: 'Error al obtener estadísticas: $e',
      );
    }
  }
}
