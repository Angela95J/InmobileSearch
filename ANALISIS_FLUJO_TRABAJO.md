# 📊 Análisis de Flujo de Trabajo - Sistema de Alquiler Inmobiliario con Blockchain

## 🏗️ Arquitectura General del Sistema

### Stack Tecnológico

**Backend:**
- Framework: Laravel 12.24.0 (PHP 8.2+)
- Base de datos: PostgreSQL
- ORM: Eloquent
- WebSockets: Laravel Reverb 1.6+
- Blockchain: web3.php 0.1.6
- Permisos: Spatie/Permission 6.21

**Frontend:**
- Framework: Flutter 3.7+
- Lenguaje: Dart 3.7.0+
- Estado: Provider 6.1.1
- Maps: google_maps_flutter 2.9.0
- Geolocalización: geolocator 13.0.2, geocoding 3.0.0
- Blockchain: web3dart 2.7.1

**Blockchain:**
- Red: Ethereum (Ganache en desarrollo)
- Smart Contract: Solidity ^0.8.10
- Framework: Truffle
- Dirección del contrato: 0x240378E4a4FdF7c7162fD1E27DD6F568940328bD

---

## 🔄 Flujo de Trabajo Completo del Sistema

### 1. 👤 REGISTRO DE USUARIOS

#### Backend (Laravel)
**Archivo:** `app/Http/Controllers/AuthenticatedController.php`

**Flujo:**
```
1. Usuario envía datos (nombre, email, password, rol)
   ↓
2. Validación con RegisterRequest
   ↓
3. Encriptar password (Hash::make)
   ↓
4. Crear usuario en BD (tabla users)
   ↓
5. Asignar rol (propietario o cliente) via Spatie
   ↓
6. Generar wallet Ethereum (WalletService)
   ↓
7. Asignar wallet_address y wallet_private_key encriptada
   ↓
8. Retornar token JWT + datos usuario
```

#### Frontend (Flutter)
**Archivo:** `lib/presentacion/screens/auth/register_screen.dart`

**Flujo:**
```
1. Formulario de registro
   ↓
2. Validación local (email, password)
   ↓
3. Enviar POST a /api/register
   ↓
4. Guardar token en SharedPreferences
   ↓
5. Navegar a HomeScreen según rol
```

---

### 2. 🏠 REGISTRO DE INMUEBLES (PROPIETARIO)

#### Backend (Laravel)
**Archivo:** `app/Http/Controllers/InmuebleController.php::store()`

**Flujo Actual:**
```
1. Propietario envía datos del inmueble
   ├─ user_id (propietario)
   ├─ nombre (único)
   ├─ direccion, ciudad, pais
   ├─ detalle, num_habitacion, num_piso
   ├─ precio
   ├─ tipo_inmueble_id
   ├─ accesorios (JSON)
   ├─ servicios_basicos (JSON)
   └─ latitude, longitude (OPCIONAL actualmente)
   ↓
2. Validación con StoreInmuebleRequest
   ↓
3. Crear registro en tabla 'inmuebles'
   ↓
4. Retornar inmueble creado con ID
```

**API Endpoint:**
```
POST /app/inmuebles/store
```

**Validaciones Actuales (StoreInmuebleRequest):**
```php
'user_id' => 'required|exists:users,id',
'nombre' => 'required|string|max:255|unique:inmuebles',
'direccion' => 'nullable|string|max:500',
'ciudad' => 'nullable|string|max:100',
'pais' => 'nullable|string|max:100',
'precio' => 'required|numeric|min:0',
'tipo_inmueble_id' => 'nullable|exists:tipo_inmuebles,id',
// ⚠️ FALTA: Validación de latitude y longitude
```

#### Frontend (Flutter)
**Archivo:** `lib/presentacion/screens/home_propietario/inmuebles/detalle_inmuebles.dart`

**Flujo:**
```
1. Propietario abre formulario de registro
   ↓
2. Completa campos básicos (nombre, precio, habitaciones, etc.)
   ↓
3. Puede subir imágenes (POST /app/inmuebles/subir-imagen)
   ↓
4. Envía formulario
   ↓
5. InmuebleNegocio.createInmueble()
   ↓
6. POST a /app/inmuebles/store
   ↓
7. Navegar de regreso a lista de inmuebles
```

**Problema Detectado:**
- ❌ No hay captura automática de coordenadas GPS
- ❌ No hay selector de ubicación en mapa
- ❌ Los campos latitude/longitude no se están enviando

---

### 3. 🖼️ GALERÍA DE IMÁGENES

