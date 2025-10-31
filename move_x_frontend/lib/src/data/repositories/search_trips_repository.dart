import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/config/api_config.dart';
import 'package:move_x_frontend/src/data/services/empresa_service.dart';

class SearchTripsRepository {
  String get baseUrl => ApiConfig.baseUrl;
  final AuthStorageService authStorageService;

  SearchTripsRepository(this.authStorageService);

  Future<List<Map<String, dynamic>>> getAvailableTrips() async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }
    
    final response = await http.get(
      Uri.parse('$baseUrl/api/cargas/disponibles'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Assuming the API returns a list of trips
      if (data is List) {
        
        // Enrich each trip with company information
        List<Map<String, dynamic>> enrichedTrips = [];
        final empresaService = EmpresaService();
        for (var trip in data) {
          try {
            // Obtener el ID del usuario que publicó
            final publicadoPorId = trip['publicadoPor']?['id'];
            if (publicadoPorId != null) {
              final empresaInfo = await empresaService.getEmpresaInfo(publicadoPorId);
              enrichedTrips.add({
                ...trip,
                'empresaInfo': empresaInfo,
              });
            } else {
              enrichedTrips.add({
                ...trip,
                'empresaInfo': null,
              });
            }
          } catch (e) {
            enrichedTrips.add({
              ...trip,
              'empresaInfo': null,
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
        throw ('No se encontraron viajes disponibles.');
      } else {
        throw ('Error del servidor: ${errorData['message'] ?? 'Error desconocido'}');
      }
    }
  }
}