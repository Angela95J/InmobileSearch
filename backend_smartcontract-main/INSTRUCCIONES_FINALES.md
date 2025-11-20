# INSTRUCCIONES FINALES - Configuración de Wallets

## ✋ LEE ESTO PRIMERO

**Problema identificado:** Las wallets configuradas NO son las de tu Ganache real. Por eso tienen 0 ETH y las transacciones fallan.

**Solución:** Necesitas copiar las direcciones y claves privadas REALES de tu Ganache Desktop.

---

## 📋 PASOS A SEGUIR

### PASO 1: Abre Ganache Desktop

1. Abre la aplicación **Ganache**
2. Asegúrate de que esté corriendo en el puerto **7545**
3. Ve a la pestaña **"ACCOUNTS"**

---

### PASO 2: Copia las Wallets de Ganache

Verás algo como esto:

```
INDEX   ADDRESS                                     BALANCE
  0     0x742d35Cc6634C0532925a3b844Bc454e4438f44e  100.00 ETH  🔑
  1     0x5AeD2B8A1c8b6aEa5bD6eB5a8e1D3f4C2b9A8e7f  100.00 ETH  🔑
  2     0x...                                       100.00 ETH  🔑
  ...
```

Para CADA una de las primeras 10 cuentas:

1. **Copia la dirección (ADDRESS)**
   - Ejemplo: `0x742d35Cc6634C0532925a3b844Bc454e4438f44e`

2. **Haz clic en el ícono de llave (🔑)** a la derecha
   - Se abrirá un modal con la PRIVATE KEY

3. **Copia la PRIVATE KEY**
   - Ejemplo: `0x4c0883a69102937d6231471b5dbb6204fe512961708279f8c1b1f7b1d3a31c4b`

4. **Anota ambos valores** (puedes usar un bloc de notas temporal)

**IMPORTANTE:** Necesitas copiar las 10 primeras cuentas (índices 0-9).

---

### PASO 3: Actualiza blockchain.php

1. Abre el archivo:
   ```
   backend_smartcontract-main/config/blockchain.php
   ```

2. Busca la sección `ganache_wallets` (línea 32)

3. Reemplaza cada wallet con tus datos REALES de Ganache:

**ANTES (con placeholders):**
```php
// Wallet 3 - REEMPLAZAR CON TUS DATOS DE GANACHE
[
    'address' => '0xYOUR_GANACHE_ADDRESS_3',
    'private_key' => '0xYOUR_GANACHE_PRIVATE_KEY_3',
],
```

**DESPUÉS (con tus datos reales):**
```php
// Wallet 3 - DE GANACHE CUENTA #2 (índice 2)
[
    'address' => '0x1234567890abcdef1234567890abcdef12345678',  // ⬅️ TU DIRECCIÓN REAL
    'private_key' => '0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890',  // ⬅️ TU CLAVE PRIVADA REAL
],
```

4. **Repite para las 10 wallets** (o al menos las primeras 5)

5. **Guarda el archivo**

---

### PASO 4: Verifica que las Wallets Tengan Fondos

Abre una terminal en `backend_smartcontract-main` y ejecuta:

```bash
php check_balances.php
```

**Resultado esperado:**

```
=== VERIFICAR FONDOS EN GANACHE ===

Probando conexión a Ganache...
✓ Conectado a Ganache
  Network ID: 5777
  Block Number: X
================================================================================

Verificando fondos de wallets configuradas:
--------------------------------------------------------------------------------
Wallet 1: 0xTU_DIRECCION_REAL
  Balance: 100.0000 ETH
  Wei: 100000000000000000000
  ✓ Fondos suficientes                    ⬅️ ESTO ES LO QUE QUIERES VER

Wallet 2: 0xTU_DIRECCION_REAL
  Balance: 100.0000 ETH
  Wei: 100000000000000000000
  ✓ Fondos suficientes                    ⬅️ ESTO ES LO QUE QUIERES VER

...
```

**Si ves "⚠️ ADVERTENCIA: Fondos bajos (menos de 1 ETH)":**
- ❌ La wallet NO es de tu Ganache real
- Verifica que copiaste la dirección correcta
- Verifica que Ganache esté corriendo

---

### PASO 5: Configura los 2 Usuarios de Demo

Una vez que `check_balances.php` muestre fondos correctamente, ejecuta:

```bash
php setup_demo_users.php
```

Esto asignará:
- **Wallet 1** → Usuario Propietario (Angela)
- **Wallet 2** → Usuario Cliente (Test User 2 o Camila)

