/// Configuración de Mapbox
/// 
/// IMPORTANTE: Para obtener tu token de acceso:
/// 1. Ve a https://account.mapbox.com/
/// 2. Crea una cuenta o inicia sesión
/// 3. Ve a la sección "Access tokens"
/// 4. Copia tu "Default public token" o crea uno nuevo
/// 5. Reemplaza el valor de ACCESS_TOKEN a continuación
class MapboxConfig {
  // Token de Mapbox configurado
  // IMPORTANTE: Este debe ser un PUBLIC TOKEN (empieza con 'pk.'), no un SECRET TOKEN ('sk.')
  static const String ACCESS_TOKEN = 'pk.eyJ1IjoiMG1vbnNpZXVyY2hhdDAiLCJhIjoiY21nendkYzYxMDA3bDJpcHAxYWV1aDc0OSJ9.Wj7_s8xwZ8sDrBdzkPcjOQ';
  
  // Estilo del mapa (puedes cambiarlo a otros estilos de Mapbox)
  static const String MAP_STYLE = 'mapbox://styles/mapbox/streets-v12';
  
  // Alternativas de estilos:
  // 'mapbox://styles/mapbox/streets-v12' - Calles
  // 'mapbox://styles/mapbox/outdoors-v12' - Exterior
  // 'mapbox://styles/mapbox/light-v11' - Claro
  // 'mapbox://styles/mapbox/dark-v11' - Oscuro
  // 'mapbox://styles/mapbox/satellite-v9' - Satélite
  // 'mapbox://styles/mapbox/satellite-streets-v12' - Satélite con calles
  // 'mapbox://styles/mapbox/navigation-day-v1' - Navegación día
  // 'mapbox://styles/mapbox/navigation-night-v1' - Navegación noche
  
  // Ubicación por defecto (Bogotá, Colombia)
  static const double DEFAULT_LATITUDE = 4.60971;
  static const double DEFAULT_LONGITUDE = -74.08175;
  static const double DEFAULT_ZOOM = 12.0;
}
