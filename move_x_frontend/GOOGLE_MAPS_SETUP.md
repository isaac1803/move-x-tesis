# Configuración de Google Maps

## Obtener API Key de Google Maps

Para que el mapa funcione, necesitas obtener una API Key de Google Maps:

### Pasos:

1. **Ve a Google Cloud Console**
   - Visita: https://console.cloud.google.com/

2. **Crea o selecciona un proyecto**
   - Haz clic en el menú desplegable del proyecto (arriba)
   - Crea un nuevo proyecto o selecciona uno existente

3. **Habilita las APIs necesarias**
   - Ve a "APIs & Services" > "Library"
   - Busca y habilita:
     - **Maps SDK for Android**
     - **Maps SDK for iOS** (si vas a usar iOS)

4. **Crea las credenciales (API Key)**
   - Ve a "APIs & Services" > "Credentials"
   - Haz clic en "+ CREATE CREDENTIALS" > "API Key"
   - Se generará una API Key

5. **Restringe la API Key (Recomendado para producción)**
   - Haz clic en la API Key que acabas de crear
   - En "Application restrictions", selecciona "Android apps"
   - Añade el nombre del paquete: `com.example.move_x_frontend`
   - Añade tu SHA-1 fingerprint (opcional para desarrollo)

6. **Configura la API Key en tu proyecto**
   
   **Para Android:**
   - Abre: `android/app/src/main/AndroidManifest.xml`
   - Reemplaza `YOUR_GOOGLE_MAPS_API_KEY_HERE` con tu API Key
   
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="TU_API_KEY_AQUI"/>
   ```

   **Para iOS** (si usas iOS):
   - Abre: `ios/Runner/AppDelegate.swift`
   - Añade tu API Key en el método `application`

## Notas Importantes

- **Para desarrollo**: Puedes usar la API Key sin restricciones
- **Para producción**: SIEMPRE restringe tu API Key
- **Cuota gratuita**: Google Maps ofrece $200 de crédito mensual gratuito
- **Facturación**: Debes habilitar facturación en Google Cloud (pero no te cobrarán si no excedes la cuota gratuita)

## Funcionalidades del Mapa Implementadas

✅ Mapa interactivo de Google Maps
✅ Marcador en tu ubicación actual
✅ Botones de zoom (+/-)
✅ Botón de centrar en ubicación
✅ Panel de información con coordenadas
✅ Animaciones suaves
✅ Diseño responsive
✅ Manejo de permisos

## Problemas Comunes

### Error: "Google Maps API key not specified"
- Asegúrate de haber agregado la API Key en `AndroidManifest.xml`

### El mapa aparece gris
- Verifica que hayas habilitado "Maps SDK for Android" en Google Cloud Console
- Verifica que la API Key sea correcta

### "BILLING_NOT_ENABLED"
- Debes habilitar facturación en Google Cloud Console (no te cobrarán dentro de la cuota gratuita)
