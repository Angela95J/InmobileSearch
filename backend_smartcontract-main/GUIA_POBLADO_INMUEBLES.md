# 🏠 Guía de Poblado de Inmuebles - Santa Cruz de la Sierra

Esta guía explica cómo utilizar el script de poblado de inmuebles para generar datos realistas en tu aplicación.

## 📋 Requisitos Previos

Antes de ejecutar el seeder de inmuebles, asegúrate de tener:

1. **Propietarios registrados**: El script busca usuarios con `rol = 'propietario'`
2. **Tipos de inmuebles**: Debe haber registros en la tabla `tipo_inmuebles`
3. **Base de datos configurada**: Laravel debe estar conectado correctamente a tu base de datos

## 🚀 Cómo Ejecutar el Script

### Opción 1: Ejecutar solo el InmuebleSeeder

```bash
php artisan db:seed --class=InmuebleSeeder
```

### Opción 2: Ejecutar todos los seeders (si está incluido en DatabaseSeeder)

```bash
php artisan db:seed
```

### Opción 3: Ejecutar con refresh (⚠️ Cuidado: Borra todos los datos)

```bash
php artisan migrate:fresh --seed
```

## 📊 ¿Qué Genera el Script?

El script crea **50 inmuebles por cada propietario** con las siguientes características:

### 🌍 Ubicación
- **Ciudad**: Santa Cruz de la Sierra, Bolivia
- **Radio**: 20 km desde el centro de la ciudad
- **Coordenadas GPS**: Generadas aleatoriamente dentro del radio
- **Zonas**: 25 zonas residenciales reales de Santa Cruz:
  - Zonas Premium: Equipetrol, Las Palmas, Urubó, Sirari
  - Zonas Populares: Plan 3000, Villa 1ro de Mayo, UV 40, UV 54, etc.
  - Avenidas: Av. Beni, Av. Banzer, Av. Cristo Redentor, Av. Alemana

### 🏢 Tipos de Inmuebles Soportados
- Casa (2-5 habitaciones)
- Apartamento (1-4 habitaciones)
- Departamento (1-4 habitaciones)
- Duplex (3-5 habitaciones)
- Estudio/Monoambiente (1 habitación)
- Oficina (1-6 espacios)
- Local Comercial (1-3 espacios)

### 💰 Precios en ETH
Los precios se calculan dinámicamente basándose en:
- **Tipo de inmueble**: Casa (0.8 ETH base), Apartamento (0.5 ETH base), etc.
- **Número de habitaciones**: +0.15 ETH por habitación adicional
- **Zona**: Zonas premium tienen multiplicador 1.3x
- **Accesorios**: +0.02 ETH por cada accesorio
- **Variación aleatoria**: ±10% para mayor realismo

**Rango de precios esperado**: 0.25 ETH - 2.5 ETH/mes

### 🛠️ Accesorios y Servicios

#### Accesorios (5-15 por inmueble):
- Aire acondicionado
- Ventiladores de techo
- Cocina a gas
- Refrigerador
- Microondas
- Lavadora
- Calefón
- Closets empotrados
- Cortinas
- Estacionamiento (techado/descubierto)
- Portón eléctrico
- Cámaras de seguridad
- Citófono
- Jardín
- Parrillero
- Tanque de agua elevado
- Sistema de alarma
- Rejas de seguridad
- Piscina

#### Servicios Básicos (3-7 por inmueble):
- Agua potable SAGUAPAC
- Energía eléctrica CRE
- Gas natural
- Internet fibra óptica
- TV por cable
- Recolección de basura
- Alcantarillado

### 📝 Nombres y Descripciones
- **Nombres**: Generados automáticamente con formato atractivo
  - Ejemplo: "Casa Moderna 3 Hab - Equipetrol"
  - Ejemplo: "Apartamento Ejecutivo 2 Hab - Las Palmas"

- **Descripciones**: Detalladas y profesionales
  - Incluyen ubicación, características y amenidades
  - Optimizadas para búsquedas

### 📍 Direcciones Reales
- **Calles**: Basadas en calles reales de Santa Cruz
  - Calle Independencia, Calle Warnes, Av. Roca y Coronado, etc.
