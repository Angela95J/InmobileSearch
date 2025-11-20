# Diagrama UML - Base de Datos del Sistema Inmobiliario con Blockchain

## Diagrama Entidad-Relación (ER Diagram)

```
┌──────────────────────────────────────────────────────────────────────────────────────┐
│                    SISTEMA DE GESTIÓN INMOBILIARIA CON BLOCKCHAIN                    │
│                              Diagrama de Base de Datos                                │
└──────────────────────────────────────────────────────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                                  MÓDULO DE USUARIOS                                    ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────┐
│          USERS (users)              │
├─────────────────────────────────────┤
│ PK  id: BIGINT                      │
│     name: VARCHAR(255)              │
│ UK  email: VARCHAR(255)             │
│ UK  usernick: VARCHAR(255)          │
│     wallet_address: VARCHAR(255) ∅  │ ◄──── BLOCKCHAIN
│     wallet_private_key: TEXT ∅      │ ◄──── BLOCKCHAIN (Encriptada)
│ UK  num_id: VARCHAR(255)            │
│     telefono: VARCHAR(255) ∅        │
│     photo_path: VARCHAR(255) ∅      │
│     email_verified_at: TIMESTAMP ∅  │
│     password: VARCHAR(255)          │
│     tipo_usuario: ENUM              │ ◄──── ['propietario', 'cliente']
│     direccion: VARCHAR(255) ∅       │
│     remember_token: VARCHAR(100) ∅  │
│     created_at: TIMESTAMP           │
│     updated_at: TIMESTAMP           │
└─────────────────────────────────────┘
         │
         │ 1
         │
         │ N
         ▼
┌─────────────────────────────────────┐
│ PASSWORD_RESET_TOKENS               │
│   (password_reset_tokens)           │
├─────────────────────────────────────┤
│ PK  email: VARCHAR(255)             │
│     token: VARCHAR(255)             │
│     created_at: TIMESTAMP ∅         │
└─────────────────────────────────────┘


┌─────────────────────────────────────┐
│        SESSIONS (sessions)          │
├─────────────────────────────────────┤
│ PK  id: VARCHAR(255)                │
│ FK  user_id: BIGINT ∅               │ ──┐
│     ip_address: VARCHAR(45) ∅       │   │
│     user_agent: TEXT ∅              │   │
│     payload: LONGTEXT               │   │
│ IDX last_activity: INTEGER          │   │
└─────────────────────────────────────┘   │
                                          │
                      ┌───────────────────┘
                      │ N:1
                      ▼
         ┌─────────────────────────────────────┐
         │          USERS (users)              │
         └─────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                      MÓDULO DE ROLES Y PERMISOS (SPATIE)                              ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────┐        ┌─────────────────────────────────────┐
│      ROLES (roles)                  │        │   PERMISSIONS (permissions)         │
├─────────────────────────────────────┤        ├─────────────────────────────────────┤
│ PK  id: BIGINT                      │        │ PK  id: BIGINT                      │
│     name: VARCHAR(255)              │        │     name: VARCHAR(255)              │
│     guard_name: VARCHAR(255)        │        │     guard_name: VARCHAR(255)        │
│ UK  (name, guard_name)              │        │ UK  (name, guard_name)              │
│     created_at: TIMESTAMP           │        │     created_at: TIMESTAMP           │
│     updated_at: TIMESTAMP           │        │     updated_at: TIMESTAMP           │
└─────────────────────────────────────┘        └─────────────────────────────────────┘
              │                                              │
              │ N                                            │ N
              │                                              │
              ▼                                              ▼
┌─────────────────────────────────────┐        ┌─────────────────────────────────────┐
│ ROLE_HAS_PERMISSIONS                │        │  MODEL_HAS_PERMISSIONS              │
│   (role_has_permissions)            │        │   (model_has_permissions)           │
├─────────────────────────────────────┤        ├─────────────────────────────────────┤
│ PK  permission_id: BIGINT           │───┐    │ PK  permission_id: BIGINT           │
│ PK  role_id: BIGINT                 │   │    │     model_type: VARCHAR(255)        │
│ FK  → permissions.id                │   │    │ PK  model_id: BIGINT                │
│ FK  → roles.id                      │   │    │ FK  → permissions.id                │
└─────────────────────────────────────┘   │    └─────────────────────────────────────┘
              │                           │
              │ N                         │
              │                           │
              ▼                           │
┌─────────────────────────────────────┐   │
│    MODEL_HAS_ROLES                  │   │
│      (model_has_roles)              │   │
├─────────────────────────────────────┤   │
│ PK  role_id: BIGINT                 │◄──┘
│     model_type: VARCHAR(255)        │
│ PK  model_id: BIGINT                │
│ FK  → roles.id                      │
└─────────────────────────────────────┘
              │
              │ N
              ▼
┌─────────────────────────────────────┐
│          USERS (users)              │
└─────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                            MÓDULO DE PROPIEDADES                                       ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────┐
│   TIPO_INMUEBLES (tipo_inmuebles)   │
├─────────────────────────────────────┤
│ PK  id: BIGINT                      │
│ UK  nombre: VARCHAR(255)            │
│     detalle: VARCHAR(255) ∅         │
│     created_at: TIMESTAMP           │
│     updated_at: TIMESTAMP           │
└─────────────────────────────────────┘
              │
              │ 1
              │
              │ N
              ▼
┌─────────────────────────────────────────────────────┐
│          INMUEBLES (inmuebles)                      │
├─────────────────────────────────────────────────────┤
│ PK  id: BIGINT                                      │
│ FK  user_id: BIGINT                  ───────────────┼──► USERS (Propietario)
│ UK  nombre: VARCHAR(255)                            │
│     direccion: VARCHAR(255) ∅                       │ ◄──── NUEVA
│     latitude: DECIMAL(10,7) ∅                       │ ◄──── NUEVA (Geolocalización)
│     longitude: DECIMAL(10,7) ∅                      │ ◄──── NUEVA (Geolocalización)
│     ciudad: VARCHAR(255) ∅                          │ ◄──── NUEVA
│     pais: VARCHAR(255) = 'Bolivia'                  │ ◄──── NUEVA
│     detalle: VARCHAR(255) ∅                         │
│     num_habitacion: VARCHAR(255) = '01'             │
│     num_piso: VARCHAR(255) = 'PB'                   │
│     precio: DOUBLE = 1                              │
│     isOcupado: BOOLEAN = false                      │
│ FK  tipo_inmueble_id: BIGINT ∅      ────────────────┼──► TIPO_INMUEBLES
│     accesorios: JSON ∅                              │
│     servicios_basicos: JSON ∅                       │
│     created_at: TIMESTAMP                           │
│     updated_at: TIMESTAMP                           │
└─────────────────────────────────────────────────────┘
         │                    │
         │ 1                  │ 1
         │                    │
         │ N                  │ N
         ▼                    ▼
┌────────────────────────┐  ┌─────────────────────────────────────┐
│  GALERIA_INMUEBLES     │  │  TOURS_VIRTUALES                    │
│  (galeria_inmuebles)   │  │  (tours_virtuales)                  │
├────────────────────────┤  ├─────────────────────────────────────┤
│ PK id: BIGINT          │  │ PK  id: BIGINT                      │
│ FK inmueble_id: BIGINT │  │ FK  inmueble_id: BIGINT             │
│ UK photo_path: VARCHAR │  │     escena_nombre: VARCHAR(100)     │
│    created_at: TS      │  │     imagen_panorama_url: TEXT       │
│    updated_at: TS      │  │ IDX orden: INTEGER = 0              │
└────────────────────────┘  │     hotspots: JSON ∅                │
                            │     es_escena_inicial: BOOLEAN      │
                            │     descripcion: TEXT ∅             │
                            │     created_at: TIMESTAMP           │
                            │     updated_at: TIMESTAMP           │
                            └─────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                         MÓDULO DE SOLICITUDES Y CONTRATOS                              ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────────────────────┐
│   SOLICITUD_ALQUILER (solicitud_alquiler)           │
├─────────────────────────────────────────────────────┤
│ PK  id: BIGINT                                      │
│ FK  inmueble_id: BIGINT             ────────────────┼──► INMUEBLES
│ FK  user_id: BIGINT (Cliente)       ────────────────┼──► USERS
│     estado: VARCHAR(255) = 'pendiente'              │
│     mensaje: VARCHAR(255) ∅                         │
│     servicios_basicos: JSON ∅                       │
│     created_at: TIMESTAMP                           │
│     updated_at: TIMESTAMP                           │
└─────────────────────────────────────────────────────┘
              │
              │ 1
              │
              │ 0..1
              ▼
┌─────────────────────────────────────────────────────────────┐
│             CONTRATOS (contratos)                           │
├─────────────────────────────────────────────────────────────┤
│ PK  id: BIGINT                                              │
│ FK  inmueble_id: BIGINT                 ────────────────────┼──► INMUEBLES
│ FK  user_id: BIGINT (Inquilino)         ────────────────────┼──► USERS
│ FK  solicitud_alquiler_id: BIGINT ∅     ────────────────────┼──► SOLICITUD_ALQUILER
│     fecha_inicio: DATETIME = now()                          │
│     fecha_fin: DATETIME ∅                                   │
│     fecha_pago: DATETIME ∅                                  │
│     monto: DOUBLE = 0                                       │
│     detalle: VARCHAR(255) = ''                              │
│     condicionales: JSON ∅                                   │
│     estado: VARCHAR(255) = 'activo'                         │ ◄── ['activo', 'inactivo', 'cancelado', 'aprobado']
│     blockchain_address: VARCHAR(255) ∅  ◄─────────────────  │     BLOCKCHAIN - TX Hash
│     cliente_aprobado: BOOLEAN = false   ◄─────────────────  │     BLOCKCHAIN - Firma digital
│     created_at: TIMESTAMP                                   │
│     updated_at: TIMESTAMP                                   │
└─────────────────────────────────────────────────────────────┘
              │
              │ 1
              │
              │ N
              ▼
┌─────────────────────────────────────────────────────────────┐
│                 PAGOS (pagos)                               │
├─────────────────────────────────────────────────────────────┤
│ PK  id: BIGINT                                              │
│ FK  contrato_id: BIGINT                 ────────────────────┼──► CONTRATOS
│     blockchain_id: VARCHAR(255) ∅       ◄─────────────────  │     BLOCKCHAIN - TX Hash
│     fecha_pago: DATE = now()                                │
│     monto: DOUBLE = 0                                       │
│     estado: VARCHAR(255) = ''                               │ ◄── ['pendiente', 'pagado', 'atrasado']
│     historial_acciones: JSON ∅                              │ ◄── Historial blockchain
│     created_at: TIMESTAMP                                   │
│     updated_at: TIMESTAMP                                   │
└─────────────────────────────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                            MÓDULO DE DISPOSITIVOS IoT                                  ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────┐
│       DEVICES (devices)             │
├─────────────────────────────────────┤
│ PK  id: BIGINT                      │
│     type: VARCHAR(255)              │ ◄── ['chapa', 'luz', 'termostato', 'cámara']
│     status: VARCHAR(255) = 'activo' │
│     macAddress: VARCHAR(255) ∅      │ ◄── Dirección MAC del dispositivo
│     created_at: TIMESTAMP           │
│     updated_at: TIMESTAMP           │
└─────────────────────────────────────┘
              │
              │ 1
              │
              │ N
              ▼
┌─────────────────────────────────────────────────┐
│  INMUEBLE_DEVICES (inmueble_devices)           │
├─────────────────────────────────────────────────┤
│ PK  id: BIGINT                                  │
│ FK  inmueble_id: BIGINT     ────────────────────┼──► INMUEBLES
│ FK  device_id: BIGINT       ────────────────────┼──► DEVICES
│     role: VARCHAR(255)                          │ ◄── Rol del dispositivo
│     fechaAsignacion: DATE = now()               │
│     status: VARCHAR(255)                        │ ◄── ['abierta'/'cerrada', 'encendida'/'apagada']
│     created_at: TIMESTAMP                       │
│     updated_at: TIMESTAMP                       │
└─────────────────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                      MÓDULO DE REPORTES E INTELIGENCIA ARTIFICIAL                      ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────────────────────────────────────┐
│                   REPORTES (reportes)                               │
├─────────────────────────────────────────────────────────────────────┤
│ PK  id: BIGINT                                                      │
│ FK  user_id: BIGINT                         ────────────────────────┼──► USERS
│     tipo: ENUM                              ◄───────────────────────│── ['financiero', 'propiedad',
│     periodo: VARCHAR(20)                                            │    'mercado', 'inquilinos',
│     datos: JSON ∅                           ◄───────────────────────│─  'prediccion', 'eficiencia']
│     predicciones_ml: JSON ∅                 ◄───────────────────────│── ML Service (FastAPI)
│     insights_ia: JSON ∅                     ◄───────────────────────│── Groq API / DeepSeek
│     pdf_url: VARCHAR(255) ∅                                         │
│     estado: ENUM = 'generando'              ◄───────────────────────│── ['generando', 'completado', 'error']
│     error_mensaje: TEXT ∅                                           │
│     generado_en: TIMESTAMP ∅                                        │
│ IDX (user_id, tipo, periodo)                                        │
│ IDX estado                                                          │
│     created_at: TIMESTAMP                                           │
│     updated_at: TIMESTAMP                                           │
└─────────────────────────────────────────────────────────────────────┘


┌─────────────────────────────────────────────────────────────┐
│            CHAT_REPORTES (chat_reportes)                    │
├─────────────────────────────────────────────────────────────┤
│ PK  id: BIGINT                                              │
│ FK  user_id: BIGINT                 ────────────────────────┼──► USERS
│ IDX sesion_id: VARCHAR(255)                                 │ ◄── Agrupa conversación
│     rol: ENUM                       ◄───────────────────────│── ['usuario', 'asistente']
│     contenido: TEXT                                         │
│     metadata: JSON ∅                ◄───────────────────────│── tipo_consulta, gráficos, etc.
│     created_at: TIMESTAMP                                   │
│     updated_at: TIMESTAMP                                   │
└─────────────────────────────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                          MÓDULO DE SISTEMA Y CONFIGURACIÓN                             ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────┐
│         MENUS (menus)               │
├─────────────────────────────────────┤
│ PK  id: BIGINT                      │
│     title: VARCHAR(255)             │
│     href: VARCHAR(255)              │
│     icon: VARCHAR(255)              │
│     isMain: BOOLEAN = true          │
│     created_at: TIMESTAMP           │
│     updated_at: TIMESTAMP           │
└─────────────────────────────────────┘


┌─────────────────────────────────────┐
│         CACHE (cache)               │
├─────────────────────────────────────┤
│ PK  key: VARCHAR(255)               │
│     value: MEDIUMTEXT               │
│     expiration: INTEGER             │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│     CACHE_LOCKS (cache_locks)       │
├─────────────────────────────────────┤
│ PK  key: VARCHAR(255)               │
│     owner: VARCHAR(255)             │
│     expiration: INTEGER             │
└─────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                            MÓDULO DE COLAS Y JOBS                                      ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────┐
│          JOBS (jobs)                │
├─────────────────────────────────────┤
│ PK  id: BIGINT                      │
│ IDX queue: VARCHAR(255)             │
│     payload: LONGTEXT               │
│     attempts: TINYINT               │
│     reserved_at: INTEGER ∅          │
│     available_at: INTEGER           │
│     created_at: INTEGER             │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│   JOB_BATCHES (job_batches)         │
├─────────────────────────────────────┤
│ PK  id: VARCHAR(255)                │
│     name: VARCHAR(255)              │
│     total_jobs: INTEGER             │
│     pending_jobs: INTEGER           │
│     failed_jobs: INTEGER            │
│     failed_job_ids: LONGTEXT        │
│     options: MEDIUMTEXT ∅           │
│     cancelled_at: INTEGER ∅         │
│     created_at: INTEGER             │
│     finished_at: INTEGER ∅          │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│   FAILED_JOBS (failed_jobs)         │
├─────────────────────────────────────┤
│ PK  id: BIGINT                      │
│ UK  uuid: VARCHAR(255)              │
│     connection: TEXT                │
│     queue: TEXT                     │
│     payload: LONGTEXT               │
│     exception: LONGTEXT             │
│     failed_at: TIMESTAMP            │
└─────────────────────────────────────┘


╔═══════════════════════════════════════════════════════════════════════════════════════╗
║                           RESUMEN DE RELACIONES                                        ║
╚═══════════════════════════════════════════════════════════════════════════════════════╝

USERS (1) ────► (N) INMUEBLES          [Un propietario tiene muchas propiedades]
USERS (1) ────► (N) SOLICITUD_ALQUILER [Un inquilino hace muchas solicitudes]
USERS (1) ────► (N) CONTRATOS          [Un inquilino tiene muchos contratos]
USERS (1) ────► (N) REPORTES           [Un usuario genera muchos reportes]
USERS (1) ────► (N) CHAT_REPORTES      [Un usuario tiene muchos mensajes de chat]
USERS (N) ◄───► (N) ROLES              [Muchos a muchos - Spatie Permissions]
USERS (N) ◄───► (N) PERMISSIONS        [Muchos a muchos - Spatie Permissions]

TIPO_INMUEBLES (1) ────► (N) INMUEBLES [Un tipo tiene muchos inmuebles]

INMUEBLES (1) ────► (N) GALERIA_INMUEBLES    [Un inmueble tiene muchas fotos]
INMUEBLES (1) ────► (N) TOURS_VIRTUALES      [Un inmueble tiene un tour completo]
INMUEBLES (1) ────► (N) SOLICITUD_ALQUILER   [Un inmueble recibe muchas solicitudes]
INMUEBLES (1) ────► (N) CONTRATOS            [Un inmueble tiene muchos contratos]
INMUEBLES (N) ◄───► (N) DEVICES              [Muchos a muchos - INMUEBLE_DEVICES]

SOLICITUD_ALQUILER (1) ────► (0..1) CONTRATOS [Una solicitud puede convertirse en contrato]

CONTRATOS (1) ────► (N) PAGOS                 [Un contrato tiene muchos pagos]

DEVICES (1) ────► (N) INMUEBLE_DEVICES       [Un dispositivo en múltiples inmuebles]

ROLES (N) ◄───► (N) PERMISSIONS               [Muchos a muchos]
```

