import 'dart:convert';
import 'dart:io';
import '../datos/ApiService.dart';
import 'models/response_model.dart';
import 'models/tour_virtual_model.dart';

class TourVirtualNegocio {
  final ApiService _apiService = ApiService.getInstance();

  /// Obtener todos los tours virtuales de un inmueble
  Future<ResponseModel> getToursDeInmueble(int inmuebleId) async {
    try {
      ResponseModel response = await _apiService.get(
        'tours-virtuales/inmueble/$inmuebleId',
      );

      if (response.isSuccess) {
        List<TourVirtualModel> tours = TourVirtualModel.fromList(response.data);
        return ResponseModel(
          statusCode: 200,
          isSuccess: true,
          isRequest: true,
          isMessageError: false,
          data: tours,
          message: 'Tours virtuales obtenidos correctamente',
        );
      }

      return response;
    } catch (e) {
      return ResponseModel(
        statusCode: 500,
        isSuccess: false,
        isRequest: false,
        isMessageError: true,
        messageError: 'Error al obtener tours virtuales: $e',
      );
    }
  }

  /// Verificar si un inmueble tiene tour virtual
  Future<ResponseModel> tieneTourVirtual(int inmuebleId) async {
    try {
      ResponseModel response = await _apiService.get(
        'tours-virtuales/inmueble/$inmuebleId/tiene-tour',
      );

      return response;
    } catch (e) {
      return ResponseModel(
        statusCode: 500,
        isSuccess: false,
        isRequest: false,
        isMessageError: true,
        messageError: 'Error al verificar tour virtual: $e',
      );
    }
  }

  /// Crear una nueva escena de tour virtual
  Future<ResponseModel> crearEscenaTour({
    required int inmuebleId,
    required String escenaNombre,
    required File imagenPanorama,
    int orden = 0,
    bool esEscenaInicial = false,
    String? descripcion,
  }) async {
    try {
      Map<String, String> data = {
        'inmueble_id': inmuebleId.toString(),
        'escena_nombre': escenaNombre,
        'orden': orden.toString(),
        'es_escena_inicial': esEscenaInicial ? '1' : '0',
      };

      if (descripcion != null && descripcion.isNotEmpty) {
        data['descripcion'] = descripcion;
      }

      ResponseModel response = await _apiService.uploadFileWithFields(
        'tours-virtuales/store',
        imagenPanorama.path,
        data,
        fileFieldName: 'imagen_panorama',
      );

      if (response.isSuccess) {
        TourVirtualModel tour = TourVirtualModel.fromJson(response.data);
        return ResponseModel(
          statusCode: 200,
          isSuccess: true,
          isRequest: true,
          isMessageError: false,
          data: tour,
          message: 'Escena de tour virtual creada exitosamente',
        );
      }

      return response;
    } catch (e) {
      return ResponseModel(
        statusCode: 500,
        isSuccess: false,
        isRequest: false,
        isMessageError: true,
        messageError: 'Error al crear escena de tour: $e',
      );
    }
  }

  /// Actualizar una escena de tour virtual
  Future<ResponseModel> actualizarEscenaTour({
    required int tourId,
    String? escenaNombre,
    File? imagenPanorama,
    int? orden,
    bool? esEscenaInicial,
    String? descripcion,
    List<Map<String, dynamic>>? hotspots,
  }) async {
    try {
      Map<String, dynamic> data = {};

      if (escenaNombre != null) data['escena_nombre'] = escenaNombre;
      if (orden != null) data['orden'] = orden.toString();
      if (esEscenaInicial != null) {
        data['es_escena_inicial'] = esEscenaInicial ? '1' : '0';
      }
      if (descripcion != null) data['descripcion'] = descripcion;
      if (hotspots != null) data['hotspots'] = hotspots;

      ResponseModel response;

      if (imagenPanorama != null) {
        // Si hay nueva imagen, usar uploadFileWithFields
        // Convertir hotspots a String JSON para multipart
        Map<String, String> stringData = {};
        data.forEach((key, value) {
          if (key == 'hotspots') {
            stringData[key] = jsonEncode(value);
          } else {
            stringData[key] = value.toString();
          }
        });

        response = await _apiService.uploadFileWithFields(
          'tours-virtuales/$tourId/update',
          imagenPanorama.path,
          stringData,
          fileFieldName: 'imagen_panorama',
        );
      } else {
        // Si no hay imagen, usar POST normal
        response = await _apiService.post(
          'tours-virtuales/$tourId/update',
          data,
        );
      }

      if (response.isSuccess) {
        TourVirtualModel tour = TourVirtualModel.fromJson(response.data);
        return ResponseModel(
          statusCode: 200,
          isSuccess: true,
          isRequest: true,
          isMessageError: false,
          data: tour,
          message: 'Escena actualizada exitosamente',
        );
      }

      return response;
    } catch (e) {
      return ResponseModel(
        statusCode: 500,
        isSuccess: false,
        isRequest: false,
        isMessageError: true,
        messageError: 'Error al actualizar escena: $e',
      );
    }
  }

  /// Eliminar una escena de tour virtual
  Future<ResponseModel> eliminarEscenaTour(int tourId) async {
    try {
      ResponseModel response = await _apiService.delete(
        'tours-virtuales/$tourId',
      );

      return response;
    } catch (e) {
      return ResponseModel(
        statusCode: 500,
        isSuccess: false,
        isRequest: false,
        isMessageError: true,
        messageError: 'Error al eliminar escena: $e',
      );
    }
  }

  /// Agregar hotspot a una escena
  Future<ResponseModel> agregarHotspot({
    required int tourId,
    required String tipo, // 'info' o 'scene'
    required double pitch,
    required double yaw,
    String? texto,
    int? escenaDestinoId,
  }) async {
    try {
      Map<String, dynamic> data = {
        'tipo': tipo,
        'pitch': pitch,
        'yaw': yaw,
      };

      if (texto != null && texto.isNotEmpty) {
        data['texto'] = texto;
      }

      if (tipo == 'scene' && escenaDestinoId != null) {
        data['escena_destino_id'] = escenaDestinoId;
      }

      ResponseModel response = await _apiService.post(
        'tours-virtuales/$tourId/hotspot',
        data,
      );

      return response;
    } catch (e) {
      return ResponseModel(
        statusCode: 500,
        isSuccess: false,
        isRequest: false,
        isMessageError: true,
        messageError: 'Error al agregar hotspot: $e',
      );
    }
  }
}