#### Backend
**Archivo:** `app/Http/Controllers/InmuebleController.php`

**Flujo:**
```
1. POST /app/inmuebles/subir-imagen
   ├─ inmueble_id
   ├─ imagen (file)
   ↓
2. Guardar en storage/app/public/inmuebles
   ↓
3. Crear registro en galeria_inmuebles
   ├─ inmueble_id (FK)
   ├─ photo_path (ej: inmuebles/abc123.jpg)
   ↓
4. Retornar URL pública
```

**API para Obtener Galería:**
```
GET /app/inmuebles/{id}/galeria
→ Retorna array de imágenes con URLs completas
```

#### Frontend
**Archivo:** `lib/presentacion/widgets/image_carousel_inmueble.dart`

**Flujo:**
```
1. Cargar imágenes desde API
   ↓
2. Mostrar en Carousel/PageView
   ↓
3. Permitir zoom y navegación
```

---

### 4. 🔍 BÚSQUEDA DE INMUEBLES (CLIENTE)

#### Backend
**Archivo:** `app/Http/Controllers/InmuebleController.php`

**Endpoints Disponibles:**

1. **Búsqueda General:**
```
POST /app/inmuebles/query
Body: { filters... }
→ Retorna inmuebles filtrados
```

2. **Búsqueda por Proximidad GPS (Fórmula Haversine):**
```
GET /app/inmuebles/cercanos/buscar?latitude=X&longitude=Y&radio=5
→ Calcula distancia en km usando:
   (6371 * acos(cos(radians(?)) * cos(radians(latitude))
   * cos(radians(longitude) - radians(?))
   + sin(radians(?)) * sin(radians(latitude))))
→ Retorna inmuebles dentro del radio ordenados por distancia
```

3. **Para Mapa Interactivo:**
```
GET /app/inmuebles/mapa/todos
→ Solo inmuebles con latitude/longitude != null
→ Solo isOcupado = false
→ Con relaciones: user, tipoInmueble, imagenes
```

4. **Por Ciudad:**
```
GET /app/inmuebles/ciudad/{ciudad}
```

#### Frontend
**Archivo:** `lib/presentacion/screens/inmueble/inmueble_screen.dart`

**Flujo:**
```
1. Cliente abre pantalla de búsqueda
   ↓
2. InmuebleProvider.loadInmuebles()
   ↓
3. GET /app/inmuebles/query
   ↓
4. Mostrar en ListView con InmuebleCard
   ↓
5. Cliente puede:
   ├─ Ver detalles (tap en card)
   ├─ Filtrar (precio, habitaciones, ciudad)
   └─ Solicitar alquiler
```

---

### 5. 📝 SOLICITUD DE ALQUILER

#### Backend
**Archivo:** `app/Http/Controllers/SolicitudAlquilerModelController.php`

**Flujo:**
```
1. Cliente envía solicitud
   ├─ inmueble_id
   ├─ user_id (cliente)
   ├─ mensaje (opcional)
   ├─ servicios_basicos (JSON)
   ↓
2. Crear registro en solicitud_alquiler
   ├─ estado = 'pendiente'
   ├─ fecha_solicitud = now()
   ↓
3. Evento WebSocket: 'request-status-changed'
   ├─ Canal: user.{propietario_id}
   ├─ Notifica al propietario
   ↓
4. Retornar solicitud creada
```

**API:**
```
POST /app/solicitudes-alquiler/store
```

#### Frontend
**Archivo:** `lib/presentacion/screens/inmueble/solicitud_alquiler_screen.dart`

**Flujo:**
```
1. Cliente toca "Solicitar Alquiler"
   ↓
2. Formulario con:
   ├─ Mensaje para propietario
   ├─ Servicios básicos requeridos
   ↓
3. Enviar POST a API
   ↓
4. Mostrar confirmación
   ↓
5. Navegar a "Mis Solicitudes"
```

---

### 6. ✅ APROBACIÓN DE SOLICITUD (PROPIETARIO)

#### Backend
**Archivo:** `app/Http/Controllers/SolicitudAlquilerModelController.php`

**Flujo:**
```
1. Propietario recibe notificación (WebSocket)
   ↓
2. Propietario revisa solicitud
   ↓
3. PUT /app/solicitudes-alquiler/{id}/estado
   ├─ estado = 'aprobado' o 'rechazado'
   ↓
4. Si aprobado → Crear contrato pendiente
   ↓
5. Evento WebSocket: 'request-status-changed'
   ├─ Canal: user.{cliente_id}
   ├─ Notifica al cliente
```

---

