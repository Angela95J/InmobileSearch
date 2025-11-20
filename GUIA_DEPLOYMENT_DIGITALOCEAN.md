# Guía Completa de Deployment en DigitalOcean

## Índice
1. [Resumen del Proyecto](#resumen-del-proyecto)
2. [Arquitectura del Sistema](#arquitectura-del-sistema)
3. [Requisitos de Infraestructura](#requisitos-de-infraestructura)
4. [Preparación Previa al Deployment](#preparación-previa-al-deployment)
5. [OPCIÓN A: Deployment con Docker (Recomendado)](#opción-a-deployment-con-docker-recomendado)
6. [OPCIÓN B: Deployment Tradicional](#opción-b-deployment-tradicional)
7. [Configuración de Base de Datos](#configuración-de-base-de-datos)
8. [Configuración de Blockchain](#configuración-de-blockchain)
9. [Configuración de Servicios Externos](#configuración-de-servicios-externos)
10. [Deployment del Backend Laravel](#deployment-del-backend-laravel)
11. [Deployment del Frontend Mobile (Flutter)](#deployment-del-frontend-mobile)
12. [Configuración de Dominios y SSL](#configuración-de-dominios-y-ssl)
13. [Monitoreo y Mantenimiento](#monitoreo-y-mantenimiento)
14. [Troubleshooting](#troubleshooting)

---

## Resumen del Proyecto

### Tecnologías Principales

**Backend:**
- Laravel 12.24 (PHP 8.2+)
- PostgreSQL / MySQL (producción) o SQLite (desarrollo)
- Laravel Reverb (WebSockets)
- Queue Workers (jobs asíncronos)

**Frontend:**
- Flutter (aplicación móvil multiplataforma)
- Inertia.js + Vue.js 3 (interfaz web administrativa)
- Vite para build

**Blockchain:**
- Smart Contracts en Solidity 0.8.10
- Web3.php para interacción desde PHP
- Ganache (desarrollo) / Red Ethereum compatible (producción)
- Truffle para deployment de contratos

**Servicios Adicionales:**
- n8n (automatización y workflows de IA)
- FastAPI (servicio de ML para predicciones)
- Groq API / DeepSeek (procesamiento de lenguaje natural)
- Redis (caché y colas)

### Funcionalidades del Sistema
- Gestión de propiedades inmobiliarias
- Contratos inteligentes en blockchain
- Sistema de pagos con wallet Ethereum
- Chat con IA para reportes inteligentes
- Predicciones con Machine Learning
- Tours virtuales 360°
- IoT para control de dispositivos
- Sistema de roles y permisos

---

## Arquitectura del Sistema

```
┌─────────────────────────────────────────────────────────────┐
│                    DIGITALOCEAN DROPLET                      │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Nginx      │  │  Laravel     │  │  PostgreSQL  │     │
│  │  (Reverse    │→ │  Backend     │→ │  Database    │     │
│  │   Proxy)     │  │  :8000       │  │  :5432       │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│         ↓                 ↓                                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Supervisor  │  │  Redis       │  │  n8n         │     │
│  │  (Queues +   │  │  :6379       │  │  :5678       │     │
│  │   Reverb)    │  └──────────────┘  └──────────────┘     │
│  └──────────────┘                                           │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐                        │
│  │  Ganache/    │  │  ML FastAPI  │                        │
│  │  Ethereum    │  │  :8001       │                        │
│  │  :7545/8545  │  └──────────────┘                        │
│  └──────────────┘                                           │
└─────────────────────────────────────────────────────────────┘
         ↑                                    ↑
         │                                    │
    ┌────────────┐                    ┌──────────────┐
    │  Flutter   │                    │   Web Admin  │
    │  Mobile    │                    │   (Browser)  │
    │    App     │                    └──────────────┘
    └────────────┘
```

---

## Requisitos de Infraestructura

### Droplet Recomendado en DigitalOcean

**Configuración Mínima (Desarrollo/Testing):**
- Plan: Basic Droplet
- CPU: 2 vCPUs
- RAM: 4 GB
- SSD: 80 GB
- Costo: ~$24/mes

**Configuración Recomendada (Producción):**
- Plan: General Purpose
- CPU: 4 vCPUs
- RAM: 8 GB
- SSD: 160 GB
- Costo: ~$48/mes

**Sistema Operativo:**
- Ubuntu 22.04 LTS (recomendado)
- Debian 11 (alternativa)

### Servicios Externos Necesarios

1. **Base de Datos PostgreSQL** (Managed Database recomendado)
   - Plan: Basic (1 GB RAM, 10 GB SSD) - $15/mes
   - Alternativa: Instalar en el mismo droplet (no recomendado para producción)

2. **Spaces (Object Storage)** para archivos estáticos
   - 250 GB: $5/mes
   - Para almacenar imágenes de propiedades, tours virtuales

3. **Dominio propio** (opcional pero recomendado)
   - Ejemplo: tuempresa.com
   - API: api.tuempresa.com
   - Admin: admin.tuempresa.com

4. **Redis** (Managed Redis recomendado para producción)
   - Plan: Basic (1 GB) - $15/mes
   - Alternativa: Instalar en droplet

---

## Preparación Previa al Deployment

### 1. Preparar el Código

#### Backend Laravel

```bash
cd backend_smartcontract-main

# Actualizar dependencias
composer install --no-dev --optimize-autoloader

# Generar archivo de producción
cp .env.example .env.production

# Optimizar autoloader
composer dump-autoload --optimize

# Verificar que no haya errores
php artisan config:clear
php artisan route:clear
php artisan view:clear
```

#### Frontend Vue.js (Admin)

```bash
cd backend_smartcontract-main

# Instalar dependencias
npm install

# Build de producción
npm run build

# Los archivos compilados estarán en public/build/
```

### 2. Configurar Variables de Entorno

Crea un archivo `.env.production` con las siguientes configuraciones:

```env
# ==========================================
# APLICACIÓN
# ==========================================
APP_NAME="TuSistemaInmobiliario"
APP_ENV=production
APP_KEY=base64:GENERAR_CON_php_artisan_key:generate
APP_DEBUG=false
APP_URL=https://api.tudominio.com

APP_LOCALE=es
APP_FALLBACK_LOCALE=es
APP_FAKER_LOCALE=es_ES

# ==========================================
# BASE DE DATOS - POSTGRESQL (DIGITALOCEAN)
# ==========================================
DB_CONNECTION=pgsql
DB_HOST=tu-database-do-user-XXXXX-0.db.ondigitalocean.com
DB_PORT=25060
DB_DATABASE=inmobiliaria_db
DB_USERNAME=doadmin
DB_PASSWORD=TU_PASSWORD_AQUI
DB_SSLMODE=require

# ==========================================
# REDIS (CACHE Y QUEUES)
# ==========================================
REDIS_CLIENT=phpredis
REDIS_HOST=tu-redis-do-user-XXXXX-0.db.ondigitalocean.com
REDIS_PASSWORD=TU_REDIS_PASSWORD
REDIS_PORT=25061
REDIS_DB=0

CACHE_STORE=redis
SESSION_DRIVER=redis
QUEUE_CONNECTION=redis

# ==========================================
# EMAIL (CONFIGURA TU PROVEEDOR)
# ==========================================
MAIL_MAILER=smtp
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=tu-email@gmail.com
MAIL_PASSWORD=tu-app-password
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS=noreply@tudominio.com
MAIL_FROM_NAME="${APP_NAME}"

# ==========================================
# STORAGE (DIGITALOCEAN SPACES)
# ==========================================
FILESYSTEM_DISK=s3
AWS_ACCESS_KEY_ID=tu-spaces-key
AWS_SECRET_ACCESS_KEY=tu-spaces-secret
AWS_DEFAULT_REGION=nyc3
AWS_BUCKET=tu-bucket-inmobiliaria
AWS_ENDPOINT=https://nyc3.digitaloceanspaces.com
AWS_USE_PATH_STYLE_ENDPOINT=false

# ==========================================
# BLOCKCHAIN - ETHEREUM PRODUCCIÓN
# ==========================================
BLOCKCHAIN_MODE=production
BLOCKCHAIN_ENABLED=true

# Usa Infura, Alchemy o tu propio nodo
BLOCKCHAIN_RPC_URL=https://mainnet.infura.io/v3/TU_INFURA_API_KEY
# O para red de prueba (testnet):
# BLOCKCHAIN_RPC_URL=https://sepolia.infura.io/v3/TU_INFURA_API_KEY

BLOCKCHAIN_CHAIN_ID=1  # 1=Mainnet, 11155111=Sepolia
BLOCKCHAIN_CONTRACT_ADDRESS=0xTU_CONTRATO_DEPLOYADO_EN_MAINNET

# Wallet del servidor (para transacciones administrativas)
BLOCKCHAIN_WALLET_ADDRESS=0xTU_WALLET_PRODUCCION
BLOCKCHAIN_WALLET_PRIVATE_KEY=0xTU_PRIVATE_KEY_PRODUCCION

BLOCKCHAIN_GAS_LIMIT=3000000
BLOCKCHAIN_GAS_PRICE=20000000000
BLOCKCHAIN_TX_TIMEOUT=120

# ==========================================
# LARAVEL REVERB (WEBSOCKETS)
# ==========================================
REVERB_APP_ID=tu-app-id
REVERB_APP_KEY=tu-app-key
REVERB_APP_SECRET=tu-app-secret
REVERB_HOST=api.tudominio.com
REVERB_PORT=8080
REVERB_SCHEME=https

VITE_REVERB_APP_KEY="${REVERB_APP_KEY}"
VITE_REVERB_HOST="${REVERB_HOST}"
VITE_REVERB_PORT="${REVERB_PORT}"
VITE_REVERB_SCHEME="${REVERB_SCHEME}"

# ==========================================
# N8N WORKFLOW ENGINE
# ==========================================
N8N_URL=http://localhost:5678
N8N_WEBHOOK_BASE_URL=https://api.tudominio.com/n8n

# ==========================================
# ML SERVICE (FASTAPI)
# ==========================================
ML_SERVICE_URL=http://localhost:8001

# ==========================================
# SERVICIOS DE IA
# ==========================================
# Groq API
GROQ_API_KEY=tu-groq-api-key

# DeepSeek (alternativa)
DEEPSEEK_API_KEY=tu-deepseek-api-key

# ==========================================
# LOGS Y MONITORING
# ==========================================
LOG_CHANNEL=stack
LOG_STACK=daily
LOG_LEVEL=error
LOG_DEPRECATIONS_CHANNEL=null

# ==========================================
# SEGURIDAD
# ==========================================
SESSION_LIFETIME=120
SESSION_ENCRYPT=true
SESSION_PATH=/
SESSION_DOMAIN=.tudominio.com
SESSION_SECURE_COOKIE=true

SANCTUM_STATEFUL_DOMAINS=tudominio.com,api.tudominio.com,admin.tudominio.com
```

### 3. Preparar Smart Contracts

Si vas a deployar en mainnet o testnet de Ethereum:

```bash
cd backend_smartcontract-main/blockchain-deployment

# Editar truffle-config.js para agregar red de producción
nano truffle-config.js
```

Ejemplo de configuración para Sepolia (testnet):

```javascript
module.exports = {
  networks: {
    // Red de prueba Sepolia
    sepolia: {
      provider: () => new HDWalletProvider(
        'TU_MNEMONIC_DE_12_PALABRAS',
        'https://sepolia.infura.io/v3/TU_INFURA_API_KEY'
      ),
      network_id: 11155111,
      gas: 4500000,
      gasPrice: 10000000000,
      confirmations: 2,
      timeoutBlocks: 200,
      skipDryRun: true
    },

    // Red principal (Mainnet) - CUIDADO: usa ETH real
    mainnet: {
      provider: () => new HDWalletProvider(
        'TU_MNEMONIC_DE_12_PALABRAS',
        'https://mainnet.infura.io/v3/TU_INFURA_API_KEY'
      ),
      network_id: 1,
      gas: 5000000,
      gasPrice: 20000000000,
      confirmations: 2,
      timeoutBlocks: 200,
      skipDryRun: false
    }
  },

  compilers: {
    solc: {
      version: "0.8.10",
      settings: {
        optimizer: {
          enabled: true,
          runs: 200
        },
      }
    },
  }
};
```

**Deploy del contrato:**

```bash
# Para testnet (Sepolia)
truffle migrate --network sepolia

# Para mainnet (PRECAUCIÓN: requiere ETH real)
truffle migrate --network mainnet

# Guardar la dirección del contrato deployado
# La verás en el output como: "RentalContract: 0x..."
```

---

## OPCIÓN A: Deployment con Docker (Recomendado)

### Ventajas de Docker

- ✅ **Portabilidad**: El mismo ambiente en desarrollo, staging y producción
- ✅ **Consistencia**: Elimina el "funciona en mi máquina"
- ✅ **Aislamiento**: Cada servicio en su propio contenedor
- ✅ **Escalabilidad**: Fácil de escalar horizontalmente
- ✅ **Versionado**: Control de versiones de toda la infraestructura
- ✅ **Rollback rápido**: Volver a versión anterior en segundos
- ✅ **Simplificación**: Un comando para levantar todo el sistema

### Arquitectura Docker

```
┌─────────────────────────────────────────────────────────────┐
│                    DIGITALOCEAN DROPLET                      │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Docker Compose Stack                     │  │
│  │                                                        │  │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐     │  │
│  │  │   Nginx    │  │  Laravel   │  │ PostgreSQL │     │  │
│  │  │  (Proxy)   │→ │   App      │→ │     DB     │     │  │
│  │  │   :80/443  │  │   :9000    │  │   :5432    │     │  │
│  │  └────────────┘  └────────────┘  └────────────┘     │  │
│  │         ↓              ↓                               │  │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐     │  │
│  │  │   Queue    │  │   Redis    │  │    n8n     │     │  │
│  │  │  Worker    │  │   :6379    │  │   :5678    │     │  │
│  │  └────────────┘  └────────────┘  └────────────┘     │  │
│  │                                                        │  │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐     │  │
│  │  │  Reverb    │  │  Ganache/  │  │ ML FastAPI │     │  │
│  │  │   :8080    │  │  Ethereum  │  │   :8001    │     │  │
│  │  └────────────┘  │   :7545    │  └────────────┘     │  │
│  │                  └────────────┘                       │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### Paso 1: Crear Archivos Docker

#### 1.1 Dockerfile para Laravel

Crea `backend_smartcontract-main/Dockerfile`:

```dockerfile
FROM php:8.2-fpm

# Argumentos de build
ARG USER_ID=1000
ARG GROUP_ID=1000

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    zip \
    unzip \
    libpq-dev \
    libgmp-dev \
    supervisor \
    nodejs \
    npm \
    && docker-php-ext-configure gd \
    && docker-php-ext-install pdo pdo_mysql pdo_pgsql pgsql mbstring exif pcntl bcmath gd zip gmp intl \
    && pecl install redis \
    && docker-php-ext-enable redis

# Limpiar cache
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Instalar Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Crear usuario para la aplicación
RUN groupadd -g ${GROUP_ID} laravel \
    && useradd -u ${USER_ID} -g laravel -m -s /bin/bash laravel

# Configurar directorio de trabajo
WORKDIR /var/www

# Copiar archivos de la aplicación
COPY --chown=laravel:laravel . /var/www

# Instalar dependencias de PHP
USER laravel
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Instalar dependencias de Node.js
RUN npm install
RUN npm run build

# Ajustar permisos
USER root
RUN chmod -R 755 /var/www/storage /var/www/bootstrap/cache
RUN chown -R laravel:www-data /var/www/storage /var/www/bootstrap/cache

# Configurar Supervisor
COPY docker/supervisor/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Exponer puerto PHP-FPM
EXPOSE 9000

# Cambiar a usuario laravel
USER laravel

# Comando por defecto
CMD ["/usr/bin/supervisord", "-n", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
```

#### 1.2 Dockerfile para ML Service

Crea `ml-reportes-service/Dockerfile`:

```dockerfile
FROM python:3.11-slim

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    libpq-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Configurar directorio de trabajo
WORKDIR /app

# Copiar requirements
COPY requirements.txt .

# Instalar dependencias de Python
RUN pip install --no-cache-dir -r requirements.txt

# Copiar código de la aplicación
COPY . .

# Crear usuario no-root
RUN useradd -m -s /bin/bash mluser && chown -R mluser:mluser /app
USER mluser

# Exponer puerto
EXPOSE 8001

# Comando para ejecutar la aplicación
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8001"]
```

#### 1.3 docker-compose.yml Principal

Crea `docker-compose.yml` en la raíz del proyecto:

```yaml
version: '3.8'

services:
  # =====================================
  # NGINX - Reverse Proxy
  # =====================================
  nginx:
    image: nginx:alpine
    container_name: inmobiliaria-nginx
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./backend_smartcontract-main/public:/var/www/public
      - ./docker/nginx/conf.d:/etc/nginx/conf.d
      - ./docker/nginx/ssl:/etc/nginx/ssl
      - ./docker/logs/nginx:/var/log/nginx
    networks:
      - inmobiliaria-network
    depends_on:
      - app

  # =====================================
  # LARAVEL APPLICATION
  # =====================================
  app:
    build:
      context: ./backend_smartcontract-main
      dockerfile: Dockerfile
    container_name: inmobiliaria-app
    restart: unless-stopped
    working_dir: /var/www
    volumes:
      - ./backend_smartcontract-main:/var/www
      - ./docker/logs/laravel:/var/www/storage/logs
    environment:
      - DB_CONNECTION=pgsql
      - DB_HOST=postgres
      - DB_PORT=5432
      - DB_DATABASE=${DB_DATABASE}
      - DB_USERNAME=${DB_USERNAME}
      - DB_PASSWORD=${DB_PASSWORD}
      - REDIS_HOST=redis
      - REDIS_PORT=6379
      - BLOCKCHAIN_RPC_URL=http://ganache:7545
      - ML_SERVICE_URL=http://ml-service:8001
      - N8N_URL=http://n8n:5678
    networks:
      - inmobiliaria-network
    depends_on:
      - postgres
      - redis
      - ganache

  # =====================================
  # QUEUE WORKER
  # =====================================
  queue-worker:
    build:
      context: ./backend_smartcontract-main
      dockerfile: Dockerfile
    container_name: inmobiliaria-queue-worker
    restart: unless-stopped
    working_dir: /var/www
    command: php artisan queue:work redis --sleep=3 --tries=3 --max-time=3600
    volumes:
      - ./backend_smartcontract-main:/var/www
    environment:
      - DB_CONNECTION=pgsql
      - DB_HOST=postgres
      - DB_PORT=5432
      - DB_DATABASE=${DB_DATABASE}
      - DB_USERNAME=${DB_USERNAME}
      - DB_PASSWORD=${DB_PASSWORD}
      - REDIS_HOST=redis
      - REDIS_PORT=6379
    networks:
      - inmobiliaria-network
    depends_on:
      - app
      - redis

  # =====================================
  # LARAVEL REVERB (WebSockets)
  # =====================================
  reverb:
    build:
      context: ./backend_smartcontract-main
      dockerfile: Dockerfile
    container_name: inmobiliaria-reverb
    restart: unless-stopped
    working_dir: /var/www
    command: php artisan reverb:start --host=0.0.0.0 --port=8080
    ports:
      - "8080:8080"
    volumes:
      - ./backend_smartcontract-main:/var/www
    environment:
      - DB_CONNECTION=pgsql
      - DB_HOST=postgres
      - DB_PORT=5432
      - REDIS_HOST=redis
      - REDIS_PORT=6379
    networks:
      - inmobiliaria-network
    depends_on:
      - app
      - redis

  # =====================================
  # POSTGRESQL DATABASE
  # =====================================
  postgres:
    image: postgres:15-alpine
    container_name: inmobiliaria-postgres
    restart: unless-stopped
    ports:
      - "5432:5432"
    environment:
      POSTGRES_DB: ${DB_DATABASE}
      POSTGRES_USER: ${DB_USERNAME}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres-data:/var/lib/postgresql/data
      - ./docker/postgres/init:/docker-entrypoint-initdb.d
    networks:
      - inmobiliaria-network

  # =====================================
  # REDIS CACHE & QUEUE
  # =====================================
  redis:
    image: redis:7-alpine
    container_name: inmobiliaria-redis
    restart: unless-stopped
    ports:
      - "6379:6379"
    command: redis-server --appendonly yes --requirepass ${REDIS_PASSWORD}
    volumes:
      - redis-data:/data
    networks:
      - inmobiliaria-network

  # =====================================
  # GANACHE (Ethereum Local Blockchain)
  # =====================================
  ganache:
    image: trufflesuite/ganache:latest
    container_name: inmobiliaria-ganache
    restart: unless-stopped
    ports:
      - "7545:7545"
    command:
      - --host=0.0.0.0
      - --port=7545
      - --networkId=5777
      - --gasLimit=6721975
      - --gasPrice=20000000000
      - --accounts=10
      - --defaultBalanceEther=100
      - --mnemonic=your twelve word mnemonic phrase goes here for deterministic accounts
      - --db=/ganache_data
    volumes:
      - ganache-data:/ganache_data
    networks:
      - inmobiliaria-network

  # =====================================
  # N8N WORKFLOW AUTOMATION
  # =====================================
  n8n:
    image: n8nio/n8n:latest
    container_name: inmobiliaria-n8n
    restart: unless-stopped
    ports:
      - "5678:5678"
    environment:
      - N8N_HOST=0.0.0.0
      - N8N_PORT=5678
      - N8N_PROTOCOL=http
      - WEBHOOK_URL=https://api.tudominio.com/n8n
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=${N8N_USER}
      - N8N_BASIC_AUTH_PASSWORD=${N8N_PASSWORD}
      - DB_TYPE=postgresdb
      - DB_POSTGRESDB_HOST=postgres
      - DB_POSTGRESDB_PORT=5432
      - DB_POSTGRESDB_DATABASE=n8n_db
      - DB_POSTGRESDB_USER=${DB_USERNAME}
      - DB_POSTGRESDB_PASSWORD=${DB_PASSWORD}
    volumes:
      - n8n-data:/home/node/.n8n
      - ./n8n-workflows:/workflows
    networks:
      - inmobiliaria-network
    depends_on:
      - postgres

  # =====================================
  # ML SERVICE (FastAPI)
  # =====================================
  ml-service:
    build:
      context: ./ml-reportes-service
      dockerfile: Dockerfile
    container_name: inmobiliaria-ml-service
    restart: unless-stopped
    ports:
      - "8001:8001"
    environment:
      - DATABASE_URL=postgresql://${DB_USERNAME}:${DB_PASSWORD}@postgres:5432/${DB_DATABASE}
    volumes:
      - ./ml-reportes-service:/app
      - ml-models:/app/models
    networks:
      - inmobiliaria-network
    depends_on:
      - postgres

# =====================================
# NETWORKS
# =====================================
networks:
  inmobiliaria-network:
    driver: bridge

# =====================================
# VOLUMES
# =====================================
volumes:
  postgres-data:
    driver: local
  redis-data:
    driver: local
  ganache-data:
    driver: local
  n8n-data:
    driver: local
  ml-models:
    driver: local
```

#### 1.4 Archivo .env.docker

Crea `.env.docker` en la raíz:

```env
# Database
DB_DATABASE=inmobiliaria_db
DB_USERNAME=laravel_user
DB_PASSWORD=secure_password_change_me

# Redis
REDIS_PASSWORD=redis_password_change_me

# n8n
N8N_USER=admin
N8N_PASSWORD=n8n_password_change_me

# App
APP_KEY=base64:GENERAR_CON_php_artisan_key:generate
APP_ENV=production
APP_DEBUG=false
```

#### 1.5 Configuración de Nginx para Docker

Crea `docker/nginx/conf.d/default.conf`:

```nginx
upstream laravel {
    server app:9000;
}

server {
    listen 80;
    server_name _;

    root /var/www/public;
    index index.php index.html;

    client_max_body_size 100M;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        fastcgi_pass laravel;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        include fastcgi_params;
        fastcgi_read_timeout 300;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }

    # WebSocket support (Reverb)
    location /app/ {
        proxy_pass http://reverb:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "Upgrade";
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }

    # n8n webhooks
    location /n8n/ {
        proxy_pass http://n8n:5678/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # ML Service
    location /ml/ {
        proxy_pass http://ml-service:8001/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

#### 1.6 Configuración de Supervisor

Crea `docker/supervisor/supervisord.conf`:

```ini
[supervisord]
nodaemon=true
user=root
logfile=/var/log/supervisor/supervisord.log
pidfile=/var/run/supervisord.pid

[program:php-fpm]
command=/usr/local/sbin/php-fpm -F
stdout_logfile=/dev/stdout
stdout_logfile_maxbytes=0
stderr_logfile=/dev/stderr
stderr_logfile_maxbytes=0
autorestart=true
startretries=0
```

### Paso 2: Preparar el Servidor

```bash
# Conectarse al droplet
ssh root@tu-ip-droplet

# Actualizar sistema
apt update && apt upgrade -y

# Instalar Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh

# Instalar Docker Compose
apt install -y docker-compose-plugin

# Verificar instalación
docker --version
docker compose version

# Habilitar Docker al inicio
systemctl enable docker
systemctl start docker

# Agregar usuario al grupo docker (opcional)
usermod -aG docker $USER
```

### Paso 3: Clonar y Configurar Proyecto

```bash
# Crear directorio para la aplicación
mkdir -p /opt/inmobiliaria
cd /opt/inmobiliaria

# Clonar repositorio
git clone https://github.com/tu-usuario/tu-repo.git .

# O subir archivos
# scp -r tu-proyecto/* root@tu-ip:/opt/inmobiliaria/

# Copiar variables de entorno
cp .env.docker .env

# Editar variables de entorno
nano .env
```

### Paso 4: Build y Deploy

```bash
# Build de las imágenes
docker compose build

# Levantar servicios
docker compose up -d

# Ver estado de los contenedores
docker compose ps

# Ver logs
docker compose logs -f

# Ver logs de un servicio específico
docker compose logs -f app
```

### Paso 5: Inicializar Aplicación

```bash
# Generar key de Laravel
docker compose exec app php artisan key:generate

# Ejecutar migraciones
docker compose exec app php artisan migrate --force

# Ejecutar seeders
docker compose exec app php artisan db:seed --force

# Optimizar
docker compose exec app php artisan optimize
docker compose exec app php artisan config:cache
docker compose exec app php artisan route:cache
docker compose exec app php artisan view:cache

# Crear link de storage
docker compose exec app php artisan storage:link
```

### Paso 6: Deploy de Smart Contracts

```bash
# Entrar al contenedor de la app
docker compose exec app bash

# Navegar a blockchain deployment
cd blockchain-deployment

# Instalar dependencias
npm install

# Deploy de contratos (a Ganache en Docker)
truffle migrate --network development

# O deploy a red externa (Sepolia, Mainnet)
truffle migrate --network sepolia

# Copiar dirección del contrato al .env
# Salir del contenedor
exit

# Actualizar .env con la dirección del contrato
nano backend_smartcontract-main/.env
# BLOCKCHAIN_CONTRACT_ADDRESS=0xDIRECCION_DEL_CONTRATO

# Reiniciar app para recargar configuración
docker compose restart app
```

### Paso 7: Configurar SSL con Let's Encrypt

```bash
# Instalar certbot
apt install -y certbot

# Detener nginx temporalmente
docker compose stop nginx

# Obtener certificados
certbot certonly --standalone \
  -d api.tudominio.com \
  -d admin.tudominio.com \
  --email tu-email@ejemplo.com \
  --agree-tos \
  --non-interactive

# Copiar certificados al directorio de Docker
mkdir -p docker/nginx/ssl
cp /etc/letsencrypt/live/api.tudominio.com/fullchain.pem docker/nginx/ssl/
cp /etc/letsencrypt/live/api.tudominio.com/privkey.pem docker/nginx/ssl/

# Actualizar configuración de Nginx para HTTPS
nano docker/nginx/conf.d/default.conf
```

Agregar configuración HTTPS:

```nginx
server {
    listen 443 ssl http2;
    server_name api.tudominio.com;

    ssl_certificate /etc/nginx/ssl/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/privkey.pem;

    # Resto de configuración igual que el server block anterior
    # ...
}

server {
    listen 80;
    server_name api.tudominio.com;
    return 301 https://$server_name$request_uri;
}
```

```bash
# Reiniciar nginx
docker compose up -d nginx
```

### Paso 8: Comandos Útiles de Docker

```bash
# Ver todos los contenedores
docker compose ps

# Ver logs de todos los servicios
docker compose logs -f

# Ver logs de un servicio específico
docker compose logs -f app

# Reiniciar un servicio
docker compose restart app

# Detener todos los servicios
docker compose down

# Detener y eliminar volúmenes (CUIDADO: borra datos)
docker compose down -v

# Ejecutar comando en contenedor
docker compose exec app php artisan migrate

# Entrar a shell de contenedor
docker compose exec app bash
docker compose exec postgres psql -U laravel_user -d inmobiliaria_db

# Ver uso de recursos
docker stats

# Limpiar imágenes no usadas
docker system prune -a

# Rebuild de un servicio específico
docker compose build --no-cache app
docker compose up -d app
```

### Paso 9: Actualizar la Aplicación (Deploy Continuo)

```bash
# Pull del último código
cd /opt/inmobiliaria
git pull origin main

# Rebuild y restart (sin downtime significativo)
docker compose build app
docker compose up -d --no-deps app

# Ejecutar migraciones si hay cambios
docker compose exec app php artisan migrate --force

# Limpiar y optimizar
docker compose exec app php artisan optimize:clear
docker compose exec app php artisan optimize

# Reiniciar workers para cargar nuevo código
docker compose restart queue-worker reverb
```

### Paso 10: Monitoreo de Contenedores

#### Healthchecks en docker-compose.yml

Agregar a cada servicio:

```yaml
  app:
    # ... configuración anterior
    healthcheck:
      test: ["CMD", "php", "artisan", "health:check"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s

  postgres:
    # ... configuración anterior
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USERNAME}"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    # ... configuración anterior
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 3s
      retries: 3
```

#### Script de monitoreo

Crea `docker/scripts/monitor.sh`:

```bash
#!/bin/bash

echo "=== DOCKER CONTAINERS STATUS ==="
docker compose ps

echo -e "\n=== RESOURCE USAGE ==="
docker stats --no-stream

echo -e "\n=== DISK USAGE ==="
docker system df

echo -e "\n=== CONTAINER LOGS (LAST 20 LINES) ==="
for service in app queue-worker reverb postgres redis ganache n8n ml-service; do
    echo -e "\n--- $service ---"
    docker compose logs --tail=20 $service
done
```

```bash
chmod +x docker/scripts/monitor.sh
```

### Paso 11: Backup con Docker

Crea `docker/scripts/backup.sh`:

```bash
#!/bin/bash

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/opt/inmobiliaria/backups"
mkdir -p $BACKUP_DIR

echo "Starting backup at $(date)"

# Backup de PostgreSQL
echo "Backing up database..."
docker compose exec -T postgres pg_dump -U laravel_user inmobiliaria_db > \
  $BACKUP_DIR/db_$DATE.sql

# Backup de volúmenes Docker
echo "Backing up volumes..."
docker run --rm \
  -v inmobiliaria_postgres-data:/data \
  -v $BACKUP_DIR:/backup \
  alpine tar czf /backup/postgres-volume_$DATE.tar.gz /data

docker run --rm \
  -v inmobiliaria_redis-data:/data \
  -v $BACKUP_DIR:/backup \
  alpine tar czf /backup/redis-volume_$DATE.tar.gz /data

# Backup de archivos de storage de Laravel
echo "Backing up storage files..."
docker compose exec -T app tar czf - storage | cat > $BACKUP_DIR/storage_$DATE.tar.gz

# Comprimir y cifrar (opcional)
echo "Compressing backups..."
tar czf $BACKUP_DIR/full_backup_$DATE.tar.gz $BACKUP_DIR/*_$DATE.*

# Limpiar backups antiguos (más de 7 días)
echo "Cleaning old backups..."
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup completed at $(date)"
```

```bash
chmod +x docker/scripts/backup.sh

# Agregar a cron (diario a las 2 AM)
crontab -e
```

```cron
0 2 * * * /opt/inmobiliaria/docker/scripts/backup.sh >> /var/log/backup.log 2>&1
```

### Paso 12: Estructura de Directorios Final

```
/opt/inmobiliaria/
├── backend_smartcontract-main/
│   ├── Dockerfile
│   ├── .env
│   └── ... (código Laravel)
├── ml-reportes-service/
│   ├── Dockerfile
│   ├── requirements.txt
│   └── app/
├── n8n-workflows/
│   └── *.json
├── docker/
│   ├── nginx/
│   │   ├── conf.d/
│   │   │   └── default.conf
│   │   └── ssl/
│   │       ├── fullchain.pem
│   │       └── privkey.pem
│   ├── supervisor/
│   │   └── supervisord.conf
│   ├── postgres/
│   │   └── init/
│   └── scripts/
│       ├── monitor.sh
│       └── backup.sh
├── docker-compose.yml
├── .env.docker
└── backups/
```

### Ventajas de este Setup con Docker

1. **Un comando para todo**: `docker compose up -d`
2. **Aislamiento completo**: Cada servicio en su contenedor
3. **Fácil rollback**: Cambiar a versión anterior del código
4. **Portabilidad**: Mismo setup en cualquier servidor
5. **Escalabilidad**: Fácil agregar más workers o servicios
6. **Desarrollo local idéntico**: Mismo docker-compose en local
7. **CI/CD simplificado**: Integración con GitHub Actions, GitLab CI

### Limitaciones y Consideraciones

- **Recursos**: Docker agrega overhead (~500MB de RAM extra)
- **Networking**: Configurar correctamente network mode
- **Persistencia**: Usar volumes para datos importantes
- **Logs**: Implementar log rotation para evitar disco lleno
- **Seguridad**: No exponer puertos innecesarios

---

## OPCIÓN B: Deployment Tradicional

Si prefieres deployment tradicional sin Docker, continúa con esta sección.

### Paso 1: Crear Droplet

1. Ingresa a tu cuenta de DigitalOcean
2. Click en "Create" → "Droplets"
3. Selecciona:
   - **Region**: Closest to your users (ejemplo: New York)
   - **Image**: Ubuntu 22.04 LTS
   - **Size**: General Purpose - 4 GB RAM / 2 vCPUs ($24/mo)
   - **Authentication**: SSH Key (recomendado) o Password
   - **Hostname**: inmobiliaria-api-prod

4. Click "Create Droplet"

### Paso 2: Configuración Inicial del Servidor

Conéctate al droplet:

```bash
ssh root@tu-ip-del-droplet
```

#### Actualizar sistema

```bash
apt update && apt upgrade -y
```

#### Instalar requisitos básicos

```bash
# Instalar software necesario
apt install -y \
  software-properties-common \
  curl \
  wget \
  git \
  unzip \
  supervisor \
  nginx \
  ufw

# Agregar repositorio de PHP 8.2
add-apt-repository ppa:ondrej/php -y
apt update

# Instalar PHP 8.2 y extensiones necesarias
apt install -y \
  php8.2-fpm \
  php8.2-cli \
  php8.2-common \
  php8.2-mysql \
  php8.2-pgsql \
  php8.2-sqlite3 \
  php8.2-zip \
  php8.2-gd \
  php8.2-mbstring \
  php8.2-curl \
  php8.2-xml \
  php8.2-bcmath \
  php8.2-gmp \
  php8.2-intl \
  php8.2-redis

# Verificar versión de PHP
php -v
```

#### Instalar Composer

```bash
curl -sS https://getcomposer.org/installer | php
mv composer.phar /usr/local/bin/composer
chmod +x /usr/local/bin/composer
composer --version
```

#### Instalar Node.js y npm

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs
node --version
npm --version
```

#### Instalar PostgreSQL Client

```bash
apt install -y postgresql-client
```

#### Instalar Redis (si no usas Managed Redis)

```bash
apt install -y redis-server
systemctl enable redis-server
systemctl start redis-server
```

### Paso 3: Configurar Firewall

```bash
# Permitir SSH, HTTP, HTTPS
ufw allow OpenSSH
ufw allow 'Nginx Full'

# Permitir Reverb WebSocket
ufw allow 8080/tcp

# Habilitar firewall
ufw --force enable
ufw status
```

### Paso 4: Crear Usuario para la Aplicación

```bash
# Crear usuario
adduser laravel --disabled-password --gecos ""

# Agregar al grupo www-data
usermod -aG www-data laravel

# Cambiar a usuario laravel
su - laravel
```

### Paso 5: Clonar el Repositorio

```bash
# Como usuario laravel
cd /home/laravel

# Clonar tu repositorio (ajusta la URL)
git clone https://github.com/tu-usuario/tu-repo.git inmobiliaria
cd inmobiliaria/backend_smartcontract-main

# O si tienes el código comprimido
# scp tu-proyecto.zip root@tu-ip:/home/laravel/
# unzip tu-proyecto.zip
```

---

## Configuración de Base de Datos

### Opción A: Usar Managed Database de DigitalOcean (Recomendado)

1. En el panel de DigitalOcean, ve a "Databases"
2. Click "Create Database Cluster"
3. Selecciona:
   - **Engine**: PostgreSQL 15
   - **Plan**: Basic - 1 GB RAM ($15/mo)
   - **Region**: Same as your droplet
   - **Database name**: inmobiliaria-db

4. Una vez creado, agrega tu droplet a la lista de "Trusted Sources"
5. Copia las credenciales de conexión

6. Crear base de datos:

```bash
# Conectarse a la base de datos
psql -h tu-database-do-user-XXXXX-0.db.ondigitalocean.com \
     -U doadmin \
     -p 25060 \
     -d defaultdb

# Crear base de datos
CREATE DATABASE inmobiliaria_db;

# Salir
\q
```

### Opción B: Instalar PostgreSQL en el Droplet

```bash
# Como root
apt install -y postgresql postgresql-contrib

# Iniciar servicio
systemctl start postgresql
systemctl enable postgresql

# Configurar PostgreSQL
sudo -u postgres psql

# En el prompt de PostgreSQL:
CREATE DATABASE inmobiliaria_db;
CREATE USER laravel_user WITH PASSWORD 'tu-password-seguro';
GRANT ALL PRIVILEGES ON DATABASE inmobiliaria_db TO laravel_user;
\q
```

Editar `/etc/postgresql/14/main/postgresql.conf`:

```bash
listen_addresses = 'localhost'
```

Reiniciar:

```bash
systemctl restart postgresql
```

---

## Configuración de Blockchain

### Opción A: Usar Infura o Alchemy (Recomendado para producción)

1. **Crear cuenta en Infura**: https://infura.io
2. Crear un nuevo proyecto
3. Copiar el endpoint:
   - Mainnet: `https://mainnet.infura.io/v3/TU_API_KEY`
   - Sepolia: `https://sepolia.infura.io/v3/TU_API_KEY`

4. Configurar en `.env`:

```env
BLOCKCHAIN_RPC_URL=https://sepolia.infura.io/v3/TU_API_KEY
BLOCKCHAIN_CHAIN_ID=11155111
```

### Opción B: Instalar Ganache en el Servidor (Solo desarrollo)

```bash
# Instalar Ganache CLI
npm install -g ganache

# Crear script para ejecutar Ganache
nano /home/laravel/ganache-start.sh
```

Contenido del script:

```bash
#!/bin/bash
ganache \
  --host 127.0.0.1 \
  --port 7545 \
  --networkId 5777 \
  --gasLimit 6721975 \
  --gasPrice 20000000000 \
  --accounts 10 \
  --defaultBalanceEther 100 \
  --mnemonic "tu mnemonic de 12 palabras para ganache" \
  --db /home/laravel/ganache-db
```

```bash
chmod +x /home/laravel/ganache-start.sh
```

Crear servicio systemd:

```bash
# Como root
nano /etc/systemd/system/ganache.service
```

```ini
[Unit]
Description=Ganache Ethereum Local Node
After=network.target

[Service]
Type=simple
User=laravel
WorkingDirectory=/home/laravel
ExecStart=/home/laravel/ganache-start.sh
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
systemctl daemon-reload
systemctl enable ganache
systemctl start ganache
systemctl status ganache
```

### Deployar Smart Contracts

```bash
# Como usuario laravel
cd /home/laravel/inmobiliaria/backend_smartcontract-main/blockchain-deployment

# Instalar dependencias
npm install

# Deploy a red de prueba
truffle migrate --network sepolia

# Guardar la dirección del contrato
# Ejemplo output:
# RentalContract: 0x1234567890abcdef1234567890abcdef12345678

# Copiar a .env:
# BLOCKCHAIN_CONTRACT_ADDRESS=0x1234567890abcdef1234567890abcdef12345678
```

---

## Configuración de Servicios Externos

### 1. n8n (Workflow Automation)

```bash
# Como root
npm install -g n8n

# Crear directorio para datos
mkdir -p /home/laravel/.n8n
chown -R laravel:laravel /home/laravel/.n8n

# Crear servicio systemd
nano /etc/systemd/system/n8n.service
```

```ini
[Unit]
Description=n8n Workflow Automation
After=network.target

[Service]
Type=simple
User=laravel
Environment="N8N_HOST=0.0.0.0"
Environment="N8N_PORT=5678"
Environment="N8N_PROTOCOL=http"
Environment="WEBHOOK_URL=https://api.tudominio.com/n8n"
Environment="N8N_BASIC_AUTH_ACTIVE=true"
Environment="N8N_BASIC_AUTH_USER=admin"
Environment="N8N_BASIC_AUTH_PASSWORD=tu-password-seguro"
WorkingDirectory=/home/laravel
ExecStart=/usr/bin/n8n
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
systemctl daemon-reload
systemctl enable n8n
systemctl start n8n
systemctl status n8n
```

**Importar workflows:**

1. Accede a `http://tu-ip:5678`
2. Importa el archivo: `n8n-workflows/chat-reportes-agente-ia-CON-ML.json`
3. Configura las API keys (Groq, DeepSeek)
4. Activa el workflow

### 2. ML Service (FastAPI)

```bash
# Como usuario laravel
cd /home/laravel

# Verificar si existe el directorio
ls inmobiliaria/ml-reportes-service/

# Si no existe, crearlo
mkdir -p inmobiliaria/ml-reportes-service
cd inmobiliaria/ml-reportes-service

# Instalar Python y virtualenv
sudo apt install -y python3 python3-pip python3-venv

# Crear entorno virtual
python3 -m venv venv
source venv/bin/activate

# Instalar dependencias (si tienes requirements.txt)
pip install fastapi uvicorn scikit-learn pandas numpy joblib sqlalchemy psycopg2-binary

# Crear estructura básica si no existe
mkdir -p app
```

Crear archivo `app/main.py`:

```python
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(title="ML Reportes Service")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"status": "ok", "service": "ML Reportes"}

@app.post("/predict/ingresos")
async def predict_ingresos(data: dict):
    # Tu lógica de predicción
    return {"prediction": "example"}
```

Crear servicio systemd:

```bash
# Como root
nano /etc/systemd/system/ml-service.service
```

```ini
[Unit]
Description=ML Reportes FastAPI Service
After=network.target

[Service]
Type=simple
User=laravel
WorkingDirectory=/home/laravel/inmobiliaria/ml-reportes-service
Environment="PATH=/home/laravel/inmobiliaria/ml-reportes-service/venv/bin"
ExecStart=/home/laravel/inmobiliaria/ml-reportes-service/venv/bin/uvicorn app.main:app --host 0.0.0.0 --port 8001
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
systemctl daemon-reload
systemctl enable ml-service
systemctl start ml-service
systemctl status ml-service
```

---

## Deployment del Backend Laravel

### Paso 1: Configurar Aplicación

```bash
# Como usuario laravel
cd /home/laravel/inmobiliaria/backend_smartcontract-main

# Copiar archivo de producción
cp .env.production .env

# Editar variables de entorno
nano .env

# Instalar dependencias de producción
composer install --no-dev --optimize-autoloader

# Generar key de aplicación (si no existe)
php artisan key:generate

# Optimizar configuración
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Migrar base de datos
php artisan migrate --force

# Ejecutar seeders (si es necesario)
php artisan db:seed --force

# Crear storage links
php artisan storage:link

# Ajustar permisos
chmod -R 755 storage bootstrap/cache
chown -R laravel:www-data storage bootstrap/cache
```

### Paso 2: Configurar Nginx

```bash
# Como root
nano /etc/nginx/sites-available/inmobiliaria-api
```

Contenido:

```nginx
server {
    listen 80;
    server_name api.tudominio.com;

    root /home/laravel/inmobiliaria/backend_smartcontract-main/public;
    index index.php index.html;

    # Logs
    access_log /var/log/nginx/inmobiliaria-access.log;
    error_log /var/log/nginx/inmobiliaria-error.log;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Max upload size
    client_max_body_size 100M;

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php8.2-fpm.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        include fastcgi_params;
        fastcgi_read_timeout 300;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }

    # WebSocket support (Reverb)
    location /app/ {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "Upgrade";
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }

    # n8n webhooks
    location /n8n/ {
        proxy_pass http://127.0.0.1:5678/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

Habilitar sitio:

```bash
ln -s /etc/nginx/sites-available/inmobiliaria-api /etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
```

### Paso 3: Configurar PHP-FPM

```bash
# Editar configuración de pool
nano /etc/php/8.2/fpm/pool.d/www.conf
```

Ajustar:

```ini
user = laravel
group = www-data
listen.owner = laravel
listen.group = www-data
pm = dynamic
pm.max_children = 50
pm.start_servers = 10
pm.min_spare_servers = 5
pm.max_spare_servers = 20
```

```bash
# Editar php.ini
nano /etc/php/8.2/fpm/php.ini
```

Ajustar:

```ini
memory_limit = 512M
upload_max_filesize = 100M
post_max_size = 100M
max_execution_time = 300
```

```bash
# Reiniciar PHP-FPM
systemctl restart php8.2-fpm
```

### Paso 4: Configurar Queues y Reverb con Supervisor

```bash
# Como root
nano /etc/supervisor/conf.d/inmobiliaria-workers.conf
```

Contenido:

```ini
; Laravel Queue Worker
[program:inmobiliaria-queue-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /home/laravel/inmobiliaria/backend_smartcontract-main/artisan queue:work redis --sleep=3 --tries=3 --max-time=3600
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=laravel
numprocs=4
redirect_stderr=true
stdout_logfile=/home/laravel/inmobiliaria/backend_smartcontract-main/storage/logs/queue-worker.log
stopwaitsecs=3600

; Laravel Reverb WebSocket Server
[program:inmobiliaria-reverb]
command=php /home/laravel/inmobiliaria/backend_smartcontract-main/artisan reverb:start --host=0.0.0.0 --port=8080
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=laravel
redirect_stderr=true
stdout_logfile=/home/laravel/inmobiliaria/backend_smartcontract-main/storage/logs/reverb.log
```

```bash
# Recargar configuración
supervisorctl reread
supervisorctl update
supervisorctl start all
supervisorctl status
```

### Paso 5: Configurar Cron para Tareas Programadas

```bash
# Como usuario laravel
crontab -e
```

Agregar:

```cron
* * * * * cd /home/laravel/inmobiliaria/backend_smartcontract-main && php artisan schedule:run >> /dev/null 2>&1
```

---

## Deployment del Frontend Mobile (Flutter)

### Para Android

```bash
# En tu máquina local (no en el servidor)
cd contract_smart-main

# Actualizar configuración de producción
# Editar lib/config/api_config.dart
```

```dart
class ApiConfig {
  static const String baseUrl = 'https://api.tudominio.com';
  static const String wsUrl = 'wss://api.tudominio.com/app';
  static const String n8nWebhookUrl = 'https://api.tudominio.com/n8n/webhook';
}
```

```bash
# Build de producción
flutter build apk --release
# O para App Bundle (Google Play)
flutter build appbundle --release

# Los archivos estarán en:
# build/app/outputs/flutter-apk/app-release.apk
# build/app/outputs/bundle/release/app-release.aab
```

### Para iOS

```bash
flutter build ios --release

# Abrir en Xcode para firmar y subir a App Store
open ios/Runner.xcworkspace
```

### Para Web (Admin Panel)

Si quieres servir el admin web:

```bash
flutter build web --release

# Copiar al servidor
scp -r build/web/* root@tu-ip:/var/www/admin-inmobiliaria/
```

Configurar Nginx para admin:

```nginx
server {
    listen 80;
    server_name admin.tudominio.com;

    root /var/www/admin-inmobiliaria;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

---

## Configuración de Dominios y SSL

### Paso 1: Configurar DNS

En tu proveedor de dominios (NameCheap, GoDaddy, etc.):

```
A Record:  api.tudominio.com   →   TU_IP_DROPLET
A Record:  admin.tudominio.com →   TU_IP_DROPLET
```

### Paso 2: Instalar Certbot (Let's Encrypt)

```bash
# Como root
apt install -y certbot python3-certbot-nginx

# Obtener certificados SSL
certbot --nginx -d api.tudominio.com -d admin.tudominio.com

# Renovación automática
certbot renew --dry-run

# Agregar cron para renovación
echo "0 12 * * * /usr/bin/certbot renew --quiet" | crontab -
```

Certbot configurará automáticamente Nginx para HTTPS.

---

## Monitoreo y Mantenimiento

### 1. Logs Importantes

```bash
# Logs de Laravel
tail -f /home/laravel/inmobiliaria/backend_smartcontract-main/storage/logs/laravel.log

# Logs de Nginx
tail -f /var/log/nginx/inmobiliaria-error.log

# Logs de Queue Workers
tail -f /home/laravel/inmobiliaria/backend_smartcontract-main/storage/logs/queue-worker.log

# Logs de Reverb
tail -f /home/laravel/inmobiliaria/backend_smartcontract-main/storage/logs/reverb.log

# Logs del sistema
tail -f /var/log/syslog
```

### 2. Comandos de Mantenimiento

```bash
# Limpiar caché
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear

# Optimizar
php artisan optimize
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Reiniciar workers
supervisorctl restart inmobiliaria-queue-worker:*
supervisorctl restart inmobiliaria-reverb
```

### 3. Backup Automático

```bash
# Crear script de backup
nano /home/laravel/backup-inmobiliaria.sh
```

```bash
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/home/laravel/backups"
APP_DIR="/home/laravel/inmobiliaria/backend_smartcontract-main"

mkdir -p $BACKUP_DIR

# Backup de base de datos
pg_dump -h tu-db-host -U doadmin -d inmobiliaria_db > $BACKUP_DIR/db_$DATE.sql

# Backup de archivos
tar -czf $BACKUP_DIR/files_$DATE.tar.gz $APP_DIR/storage

# Mantener solo últimos 7 días
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

# Subir a Spaces (opcional)
s3cmd put $BACKUP_DIR/db_$DATE.sql s3://tu-bucket/backups/
s3cmd put $BACKUP_DIR/files_$DATE.tar.gz s3://tu-bucket/backups/
```

```bash
chmod +x /home/laravel/backup-inmobiliaria.sh

# Agregar a cron (diario a las 2 AM)
crontab -e
```

```cron
0 2 * * * /home/laravel/backup-inmobiliaria.sh
```

### 4. Monitoreo con Uptime Robot

1. Crea cuenta en https://uptimerobot.com (gratis)
2. Agrega monitor HTTP(S) para `https://api.tudominio.com/api/health`
3. Configura alertas por email

Crear endpoint de health en Laravel:

```php
// routes/api.php
Route::get('/health', function () {
    return response()->json([
        'status' => 'ok',
        'timestamp' => now(),
        'services' => [
            'database' => DB::connection()->getPdo() ? 'ok' : 'error',
            'redis' => Redis::connection()->ping() ? 'ok' : 'error',
        ]
    ]);
});
```

---

## Troubleshooting

### Error: "500 Internal Server Error"

```bash
# Verificar logs
tail -50 /home/laravel/inmobiliaria/backend_smartcontract-main/storage/logs/laravel.log
tail -50 /var/log/nginx/inmobiliaria-error.log

# Verificar permisos
cd /home/laravel/inmobiliaria/backend_smartcontract-main
chmod -R 755 storage bootstrap/cache
chown -R laravel:www-data storage bootstrap/cache

# Limpiar caché
php artisan cache:clear
php artisan config:clear
php artisan view:clear
```

### Error: "Connection refused" a base de datos

```bash
# Verificar conexión
psql -h tu-db-host -U doadmin -d inmobiliaria_db

# Verificar .env
cat .env | grep DB_

# Limpiar configuración en caché
php artisan config:clear
```

### Error: Workers no procesan jobs

```bash
# Verificar estado de supervisor
supervisorctl status

# Ver logs
tail -f storage/logs/queue-worker.log

# Reiniciar workers
supervisorctl restart inmobiliaria-queue-worker:*

# Ver colas
php artisan queue:work --once
```

### Error: "Cannot connect to blockchain"

```bash
# Verificar conectividad
curl -X POST -H "Content-Type: application/json" \
  --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' \
  TU_BLOCKCHAIN_RPC_URL

# Verificar configuración
cat .env | grep BLOCKCHAIN_

# Test desde Laravel
php artisan tinker
>>> app('App\Services\Blockchain\BlockchainService')->checkConnection();
```

### Error: SSL certificate issues

```bash
# Verificar certificados
certbot certificates

# Renovar manualmente
certbot renew

# Recargar Nginx
nginx -t && systemctl reload nginx
```

### Error: Out of memory

```bash
# Verificar uso de memoria
free -m

# Ver procesos
top
htop

# Reiniciar servicios pesados
systemctl restart php8.2-fpm
supervisorctl restart all
```

### Logs de diagnóstico completo

```bash
# Script de diagnóstico
cat > /home/laravel/diagnostico.sh << 'EOF'
#!/bin/bash
echo "=== SYSTEM INFO ==="
uname -a
df -h
free -m

echo -e "\n=== SERVICES STATUS ==="
systemctl status nginx --no-pager
systemctl status php8.2-fpm --no-pager
systemctl status postgresql --no-pager
systemctl status redis-server --no-pager
supervisorctl status

echo -e "\n=== LAST 20 LARAVEL ERRORS ==="
tail -20 /home/laravel/inmobiliaria/backend_smartcontract-main/storage/logs/laravel.log

echo -e "\n=== LAST 20 NGINX ERRORS ==="
tail -20 /var/log/nginx/inmobiliaria-error.log

echo -e "\n=== PHP VERSION ==="
php -v

echo -e "\n=== COMPOSER PACKAGES ==="
cd /home/laravel/inmobiliaria/backend_smartcontract-main
composer show
EOF

chmod +x /home/laravel/diagnostico.sh
/home/laravel/diagnostico.sh
```

---

## Checklist de Deployment

### Pre-Deployment

- [ ] Código en producción está testeado
- [ ] Variables de entorno configuradas
- [ ] Base de datos creada en DigitalOcean
- [ ] Dominios apuntando al servidor
- [ ] Smart contracts deployados en blockchain
- [ ] API keys de servicios externos obtenidas
- [ ] Backups configurados

### Durante Deployment

- [ ] Droplet creado y configurado
- [ ] PHP 8.2 y extensiones instaladas
- [ ] Nginx configurado
- [ ] PostgreSQL conectado
- [ ] Redis funcionando
- [ ] Código clonado y dependencias instaladas
- [ ] Migraciones ejecutadas
- [ ] Supervisor configurado (queues + reverb)
- [ ] n8n instalado y workflows importados
- [ ] ML Service corriendo
- [ ] SSL/HTTPS configurado
- [ ] Firewall configurado

### Post-Deployment

- [ ] Sitio accesible vía HTTPS
- [ ] API responde correctamente
- [ ] WebSockets funcionando
- [ ] Queues procesando jobs
- [ ] Blockchain conectado
- [ ] n8n workflows activos
- [ ] ML predictions funcionando
- [ ] Logs monitoreándose
- [ ] Backups automáticos programados
- [ ] Monitoreo de uptime configurado

---

## Costos Estimados Mensuales (DigitalOcean)

| Servicio | Plan | Costo |
|----------|------|-------|
| Droplet (4GB RAM) | General Purpose | $24/mes |
| PostgreSQL Managed | Basic (1GB) | $15/mes |
| Redis Managed | Basic (1GB) | $15/mes |
| Spaces (250GB) | Storage | $5/mes |
| Backups automáticos | 20% del droplet | $5/mes |
| Dominio | Anual | $12/año |
| **Total** | | **~$65/mes** |

**Alternativa económica** (sin managed services):
- Droplet 4GB + todo instalado localmente: **~$24-30/mes**

---

## Recursos Adicionales

### Documentación

- Laravel: https://laravel.com/docs
- DigitalOcean: https://docs.digitalocean.com
- Nginx: https://nginx.org/en/docs/
- PostgreSQL: https://www.postgresql.org/docs/
- Web3.php: https://github.com/web3p/web3.php
- Truffle: https://trufflesuite.com/docs/
- n8n: https://docs.n8n.io/

### Comunidades

- Laravel Discord: https://discord.gg/laravel
- DigitalOcean Community: https://www.digitalocean.com/community
- Ethereum Stack Exchange: https://ethereum.stackexchange.com/

### Herramientas Útiles

- Laravel Forge (deployment automatizado): https://forge.laravel.com
- Ploi (alternativa a Forge): https://ploi.io
- Laravel Envoyer (zero-downtime deployment): https://envoyer.io

---

## Soporte y Contacto

Para problemas específicos del deployment:

1. Revisa los logs detallados
2. Ejecuta el script de diagnóstico
3. Consulta la sección de Troubleshooting
4. Busca en la documentación oficial
5. Pregunta en las comunidades mencionadas

---

**Última actualización**: Noviembre 2025
**Versión**: 1.0
**Autor**: Sistema de documentación automática

---

¡Tu sistema inmobiliario con blockchain está listo para producción! 🚀
