/// Configuración de Google Maps
/// 
/// IMPORTANTE: Para obtener tu API Key de Google Maps:
/// 1. Ve a https://console.cloud.google.com/
/// 2. Crea un proyecto o selecciona uno existente
/// 3. Ve a "APIs & Services" > "Credentials"
/// 4. Crea una "API Key" 
/// 5. Habilita "Maps SDK for Android" y "Maps SDK for iOS"
/// 6. Reemplaza el valor de GOOGLE_MAPS_API_KEY a continuación
class GoogleMapsConfig {
  // API Key de Google Maps (se puede dejar vacía para desarrollo, 
  // pero es necesaria para producción)
  static const String GOOGLE_MAPS_API_KEY = 'YOUR_GOOGLE_MAPS_API_KEY_HERE';
  
  // Ubicación por defecto (Bogotá, Colombia)
  static const double DEFAULT_LATITUDE = 4.60971;
  static const double DEFAULT_LONGITUDE = -74.08175;
  static const double DEFAULT_ZOOM = 12.0;
  
  // Estilos de mapa
  static const String MAP_STYLE_NORMAL = 'normal';
  static const String MAP_STYLE_SATELLITE = 'satellite';
  static const String MAP_STYLE_TERRAIN = 'terrain';
  static const String MAP_STYLE_HYBRID = 'hybrid';
}
