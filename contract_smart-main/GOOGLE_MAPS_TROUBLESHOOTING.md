# Solución de Problemas de Google Maps

## Problema Identificado
El mapa de Google Maps no se visualiza correctamente al registrar un inmueble.

## Soluciones Implementadas

### 1. Mejoras en el Widget de Selección de Ubicación
- ✅ Agregado `ClipRect` para mejorar el rendering del mapa
- ✅ Forzar actualización de la cámara después de crear el mapa
- ✅ Agregado indicador de carga mientras el mapa se inicializa
- ✅ Habilitadas todas las opciones de gestos del mapa
- ✅ Deshabilitado modo lite (`liteModeEnabled: false`)

### 2. Verificación de API Key
La API Key de Google Maps está configurada en:
- **Archivo**: `android/app/src/main/AndroidManifest.xml`
- **Línea**: 60-62
- **API Key**: AIzaSyBBv1vF94nnD5EHf99NObUwD4pKaEjNEwg

## Pasos Adicionales para Verificar

### 1. Verificar que la API Key esté habilitada en Google Cloud Console

Visita: https://console.cloud.google.com/google/maps-apis/credentials

Asegúrate de que las siguientes APIs estén habilitadas:
- ✅ Maps SDK for Android
- ✅ Maps SDK for iOS (si usas iOS)
- ✅ Geocoding API
- ✅ Places API

### 2. Verificar restricciones de la API Key

En Google Cloud Console:
1. Ve a **Credentials** (Credenciales)
2. Selecciona tu API Key
3. En **Application restrictions** (Restricciones de aplicación):
   - Selecciona "Android apps"
   - Agrega el package name: `com.rentals.sw.rentals`
   - Agrega el SHA-1 certificate fingerprint

Para obtener el SHA-1:
```bash
cd android
./gradlew signingReport
```

### 3. Verificar permisos en AndroidManifest.xml

Ya configurados en `android/app/src/main/AndroidManifest.xml`:
- ✅ `ACCESS_FINE_LOCATION`
- ✅ `ACCESS_COARSE_LOCATION`
- ✅ `ACCESS_BACKGROUND_LOCATION`
- ✅ `INTERNET`
- ✅ `ACCESS_NETWORK_STATE`

### 4. Ejecutar el proyecto

```bash
# Limpiar el build anterior
flutter clean

# Obtener dependencias
flutter pub get

# Ejecutar en el dispositivo
flutter run
```

### 5. Si el mapa sigue sin aparecer

1. **Verificar logs en la consola**:
   ```bash
   flutter run --verbose
   ```
   Busca mensajes de error relacionados con Google Maps.

2. **Verificar que el dispositivo tenga Google Play Services**:
   - Los mapas de Google requieren Google Play Services
   - No funcionan en emuladores sin Google Play

3. **Verificar conexión a Internet**:
   - El mapa requiere conexión a Internet para cargar los tiles

4. **Probar en un dispositivo físico**:
   - Algunos emuladores tienen problemas con Google Maps
   - Usa un dispositivo Android físico para pruebas más precisas

## Código Actualizado

El archivo `lib/presentacion/widgets/location_picker_widget.dart` ha sido actualizado con:
- Mejor manejo de la inicialización del mapa
- Indicador de carga visual
- Configuración completa de opciones del mapa

## Siguiente Paso

Ejecuta la aplicación y prueba nuevamente:
```bash
flutter run
```

Si el problema persiste, revisa los logs y verifica la configuración de la API Key en Google Cloud Console.