---

## Diagrama de Clases UML (Orientado a Objetos)

```plantuml
@startuml Sistema Inmobiliario Blockchain

' ========================================
' DEFINICIÓN DE ESTILOS
' ========================================
skinparam class {
    BackgroundColor<<Entity>> LightBlue
    BackgroundColor<<Blockchain>> LightGreen
    BackgroundColor<<IoT>> LightYellow
    BackgroundColor<<AI>> LightPink
    BackgroundColor<<System>> LightGray
    BorderColor Black
    ArrowColor Black
    FontSize 11
}

' ========================================
' MÓDULO DE USUARIOS Y AUTENTICACIÓN
' ========================================
class User <<Entity>> {
    + id: bigint
    + name: string
    + email: string {unique}
    + usernick: string {unique}
    + wallet_address: string?
    + wallet_private_key: text? {encrypted}
    + num_id: string {unique}
    + telefono: string?
    + photo_path: string?
    + email_verified_at: timestamp?
    + password: string
    + tipo_usuario: enum
    + direccion: string?
    + remember_token: string?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + hasRole(role: string): bool
    + hasPermission(permission: string): bool
    + assignRole(role: Role): void
    + getBalance(): float
}

class Role <<Entity>> {
    + id: bigint
    + name: string
    + guard_name: string
    + created_at: timestamp
    + updated_at: timestamp
    --
    + givePermissionTo(permission: Permission): void
    + revokePermissionTo(permission: Permission): void
    + hasPermissionTo(permission: Permission): bool
}

class Permission <<Entity>> {
    + id: bigint
    + name: string
    + guard_name: string
    + created_at: timestamp
    + updated_at: timestamp
}

class Session <<System>> {
    + id: string
    + user_id: bigint?
    + ip_address: string?
    + user_agent: text?
    + payload: longtext
    + last_activity: integer
}

class PasswordResetToken <<System>> {
    + email: string
    + token: string
    + created_at: timestamp?
}

' ========================================
' MÓDULO DE PROPIEDADES
' ========================================
class TipoInmueble <<Entity>> {
    + id: bigint
    + nombre: string {unique}
    + detalle: string?
    + created_at: timestamp
    + updated_at: timestamp
}

class Inmueble <<Entity>> {
    + id: bigint
    + user_id: bigint {FK}
    + nombre: string {unique}
    + direccion: string?
    + latitude: decimal(10,7)?
    + longitude: decimal(10,7)?
    + ciudad: string?
    + pais: string
    + detalle: string?
    + num_habitacion: string
    + num_piso: string
    + precio: double
    + isOcupado: boolean
    + tipo_inmueble_id: bigint? {FK}
    + accesorios: json?
    + servicios_basicos: json?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + marcarComoOcupado(): void
    + marcarComoDisponible(): void
    + calcularPrecioConDeposito(): float
    + getUbicacion(): Coordinates
}

class GaleriaInmueble <<Entity>> {
    + id: bigint
    + inmueble_id: bigint {FK}
    + photo_path: string {unique}
    + created_at: timestamp
    + updated_at: timestamp
}

class TourVirtual <<Entity>> {
    + id: bigint
    + inmueble_id: bigint {FK}
    + escena_nombre: string(100)
    + imagen_panorama_url: text
    + orden: integer
    + hotspots: json?
    + es_escena_inicial: boolean
    + descripcion: text?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + agregarHotspot(hotspot: json): void
    + getEscenaSiguiente(): TourVirtual?
}

' ========================================
' MÓDULO DE SOLICITUDES Y CONTRATOS
' ========================================
class SolicitudAlquiler <<Entity>> {
    + id: bigint
    + inmueble_id: bigint {FK}
    + user_id: bigint {FK}
    + estado: string
    + mensaje: string?
    + servicios_basicos: json?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + aprobar(): Contrato
    + rechazar(motivo: string): void
}

class Contrato <<Blockchain>> {
    + id: bigint
    + inmueble_id: bigint {FK}
    + user_id: bigint {FK}
    + solicitud_alquiler_id: bigint? {FK}
    + fecha_inicio: datetime
    + fecha_fin: datetime?
    + fecha_pago: datetime?
    + monto: double
    + detalle: string
    + condicionales: json?
    + estado: string
    + blockchain_address: string?
    + cliente_aprobado: boolean
    + created_at: timestamp
    + updated_at: timestamp
    --
    + crearEnBlockchain(): string
    + aprobarPorCliente(user: User): void
    + cancelar(motivo: string): void
    + verificarExpiracion(): boolean
}

class Pago <<Blockchain>> {
    + id: bigint
    + contrato_id: bigint {FK}
    + blockchain_id: string?
    + fecha_pago: date
    + monto: double
    + estado: string
    + historial_acciones: json?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + procesarEnBlockchain(): string
    + verificarConfirmacion(): boolean
    + obtenerDetallesBlockchain(): json
}

' ========================================
' MÓDULO DE DISPOSITIVOS IoT
' ========================================
class Device <<IoT>> {
    + id: bigint
    + type: string
    + status: string
    + macAddress: string?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + encender(): void
    + apagar(): void
    + obtenerEstado(): string
}

class InmuebleDevice <<IoT>> {
    + id: bigint
    + inmueble_id: bigint {FK}
    + device_id: bigint {FK}
    + role: string
    + fechaAsignacion: date
    + status: string
    + created_at: timestamp
    + updated_at: timestamp
    --
    + cambiarEstado(nuevoEstado: string): void
    + registrarAcceso(user: User): void
}

' ========================================
' MÓDULO DE REPORTES E IA
' ========================================
class Reporte <<AI>> {
    + id: bigint
    + user_id: bigint {FK}
    + tipo: enum
    + periodo: string(20)
    + datos: json?
    + predicciones_ml: json?
    + insights_ia: json?
    + pdf_url: string?
    + estado: enum
    + error_mensaje: text?
    + generado_en: timestamp?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + generar(): void
    + obtenerPrediccionesML(): json
    + obtenerInsightsIA(): json
    + exportarPDF(): string
}

class ChatReporte <<AI>> {
    + id: bigint
    + user_id: bigint {FK}
    + sesion_id: string
    + rol: enum
    + contenido: text
    + metadata: json?
    + created_at: timestamp
    + updated_at: timestamp
    --
    + procesarConsulta(): json
    + generarGrafico(): json
    + obtenerSugerencias(): array
}

' ========================================
' MÓDULO DE SISTEMA
' ========================================
class Menu <<System>> {
    + id: bigint
    + title: string
    + href: string
    + icon: string
    + isMain: boolean
    + created_at: timestamp
    + updated_at: timestamp
}

class Job <<System>> {
    + id: bigint
    + queue: string
    + payload: longtext
    + attempts: tinyint
    + reserved_at: integer?
    + available_at: integer
    + created_at: integer
}

class Cache <<System>> {
    + key: string
    + value: mediumtext
    + expiration: integer
}

' ========================================
' RELACIONES - USUARIOS
' ========================================
User "1" -- "*" Inmueble : posee >
User "1" -- "*" SolicitudAlquiler : solicita >
User "1" -- "*" Contrato : alquila >
User "1" -- "*" Reporte : genera >
User "1" -- "*" ChatReporte : chatea >
User "1" -- "*" Session : tiene >
User "*" -- "*" Role : tiene >
User "*" -- "*" Permission : tiene >
Role "*" -- "*" Permission : contiene >

' ========================================
' RELACIONES - PROPIEDADES
' ========================================
TipoInmueble "1" -- "*" Inmueble : clasifica >
Inmueble "1" -- "*" GaleriaInmueble : contiene >
Inmueble "1" -- "*" TourVirtual : tiene >
Inmueble "1" -- "*" SolicitudAlquiler : recibe >
Inmueble "1" -- "*" Contrato : se alquila en >
Inmueble "*" -- "*" Device : tiene >
Inmueble "1" -- "*" InmuebleDevice : configura >
Device "1" -- "*" InmuebleDevice : se instala en >

' ========================================
' RELACIONES - CONTRATOS Y PAGOS
' ========================================
SolicitudAlquiler "1" -- "0..1" Contrato : genera >
Contrato "1" -- "*" Pago : recibe >

' ========================================
' NOTAS Y LEYENDAS
' ========================================
note top of User
  Tabla principal de usuarios
  Soporta roles: propietario, cliente
  Integración con blockchain mediante wallet
end note

note top of Contrato
  Contratos registrados en blockchain
  blockchain_address: Hash de transacción
  cliente_aprobado: Firma digital del inquilino
end note

note top of Pago
  Pagos procesados en blockchain
  blockchain_id: Hash de transacción
  historial_acciones: Log de eventos
end note

note top of Reporte
  Reportes con ML e IA
  predicciones_ml: Desde FastAPI
  insights_ia: Desde Groq/DeepSeek
end note

note top of InmuebleDevice
  Relación N:N entre Inmuebles y Devices
  Permite múltiples dispositivos por inmueble
  y un dispositivo en múltiples inmuebles
end note

@enduml
```