- **Formato**: "Calle Independencia #1234, Equipetrol"

### 🔢 Estado de Ocupación
- **70% Disponibles** (isOcupado = false)
- **30% Ocupados** (isOcupado = true)

## 📸 Agregar Imágenes Manualmente

El script **NO incluye imágenes**. Debes agregarlas manualmente después de ejecutar el seeder.

### Pasos para agregar imágenes:

1. **Prepara tus imágenes**:
   - Formato: JPG o PNG
   - Tamaño recomendado: 1200x800 px
   - Peso recomendado: < 500KB

2. **Sube las imágenes a través de la API o interfaz**:
   - Endpoint: `POST /api/inmuebles/{id}/galeria`
   - O usa el panel de administración en la app Flutter

3. **Recomendación**: Al menos 1 imagen por inmueble para mejor presentación

## 🎯 Ejemplo de Salida del Script

```
🏠 Iniciando poblado de inmuebles para Santa Cruz de la Sierra...
👥 Propietarios encontrados: 3
🏢 Tipos de inmuebles disponibles: 7

👤 Creando inmuebles para: Juan Pérez
  ✅ Creados 10/50 inmuebles
  ✅ Creados 20/50 inmuebles
  ✅ Creados 30/50 inmuebles
  ✅ Creados 40/50 inmuebles
  ✅ Creados 50/50 inmuebles

👤 Creando inmuebles para: María García
  ✅ Creados 10/50 inmuebles
  ...

🎉 ¡Poblado completado exitosamente!
📊 Total de inmuebles creados: 150
🏠 Distribución: 3 propietarios × 50 inmuebles

💡 Nota: Las imágenes deben agregarse manualmente a cada inmueble
```

## 🔍 Verificar los Datos

Después de ejecutar el seeder, puedes verificar los datos:

```bash
# Ver total de inmuebles
php artisan tinker
>>> App\Models\Inmueble::count()

# Ver inmuebles de un propietario específico
>>> App\Models\Inmueble::where('user_id', 1)->count()

# Ver inmuebles disponibles
>>> App\Models\Inmueble::where('isOcupado', false)->count()

# Ver inmuebles en zona específica
>>> App\Models\Inmueble::where('direccion', 'like', '%Equipetrol%')->count()
```

## ⚠️ Advertencias

1. **No ejecutar múltiples veces**: Cada ejecución crea 50 nuevos inmuebles por propietario
2. **Revisar propietarios antes**: Asegúrate de tener propietarios creados
3. **Tipos de inmuebles**: Verifica que existan tipos de inmuebles en la base de datos
4. **Espacio en disco**: 50 inmuebles × propietarios puede generar muchos registros

## 🛠️ Personalización

Si deseas personalizar el script, puedes modificar:

- **Número de inmuebles**: Cambia `for ($i = 1; $i <= 50; $i++)` (línea 98)
- **Radio de ubicación**: Modifica `$radioKm = 20` (línea 51)
- **Zonas**: Edita el array `$zonas` (líneas 54-61)
- **Precios base**: Modifica `$preciosBase` (líneas 324-333)
- **Porcentaje de ocupados**: Cambia `$faker->boolean(30)` (línea 148)

## 📞 Soporte

Si encuentras problemas:
1. Verifica los requisitos previos
2. Revisa los logs de Laravel: `storage/logs/laravel.log`
3. Ejecuta con verbose: `php artisan db:seed --class=InmuebleSeeder -v`

## ✅ Checklist de Verificación

Antes de ejecutar:
- [ ] ¿Hay propietarios en la base de datos?
- [ ] ¿Existen tipos de inmuebles?
- [ ] ¿La conexión a la base de datos funciona?
- [ ] ¿Tienes espacio suficiente en la base de datos?

Después de ejecutar:
- [ ] ¿Se crearon los inmuebles esperados?
- [ ] ¿Las coordenadas GPS están en Santa Cruz?
- [ ] ¿Los precios son razonables?
- [ ] ¿Las direcciones tienen sentido?

---

**¡Listo!** Tu aplicación ahora tiene inmuebles realistas de Santa Cruz de la Sierra. Recuerda agregar las imágenes manualmente para una mejor experiencia de usuario. 🏠✨
