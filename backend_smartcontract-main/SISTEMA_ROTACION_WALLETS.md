# Sistema de Rotación de Wallets

## Concepto

El sistema está diseñado para soportar **1000+ usuarios registrados** pero solo asignar wallets a usuarios **activos**.

## Funcionamiento Actual

### 1. Wallets Disponibles
- Configuradas en `config/blockchain.php`
- Total: **10 wallets** de Ganache con fondos (100 ETH cada una)

### 2. Asignación de Wallets

**Al registrar un usuario nuevo o cuando necesita una wallet:**

```php
// En WalletService::assignWalletToUser()

if (config('blockchain.mode') === 'ganache') {
    $ganacheWallets = config('blockchain.ganache_wallets', []);

    foreach ($ganacheWallets as $ganacheWallet) {
        // Buscar wallet NO asignada a ningún usuario
        $existingUser = User::where('wallet_address', $ganacheWallet['address'])->first();

        if (!$existingUser) {
            // ✓ Esta wallet está disponible, asignarla
            $user->wallet_address = $ganacheWallet['address'];
            $user->wallet_private_key = $ganacheWallet['private_key'];
            $user->save();
            break;
        }
    }
}
```

### 3. Escenarios de Uso

#### Escenario A: Primeros 10 Usuarios
```
Usuario 1  → Wallet 1 (100 ETH)
Usuario 2  → Wallet 2 (100 ETH)
Usuario 3  → Wallet 3 (100 ETH)
...
Usuario 10 → Wallet 10 (100 ETH)
```

✅ **Todos tienen wallets con fondos**

#### Escenario B: Usuario 11 se registra
```
Usuario 11 → ⚠️ NO HAY WALLETS DISPONIBLES
```

El sistema genera una wallet nueva sin fondos (comportamiento actual).

**Advertencia en logs:**
```
All Ganache wallets are assigned, generating new wallet (will need manual funding)
```

## Soluciones para 1000+ Usuarios

### Opción 1: Wallets Persistentes (Actual)

**Descripción:** Cada usuario tiene su wallet permanentemente asignada.

**Ventajas:**
- Simple de implementar (ya está implementado)
- Cada usuario siempre tiene la misma dirección
- Fácil de auditar y rastrear

**Desventajas:**
- Solo soporta 10 usuarios activos con fondos
- Usuario 11+ necesita fondos manuales

**Ideal para tu caso de uso:**
✅ **SÍ** - Solo necesitas 2 usuarios activos para la demo (propietario + cliente)

### Opción 2: Wallets Temporales (Rotación por Sesión)

**Descripción:** Las wallets se asignan al iniciar sesión y se liberan al cerrar sesión.

**Ventajas:**
- Soporta 1000+ usuarios registrados
- Solo 10 pueden estar activos simultáneamente
- Reutiliza wallets automáticamente

**Desventajas:**
- Más complejo de implementar
- Requiere gestión de sesiones
- El usuario cambia de dirección cada vez que se loguea

**Ideal para:**
- Sistemas con muchos usuarios pero pocos activos simultáneamente
- No aplicable para blockchain (las direcciones deben ser permanentes)

### Opción 3: Wallet Pool con Transacciones desde Backend

**Descripción:** Los usuarios no tienen wallets propias. El backend firma todas las transacciones.

**Ventajas:**
- Soporta usuarios ilimitados
- No necesita asignar wallets individuales

**Desventajas:**
- Cambia completamente la arquitectura
- Los usuarios no controlan sus propios fondos
- No es verdadera descentralización

## Recomendación para tu Proyecto

### Sistema Actual (Recomendado) ✅

Para tu caso de uso específico:
- **Demo con 2 usuarios activos** (propietario + cliente)
- **1000+ usuarios registrados** en la base de datos
- Solo los 2 usuarios de demo necesitan wallets con fondos

**Configuración Recomendada:**

1. **Configurar 10 wallets de Ganache** (como respaldo)

2. **Asignar manualmente las wallets a tus 2 usuarios de demo:**

```sql
-- Usuario Propietario (Angela)
UPDATE users
SET wallet_address = '0xWALLET_1_DE_GANACHE',
    wallet_private_key = 'PRIVATE_KEY_1'
WHERE id = 1;

-- Usuario Cliente (Test User 2 o Camila)
UPDATE users
SET wallet_address = '0xWALLET_2_DE_GANACHE',
    wallet_private_key = 'PRIVATE_KEY_2'
WHERE id = 3;
```

3. **Los otros 998 usuarios** pueden:
   - No tener wallet (NULL)
   - Tener wallets generadas sin fondos (solo para demostración)

### Script para Configurar Demo

He creado un script adicional para esto:

```php
// setup_demo_users.php
<?php

require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

$ganacheWallets = config('blockchain.ganache_wallets');

// Asignar Wallet 1 al propietario
$propietario = App\Models\User::find(1); // Angela
if ($propietario) {
    $propietario->wallet_address = $ganacheWallets[0]['address'];
    $propietario->wallet_private_key = str_replace('0x', '', $ganacheWallets[0]['private_key']);
    $propietario->save();
    echo "✓ Propietario configurado con Wallet 1\n";
}

// Asignar Wallet 2 al cliente
$cliente = App\Models\User::find(3); // Test User 2
if ($cliente) {
    $cliente->wallet_address = $ganacheWallets[1]['address'];
    $cliente->wallet_private_key = str_replace('0x', '', $ganacheWallets[1]['private_key']);
    $cliente->save();
    echo "✓ Cliente configurado con Wallet 2\n";
}

echo "\n=== DEMO LISTA ===\n";
```

## Limitaciones y Consideraciones

### Limitación Actual: 10 Usuarios Activos Máximo

Si en el futuro necesitas más de 10 usuarios activos:

1. **Agregar más cuentas a Ganache:**
   - Ganache permite hasta 100 cuentas por defecto
   - Edita `ganache_wallets` en `config/blockchain.php`

2. **Usar múltiples instancias de Ganache:**
   - No recomendado (complejidad alta)

3. **Migrar a testnet real:**
   - Sepolia, Goerli, etc.
   - Requiere faucets para obtener fondos

## Próximos Pasos

1. ✅ Configurar las 10 wallets reales de Ganache en `blockchain.php`
2. ✅ Ejecutar `php check_balances.php` para verificar fondos
3. ✅ Ejecutar `php update_wallets.php` para asignar wallets a usuarios
4. ✅ Probar creación de contrato en Flutter
5. ✅ Demo funcional con propietario y cliente

## Resumen Técnico

**Estado Actual:**
```
Usuarios Registrados: 3
Usuarios con Wallet: 3
Usuarios con Fondos: 0 ❌

Wallets Configuradas: 10
Wallets Válidas: 2
Wallets con Fondos: 0 ❌ (no son las reales de Ganache)
```

**Estado Objetivo:**
```
Usuarios Registrados: 1000+
Usuarios Activos (Demo): 2
Usuarios con Fondos: 2 ✅

Wallets Configuradas: 10
Wallets Válidas: 10
Wallets con Fondos: 10 ✅ (cada una con 100 ETH)
```