### 7. 📄 CREACIÓN DE CONTRATO

#### Backend
**Archivo:** `app/Http/Controllers/ContratoController.php`

**Flujo:**
```
1. Propietario/Sistema crea contrato
   ├─ inmueble_id
   ├─ user_id (propietario)
   ├─ solicitud_alquiler_id
   ├─ fecha_inicio, fecha_fin
   ├─ fecha_pago (día del mes)
   ├─ monto
   ├─ condicionales (JSON)
   ↓
2. Guardar en tabla 'contratos'
   ├─ estado = 'pendiente'
   ├─ cliente_aprobado = false
   ↓
3. Evento WebSocket: 'contract-generated'
   ├─ Notifica al cliente
   ↓
4. Retornar contrato
```

**API:**
```
POST /app/contratos/store
```

---

### 8. ⛓️ REGISTRO EN BLOCKCHAIN

#### Backend
**Archivo:** `app/Services/Blockchain/RentalContractService.php`

**Flujo:**
```
1. Cliente aprueba contrato (PUT /app/contratos/{id}/estado)
   ↓
2. RentalContractService::createRentalContract()
   ├─ Obtener wallet_address del propietario
   ├─ Obtener wallet_address del cliente
   ├─ Crear transacción Ethereum
   ├─ Llamar a smart contract:
   │   createContract(
   │     contractId,
   │     landlord_address,
   │     tenant_address,
   │     propertyId,
   │     rentAmount (Wei),
   │     depositAmount,
   │     startDate (timestamp),
   │     endDate (timestamp)
   │   )
   ↓
3. Firmar transacción con private_key del backend
   ↓
4. Enviar a nodo Ganache (BLOCKCHAIN_RPC_URL)
   ↓
5. Esperar confirmación (60s timeout)
   ↓
6. Guardar blockchain_address en BD
   ├─ blockchain_address = transaction_hash
   ↓
7. Actualizar estado contrato = 'activo'
   ↓
8. Actualizar inmueble.isOcupado = true
```

**Smart Contract (Solidity):**
```solidity
function createContract(
    uint256 _contractId,
    address _landlord,
    address _tenant,
    uint256 _propertyId,
    uint256 _rentAmount,
    uint256 _depositAmount,
    uint256 _startDate,
    uint256 _endDate,
    string memory _termsHash
) public returns (uint256)
```

---

### 9. 💰 PAGOS MENSUALES

#### Backend
**Archivo:** `app/Services/Blockchain/RentalContractService.php::makePayment()`

**Flujo:**
```
1. Cliente realiza pago
   ├─ contrato_id
   ├─ monto
   ↓
2. Crear registro en tabla 'pagos'
   ├─ contrato_id (FK)
   ├─ user_id (cliente)
   ├─ monto
   ├─ fecha_pago = now()
   ├─ estado = 'pendiente'
   ↓
3. Registrar pago en blockchain
   ├─ Obtener blockchain_address del contrato
   ├─ Llamar smart contract:
   │   makePayment(contractId) payable
   ├─ Transferir Ether del cliente al propietario
   ↓
4. Actualizar pago.estado = 'completado'
   ├─ blockchain_tx_hash = hash de transacción
   ↓
5. Actualizar contrato.fecha_pago → próximo mes
   ↓
6. Evento WebSocket: 'payment-received'
   ├─ Notifica a propietario
```

**Smart Contract:**
```solidity
function makePayment(uint256 _contractId)
    public
    payable
    contractExists(_contractId)
{
    RentalAgreement storage agreement = contracts[_contractId];
    require(msg.value >= agreement.rentAmount);

    // Transferir al propietario
    payable(agreement.landlord).transfer(msg.value);

    agreement.lastPaymentDate = block.timestamp;
    emit PaymentReceived(_contractId, msg.sender, msg.value);
}
```

---

### 10. 📊 DASHBOARD DE PROPIETARIO

#### Frontend
**Archivo:** `lib/presentacion/screens/home_propietario/home_propietario_screen.dart`

**Funcionalidades:**
```
1. Mis Inmuebles
   ├─ GET /app/inmuebles/propietario/{userId}
   ├─ Ver lista de propiedades
   ├─ Agregar nuevo inmueble
   ├─ Editar/Eliminar
   └─ Ver galería

2. Solicitudes Pendientes
   ├─ GET /app/solicitudes-alquiler/propietario/{userId}
   ├─ Ver detalles del solicitante
   ├─ Aprobar/Rechazar
   └─ Recibe notificaciones en tiempo real (Reverb)

3. Contratos Activos
   ├─ GET /app/contratos/propietario/{userId}
   ├─ Ver términos del contrato
   ├─ Historial de pagos
   └─ Estado en blockchain

4. Pagos Recibidos
   ├─ GET /app/pagos/propietario/{userId}
   ├─ Ver transacciones
   └─ Verificar en blockchain

5. Wallet
   ├─ Ver balance en Ether
   ├─ Dirección pública
   └─ Historial de transacciones
```

