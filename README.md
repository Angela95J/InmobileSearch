# 🏠 SmartContract Rentals - Sistema de Alquiler Descentralizado

[![Laravel](https://img.shields.io/badge/Laravel-12.24-FF2D20?style=for-the-badge&logo=laravel&logoColor=white)](https://laravel.com)
[![Flutter](https://img.shields.io/badge/Flutter-3.7-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Ethereum](https://img.shields.io/badge/Ethereum-Smart_Contracts-3C3C3D?style=for-the-badge&logo=ethereum&logoColor=white)](https://ethereum.org)
[![Vue.js](https://img.shields.io/badge/Vue.js-3.x-4FC08D?style=for-the-badge&logo=vue.js&logoColor=white)](https://vuejs.org)

> **Plataforma blockchain para gestión de alquileres de propiedades con contratos inteligentes, tours virtuales 360° y control IoT**

## 📋 Tabla de Contenidos

- [Descripción](#-descripción)
- [Características Principales](#-características-principales)
- [Tecnologías](#️-tecnologías)
- [Arquitectura](#-arquitectura)
- [Requisitos Previos](#-requisitos-previos)
- [Instalación](#-instalación)
- [Configuración](#️-configuración)
- [Uso](#-uso)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Smart Contracts](#-smart-contracts)
- [API Documentation](#-api-documentation)
- [Deployment](#-deployment)
- [Contribución](#-contribución)
- [Licencia](#-licencia)

## 🎯 Descripción

**SmartContract Rentals** es una plataforma innovadora que revoluciona el mercado de alquileres inmobiliarios mediante la integración de tecnología blockchain (Ethereum), permitiendo contratos transparentes, pagos seguros con criptomonedas y gestión automatizada de propiedades.

### Problema que resuelve

- ❌ Contratos tradicionales modificables y poco transparentes
- ❌ Pagos sin trazabilidad completa
- ❌ Procesos lentos y burocráticos
- ❌ Falta de confianza entre arrendadores y arrendatarios
- ❌ Dificultad para visitar propiedades remotamente

### Solución

- ✅ Contratos inmutables en blockchain Ethereum
- ✅ Pagos trazables y transparentes con ETH
- ✅ Automatización mediante Smart Contracts
- ✅ Registro permanente de todas las transacciones
- ✅ Tours virtuales 360° y control IoT de dispositivos

## ✨ Características Principales

### 🔐 Blockchain & Smart Contracts

- **Contratos Inteligentes** en Solidity deployados en Ganache/Ethereum
- **Wallets** generadas automáticamente para cada usuario
- **Pagos** con ETH directamente desde la aplicación
- **Trazabilidad** completa de todas las transacciones
- **Depósitos de garantía** gestionados automáticamente

### 📱 Aplicación Móvil (Flutter)

- Interfaz nativa para **Android e iOS**
- **Búsqueda avanzada** de propiedades con filtros
- **Mapas interactivos** con GPS para ubicación exacta
- **Tours virtuales 360°** integrados
- **Notificaciones push** en tiempo real (Laravel Reverb)
- **Control IoT** de dispositivos (luces, puertas)
- **Chat en vivo** con IA para soporte

### 💻 Panel Web (Laravel + Inertia.js + Vue.js)

- Dashboard administrativo completo
- Gestión de usuarios, roles y permisos
- **Reportes ML** con predicciones de ocupación
- Gestión de propiedades, contratos y pagos
- Visualización de métricas en tiempo real

### 🏠 Gestión de Propiedades

- Registro con **geolocalización GPS**
- Galería de imágenes con carousel
- Tours virtuales 360° integrados
- Servicios básicos y accesorios
- Clasificación por tipo de inmueble
- Control de disponibilidad en tiempo real

### 💰 Sistema de Pagos

- Pagos mensuales automáticos vía blockchain
- Conversión **ETH ↔ USD** en tiempo real
- Historial completo de transacciones
- Generación de **recibos PDF** automáticos
- Depósitos de garantía bloqueados en smart contract

### 🔔 Notificaciones en Tiempo Real

- WebSockets con **Laravel Reverb**
- Notificaciones de nuevos contratos
- Alertas de pagos recibidos/pendientes
- Recordatorios de vencimiento

### 🤖 Inteligencia Artificial

- **Chatbot IA** para consultas instantáneas
- **ML Predictions** para análisis de ocupación
- Reportes predictivos de ingresos

### 🌐 Tours Virtuales 360°

- Visualización inmersiva de propiedades
- Navegación interactiva entre habitaciones
- Hotspots informativos
- Integración con Google Street View

### 🔧 Control IoT

- Integración con dispositivos ESP32
- Control de **cerraduras inteligentes**
- Gestión de **iluminación**
- Dashboard de dispositivos en tiempo real

## 🛠️ Tecnologías

### Backend

- **Laravel 12.24** - Framework PHP
- **PostgreSQL** - Base de datos relacional
- **Laravel Reverb** - WebSockets en tiempo real
- **Spatie Laravel Permission** - Gestión de roles
- **DomPDF** - Generación de PDFs
- **Inertia.js** - Stack moderno SPA

### Frontend Web

- **Vue.js 3** - Framework progresivo
- **Tailwind CSS** - Framework CSS utility-first
- **Chart.js** - Visualización de datos

### Mobile App

- **Flutter 3.7** - Framework multiplataforma
- **Dart 3.9** - Lenguaje de programación
- **Provider** - Gestión de estado
- **Google Maps** - Mapas y geolocalización
- **HTTP** - Cliente REST API

### Blockchain

- **Solidity** - Lenguaje de Smart Contracts
- **Web3.php** - Librería PHP para Ethereum
- **Ganache** - Blockchain local de desarrollo
- **Ethereum** - Red blockchain

### Herramientas Adicionales

- **n8n** - Automatización de workflows
- **Python FastAPI** - Servicio ML de reportes
- **Ollama** - IA local para chatbot
- **ESP32** - Microcontroladores IoT

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                    CAPA DE PRESENTACIÓN                     │
├──────────────────────┬──────────────────────────────────────┤
│   Flutter Mobile App │      Laravel + Inertia + Vue.js      │
│   (iOS/Android)      │         (Panel Web Admin)            │
└──────────────────────┴──────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     CAPA DE NEGOCIO                         │
│                   Laravel Backend API                        │
│  ┌──────────────┬──────────────┬──────────────────────┐     │
│  │ Controllers  │  Services    │   Providers          │     │
│  │ Middleware   │  Events      │   Notifications      │     │
│  └──────────────┴──────────────┴──────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
┌──────────────┐   ┌──────────────────┐   ┌────────────────┐
│  PostgreSQL  │   │ Ethereum Network │   │ Laravel Reverb │
│   Database   │   │  Smart Contracts │   │   WebSockets   │
└──────────────┘   └──────────────────┘   └────────────────┘
                            │
                            ▼
                   ┌─────────────────┐
                   │  Ganache/Sepolia│
                   │   (Blockchain)  │
                   └─────────────────┘
```

## 📦 Requisitos Previos

### Software Requerido

- **PHP** >= 8.2
- **Composer** >= 2.0
- **Node.js** >= 18.x
- **PostgreSQL** >= 14
- **Flutter** >= 3.7
- **Ganache** (para desarrollo local)
- **Git**

### Opcional

- **Docker** & Docker Compose
- **Python** 3.11+ (para servicio ML)
- **n8n** (para automatizaciones)

## 🚀 Instalación

### 1. Clonar el Repositorio

```bash
git clone https://github.com/tu-usuario/smartcontract-rentals.git
cd smartcontract-rentals
```

### 2. Backend (Laravel)

```bash
cd backend_smartcontract-main

# Instalar dependencias
composer install
npm install

# Copiar archivo de configuración
cp .env.example .env

# Generar key de aplicación
php artisan key:generate

# Configurar base de datos en .env
# DB_CONNECTION=pgsql
# DB_HOST=127.0.0.1
# DB_PORT=5432
# DB_DATABASE=smartcontract_db
# DB_USERNAME=postgres
# DB_PASSWORD=tu_password

# Ejecutar migraciones
php artisan migrate --seed

# Compilar assets
npm run build
```

### 3. Frontend Mobile (Flutter)

```bash
cd contract_smart-main

# Instalar dependencias
flutter pub get

# Copiar configuración
cp .env.example .env

# Configurar URLs en .env
# BASE_LOCAL_URL=http://192.168.1.33:8000/api/app/
# BASE_PROD_URL=https://tu-dominio.com/api/app/

# Ejecutar en emulador/dispositivo
flutter run
```

### 4. Blockchain (Ganache)

```bash
# Iniciar Ganache en puerto 7545
ganache-cli --port 7545 --networkId 5777

# O usar Ganache GUI
```

### 5. Deploy Smart Contracts

```bash
cd backend_smartcontract-main

# Compilar y deployar contratos
php artisan blockchain:deploy
```

## ⚙️ Configuración

### Variables de Entorno Backend (.env)

```env
# Aplicación
APP_NAME="SmartContract Rentals"
APP_ENV=local
APP_KEY=base64:...
APP_DEBUG=true
APP_URL=http://localhost:8000

# Base de Datos
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=smartcontract_db
DB_USERNAME=postgres
DB_PASSWORD=password

# Blockchain
BLOCKCHAIN_RPC_URL=http://127.0.0.1:7545
BLOCKCHAIN_CHAIN_ID=5777
BLOCKCHAIN_CONTRACT_ADDRESS=0x...
BLOCKCHAIN_OWNER_PRIVATE_KEY=0x...

# Laravel Reverb (WebSockets)
BROADCAST_CONNECTION=reverb
REVERB_APP_ID=your-app-id
REVERB_APP_KEY=your-app-key
REVERB_APP_SECRET=your-app-secret

# Email
MAIL_MAILER=smtp
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=your-email@gmail.com
MAIL_PASSWORD=your-app-password
```

### Variables de Entorno Flutter (.env)

```env
# URLs Backend
BASE_LOCAL_URL=http://192.168.1.33:8000/api/app/
BASE_LOCAL_URL_IMAGE=http://192.168.1.33:8000
BASE_PROD_URL=https://api.tu-dominio.com/api/app/
BASE_PROD_URL_IMAGE=https://api.tu-dominio.com

# Configuración App
APP_ENV=local

# URLs IoT
URL_CONTROL_CHAPA=http://192.168.1.100/toggle
URL_CONTROL_LUCES=http://192.168.1.101/toggle
```

## 🎮 Uso

### Iniciar Servicios

```bash
# Terminal 1: Backend Laravel
cd backend_smartcontract-main
php artisan serve

# Terminal 2: Queue Worker (trabajos en segundo plano)
php artisan queue:listen

# Terminal 3: Reverb WebSockets
php artisan reverb:start

# Terminal 4: Flutter App
cd contract_smart-main
flutter run

# Terminal 5: Ganache (Blockchain)
ganache-cli --port 7545
```

### Acceso a la Aplicación

- **Panel Web Admin**: http://localhost:8000
- **API Docs**: http://localhost:8000/api/documentation
- **Mobile App**: Ejecutar desde emulador o dispositivo físico

### Usuarios de Prueba

| Rol | Email | Password |
|-----|-------|----------|
| Admin | admin@smartcontract.com | admin123 |
| Propietario | propietario@test.com | password |
| Cliente | cliente@test.com | password |

## 📁 Estructura del Proyecto

```
smartcontract-rentals/
│
├── backend_smartcontract-main/      # Backend Laravel
│   ├── app/
│   │   ├── Http/Controllers/        # Controladores REST API
│   │   ├── Models/                  # Modelos Eloquent
│   │   ├── Services/
│   │   │   └── Blockchain/          # Servicios blockchain
│   │   └── Events/                  # Eventos y listeners
│   ├── database/
│   │   ├── migrations/              # Migraciones de BD
│   │   └── seeders/                 # Datos de prueba
│   ├── resources/
│   │   ├── js/                      # Vue.js components
│   │   └── views/                   # Vistas Inertia
│   ├── routes/
│   │   ├── api.php                  # Rutas API
│   │   └── web.php                  # Rutas web
│   └── contracts/                   # Smart Contracts Solidity
│
├── contract_smart-main/             # Aplicación Flutter
│   ├── lib/
│   │   ├── datos/                   # Capa de datos (API)
│   │   ├── negocio/                 # Lógica de negocio
│   │   ├── presentacion/            # UI y Providers
│   │   │   ├── screens/             # Pantallas
│   │   │   ├── providers/           # Gestión de estado
│   │   │   └── widgets/             # Componentes reutilizables
│   │   └── core/                    # Constantes y utils
│   └── pubspec.yaml                 # Dependencias Flutter
│
├── ml-reportes-service/             # Servicio ML Python
│   ├── app.py                       # FastAPI server
│   └── models/                      # Modelos ML entrenados
│
├── n8n-workflows/                   # Workflows de automatización
│   └── *.json                       # Configuraciones n8n
│
└── docs/                            # Documentación
    ├── GUIA_DE_USUARIO.md
    ├── GUIA_DEPLOYMENT_DIGITALOCEAN.md
    ├── DIAGRAMA_UML_BASE_DE_DATOS.md
    └── API_DOCUMENTATION.md
```

## 📜 Smart Contracts

### RentalContract.sol

Contrato principal que gestiona el ciclo de vida de los alquileres:

```solidity
contract RentalContract {
    struct Contract {
        uint256 id;
        address landlord;
        address tenant;
        uint256 monthlyRent;
        uint256 deposit;
        uint256 startDate;
        uint256 endDate;
        bool active;
        bool tenantApproved;
    }

    // Funciones principales
    function createContract(...) external
    function approveContract(uint256 contractId) external
    function makePayment(uint256 contractId) external payable
    function terminateContract(uint256 contractId) external
    function withdrawDeposit(uint256 contractId) external
}
```

### Funcionalidades del Smart Contract

- ✅ Creación de contratos con depósito bloqueado
- ✅ Aprobación de contratos por el inquilino
- ✅ Pagos mensuales automáticos
- ✅ Liberación de depósito al finalizar
- ✅ Terminación anticipada de contratos
- ✅ Eventos para trazabilidad completa

## 📚 API Documentation

### Endpoints Principales

#### Autenticación

```http
POST   /api/app/login              # Login de usuario
POST   /api/app/create/user        # Registro de usuario
POST   /api/app/logout             # Cerrar sesión
```

#### Inmuebles

```http
POST   /api/app/inmuebles/query    # Listar inmuebles
POST   /api/app/inmuebles/store    # Crear inmueble
GET    /api/app/inmuebles/{id}     # Obtener inmueble
PUT    /api/app/inmuebles/{id}     # Actualizar inmueble
DELETE /api/app/inmuebles/{id}     # Eliminar inmueble
```

#### Contratos

```http
POST   /api/app/contratos/query    # Listar contratos
POST   /api/app/contratos/store    # Crear contrato
PUT    /api/app/contratos/{id}/estado              # Actualizar estado
PUT    /api/app/contratos/{id}/cliente-aprobado    # Aprobar/rechazar
```

#### Blockchain

```http
POST   /api/app/blockchain/contract/create         # Crear en blockchain
POST   /api/app/blockchain/contract/approve        # Aprobar contrato
POST   /api/app/blockchain/make-payment            # Realizar pago
POST   /api/app/blockchain/terminate-contract      # Terminar contrato
GET    /api/app/blockchain/wallet/balance/{userId} # Consultar balance
```

#### Tours Virtuales

```http
GET    /api/app/tours-virtuales/inmueble/{id}      # Tours de inmueble
POST   /api/app/tours-virtuales/store              # Crear tour
POST   /api/app/tours-virtuales/{id}/hotspot       # Agregar hotspot
```

Para documentación completa de API, visitar: `/api/documentation`

## 🌐 Deployment

### Opción 1: DigitalOcean (Recomendado)

Ver guía completa: [GUIA_DEPLOYMENT_DIGITALOCEAN.md](./GUIA_DEPLOYMENT_DIGITALOCEAN.md)

### Opción 2: Docker

```bash
# Construir imágenes
docker-compose build

# Iniciar servicios
docker-compose up -d

# Ver logs
docker-compose logs -f
```

### Opción 3: VPS Manual

1. Configurar servidor (Ubuntu 22.04 LTS)
2. Instalar LEMP stack (Linux, Nginx, PostgreSQL, PHP)
3. Configurar SSL con Let's Encrypt
4. Deploy de backend con Git
5. Configurar supervisor para queue workers
6. Deploy de smart contracts a testnet/mainnet

## 🧪 Testing

```bash
# Backend
cd backend_smartcontract-main
php artisan test

# Frontend Flutter
cd contract_smart-main
flutter test

# E2E Tests
flutter drive --target=test_driver/app.dart
```

## 🤝 Contribución

Las contribuciones son bienvenidas! Por favor sigue estos pasos:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add: AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

### Convención de Commits

- `feat:` Nueva funcionalidad
- `fix:` Corrección de bug
- `docs:` Cambios en documentación
- `style:` Formato, punto y coma faltante, etc.
- `refactor:` Refactorización de código
- `test:` Agregar tests
- `chore:` Actualizar dependencias, etc.

## 📝 Roadmap

- [ ] Integración con OpenZeppelin para seguridad mejorada
- [ ] Deploy a Polygon/Ethereum mainnet
- [ ] Implementar sistema de reputación on-chain
- [ ] Agregar soporte para NFTs de propiedades
- [ ] Marketplace de accesorios y servicios
- [ ] Chat P2P encriptado entre usuarios
- [ ] Integración con exchanges para conversión fiat
- [ ] App Web Progressive (PWA)

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo [LICENSE](LICENSE) para más detalles.

## 👥 Autores

- **Angela** - *Desarrollo Full Stack* - [@angela](https://github.com/angela)

## 🙏 Agradecimientos

- Laravel Framework
- Flutter Team
- Ethereum Foundation
- Comunidad OpenSource

## 📞 Soporte

¿Necesitas ayuda?

- 📧 Email: soporte@smartcontract.com
- 💬 Discord: [Unirse al servidor](https://discord.gg/...)
- 📖 Wiki: [Ver documentación](https://github.com/tu-usuario/smartcontract-rentals/wiki)
- 🐛 Issues: [Reportar bug](https://github.com/tu-usuario/smartcontract-rentals/issues)

---

<div align="center">

**⭐ Si este proyecto te fue útil, considera darle una estrella!**

Made with ❤️ by the SmartContract Rentals Team

[Website](https://smartcontract-rentals.com) • [Documentation](https://docs.smartcontract-rentals.com) • [Blog](https://blog.smartcontract-rentals.com)

</div>