---

## Descripción Detallada de Tablas

### 1. USERS (users)

**Descripción:** Tabla principal de usuarios del sistema.

**Campos principales:**
- `wallet_address`: Dirección pública de wallet Ethereum
- `wallet_private_key`: Clave privada encriptada para transacciones
- `tipo_usuario`: Enum('propietario', 'cliente') - Rol base del usuario

**Relaciones:**
- 1:N con `inmuebles` (como propietario)
- 1:N con `solicitud_alquiler` (como inquilino)
- 1:N con `contratos` (como inquilino)
- N:M con `roles` (sistema de permisos)

**Índices:**
- PRIMARY KEY: `id`
- UNIQUE: `email`, `usernick`, `num_id`
- INDEX: `email_verified_at`

---

### 2. ROLES y PERMISSIONS

**Descripción:** Sistema de roles y permisos usando Spatie Laravel Permission.

**Tablas relacionadas:**
- `roles`: Roles del sistema (Admin, Propietario, Inquilino, etc.)
- `permissions`: Permisos específicos (ver_propiedades, editar_usuarios, etc.)
- `role_has_permissions`: Relación N:M entre roles y permisos
- `model_has_roles`: Relación N:M entre usuarios y roles
- `model_has_permissions`: Permisos directos a usuarios

**Uso típico:**
```php
// Asignar rol
$user->assignRole('propietario');

// Verificar permiso
if ($user->hasPermissionTo('crear_propiedad')) {
    // ...
}
```

