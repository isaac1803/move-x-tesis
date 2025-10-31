import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/config/api_config.dart';

class CompanyTripsHistoryRepository {
  String get baseUrl => ApiConfig.baseUrl;
  final AuthStorageService authStorageService;

  CompanyTripsHistoryRepository(this.authStorageService);

  /// Obtiene los viajes del usuario actual (empresas o conductores)
  /// Para empresas: retorna viajes publicados
  /// Para conductores: retorna viajes aceptados/asignados
  Future<List<Map<String, dynamic>>> getCompanyTripsHistory() async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/cargas/mis-cargas'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        // Enriquecer cada viaje con información de la empresa
        List<Map<String, dynamic>> enrichedTrips = [];
        for (var trip in data) {
          try {
            // Obtener el ID del usuario que publicó
            final publicadoPorId = trip['publicadoPor']?['id'];

            if (publicadoPorId != null) {
              final companyInfo = await _getCompanyInfo(publicadoPorId, token);
              enrichedTrips.add({
                ...trip,
                'nombreEmpresa': companyInfo['nombreEmpresa'] ?? 'Empresa',
                'calificacionEmpresa': companyInfo['calificacion'] ?? 0.0,
                'totalViajesEmpresa': companyInfo['totalViajes'] ?? 0,
                'logoEmpresa': companyInfo['logo'] ?? '',
                'verificadoEmpresa': companyInfo['verificado'] ?? false,
              });
            } else {
              enrichedTrips.add({
                ...trip,
                'nombreEmpresa': 'Empresa',
                'calificacionEmpresa': 0.0,
                'totalViajesEmpresa': 0,
                'logoEmpresa': '',
                'verificadoEmpresa': false,
              });
            }
          } catch (e) {
            enrichedTrips.add({
              ...trip,
              'nombreEmpresa': 'Empresa',
              'calificacionEmpresa': 0.0,
              'totalViajesEmpresa': 0,
              'logoEmpresa': '',
              'verificadoEmpresa': false,
            });
          }
        }
        return enrichedTrips;
      } else {
        throw ('Formato de respuesta inesperado del servidor');
      }
    } else {
      final errorData = jsonDecode(response.body);
      if (response.statusCode == 401) {
        throw ('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 404) {
        throw ('No se encontraron viajes.');
      } else {
        throw ('Error del servidor: ${errorData['message'] ?? 'Error desconocido'}');
      }
    }
  }

  /// Cancela un viaje específico
  Future<bool> cancelTrip(String tripId) async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/api/cargas/$tripId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'estado': 'cancelada',
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      final errorData = jsonDecode(response.body);
      if (response.statusCode == 401) {
        throw ('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else if (response.statusCode == 403) {
        throw ('No tienes permiso para cancelar este viaje.');
      } else if (response.statusCode == 404) {
        throw ('Viaje no encontrado.');
      } else {
        throw ('Error al cancelar el viaje: ${errorData['message'] ?? 'Error desconocido'}');
      }
    }
  }

  /// Obtiene estadísticas de los viajes del usuario
  Future<Map<String, dynamic>> getCompanyTripsHistoryStatistics() async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/cargas/estadisticas'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final errorData = jsonDecode(response.body);
      if (response.statusCode == 401) {
        throw ('Sesión expirada. Por favor, inicia sesión nuevamente.');
      } else {
        throw ('Error al obtener estadísticas: ${errorData['message'] ?? 'Error desconocido'}');
      }
    }
  }

  Future<Map<String, dynamic>> _getCompanyInfo(String userId, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/users/empresa/$userId/public'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return {
        'nombreEmpresa': data['nombreEmpresa'] ?? 'Empresa',
        'calificacion': data['calificacion'] ?? 0.0,
        'totalViajes': data['totalViajes'] ?? 0,
        'logo': data['logo'] ?? '',
        'verificado': data['verificado'] ?? false,
      };
    } else {
      return {
        'nombreEmpresa': 'Empresa',
        'calificacion': 0.0,
        'totalViajes': 0,
        'logo': '',
        'verificado': false,
      };
    }
  }
}
