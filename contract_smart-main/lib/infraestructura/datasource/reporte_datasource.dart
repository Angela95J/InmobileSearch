import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../dominio/models/reporte_model.dart';

class ReporteDatasource {
  final String baseUrl;
  final String? token;

  ReporteDatasource({
    required this.baseUrl,
    this.token,
  });

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  /// Obtener dashboard de reportes del usuario
  Future<Map<String, dynamic>> getDashboard(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/reportes/dashboard/$userId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error al obtener dashboard: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Generar reporte SIN ML (solo datos Laravel)
  Future<ReporteModel> generarReporteSinML({
    required int userId,
    required String tipo,
    required String periodo,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reportes/generar'),
        headers: _headers,
        body: json.encode({
          'user_id': userId,
          'tipo': tipo,
          'periodo': periodo,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return ReporteModel.fromJson(data['data']);
      } else {
        throw Exception('Error al generar reporte: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Generar reporte CON ML e IA (integración completa)
  Future<ReporteModel> generarReporteConML({
    required int userId,
    required String tipo,
    required String periodo,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reportes/generar-ml'),
        headers: _headers,
        body: json.encode({
          'user_id': userId,
          'tipo': tipo,
          'periodo': periodo,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          return ReporteModel.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Error desconocido');
        }
      } else {
        throw Exception('Error al generar reporte con ML: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Obtener un reporte específico por ID
  Future<ReporteModel> getReporte(int reporteId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/reportes/$reporteId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ReporteModel.fromJson(data['data']);
      } else {
        throw Exception('Error al obtener reporte: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Listar reportes del usuario
  Future<List<ReporteModel>> listarReportes({
    required int userId,
    String? tipo,
    int? limite,
  }) async {
    try {
      final queryParams = {
        if (tipo != null) 'tipo': tipo,
        if (limite != null) 'limite': limite.toString(),
      };

      final uri = Uri.parse('$baseUrl/api/reportes/usuario/$userId')
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final reportes = (data['data'] as List)
            .map((r) => ReporteModel.fromJson(r))
            .toList();
        return reportes;
      } else {
        throw Exception('Error al listar reportes: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Eliminar un reporte
  Future<bool> eliminarReporte(int reporteId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/reportes/$reporteId'),
        headers: _headers,
      );

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw Exception('Error al eliminar reporte: $e');
    }
  }

  /// Verificar estado del servicio ML
  Future<Map<String, dynamic>> verificarEstadoML() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/reportes/ml-status'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'disponible': false,
          'mensaje': 'Servicio ML no disponible',
        };
      }
    } catch (e) {
      return {
        'disponible': false,
        'mensaje': 'Error de conexión: $e',
      };
    }
  }

  /// Entrenar modelo ML con datos del usuario
  /// (Solo para propietarios con suficientes datos históricos)
  Future<Map<String, dynamic>> entrenarModeloML(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reportes/entrenar-modelo'),
        headers: _headers,
        body: json.encode({
          'user_id': userId,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error al entrenar modelo: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  /// Exportar reporte a PDF
  Future<String?> exportarPDF(int reporteId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/reportes/$reporteId/exportar-pdf'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['pdf_url'];
      } else {
        throw Exception('Error al exportar PDF: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}
