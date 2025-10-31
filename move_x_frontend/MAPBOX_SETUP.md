# Configuración de Mapbox para Move X

## 📍 Configuración Rápida

### 1. Obtener Token de Mapbox

1. Ve a [Mapbox Account](https://account.mapbox.com/)
2. Crea una cuenta gratuita o inicia sesión
3. En el dashboard, encontrarás tu **"Default public token"** o crea uno nuevo
4. Copia el token (empieza con `pk.`)

### 2. Configurar el Token en la App

Abre el archivo: `lib/src/config/mapbox_config.dart`

Reemplaza:
```dart
static const String ACCESS_TOKEN = 'TU_TOKEN_DE_MAPBOX_AQUI';
```

Con tu token:
```dart
static const String ACCESS_TOKEN = 'pk.eyJ1Ijoixxxxxxxxxxxxxxxx';
```

### 3. Configuración Android (Opcional)

Si planeas usar características avanzadas, agrega en `android/app/src/main/AndroidManifest.xml`:

```xml
<application>
    <meta-data
        android:name="com.mapbox.token"
        android:value="TU_TOKEN_AQUI" />
</application>
```

### 4. Configuración iOS (Opcional)

En `ios/Runner/Info.plist`:

```xml
<key>MBXAccessToken</key>
<string>TU_TOKEN_AQUI</string>
```

## 🚀 Instalar Dependencias

```bash
cd move_x_frontend
flutter pub get
```

## 🗺️ Características Implementadas

- ✅ Mapa interactivo de Mapbox
- ✅ Detección de ubicación actual
- ✅ Permisos de ubicación
- ✅ Navegación fluida
- ✅ Botón para centrar en ubicación
- ✅ Indicadores de carga
- ✅ Manejo de errores
- ✅ Interfaz de advertencia si falta el token

## 📱 Permisos Requeridos

### Android (`android/app/src/main/AndroidManifest.xml`)

Ya deberían estar configurados:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

### iOS (`ios/Runner/Info.plist`)

Agrega si no existen:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Necesitamos tu ubicación para mostrarte en el mapa</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>Necesitamos tu ubicación para rastrear rutas</string>
```

## 🎨 Estilos de Mapa Disponibles

Puedes cambiar el estilo del mapa en `mapbox_config.dart`:

```dart
// Calles (por defecto)
static const String MAP_STYLE = 'mapbox://styles/mapbox/streets-v12';

// Otras opciones:
// 'mapbox://styles/mapbox/outdoors-v12' - Exterior
// 'mapbox://styles/mapbox/light-v11' - Claro
// 'mapbox://styles/mapbox/dark-v11' - Oscuro
// 'mapbox://styles/mapbox/satellite-v9' - Satélite
// 'mapbox://styles/mapbox/satellite-streets-v12' - Satélite con calles
// 'mapbox://styles/mapbox/navigation-day-v1' - Navegación día
// 'mapbox://styles/mapbox/navigation-night-v1' - Navegación noche
```

## 🔧 Solución de Problemas

### El mapa no se muestra

1. Verifica que el token esté correctamente configurado
2. Asegúrate de haber ejecutado `flutter pub get`
3. Limpia el build: `flutter clean && flutter pub get`
4. Reinicia la app

### Errores de permisos

- En Android: Asegúrate de que los permisos estén en AndroidManifest.xml
- En iOS: Verifica las descripciones de permisos en Info.plist
- Acepta los permisos cuando la app los solicite

### El mapa está en blanco

- Verifica tu conexión a internet
- Comprueba que el token sea válido en [Mapbox Account](https://account.mapbox.com/)
- Revisa que el token tenga los permisos necesarios

## 📚 Documentación Adicional

- [Mapbox Flutter SDK](https://docs.mapbox.com/android/maps/guides/)
- [Mapbox API Documentation](https://docs.mapbox.com/api/)
- [Geolocator Package](https://pub.dev/packages/geolocator)

## 🆓 Plan Gratuito de Mapbox

El plan gratuito de Mapbox incluye:
- ✅ 50,000 cargas de mapa por mes
- ✅ Acceso a todos los estilos de mapa
- ✅ Geocodificación
- ✅ Direcciones y navegación

Perfecto para desarrollo y aplicaciones pequeñas/medianas.

## 🔐 Seguridad

⚠️ **IMPORTANTE**: En producción, considera:
1. Usar variables de entorno para el token
2. Configurar restricciones de URL en Mapbox
3. Implementar tokens específicos por plataforma
4. No commitear tokens en repositorios públicos

## 📞 Contacto

Si tienes problemas con la configuración, revisa:
1. Los logs de Flutter: `flutter run -v`
2. La consola de Mapbox: [https://account.mapbox.com/](https://account.mapbox.com/)
3. Los errores de permisos en el dispositivo