---

### 3. INMUEBLES (inmuebles)

**Descripción:** Catálogo de propiedades inmobiliarias.

**Campos blockchain:**
- Ninguno directo, pero relacionado con `contratos` que sí tienen blockchain

**Campos de geolocalización:**
- `latitude`, `longitude`: Coordenadas GPS
- `direccion`, `ciudad`, `pais`: Ubicación textual

**Campos JSON:**
- `accesorios`: Array de accesorios (["refrigerador", "lavadora"])
- `servicios_basicos`: Array de servicios incluidos

**Relaciones:**
- N:1 con `users` (propietario)
- N:1 con `tipo_inmuebles`
- 1:N con `galeria_inmuebles`, `tours_virtuales`, `solicitud_alquiler`, `contratos`
- N:M con `devices` (través de `inmueble_devices`)

---

### 4. TOURS_VIRTUALES (tours_virtuales)

**Descripción:** Escenas de tours virtuales 360° de propiedades.

**Campos principales:**
- `escena_nombre`: Nombre de la habitación/área
- `imagen_panorama_url`: URL de imagen 360° equirectangular
- `orden`: Orden de navegación
- `hotspots`: JSON con puntos interactivos
  ```json
  [
    {
      "tipo": "navegacion",
      "target_escena_id": 5,
      "posicion": {"yaw": 90, "pitch": 0},
      "texto": "Ir a cocina"
    },
    {
      "tipo": "informacion",
      "texto": "Lámpara LED de bajo consumo",
      "posicion": {"yaw": 45, "pitch": 30}
    }
  ]
  ```