---

### 11. 📊 DASHBOARD DE CLIENTE

#### Frontend
**Archivo:** `lib/presentacion/screens/home_cliente/home_cliente_screen.dart`

**Funcionalidades:**
```
1. Buscar Inmuebles
   ├─ Vista de lista
   ├─ Filtros (precio, ciudad, habitaciones)
   └─ Ver detalles

2. Mis Solicitudes
   ├─ GET /app/solicitudes-alquiler/cliente/{userId}
   ├─ Ver estado (pendiente/aprobado/rechazado)
   └─ Recibe notificaciones (Reverb)

3. Mis Contratos
   ├─ GET /app/contratos/cliente/{userId}
   ├─ Ver inmueble alquilado
   ├─ Términos y condiciones
   └─ Próxima fecha de pago

4. Pagos Pendientes
   ├─ GET /app/pagos/pendientes/cliente/{userId}
   ├─ Realizar pago
   └─ Ver historial

5. Wallet
   ├─ Ver balance
   ├─ Recargar saldo
   └─ Dirección pública
```

---

### 12. 🔔 SISTEMA DE NOTIFICACIONES EN TIEMPO REAL

#### Backend (Laravel Reverb)
**Archivo:** `app/Events/`

**Eventos Implementados:**

1. **RequestStatusChanged**
```php
event(new RequestStatusChanged([
    'solicitud_id' => $solicitud->id,
    'inmueble_nombre' => $inmueble->nombre,
    'estado' => $solicitud->estado,
    'user_id' => $cliente->id
]));
```

2. **ContractGenerated**
```php
event(new ContractGenerated([
    'contrato_id' => $contrato->id,
    'inmueble' => $inmueble,
    'fecha_inicio' => $contrato->fecha_inicio
]));
```

3. **PaymentReceived**
```php
event(new PaymentReceived([
    'pago_id' => $pago->id,
    'monto' => $pago->monto,
    'contrato_id' => $contrato->id
]));
```

#### Frontend (Flutter)
**Archivo:** `lib/datos/reverb_service.dart`

**Conexión WebSocket:**
```dart
final channel = IOWebSocketChannel.connect(
  'ws://192.168.1.14:8080/app/your-key?protocol=7'
);

// Suscribirse a canal privado
channel.sink.add(jsonEncode({
  'event': 'pusher:subscribe',
  'data': {'channel': 'private-user.${userId}'}
}));

// Escuchar eventos
channel.stream.listen((message) {
  final data = jsonDecode(message);
  if (data['event'] == 'request-status-changed') {
    // Mostrar notificación
    NotificationService.show(data['data']);
  }
});
```

---

## 🔐 Seguridad Implementada

### 1. Autenticación JWT
```
- Token generado en login
- Middleware 'auth:api' en rutas protegidas
- Expiración configurable
```

### 2. Autorización por Roles (Spatie)
```
- Roles: 'propietario', 'cliente'
- Middleware: 'role:propietario'
- Permisos granulares por recurso
```

### 3. Blockchain
```
- Wallets encriptadas (AES-256)
- Transacciones firmadas con private_key
- Verificación on-chain
- Inmutabilidad de contratos
```

### 4. Validaciones
```
- FormRequest en Laravel
- Validación de inputs en Flutter
- Sanitización de datos
```

---

## 📌 Puntos Críticos Identificados

### ✅ Implementado Correctamente
1. Sistema de autenticación robusto
2. Integración blockchain funcional
3. WebSockets en tiempo real
4. Galería de imágenes
5. Búsqueda por proximidad GPS (backend)
6. Modelos con latitude/longitude

### ⚠️ Necesita Mejora (FASE 1)
1. **Validación GPS en Backend:**
   - Agregar latitude/longitude a StoreInmuebleRequest
   - Validar formato de coordenadas

2. **Captura GPS en Frontend:**
   - Implementar selector de ubicación en mapa
   - Captura automática con Geolocator
   - Autocompletar dirección con Geocoding

3. **Interfaz de Registro de Inmuebles:**
   - Mejorar UX del formulario
   - Integrar Google Maps para selección visual
   - Mostrar preview de ubicación

