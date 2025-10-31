import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../config/api_config.dart';
import '../../models/ChatMessage.dart';
import 'auth_storage_service.dart';

class ChatService {
  final AuthStorageService _authStorage = AuthStorageService();

  /// Iniciar una conversación
  Future<Conversacion?> iniciarConversacion({
    required String viajeId,
    required String empresaId,
    required String empresaNombre,
    required String conductorId,  // Ahora es requerido (pero puede ser null)
    String? conductorNombre,
  }) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) {
        print('❌ Token no disponible');
        return null;
      }

      // Validar que conductorId no sea null o vacío
      if (conductorId == null || conductorId.isEmpty) {
        print('❌ conductorId es requerido para iniciar conversación');
        throw Exception('conductorId es requerido');
      }

      final url = Uri.parse('${ApiConfig.baseUrl}/api/chat/conversacion/iniciar');

      final body = {
        'viajeId': viajeId,
        'empresaId': empresaId,
        'empresaNombre': empresaNombre,
        'conductorId': conductorId,  // Siempre enviar conductorId
        'conductorNombre': conductorNombre ?? 'Conductor',
      };

      print('📤 Iniciando conversación: viajeId=$viajeId, conductorId=$conductorId');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(body),
      );

      print('📥 Respuesta iniciar conversación: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        print('✅ Conversación iniciada exitosamente');
        return Conversacion.fromJson(data);
      } else {
        print('❌ Error al iniciar conversación: ${response.statusCode}');
        print('   Body: ${response.body}');
      }
      return null;
    } catch (e) {
      print('❌ Error al iniciar conversación: $e');
      rethrow;
    }
  }

  /// Obtener mensajes de un viaje
  Future<List<ChatMessage>> getMensajes(String viajeId, {int limit = 50, int skip = 0}) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return [];

      final url = Uri.parse(
        '${ApiConfig.baseUrl}/api/chat/viaje/$viajeId/mensajes?limit=$limit&skip=$skip',
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((msg) => ChatMessage.fromJson(msg)).toList().reversed.toList();
      }
      return [];
    } catch (e) {
      print('❌ Error al obtener mensajes: $e');
      return [];
    }
  }

  /// Enviar mensaje de texto
  Future<ChatMessage?> enviarMensajeTexto({
    required String viajeId,
    required String destinatarioId,
    required String contenido,
  }) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return null;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/chat/mensaje');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'viajeId': viajeId,
          'destinatarioId': destinatarioId,
          'contenido': contenido,
          'tipo': 'texto',
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return ChatMessage.fromJson(data);
      }
      return null;
    } catch (e) {
      print('❌ Error al enviar mensaje: $e');
      return null;
    }
  }

  /// Enviar mensaje con imágenes
  Future<ChatMessage?> enviarMensajeConImagenes({
    required String viajeId,
    required String destinatarioId,
    required String contenido,
    required List<File> imagenes,
  }) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return null;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/chat/mensaje/con-imagenes');

      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';

      // Agregar campos de texto
      request.fields['viajeId'] = viajeId;
      request.fields['destinatarioId'] = destinatarioId;
      request.fields['contenido'] = contenido;

      // Agregar imágenes
      for (var imagen in imagenes) {
        var stream = http.ByteStream(imagen.openRead());
        var length = await imagen.length();

        var multipartFile = http.MultipartFile(
          'imagenes',
          stream,
          length,
          filename: imagen.path.split('/').last,
          contentType: MediaType('image', 'jpeg'),
        );

        request.files.add(multipartFile);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return ChatMessage.fromJson(data);
      }
      return null;
    } catch (e) {
      print('❌ Error al enviar mensaje con imágenes: $e');
      return null;
    }
  }

  /// Marcar mensajes como leídos
  Future<bool> marcarComoLeidos(List<String> mensajeIds) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return false;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/chat/mensajes/marcar-leido');

      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'mensajeIds': mensajeIds,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error al marcar como leídos: $e');
      return false;
    }
  }

  /// Obtener conversaciones del usuario
  Future<List<Conversacion>> getMisConversaciones() async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return [];

      final url = Uri.parse('${ApiConfig.baseUrl}/api/chat/mis-conversaciones');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((conv) => Conversacion.fromJson(conv)).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error al obtener conversaciones: $e');
      return [];
    }
  }

  /// Obtener una conversación específica
  Future<Conversacion?> getConversacion(String viajeId) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return null;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/chat/conversacion/$viajeId');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Conversacion.fromJson(data);
      }
      return null;
    } catch (e) {
      print('❌ Error al obtener conversación: $e');
      return null;
    }
  }

  /// Asignar conductor a una carga (solo empresas)
  Future<bool> asignarConductor({
    required String cargaId,
    required String conductorId,
  }) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return false;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/cargas/$cargaId/asignar/$conductorId');

      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print('✅ Conductor asignado exitosamente');
        return true;
      } else {
        final errorData = json.decode(response.body);
        print('❌ Error al asignar conductor: ${errorData['message'] ?? 'Error desconocido'}');
        return false;
      }
    } catch (e) {
      print('❌ Error al asignar conductor: $e');
      return false;
    }
  }

  /// Aceptar asignación de viaje (solo conductores)
  Future<bool> aceptarViaje({
    required String cargaId,
  }) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return false;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/cargas/$cargaId/solicitar');

      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print('✅ Viaje aceptado exitosamente');
        return true;
      } else {
        final errorData = json.decode(response.body);
        print('❌ Error al aceptar viaje: ${errorData['message'] ?? 'Error desconocido'}');
        return false;
      }
    } catch (e) {
      print('❌ Error al aceptar viaje: $e');
      return false;
    }
  }

  /// Obtener información de una carga específica
  Future<Map<String, dynamic>?> getCargaInfo(String cargaId) async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return null;

      final url = Uri.parse('${ApiConfig.baseUrl}/api/cargas/$cargaId');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('❌ Error al obtener información de carga: $e');
      return null;
    }
  }

  /// Obtener lista de conductores disponibles para asignación
  Future<List<Map<String, dynamic>>> getConductoresDisponibles() async {
    try {
      final token = await _authStorage.getToken();
      if (token == null) return [];

      final url = Uri.parse('${ApiConfig.baseUrl}/api/users/conductores/por-verificacion?verificado=true');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((conductor) => conductor as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      print('❌ Error al obtener conductores disponibles: $e');
      return [];
    }
  }

  /// Obtener todas las conversaciones de un viaje específico (para empresas)
  /// Útil para ver todos los conductores que preguntaron sobre un viaje
  Future<List<Conversacion>> getConversacionesDelViaje(String viajeId) async {
    print('');
    print('╔════════════════════════════════════════════════════════╗');
    print('║  ChatService.getConversacionesDelViaje                ║');
    print('╚════════════════════════════════════════════════════════╝');

    try {
      print('🔐 Obteniendo token...');
      final token = await _authStorage.getToken();

      if (token == null) {
        print('❌ Token NO disponible - Usuario no autenticado');
        print('╚════════════════════════════════════════════════════════╝');
        return [];
      }

      print('✅ Token obtenido: ${token.substring(0, 20)}...');
      print('');

      final url = Uri.parse('${ApiConfig.baseUrl}/api/chat/viaje/$viajeId/conversaciones');

      print('📡 Realizando petición GET:');
      print('   URL completa: $url');
      print('   Base URL: ${ApiConfig.baseUrl}');
      print('   Viaje ID: $viajeId');
      print('   Headers:');
      print('     - Content-Type: application/json');
      print('     - Authorization: Bearer ${token.substring(0, 20)}...');
      print('');

      print('⏳ Enviando petición HTTP...');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('');
      print('📥 Respuesta recibida:');
      print('   Status Code: ${response.statusCode}');
      print('   Content-Length: ${response.body.length} caracteres');
      print('');

      if (response.statusCode == 200) {
        print('✅ Status 200 - OK');
        print('📄 Body completo de la respuesta:');
        print(response.body);
        print('');

        try {
          final List<dynamic> data = json.decode(response.body);
          print('✅ JSON parseado exitosamente');
          print('📊 Número de conversaciones en el array: ${data.length}');
          print('');

          if (data.isEmpty) {
            print('⚠️ El array está VACÍO - No hay conversaciones para este viaje');
          } else {
            print('📋 Conversaciones encontradas:');
            for (var i = 0; i < data.length; i++) {
              print('  [$i] ${data[i]}');
            }
          }
          print('');

          print('🔄 Convirtiendo a objetos Conversacion...');
          final conversaciones = data.map((conv) => Conversacion.fromJson(conv)).toList();
          print('✅ Conversión exitosa: ${conversaciones.length} conversaciones');
          print('╚════════════════════════════════════════════════════════╝');
          print('');

          return conversaciones;
        } catch (e, stackTrace) {
          print('❌ Error al parsear JSON:');
          print('   Error: $e');
          print('   StackTrace: $stackTrace');
          print('╚════════════════════════════════════════════════════════╝');
          return [];
        }
      } else {
        print('❌ Error HTTP: ${response.statusCode}');
        print('📄 Response Body:');
        print(response.body);
        print('');

        if (response.statusCode == 401) {
          print('🔒 Error 401 - No autorizado. El token puede estar expirado.');
        } else if (response.statusCode == 404) {
          print('🔍 Error 404 - Endpoint no encontrado. Verificar que el backend esté corriendo.');
        } else if (response.statusCode == 500) {
          print('⚠️ Error 500 - Error del servidor backend.');
        }

        print('╚════════════════════════════════════════════════════════╝');
        print('');
      }
      return [];
    } catch (e, stackTrace) {
      print('');
      print('❌ EXCEPCIÓN en getConversacionesDelViaje:');
      print('   Error: $e');
      print('   Tipo: ${e.runtimeType}');
      print('   StackTrace: $stackTrace');
      print('╚════════════════════════════════════════════════════════╝');
      print('');
      return [];
    }
  }
}