---

### 5. SOLICITUD_ALQUILER (solicitud_alquiler)

**Descripción:** Solicitudes de alquiler de inquilinos a propietarios.

**Estados posibles:**
- `pendiente`: Esperando respuesta del propietario
- `aprobada`: Propietario acepta, puede crear contrato
- `rechazada`: Propietario rechaza

**Flujo:**
```
Cliente solicita → Propietario aprueba → Se crea Contrato
```

---

### 6. CONTRATOS (contratos)

**Descripción:** Contratos de alquiler registrados en blockchain.

**Campos blockchain:**
- `blockchain_address`: Hash de la transacción de creación del contrato en blockchain
- `cliente_aprobado`: Firma digital del inquilino (aprobación en blockchain)

**Estados:**
- `activo`: Contrato en curso
- `aprobado`: Contrato aprobado por inquilino, esperando primer pago
- `inactivo`: Contrato vencido
- `cancelado`: Contrato cancelado antes de tiempo

**Proceso blockchain:**
1. Propietario crea contrato → `blockchain_address` se guarda
2. Inquilino aprueba → `cliente_aprobado = true` (transacción blockchain)
3. Inquilino realiza primer pago → `estado = 'activo'`

---

### 7. PAGOS (pagos)

**Descripción:** Pagos mensuales de renta procesados en blockchain.

