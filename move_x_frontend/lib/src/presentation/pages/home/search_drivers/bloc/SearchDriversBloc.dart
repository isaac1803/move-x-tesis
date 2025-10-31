import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/config/api_config.dart';
import 'SearchDriversEvent.dart';
import 'SearchDriversState.dart';

class SearchDriversBloc extends Bloc<SearchDriversEvent, SearchDriversState> {
  final AuthStorageService _authStorageService = AuthStorageService();
  String get baseUrl => ApiConfig.baseUrl;

  SearchDriversBloc() : super(const SearchDriversState()) {
    on<LoadAvailableDrivers>(_onLoadAvailableDrivers);
  }

  Future<void> _onLoadAvailableDrivers(LoadAvailableDrivers event, Emitter<SearchDriversState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final token = await _authStorageService.getToken();
      if (token == null || token.isEmpty) {
        emit(state.copyWith(isLoading: false, errorMessage: 'No autenticado', drivers: []));
        return;
      }
      
      final url = Uri.parse('$baseUrl/api/disponibilidad');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

           
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        
        // Enrich each driver availability with driver information
        List<Map<String, dynamic>> enrichedDrivers = [];
        
        for (var driverAvailability in data) {
          try {
            // Get the driver ID from the availability record
            final conductorId = driverAvailability['conductor']['id'];

            if (conductorId != null) {
              // Fetch driver info
              final driverInfo = await _getDriverInfo(conductorId, token);
              // // Print explicit values from endpoint
              // print('🔎 info-resumida para $conductorId:');
              // print('  nombres: 	${driverInfo['nombres']}');
              // print('  apellidos: 	${driverInfo['apellidos']}');
              // print('  nombreCompleto: 	${driverInfo['nombreCompleto']}');
              // print('  calificacion: 	${driverInfo['calificacion']}');
              // print('  totalViajes: 	${driverInfo['totalViajes']}');
              // print('  fotoPerfil: 	${driverInfo['fotoPerfil']}');
              // print('  verificado: 	${driverInfo['verificado']}');

              // Fetch additional info from the main driver endpoint (celular, vehiculo, etc)
              final additionalInfo = await _getDriverAdditionalInfo(conductorId, token);
              
              // Merge all data
              final enrichedDriver = {
                // Base availability data
                ...driverAvailability,
                // Ensure conductorId is preserved
                'conductorId': conductorId,
                // Driver info from info-resumida
                'nombreConductor': driverInfo['nombres'] ?? 'Conductor',
                'apellidoConductor': driverInfo['apellidos'] ?? '',
                'calificacionConductor': (driverInfo['calificacion'] is String)
                    ? double.tryParse(driverInfo['calificacion']) ?? 0.0
                    : (driverInfo['calificacion'] ?? 0.0),
                'totalViajesConductor': driverInfo['totalViajes'] ?? 0,
                'fotoPerfilConductor': driverInfo['fotoPerfil'] ?? '',
                // Additional driver info (celular, vehiculo)
                'celularConductor': additionalInfo['celular'] ??
                                   driverAvailability['conductor']?['celular'] ?? '',
                'tipoVehiculoConductor': additionalInfo['tipoVehiculo'] ??
                                        driverAvailability['tipoVehiculo'] ?? '',
                'tipoCarroceriaConductor': additionalInfo['tipoCarroceria'] ??
                                          driverAvailability['tipoCarroceria'] ?? '',
                // Características del vehículo
                'caracteristicasVehiculo': driverAvailability['caracteristicasVehiculo'] ?? '',
              };
              enrichedDrivers.add(Map<String, dynamic>.from(enrichedDriver));
            } else {
              // Without driver ID, add availability with default values
              enrichedDrivers.add({
                ...driverAvailability,
                'nombreConductor': 'Conductor',
                'apellidoConductor': '',
                'calificacionConductor': 0.0,
                'totalViajesConductor': 0,
                'fotoPerfilConductor': '',
                'celularConductor': driverAvailability['conductor']?['celular'] ?? '',
                'tipoVehiculoConductor': driverAvailability['tipoVehiculo'] ?? '',
                'tipoCarroceriaConductor': driverAvailability['tipoCarroceria'] ?? '',
              });
            }
          } catch (e) {
            print('❌ Error enriching driver: $e');
            // If driver info fails, add availability with default values
            enrichedDrivers.add({
              ...driverAvailability,
              'conductorId': driverAvailability['conductor']?['id'],
              'nombreConductor': 'Conductor',
              'apellidoConductor': '',
              'calificacionConductor': 0.0,
              'totalViajesConductor': 0,
              'fotoPerfilConductor': '',
              'celularConductor': driverAvailability['conductor']?['celular'] ?? '',
              'tipoVehiculoConductor': driverAvailability['tipoVehiculo'] ?? '',
              'tipoCarroceriaConductor': driverAvailability['tipoCarroceria'] ?? '',
            });
          }
        }

        emit(state.copyWith(isLoading: false, drivers: enrichedDrivers));
      } else {
        final errorData = jsonDecode(response.body);
        if (response.statusCode == 401) {
          emit(state.copyWith(isLoading: false, errorMessage: 'Sesión expirada. Por favor, inicia sesión nuevamente.', drivers: []));
        } else if (response.statusCode == 404) {
          emit(state.copyWith(isLoading: false, errorMessage: 'No se encontraron conductores disponibles.', drivers: []));
        } else {
          emit(state.copyWith(isLoading: false, errorMessage: 'Error del servidor: ${errorData['message'] ?? 'Error desconocido'}', drivers: []));
        }
      }
    } catch (e) {
      print('💥 Exception in _onLoadAvailableDrivers: $e');
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Error de conexión: ${e.toString()}',
        drivers: [],
      ));
    }
  }

  /// Fetch driver summary info (nombres, apellidos, calificacion, totalViajes, fotoPerfil)
  Future<Map<String, dynamic>> _getDriverInfo(String conductorId, String token) async {
    try {
      final url = Uri.parse('$baseUrl/api/users/conductor/$conductorId/info-resumida');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        return {
          'nombres': data['nombres'] ?? '',
          'apellidos': data['apellidos'] ?? '',
          'nombreCompleto': data['nombreCompleto'] ?? '',
          'calificacion': data['calificacion'] ?? 0.0,
          'totalViajes': data['totalViajes'] ?? 0,
          'fotoPerfil': data['fotoPerfil'] ?? '',
          'verificado': data['verificado'] ?? false,
        };
      } else {
        print('❌ Error fetching driver info for ID $conductorId: ${response.statusCode} - ${response.body}');
        return _getDefaultDriverInfo();
      }
    } catch (e) {
      print('💥 Exception in _getDriverInfo for ID $conductorId: $e');
      return _getDefaultDriverInfo();
    }
  }

  /// Fetch additional driver info like celular, tipoVehiculo, tipoCarroceria
  /// This might come from a different endpoint or the main user profile endpoint
  Future<Map<String, dynamic>> _getDriverAdditionalInfo(String conductorId, String token) async {
    try {
      // Try to get from the main user profile endpoint
      final url = Uri.parse('$baseUrl/api/users/conductor/$conductorId');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'celular': data['celular'] ?? data['telefono'] ?? '',
          'tipoVehiculo': data['tipoVehiculo'] ?? data['vehiculo']?['tipo'] ?? '',
          'tipoCarroceria': data['tipoCarroceria'] ?? data['vehiculo']?['carroceria'] ?? '',
        };
      } else {
        print('⚠️ Could not fetch additional info for ID $conductorId: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      print('💥 Exception in _getDriverAdditionalInfo for ID $conductorId: $e');
      return {};
    }
  }

  Map<String, dynamic> _getDefaultDriverInfo() {
    return {
      'nombres': 'Conductor',
      'apellidos': '',
      'nombreCompleto': 'Conductor',
      'calificacion': 0.0,
      'totalViajes': 0,
      'fotoPerfil': '',
      'verificado': false,
    };
  }
}