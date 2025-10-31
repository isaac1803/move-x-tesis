import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/Driver.dart';
import 'auth_storage_service.dart';

class ConductorService {
  final AuthStorageService _authStorage = AuthStorageService();

  /// Obtiene la información completa de un conductor
  Future<Driver?> getConductorInfo(String conductorId) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        print('❌ No hay token de autenticación');
        return null;
      }

      final url = Uri.parse(
        '${ApiConfig.baseUrl}/api/users/conductor/$conductorId/info-resumida',
      );

      print('📡 Obteniendo info de conductor: $url');
      print('📡 Conductor ID: $conductorId');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📥 Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Datos del conductor obtenidos exitosamente');
        print('📄 Data completa: $data');

        final driver = Driver.fromJson(data);
        print('✅ Driver parseado correctamente:');
        print('   - ID: ${driver.id}');
        print('   - UserID: ${driver.userId}');
        print('   - Nombre completo: ${driver.nombreCompleto}');
        print('   - Nombres: ${driver.nombres}');
        print('   - Apellidos: ${driver.apellidos}');
        print('   - Foto: ${driver.fotoPerfil}');
        print('   - Calificación: ${driver.calificacion}');
        print('   - Total viajes: ${driver.totalViajes}');
        print('   - Verificado: ${driver.verificado}');

        return driver;
      } else {
        print('❌ Error al obtener info de conductor: ${response.statusCode}');
        print('❌ Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Exception al obtener info de conductor: $e');
      return null;
    }
  }
}