**Campos blockchain:**
- `blockchain_id`: Hash de la transacción de pago
- `historial_acciones`: JSON con log completo
  ```json
  [
    {
      "action": "payment_created",
      "timestamp": "2025-06-05T14:30:00Z",
      "tx_hash": "0xabc123...",
      "block_number": 12345678,
      "gas_used": 21000
    }
  ]
  ```

**Estados:**
- `pendiente`: Pago no realizado
- `pagado`: Confirmado en blockchain
- `atrasado`: Vencido sin pagar

---

### 8. DEVICES e INMUEBLE_DEVICES

**Descripción:** Sistema de dispositivos IoT.

**Tipos de dispositivos:**
- `chapa`: Cerradura inteligente
- `luz`: Iluminación inteligente
- `termostato`: Control de temperatura
- `camara`: Cámara de seguridad

**InmuebleDevice** (tabla pivot):
- `role`: Función del dispositivo en el inmueble ("Puerta Principal", "Luz Sala")
- `status`: Estado actual ("abierta"/"cerrada", "encendida"/"apagada")

**Ejemplo:**
```php
// Un dispositivo (cerradura física) instalado en 3 inmuebles
Device #5 (type: chapa, mac: AA:BB:CC:DD:EE:FF)
  - InmuebleDevice: inmueble_id=1, role="Puerta Principal"
  - InmuebleDevice: inmueble_id=2, role="Puerta Principal"
  - InmuebleDevice: inmueble_id=3, role="Puerta Trasera"
```

---

### 9. REPORTES (reportes)

**Descripción:** Reportes generados con datos, ML e IA.

**Tipos de reportes:**
- `financiero`: Ingresos, gastos, ROI
- `propiedad`: Ocupación, estado de propiedades
- `mercado`: Análisis de mercado y competencia
- `inquilinos`: Perfil de inquilinos, morosidad
- `prediccion`: Predicciones futuras (ML)
- `eficiencia`: Eficiencia operativa

