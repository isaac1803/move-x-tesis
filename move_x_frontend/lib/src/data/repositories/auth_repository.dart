import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:move_x_frontend/src/config/api_config.dart';

class AuthRepository {
  String get baseUrl => ApiConfig.baseUrl;

  Future<Map<String, dynamic>> login(String email, String password) async {
    ApiConfig.printCurrentConfig(); // Debug: muestra la URL que se está usando
    
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body); // Devuelve token, user, etc.
    } else {
      // Manejar diferentes tipos de errores
      final errorData = jsonDecode(response.body);
      if (response.statusCode == 401) {
        // throw Exception('Credenciales inválidas. Verifica tu email y contraseña.');
        //Agregar backslash para separar el mensaje
        throw ('Las credenciales son inválidas verifica tu email y contraseña.');
      } else if (response.statusCode == 400) {
        // throw Exception('Datos inválidos. Revisa la información proporcionada.');
        throw ('Datos inválidos. \nRevisa la información proporcionada.');
      } else {
        // throw Exception('Error del servidor: ${errorData['message'] ?? 'Error desconocido'}');
        throw ('Error del servidor: ${errorData['message'] ?? 'Error desconocido'}');
      }
    }
  }
}