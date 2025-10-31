import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/EmpresaInfo.dart';
import 'auth_storage_service.dart';

class EmpresaService {
  final AuthStorageService _authStorage = AuthStorageService();

  /// Obtiene la información completa de una empresa incluyendo contacto
  Future<EmpresaInfo?> getEmpresaInfo(String empresaId) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        print('❌ No hay token de autenticación');
        return null;
      }

      final url = Uri.parse(
        '${ApiConfig.baseUrl}/api/users/empresa/$empresaId/info-resumida',
      );

      print('📡 Obteniendo info de empresa: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      // print(token);
      // print('📥 Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);


        final empresaInfo = EmpresaInfo.fromJson(data);
        empresaInfo.printDebugInfo();

        return empresaInfo;
      } else {
        print('❌ Error al obtener info de empresa: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Exception al obtener info de empresa: $e');
      return null;
    }
  }
}