**Resultado esperado:**

```
=== CONFIGURAR USUARIOS DE DEMO ===

Wallets válidas encontradas: 10
================================================================================

PROPIETARIO (Usuario para demostración):
--------------------------------------------------------------------------------
Usuario encontrado: Angela Carrasco (angela@gmail.com)
Wallet anterior: 0x54A93cCF5B76Ed4A1311A76EBF06cF6fD9E8938E
✓ Nueva wallet asignada: 0xTU_WALLET_REAL_1

CLIENTE (Usuario para demostración):
--------------------------------------------------------------------------------
Usuario encontrado: Test User 2 (test2@test.com)
Wallet anterior: 0xf00A1300F5C17B4294cc5ac50fA5510E9D5F25E8
✓ Nueva wallet asignada: 0xTU_WALLET_REAL_2

================================================================================
```

---

### PASO 6: Verifica los Usuarios

Ejecuta:

```bash
php check_wallets.php
```

**Deberías ver:**

```
=== VERIFICACIÓN DE WALLETS ===

ID: 1
Nombre: Angela Carrasco
Email: angela@gmail.com
Wallet: 0xTU_WALLET_REAL_1              ⬅️ Con fondos
--------------------------------------------------
ID: 3
Nombre: Test User 2
Email: test2@test.com
Wallet: 0xTU_WALLET_REAL_2              ⬅️ Con fondos
--------------------------------------------------
```

---

### PASO 7: Prueba Crear un Contrato

1. **Abre Flutter** (la app móvil)
2. **Inicia sesión como propietario** (Angela)
3. **Ve a las solicitudes de contrato**
4. **Crea un contrato**

**Resultado esperado:**
- ✅ El contrato se crea exitosamente
- ✅ No hay error de "insufficient funds"
- ✅ Puedes ver la transacción en Ganache (pestaña TRANSACTIONS)

---

## ❌ SOLUCIÓN DE PROBLEMAS

### Error: "Wallets válidas encontradas: 0"

**Causa:** No has actualizado `blockchain.php` con tus wallets reales.

**Solución:**
1. Abre `config/blockchain.php`
2. Reemplaza `0xYOUR_GANACHE_ADDRESS_X` con direcciones reales
3. Reemplaza `0xYOUR_GANACHE_PRIVATE_KEY_X` con claves privadas reales

---

### Error: "Balance: 0.0000 ETH"

**Causa:** La dirección copiada NO corresponde a tu Ganache.

**Solución:**
1. Verifica que Ganache esté corriendo
2. Copia nuevamente la dirección EXACTA de Ganache
3. Asegúrate de incluir el prefijo `0x`

---

### Error: "insufficient funds" al crear contrato

**Causa:** El usuario no tiene una wallet con fondos.

**Solución:**
1. Ejecuta `php setup_demo_users.php`
2. Verifica con `php check_balances.php` que los usuarios tengan fondos
3. Reinicia el servidor Laravel: `php artisan serve`

---

## 📝 RESUMEN DE SCRIPTS DISPONIBLES

```bash
# Ver wallets de usuarios
php check_wallets.php

# Ver fondos en Ganache de wallets configuradas
php check_balances.php

# Asignar wallets a todos los usuarios (rotación)
php update_wallets.php

# Configurar solo los 2 usuarios de demo
php setup_demo_users.php
```

---

## 📚 DOCUMENTACIÓN ADICIONAL

- **GUIA_CONFIGURAR_WALLETS.md** - Guía completa de configuración
- **SISTEMA_ROTACION_WALLETS.md** - Explicación del sistema de rotación

---

## ✅ CHECKLIST FINAL

Antes de probar en Flutter, verifica:

- [ ] Ganache corriendo en puerto 7545
- [ ] Archivo `config/blockchain.php` actualizado con wallets reales
- [ ] `php check_balances.php` muestra fondos (100 ETH) ✓
- [ ] `php setup_demo_users.php` ejecutado exitosamente
- [ ] Usuarios de demo tienen wallets asignadas
- [ ] Servidor Laravel reiniciado

Si todos los checks están ✓, el error de "insufficient funds" debería estar resuelto.

---

## 🆘 ¿NECESITAS AYUDA?

Si después de seguir todos los pasos aún tienes errores, envía:

1. Output de `php check_balances.php`
2. Output de `php check_wallets.php`
3. Screenshot de la pestaña ACCOUNTS de Ganache
4. Error exacto que aparece en Flutter o logs de Laravel
