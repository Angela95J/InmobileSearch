# GUÍA: Configurar Wallets de Ganache

## Problema Identificado

Las wallets configuradas en `config/blockchain.php` **NO son las wallets reales de tu Ganache**. Por eso tienen 0 ETH y las transacciones fallan con error "insufficient funds".

## Estado Actual

✅ Ganache conectado (Network ID: 5777, Block: 1)
❌ Wallets configuradas sin fondos (0 ETH)
❌ Usuarios con wallets sin fondos

## Solución: Pasos a Seguir

### PASO 1: Obtener las Wallets Reales de Ganache

1. **Abre Ganache Desktop** (o verifica que esté corriendo)

2. **Ve a la pestaña "ACCOUNTS"** (primera pestaña)

3. **Copia la información de las primeras 10 cuentas:**
   - Para cada cuenta, verás algo como:
     ```
     ADDRESS: 0x1234...5678
     BALANCE: 100.00 ETH
     ```
   - Haz clic en el ícono de **llave** (🔑) a la derecha de cada cuenta
   - Esto te mostrará la **PRIVATE KEY** (clave privada)
   - Ejemplo: `0xabcdef1234567890...`

4. **Anota las 10 wallets** en este formato:
   ```
   Wallet 1:
     Address: 0x...
     Private Key: 0x...

   Wallet 2:
     Address: 0x...
     Private Key: 0x...

   ... (continúa hasta Wallet 10)
   ```

### PASO 2: Actualizar la Configuración

1. **Abre el archivo:** `backend_smartcontract-main/config/blockchain.php`

2. **Encuentra la sección `ganache_wallets`** (líneas 32-83)

3. **Reemplaza cada wallet** con tus datos reales:

   Ejemplo de cómo debe quedar:
   ```php
   'ganache_wallets' => [
       // Wallet 1 - REEMPLAZADA
       [
           'address' => '0xTU_DIRECCION_REAL_1',
           'private_key' => '0xTU_CLAVE_PRIVADA_REAL_1',
       ],
       // Wallet 2 - REEMPLAZADA
       [
           'address' => '0xTU_DIRECCION_REAL_2',
           'private_key' => '0xTU_CLAVE_PRIVADA_REAL_2',
       ],
       // ... continúa con las 10 wallets
   ],
   ```

4. **IMPORTANTE:**
   - Asegúrate de incluir el prefijo `0x` en las direcciones y claves privadas
   - Las claves privadas deben tener 66 caracteres (0x + 64 caracteres hexadecimales)
   - Las direcciones deben tener 42 caracteres (0x + 40 caracteres hexadecimales)

### PASO 3: Verificar Fondos

Después de actualizar la configuración, ejecuta:

```bash
cd backend_smartcontract-main
php check_balances.php
```

**Deberías ver algo como:**
```
Wallet 1: 0xTU_DIRECCION
  Balance: 100.0000 ETH  ✓ Fondos suficientes

Wallet 2: 0xTU_DIRECCION
  Balance: 100.0000 ETH  ✓ Fondos suficientes
```

### PASO 4: Actualizar Wallets de Usuarios

Una vez verificado que las wallets tienen fondos, ejecuta:

```bash
cd backend_smartcontract-main
php update_wallets.php
```

Esto asignará automáticamente las wallets con fondos a tus usuarios existentes.

### PASO 5: Verificar Usuarios

Ejecuta:

```bash
php check_wallets.php
```

Deberías ver que cada usuario ahora tiene una wallet con fondos.

### PASO 6: Probar Creación de Contrato

1. Ve a Flutter
2. Intenta crear una solicitud de contrato
3. Ahora debería funcionar correctamente sin error de fondos

## Sistema de Rotación de Wallets

Con 10 wallets configuradas, el sistema funciona así:

- **Usuarios registrados:** Pueden ser 1000+
- **Usuarios activos:** Solo los que están usando la app
- **Asignación de wallets:** Cuando un usuario se registra o necesita una wallet:
  1. El sistema busca en las 10 wallets configuradas
  2. Encuentra la primera que NO esté asignada a otro usuario
  3. La asigna al nuevo usuario

**Ejemplo:**
- Usuario 1 (Angela) → Wallet 1
- Usuario 2 (Test User 2) → Wallet 2
- Usuario 3 (Camila) → Wallet 3
- ... hasta Usuario 10 → Wallet 10

Si necesitas más de 10 usuarios activos simultáneamente, tendrás que:
1. Agregar más wallets de Ganache al config
2. O reutilizar wallets (eliminar usuarios de prueba antiguos)

## Archivo de Respaldo

Antes de modificar `blockchain.php`, haz una copia de respaldo:

```bash
cd backend_smartcontract-main/config
cp blockchain.php blockchain.php.backup
```

## ¿Necesitas Ayuda?

Si tienes problemas:
1. Verifica que Ganache esté corriendo
2. Asegúrate de copiar las claves privadas correctamente (deben empezar con 0x)
3. Ejecuta `php check_balances.php` para verificar fondos
4. Revisa los logs: `storage/logs/laravel.log`
