import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuración de la API del backend
/// 
/// Esta clase maneja automáticamente las URLs según la plataforma:
/// - Emulador Android: usa 10.0.2.2 (apunta al localhost de tu PC)
/// - Dispositivo físico: usa tu IP local de red
/// - Web/Desktop: usa localhost
class ApiConfig {
  // TODO: Cambia esto a la IP de tu PC cuando uses un dispositivo físico
  // Encuentra tu IP con: ipconfig (Windows) o ifconfig (Mac/Linux)
  static const String _localIp = '192.168.1.100'; // Cambia esto a tu IP local
  
  static const String _port = '3000';
  
  /// Obtiene la URL base correcta según la plataforma
  static String get baseUrl {
    if (kIsWeb) {
      // En Web, usa localhost
      return 'http://localhost:$_port';
    }
    
    if (Platform.isAndroid) {
      // En emulador Android, 10.0.2.2 apunta al localhost de tu PC
      // Para dispositivo físico, necesitas usar tu IP local
      return 'http://10.0.2.2:$_port';
    }
    
    if (Platform.isIOS) {
      // En simulador iOS, localhost funciona
      // Para dispositivo físico, necesitas usar tu IP local
      return 'http://localhost:$_port';
    }
    
    // Para Windows, Linux, macOS (desarrollo)
    return 'http://localhost:$_port';
  }
  
  /// URL base para dispositivos físicos (usa tu IP local)
  static String get baseUrlPhysicalDevice {
    return 'http://$_localIp:$_port';
  }
  
  // Endpoints de la API
  static const String authLogin = '/api/auth/login';
  static const String authRegisterConductor = '/api/auth/register/conductor';
  static const String authRegisterEmpresa = '/api/auth/register/empresa';
  static const String authLogout = '/api/auth/logout';
  
  static const String userProfile = '/api/users/profile';
  static const String userEmpresaProfile = '/api/users/empresa/profile';
  static const String userConductorProfile = '/api/users/conductor/profile';
  
  static const String cargas = '/api/cargas';
  static const String cargasDisponibles = '/api/cargas/disponibles';
  
  /// Construye una URL completa
  static String getFullUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }
  
  /// Imprime la URL actual para debug
  static void printCurrentConfig() {
    print('🌐 API Config:');
    print('   Base URL: $baseUrl');
    print('   Platform: ${_getPlatformName()}');
    if (!kIsWeb && Platform.isAndroid) {
      print('   💡 Usando 10.0.2.2 (emulador) → localhost:$_port en tu PC');
    }
  }
  
  static String _getPlatformName() {
    if (kIsWeb) return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    return 'Unknown';
  }
}