**Campos de integración:**
- `datos`: Calculados por Laravel (queries a BD)
- `predicciones_ml`: Obtenidos del ML Service (FastAPI)
- `insights_ia`: Generados por Groq/DeepSeek vía n8n

**Estados:**
- `generando`: En proceso
- `completado`: Listo con PDF
- `error`: Falló la generación

---

### 10. CHAT_REPORTES (chat_reportes)

**Descripción:** Historial de conversaciones con asistente IA.

**Campos:**
- `sesion_id`: UUID que agrupa mensajes de una conversación
- `rol`: 'usuario' (pregunta) o 'asistente' (respuesta IA)
- `contenido`: Texto del mensaje
- `metadata`: JSON con datos extra
  ```json
  {
    "tipo_consulta": "ingresos",
    "grafico": {
      "tipo": "bar",
      "data": [500, 600, 400]
    },
    "insights": ["Tendencia positiva", "Ocupación baja"]
  }
  ```

**Uso:**
```php
// Obtener historial de conversación
$mensajes = ChatReporte::where('sesion_id', $uuid)
    ->orderBy('created_at', 'asc')
    ->get();
```

---

### 11. CACHE, JOBS y FAILED_JOBS

**Descripción:** Tablas del sistema Laravel.

- **cache**: Almacenamiento de caché key-value
- **cache_locks**: Locks distribuidos
- **jobs**: Cola de trabajos asíncronos
- **job_batches**: Lotes de trabajos
- **failed_jobs**: Trabajos fallidos para retry

---

## Estadísticas de la Base de Datos

```
┌────────────────────────────────────────────────────────────┐
│           RESUMEN DE LA BASE DE DATOS                      │
├────────────────────────────────────────────────────────────┤
│ Total de tablas:                    24                     │
│ Tablas de negocio:                  16                     │
│ Tablas de sistema:                   8                     │
├────────────────────────────────────────────────────────────┤
│ Tablas con blockchain:               3                     │
│   • users (wallet)                                         │
│   • contratos (blockchain_address)                         │
│   • pagos (blockchain_id)                                  │
├────────────────────────────────────────────────────────────┤
│ Tablas con IA/ML:                    2                     │
│   • reportes                                               │
│   • chat_reportes                                          │
├────────────────────────────────────────────────────────────┤
│ Tablas IoT:                          2                     │
│   • devices                                                │
│   • inmueble_devices                                       │
├────────────────────────────────────────────────────────────┤
│ Total de relaciones:                ~35                    │
│ Relaciones 1:N:                     ~25                    │
│ Relaciones N:M:                     ~10                    │
└────────────────────────────────────────────────────────────┘
```

---

## Script SQL de Creación (Resumen)

```sql
-- ========================================
-- ORDEN DE CREACIÓN DE TABLAS
-- ========================================

-- 1. Tablas base sin FK
CREATE TABLE users;
CREATE TABLE password_reset_tokens;
CREATE TABLE cache;
CREATE TABLE cache_locks;
CREATE TABLE tipo_inmuebles;
CREATE TABLE devices;
CREATE TABLE menus;

-- 2. Tablas con FK a users
CREATE TABLE sessions;
CREATE TABLE inmuebles;

-- 3. Tablas con FK a inmuebles
CREATE TABLE galeria_inmuebles;
CREATE TABLE tours_virtuales;
CREATE TABLE solicitud_alquiler;
CREATE TABLE inmueble_devices;

-- 4. Tablas con FK a solicitud_alquiler
CREATE TABLE contratos;

-- 5. Tablas con FK a contratos
CREATE TABLE pagos;

-- 6. Tablas de Spatie Permissions
CREATE TABLE permissions;
CREATE TABLE roles;
CREATE TABLE role_has_permissions;
CREATE TABLE model_has_roles;
CREATE TABLE model_has_permissions;

-- 7. Tablas de reportes e IA
CREATE TABLE reportes;
CREATE TABLE chat_reportes;

-- 8. Tablas de sistema
CREATE TABLE jobs;
CREATE TABLE job_batches;
CREATE TABLE failed_jobs;
```

---

## Casos de Uso de las Relaciones

### Caso 1: Flujo Completo de Alquiler

```
1. Cliente busca inmueble
   └─ Query: SELECT * FROM inmuebles WHERE isOcupado = false

2. Cliente solicita alquiler
   └─ INSERT INTO solicitud_alquiler (inmueble_id, user_id, estado)

3. Propietario aprueba solicitud
   └─ UPDATE solicitud_alquiler SET estado = 'aprobada'

4. Sistema crea contrato en blockchain
   └─ INSERT INTO contratos (blockchain_address, ...)

5. Inquilino aprueba contrato (firma blockchain)
   └─ UPDATE contratos SET cliente_aprobado = true

6. Inquilino realiza primer pago
   └─ INSERT INTO pagos (blockchain_id, ...)
   └─ UPDATE contratos SET estado = 'activo'
   └─ UPDATE inmuebles SET isOcupado = true
```

### Caso 2: Consulta de Reportes con IA

```
1. Usuario hace pregunta en chat
   └─ INSERT INTO chat_reportes (rol='usuario', contenido='¿Cuánto gané?')

2. Sistema procesa con n8n + Groq
   └─ Laravel query: SELECT SUM(monto) FROM pagos WHERE ...
   └─ ML Service: POST /predict/ingresos
   └─ Groq API: Generar respuesta natural

3. Sistema guarda respuesta
   └─ INSERT INTO chat_reportes (rol='asistente', contenido=..., metadata={...})

4. (Opcional) Sistema genera reporte PDF
   └─ INSERT INTO reportes (tipo, datos, predicciones_ml, insights_ia)
```

