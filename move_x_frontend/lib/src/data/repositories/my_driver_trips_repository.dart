import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/config/api_config.dart';

class DriverTripsHistoryRepository {
  String get baseUrl => ApiConfig.baseUrl;
  final AuthStorageService authStorageService;

  DriverTripsHistoryRepository(this.authStorageService);

  /// Obtiene los viajes del usuario actual (empresas o conductores)
  /// Para empresas: retorna viajes publicados
  /// Para conductores: retorna viajes aceptados/asignados
  Future<List<Map<String, dynamic>>> getDriverTripsHistory() async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }
    print(token);
    final response = await http.get(
      Uri.parse('$baseUrl/api/viajes/mis-viajes'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('');
      print('╔════════════════════════════════════════════════════════╗');
      print('║  DriverTripsHistoryRepository - Viajes del Conductor  ║');
      print('╚════════════════════════════════════════════════════════╝');
      print('📄 Response body (primeros 500 chars): ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}...');

      if (data is List) {
        print('📊 Total de viajes recibidos: ${data.length}');

        // Transformar la nueva estructura del backend al formato esperado por la app
        List<Map<String, dynamic>> transformedTrips = [];

        for (int i = 0; i < data.length; i++) {
          final trip = data[i];
          print('');
          print('─────────────────────────────────────────────────────');
          print('📦 Procesando viaje ${i + 1}/${data.length}');

          try {
            final carga = trip['carga'] ?? {};
            final empresa = trip['empresa'] ?? {};

            print('   Carga ID: ${carga['id']}');
            print('   Origen: ${trip['origen']} → Destino: ${trip['destino']}');
            print('   Empresa: ${trip['nombreEmpresa']}');
            print('   Estado: ${carga['estado']}');
            print('   Calificación: ${trip['calificacionEmpresa']}');
            print('   🔍 DEBUG - Estructura de empresa: $empresa');
            print('   🔍 DEBUG - empresa[\'id\']: ${empresa['id']}');
            print('   🔍 DEBUG - empresa[\'userId\']: ${empresa['userId']}');
            // Transformar al formato que espera Trip.fromJson
            final transformedTrip = {
              // ID del viaje (asignación)
              'tripId': trip['id'],
              'id': carga['id'], // ID de la carga

              // Información de origen y destino
              // Priorizar campos de la carga sobre los del viaje
              'origen': trip['origen'] ?? carga['ciudadOrigen'] ?? '',
              'destino': trip['destino'] ?? carga['ciudadDestino'] ?? '',
              'ciudadOrigen': trip['origen'] ?? carga['ciudadOrigen'] ?? '',
              'ciudadDestino': trip['destino'] ?? carga['ciudadDestino'] ?? '',
              'latitudOrigen': carga['latitudOrigen'],
              'longitudOrigen': carga['longitudOrigen'],
              'latitudDestino': carga['latitudDestino'],
              'longitudDestino': carga['longitudDestino'],
              'distanciaKm': carga['distanciaKm'],

              // Información del vehículo y carga
              'tipoVehiculo': carga['tipoVehiculo'] ?? trip['tipoVehiculo'] ?? '',
              'tipoCarroceria': carga['tipoCarroceria'] ?? '',
              'tipoCarga': carga['tipoCarga'] ?? '',
              'peso': trip['peso'] ?? carga['peso'] ?? '0',
              'volumen': trip['volumen'] ?? '0',
              'ancho': carga['ancho'],
              'alto': carga['alto'],
              'largo': carga['largo'],

              // Fechas y valores
              'fechaViaje': carga['fechaViaje'],
              'valorEstimado': carga['valorEstimado'],
              'observaciones': carga['observaciones'],

              // Estado
              'estado': carga['estado'],
              'createdAt': carga['createdAt'],
              'updatedAt': carga['updatedAt'],

              // Información de la empresa (ya viene en el response)
              'nombreEmpresa': trip['nombreEmpresa'] ?? empresa['email'] ?? 'Empresa',
              'calificacionEmpresa': trip['calificacionEmpresa']?.toString() ?? '0.0',
              'totalViajesEmpresa': int.tryParse(trip['totalViajesEmpresa']?.toString() ?? '0') ?? 0,
              'logoEmpresa': '', // TODO: Agregar logoEmpresa si está disponible en el backend
              'verificadoEmpresa': false,
              'celularEmpresa': trip['telefonoContacto'] ?? '',

              // Datos de la empresa para contacto
              // Intentar múltiples campos para obtener el ID de la empresa
              'publicadoPor': {
                'id': empresa['id'] ?? empresa['userId'] ?? carga['empresaId'] ?? '',
                'email': empresa['email'] ?? '',
                'role': empresa['role'] ?? 'empresa',
              },

              // ID directo del publicador (para facilitar acceso desde Trip model)
              'publicadoPorId': empresa['id'] ?? empresa['userId'] ?? carga['empresaId'] ?? '',
            };

            print('   🔍 DEBUG - publicadoPor generado: ${transformedTrip['publicadoPor']}');
            print('   🔍 DEBUG - publicadoPorId: ${transformedTrip['publicadoPorId']}');

            transformedTrips.add(transformedTrip);
            print('   ✅ Viaje transformado exitosamente');

          } catch (e, stackTrace) {
            print('   ❌ Error al procesar viaje: $e');
            print('   StackTrace: $stackTrace');
            // Continuar con el siguiente viaje en caso de error
          }
        }

        print('');
        print('✅ Total de viajes transformados: ${transformedTrips.length}');
        print('╚════════════════════════════════════════════════════════╝');
        print('');

        return transformedTrips;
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
      Uri.parse('$baseUrl/api/viajes/$tripId/cancelar'),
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
  Future<Map<String, dynamic>> getDriverTripsHistoryStatistics() async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/viajes/estadisticas'),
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

}