### ❌ No Implementado (INNOVACIONES PROPUESTAS)
1. Vista de mapa interactivo estilo Airbnb
2. Tours virtuales 360°
3. Clustering de marcadores
4. Filtros avanzados en mapa

---

## 🎯 Recomendaciones para Fase 1

### Backend (Laravel)
```php
// 1. Actualizar StoreInmuebleRequest.php
'latitude' => 'required|numeric|between:-90,90',
'longitude' => 'required|numeric|between:-180,180',

// 2. Agregar método de validación personalizada
public function withValidator($validator)
{
    $validator->after(function ($validator) {
        if ($this->latitude && $this->longitude) {
            // Validar que las coordenadas no estén en el océano, etc.
            if (!$this->isValidLocation($this->latitude, $this->longitude)) {
                $validator->errors()->add('location', 'Ubicación no válida');
            }
        }
    });
}
```

### Frontend (Flutter)
```dart
// 1. Mejorar detalle_inmuebles.dart
// Agregar LocationPickerWidget
LocationPickerWidget(
  onLocationSelected: (LatLng position) {
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  },
  onAddressChanged: (String address) {
    setState(() {
      _direccion = address;
    });
  },
)

// 2. Captura automática
Future<void> _getCurrentLocation() async {
  Position position = await Geolocator.getCurrentPosition();
  setState(() {
    _latitude = position.latitude;
    _longitude = position.longitude;
  });

  // Reverse geocoding
  List<Placemark> placemarks = await placemarkFromCoordinates(
    position.latitude,
    position.longitude
  );
  setState(() {
    _direccion = placemarks.first.street;
    _ciudad = placemarks.first.locality;
  });
}
```

---

## 📁 Archivos Clave por Módulo

### Módulo: Registro de Inmuebles
**Backend:**
- `app/Http/Controllers/InmuebleController.php`
- `app/Http/Requests/StoreInmuebleRequest.php`
- `app/Models/Inmueble.php`
- `database/migrations/2025_03_28_233311_create_inmuebles_table.php`
- `database/migrations/2025_10_27_075239_add_location_fields_to_inmuebles_table.php`

**Frontend:**
- `lib/presentacion/screens/home_propietario/inmuebles/detalle_inmuebles.dart`
- `lib/negocio/InmuebleNegocio.dart`
- `lib/negocio/models/inmueble_model.dart`
- `lib/presentacion/providers/inmueble_provider.dart`

### Módulo: Búsqueda por Ubicación
**Backend:**
- `app/Http/Controllers/InmuebleController.php::getInmueblesCercanos()`
- `app/Http/Controllers/InmuebleController.php::getInmueblesParaMapa()`

**Frontend:**
- `lib/negocio/models/ubicacion_model.dart`

### Módulo: Blockchain
**Backend:**
- `blockchain-deployment/contracts/RentalContract.sol`
- `app/Services/Blockchain/RentalContractService.php`
- `app/Services/Blockchain/WalletService.php`
- `app/Services/Blockchain/TransactionSigner.php`
- `app/Http/Controllers/BlockchainController.php`

**Frontend:**
- `lib/presentacion/providers/blockchain_provider.dart`

### Módulo: Solicitudes y Contratos
**Backend:**
- `app/Http/Controllers/SolicitudAlquilerModelController.php`
- `app/Http/Controllers/ContratoController.php`
- `app/Models/SolicitudAlquilerModel.php`
- `app/Models/Contrato.php`

**Frontend:**
- `lib/presentacion/screens/inmueble/solicitud_alquiler_screen.dart`
- `lib/negocio/ContratoNegocio.dart`

### Módulo: Pagos
**Backend:**
- `app/Http/Controllers/PagoController.php`
- `app/Models/Pago.php`

**Frontend:**
- `lib/presentacion/providers/pago_provider.dart`

---

## 🚀 Siguiente Paso: Implementar Fase 1

**Objetivo:** Mejorar el registro de inmuebles con captura obligatoria de coordenadas GPS.

**Tareas:**
1. ✅ Actualizar validaciones en `StoreInmuebleRequest.php`
2. ✅ Crear widget `LocationPickerWidget` en Flutter
3. ✅ Integrar Google Maps en formulario de registro
4. ✅ Implementar captura automática de ubicación
5. ✅ Implementar reverse geocoding para autocompletar dirección
6. ✅ Actualizar `detalle_inmuebles.dart` con nuevo selector

**Tiempo estimado:** 3-5 días

---

**Documento creado:** 2025-11-15
**Versión:** 1.0
**Autor:** Claude Code Assistant
