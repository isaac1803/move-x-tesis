import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/config/api_config.dart';

class UserRepository {
  String get baseUrl => ApiConfig.baseUrl;
  final AuthStorageService authStorageService;

  UserRepository(this.authStorageService);

  Future<Map<String, dynamic>> getUserProfile() async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/users/conductor/profile'),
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
      } else if (response.statusCode == 404) {
        throw ('Perfil de usuario no encontrado.');
      } else {
        throw ('Error del servidor: ${errorData['message'] ?? 'Error desconocido'}');
      }
    }
  }

  Future<Map<String, dynamic>> getUserProfileCompany() async {
    final token = await authStorageService.getToken();

    if (token == null || token.isEmpty) {
      throw ('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/api/users/empresa/profile'),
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
      } else if (response.statusCode == 404) {
        throw ('Perfil de usuario no encontrado.');
      } else {
        throw ('Error del servidor: ${errorData['message'] ?? 'Error desconocido'}');
      }
    }
  }

  Future<void> logout() async {
    final token = await authStorageService.getToken();

    if (token != null && token.isNotEmpty) {
      try {
        await http.post(
          Uri.parse('$baseUrl/api/auth/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } catch (e) {
        // Ignore network errors during logout, still clear local data
        print('Error during logout request: $e');
      }
    }

    // Clear local token regardless of server response
    await authStorageService.logout();
  }
}