### Caso 3: Control de Dispositivo IoT

```
1. Inquilino abre app y ve dispositivos
   └─ SELECT d.*, id.status
      FROM devices d
      JOIN inmueble_devices id ON d.id = id.device_id
      JOIN contratos c ON id.inmueble_id = c.inmueble_id
      WHERE c.user_id = ? AND c.estado = 'activo'

2. Inquilino enciende luz
   └─ UPDATE inmueble_devices SET status = 'encendida'
   └─ [Comando MQTT al dispositivo físico]

3. Sistema registra en historial
   └─ (Opcional) Guardar en tabla de auditoría
```

---

## Índices Recomendados para Optimización

```sql
-- Índices en USERS
CREATE INDEX idx_users_tipo_usuario ON users(tipo_usuario);
CREATE INDEX idx_users_wallet_address ON users(wallet_address);

-- Índices en INMUEBLES
CREATE INDEX idx_inmuebles_isOcupado ON inmuebles(isOcupado);
CREATE INDEX idx_inmuebles_precio ON inmuebles(precio);
CREATE INDEX idx_inmuebles_ciudad ON inmuebles(ciudad);
CREATE INDEX idx_inmuebles_location ON inmuebles(latitude, longitude);

-- Índices en CONTRATOS
CREATE INDEX idx_contratos_estado ON contratos(estado);
CREATE INDEX idx_contratos_fecha_fin ON contratos(fecha_fin);
CREATE INDEX idx_contratos_blockchain_address ON contratos(blockchain_address);

-- Índices en PAGOS
CREATE INDEX idx_pagos_estado ON pagos(estado);
CREATE INDEX idx_pagos_fecha_pago ON pagos(fecha_pago);
CREATE INDEX idx_pagos_blockchain_id ON pagos(blockchain_id);

-- Índices en REPORTES
CREATE INDEX idx_reportes_user_tipo_periodo ON reportes(user_id, tipo, periodo);
CREATE INDEX idx_reportes_estado ON reportes(estado);

-- Índices en CHAT_REPORTES
CREATE INDEX idx_chat_reportes_sesion_id ON chat_reportes(sesion_id);
CREATE INDEX idx_chat_reportes_user_created ON chat_reportes(user_id, created_at);
```

---

## Consideraciones de Diseño

### 1. Blockchain

**Decisiones:**
- No se guarda TODO en blockchain (sería costoso)
- Solo se guardan hashes de transacciones importantes:
  - Creación de contrato
  - Aprobación de contrato
  - Pagos
- La blockchain actúa como **capa de verificación y auditoría**

### 2. JSON Fields

**Uso de JSON en:**
- `accesorios` y `servicios_basicos`: Arrays variables
- `condicionales`: Términos flexibles del contrato
- `hotspots`: Estructura compleja de tours virtuales
- `metadata`: Datos extras no estructurados
- `historial_acciones`: Logs de eventos

**Ventajas:**
- Flexibilidad sin cambiar esquema
- Fácil agregar campos

**Desventajas:**
- No se puede indexar dentro del JSON fácilmente
- Queries más complejas

### 3. Soft Deletes

**No implementado** en este diseño, pero recomendado para:
- `users`: Mantener historial
- `inmuebles`: No perder datos de contratos antiguos
- `contratos`: Auditoría

**Implementación:**
```php
// En migración
$table->softDeletes();

// En modelo
use SoftDeletes;
```

### 4. Timestamps

**Todas las tablas** tienen `created_at` y `updated_at` para:
- Auditoría
- Ordenamiento
- Análisis temporal

---

## Migraciones y Versionado

**Orden cronológico de migraciones:**

1. `0001_01_01_000000_create_users_table.php`
2. `0001_01_01_000001_create_cache_table.php`
3. `0001_01_01_000002_create_jobs_table.php`
4. `2025_03_28_220000_create_tipo_inmuebles_table.php`
5. `2025_03_28_231558_create_permission_tables.php` (Spatie)
6. `2025_03_28_233311_create_inmuebles_table.php`
7. `2025_03_28_233312_create_solicitud_alquiler_models_table.php`
8. `2025_03_28_233313_create_contratos_table.php`
9. `2025_03_28_233321_create_pagos_table.php`
10. `2025_03_29_005007_create_galeria_inmuebles_table.php`
11. `2025_03_29_052826_create_menus_table.php`
12. `2025_06_21_005313_create_devices_table.php`
13. `2025_06_21_043633_create_inmueble_devices_table.php`
14. `2025_10_27_075239_add_location_fields_to_inmuebles_table.php`
15. `2025_11_02_052927_add_wallet_private_key_to_users_table.php`
16. `2025_11_15_000000_create_tours_virtuales_table.php`
17. `2025_11_17_122803_create_reportes_table.php`
18. `2025_11_17_182850_create_chat_reportes_table.php`

**Total:** 18 migraciones

---

## Conclusión

Este diseño de base de datos integra:

✅ **Módulo tradicional**: Usuarios, propiedades, contratos
✅ **Blockchain**: Wallets, transacciones, contratos inmutables
✅ **IoT**: Dispositivos inteligentes en propiedades
✅ **IA/ML**: Chat conversacional, reportes predictivos
✅ **Tours virtuales**: Experiencias inmersivas 360°
✅ **Sistema de permisos**: Roles y permisos granulares

**Características clave:**
- Normalizado en 3FN (Third Normal Form)
- Optimizado con índices estratégicos
- Flexible con campos JSON
- Escalable y mantenible
- Preparado para producción

---

**Versión:** 1.0
**Fecha:** Noviembre 2025
**Autor:** Documentación Técnica del Sistema
