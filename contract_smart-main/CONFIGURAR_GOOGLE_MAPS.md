# Configuración de Google Maps API Key

## Problema Actual
El mapa muestra "Cargando mapa..." pero no se visualiza. Esto indica un problema con la API Key.

## Solución Paso a Paso

### 1. Verificar que las APIs estén habilitadas en Google Cloud Console

**Ve a:** https://console.cloud.google.com/

1. **Selecciona tu proyecto** (o crea uno nuevo)
2. **Ve al menú** → APIs & Services → Library
3. **Busca y habilita las siguientes APIs:**

   ✅ **Maps SDK for Android**
   - Busca: "Maps SDK for Android"
   - Click en "ENABLE" (Habilitar)

   ✅ **Geocoding API**
   - Busca: "Geocoding API"
   - Click en "ENABLE"

   ✅ **Places API** (opcional pero recomendado)
   - Busca: "Places API"
   - Click en "ENABLE"

### 2. Crear o Verificar la API Key

**Ve a:** https://console.cloud.google.com/apis/credentials

1. Click en **"+ CREATE CREDENTIALS"** → **"API Key"**
2. Se creará una nueva API Key
3. **¡IMPORTANTE! Por ahora, déjala SIN RESTRICCIONES para testing**

### 3. Configurar la API Key (TEMPORAL - para desarrollo)

**Configuración para desarrollo (SIN RESTRICCIONES):**

1. Ve a: https://console.cloud.google.com/apis/credentials
2. Click en tu API Key
3. En **"Application restrictions"**:
   - Selecciona: **"None"** (Ninguna)
4. En **"API restrictions"**:
   - Selecciona: **"Don't restrict key"** (No restringir)
5. Click en **"SAVE"** (Guardar)

⚠️ **NOTA:** Esto es solo para desarrollo. En producción debes agregar restricciones.

### 4. Copiar la API Key

1. Copia tu API Key desde: https://console.cloud.google.com/apis/credentials
2. Debería verse algo como: `AIzaSyBBv1vF94nnD5EHf99NObUwD4pKaEjNEwg`

### 5. Actualizar la API Key en tu proyecto

Edita el archivo: `android/app/src/main/AndroidManifest.xml`

Busca la línea 60-62 y reemplaza con tu nueva API Key:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="TU_API_KEY_AQUI" />
```

### 6. Limpiar y reconstruir el proyecto

```bash
# En la terminal, dentro de la carpeta del proyecto:
flutter clean
flutter pub get
flutter run
```

### 7. Verificar en tiempo real

Después de ejecutar `flutter run`, intenta abrir el mapa y verifica los logs:

```bash
flutter logs | grep -i "google\|map\|api"
```

**Mensajes de error comunes:**

- ❌ `Authorization failure` → API Key incorrecta o no habilitada
- ❌ `API_KEY_INVALID` → Revisa que la API Key esté bien copiada
- ❌ `API_NOT_ENABLED` → Habilita "Maps SDK for Android"
- ❌ `OVER_QUERY_LIMIT` → Has excedido el límite (poco probable en desarrollo)

### 8. Si sigue sin funcionar

**Opción A: Crear una nueva API Key desde cero**

1. Ve a: https://console.cloud.google.com/apis/credentials
2. Click en "CREATE CREDENTIALS" → "API Key"
3. Copia la nueva key
4. Actualiza el AndroidManifest.xml
5. Ejecuta: `flutter clean && flutter run`

**Opción B: Verificar que Google Play Services esté instalado**

- Si usas un emulador, asegúrate de usar uno **con Google Play**
- En dispositivos físicos, verifica que Google Play Services esté actualizado

### 9. Configuración para Producción (después de que funcione)

**Una vez que el mapa funcione, agrega restricciones:**

1. Ve a tu API Key en Google Cloud Console
2. En **"Application restrictions"**:
   - Selecciona: **"Android apps"**
   - Click en **"ADD AN ITEM"**
   - Package name: `com.rentals.sw.rentals`
   - SHA-1 certificate fingerprint: (obtén con el comando abajo)

**Obtener SHA-1 fingerprint:**

```bash
cd android
./gradlew signingReport
```

Busca en el output algo como:
```
SHA1: AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD
```

3. Copia el SHA-1 y agrégalo a tu API Key
4. Click en **"SAVE"**

## Checklist de Verificación

- [ ] Proyecto creado en Google Cloud Console
- [ ] Maps SDK for Android habilitado
- [ ] Geocoding API habilitado
- [ ] API Key creada SIN restricciones (para testing)
- [ ] API Key copiada correctamente al AndroidManifest.xml
- [ ] Ejecutado `flutter clean && flutter run`
- [ ] Conexión a Internet disponible
- [ ] Google Play Services instalado (emulador/dispositivo)

## API Key Actual en el Proyecto

**Ubicación:** `android/app/src/main/AndroidManifest.xml:62`
**API Key actual:** `AIzaSyBBv1vF94nnD5EHf99NObUwD4pKaEjNEwg`

**Verifica que esta API Key esté:**
1. ✅ Creada en tu cuenta de Google Cloud
2. ✅ Habilitada para "Maps SDK for Android"
3. ✅ Sin restricciones (para testing)

## Soporte

Si después de seguir todos estos pasos el mapa sigue sin funcionar:
1. Revisa los logs: `flutter logs`
2. Verifica tu conexión a Internet
3. Prueba en un dispositivo físico con Google Play Services
