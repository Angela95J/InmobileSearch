<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\Inmueble;
use App\Models\User;
use App\Models\TipoInmueble;
use Faker\Factory as Faker;

class InmuebleSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * Este seeder crea 50 inmuebles por cada propietario con datos realistas
     * ubicados en Santa Cruz de la Sierra, Bolivia
     */
    public function run(): void
    {
        $faker = Faker::create('es_ES');

        // Obtener todos los propietarios (usuarios con tipo_usuario de propietario)
        $propietarios = User::where('tipo_usuario', 'propietario')->get();

        if ($propietarios->isEmpty()) {
            $this->command->error('❌ No se encontraron propietarios en la base de datos.');
            $this->command->info('💡 Asegúrate de ejecutar primero el UserSeeder');
            return;
        }

        // Obtener todos los tipos de inmuebles
        $tiposInmuebles = TipoInmueble::all();

        if ($tiposInmuebles->isEmpty()) {
            $this->command->error('❌ No se encontraron tipos de inmuebles.');
            $this->command->info('💡 Asegúrate de tener tipos de inmuebles en la base de datos');
            return;
        }

        $this->command->info("🏠 Iniciando poblado de inmuebles para Santa Cruz de la Sierra...");
        $this->command->info("👥 Propietarios encontrados: {$propietarios->count()}");
        $this->command->info("🏢 Tipos de inmuebles disponibles: {$tiposInmuebles->count()}");

        // Coordenadas del centro de Santa Cruz de la Sierra
        $centroLat = -17.783327;
        $centroLng = -63.182140;

        // Radio de 20km desde el centro
        $radioKm = 20;

        // Zonas residenciales de Santa Cruz de la Sierra
        $zonas = [
            'Equipetrol', 'Las Palmas', 'Urubó', 'Sirari', 'Villa Olímpica',
            'Plan 3000', 'Barrio Hamacas', 'Los Chacos', 'Cristo Redentor',
            'Av. Beni', 'Av. Banzer', 'Av. Cristo Redentor', 'Av. Alemana',
            'Av. Santos Dumont', 'Parque Industrial', 'Barrio Petrolero',
            'Villa 1ro de Mayo', 'Barrio Ferroviario', 'UV 40', 'UV 54',
            'UV 105', 'UV 200', 'Zona Norte', 'Zona Sur', 'Zona Este'
        ];

        // Calles típicas de Santa Cruz
        $calles = [
            'Calle Independencia', 'Calle Warnes', 'Calle Junín', 'Calle Sucre',
            'Calle 21 de Mayo', 'Calle Florida', 'Calle Libertad', 'Calle Potosí',
            'Av. Roca y Coronado', 'Av. San Martín', 'Av. Cañoto', 'Av. Monseñor Rivero',
            'Calle René Moreno', 'Calle Bolívar', 'Calle Ayacucho', 'Calle Cochabamba'
        ];

        // Servicios básicos comunes en Santa Cruz
        $serviciosBasicos = [
            'Agua potable SAGUAPAC',
            'Energía eléctrica CRE',
            'Gas natural',
            'Internet fibra óptica',
            'TV por cable',
            'Recolección de basura',
            'Alcantarillado'
        ];

        // Accesorios comunes
        $accesoriosDisponibles = [
            'Aire acondicionado', 'Ventiladores de techo', 'Cocina a gas',
            'Refrigerador', 'Microondas', 'Lavadora', 'Calefón',
            'Closets empotrados', 'Cortinas', 'Estacionamiento techado',
            'Estacionamiento descubierto', 'Portón eléctrico', 'Cámara de seguridad',
            'Citófono', 'Jardín', 'Parrillero', 'Tanque de agua elevado',
            'Sistema de alarma', 'Rejas de seguridad', 'Piscina'
        ];

        $totalInmuebles = 0;

        foreach ($propietarios as $propietario) {
            $this->command->info("\n👤 Creando inmuebles para: {$propietario->name}");

            // Crear 50 inmuebles por propietario
            for ($i = 1; $i <= 50; $i++) {
                // Generar coordenadas aleatorias dentro del radio de Santa Cruz
                $coordinates = $this->generateRandomCoordinates($centroLat, $centroLng, $radioKm);

                // Seleccionar tipo de inmueble aleatorio
                $tipoInmueble = $tiposInmuebles->random();

                // Generar características según el tipo de inmueble
                $caracteristicas = $this->generarCaracteristicasPorTipo($tipoInmueble->nombre);

                // Seleccionar zona y calle aleatoria
                $zona = $faker->randomElement($zonas);
                $calle = $faker->randomElement($calles);
                $numero = $faker->numberBetween(100, 9999);

                // Generar dirección completa
                $direccion = "{$calle} #{$numero}, {$zona}";

                // Seleccionar servicios básicos (3-7 servicios)
                $serviciosSeleccionados = $faker->randomElements(
                    $serviciosBasicos,
                    $faker->numberBetween(3, 7)
                );

                // Seleccionar accesorios (5-15 accesorios)
                $accesoriosSeleccionados = $faker->randomElements(
                    $accesoriosDisponibles,
                    $faker->numberBetween(5, 15)
                );

                // Generar nombre atractivo
                $nombre = $this->generarNombreInmueble($tipoInmueble->nombre, $zona, $caracteristicas['habitaciones']);

                // Generar descripción detallada
                $detalle = $this->generarDescripcionDetallada(
                    $tipoInmueble->nombre,
                    $caracteristicas,
                    $zona,
                    $accesoriosSeleccionados
                );

                // Calcular precio basado en características
                $precio = $this->calcularPrecio(
                    $tipoInmueble->nombre,
                    $caracteristicas['habitaciones'],
                    $zona,
                    count($accesoriosSeleccionados)
                );

                // Determinar si está ocupado (30% de probabilidad)
                $isOcupado = $faker->boolean(30);

                // Crear el inmueble
                Inmueble::create([
                    'user_id' => $propietario->id,
                    'nombre' => $nombre,
                    'direccion' => $direccion,
                    'latitude' => $coordinates['lat'],
                    'longitude' => $coordinates['lng'],
                    'ciudad' => 'Santa Cruz de la Sierra',
                    'pais' => 'Bolivia',
                    'detalle' => $detalle,
                    'num_habitacion' => (string)$caracteristicas['habitaciones'],
                    'num_piso' => (string)$caracteristicas['piso'],
                    'precio' => $precio,
                    'isOcupado' => $isOcupado,
                    'accesorios' => json_encode($accesoriosSeleccionados),
                    'servicios_basicos' => json_encode($serviciosSeleccionados),
                    'tipo_inmueble_id' => $tipoInmueble->id,
                ]);

                $totalInmuebles++;

                // Mostrar progreso cada 10 inmuebles
                if ($i % 10 == 0) {
                    $this->command->info("  ✅ Creados {$i}/50 inmuebles");
                }
            }
        }

        $this->command->info("\n🎉 ¡Poblado completado exitosamente!");
        $this->command->info("📊 Total de inmuebles creados: {$totalInmuebles}");
        $this->command->info("🏠 Distribución: {$propietarios->count()} propietarios × 50 inmuebles");
        $this->command->info("\n💡 Nota: Las imágenes deben agregarse manualmente a cada inmueble");
    }

    /**
     * Genera coordenadas aleatorias dentro de un radio desde un punto central
     */
    private function generateRandomCoordinates($centerLat, $centerLng, $radiusKm)
    {
        // Convertir radio de km a grados (aproximadamente)
        $radiusInDegrees = $radiusKm / 111.0;

        // Generar ángulo aleatorio
        $angle = mt_rand(0, 360);

        // Generar distancia aleatoria dentro del radio
        $distance = sqrt(mt_rand(0, 1000000) / 1000000.0) * $radiusInDegrees;

        // Calcular nuevas coordenadas
        $lat = $centerLat + ($distance * cos(deg2rad($angle)));
        $lng = $centerLng + ($distance * sin(deg2rad($angle)));

        return [
            'lat' => round($lat, 6),
            'lng' => round($lng, 6)
        ];
    }

    /**
     * Genera características según el tipo de inmueble
     */
    private function generarCaracteristicasPorTipo($tipoInmueble)
    {
        $faker = Faker::create('es_ES');

        switch (strtolower($tipoInmueble)) {
            case 'casa':
                return [
                    'habitaciones' => $faker->numberBetween(2, 5),
                    'piso' => $faker->numberBetween(1, 3),
                ];
            case 'apartamento':
            case 'departamento':
                return [
                    'habitaciones' => $faker->numberBetween(1, 4),
                    'piso' => $faker->numberBetween(1, 15),
                ];
            case 'duplex':
                return [
                    'habitaciones' => $faker->numberBetween(3, 5),
                    'piso' => 2,
                ];
            case 'estudio':
            case 'monoambiente':
                return [
                    'habitaciones' => 1,
                    'piso' => $faker->numberBetween(1, 10),
                ];
            case 'oficina':
                return [
                    'habitaciones' => $faker->numberBetween(1, 6),
                    'piso' => $faker->numberBetween(1, 20),
                ];
            case 'local comercial':
                return [
                    'habitaciones' => $faker->numberBetween(1, 3),
                    'piso' => $faker->numberBetween(1, 3),
                ];
            default:
                return [
                    'habitaciones' => $faker->numberBetween(1, 4),
                    'piso' => $faker->numberBetween(1, 10),
                ];
        }
    }

    /**
     * Genera un nombre atractivo para el inmueble (máx 100 caracteres)
     */
    private function generarNombreInmueble($tipoInmueble, $zona, $habitaciones)
    {
        $prefijos = [
            'Casa' => ['Casa', 'Casa Moderna', 'Casa Amplia'],
            'Apartamento' => ['Apto', 'Apto Moderno', 'Apto Nuevo'],
            'Departamento' => ['Depto', 'Depto Nuevo', 'Depto Moderno'],
            'Duplex' => ['Duplex', 'Duplex Premium'],
            'Estudio' => ['Estudio', 'Estudio Moderno'],
            'Oficina' => ['Oficina', 'Oficina Moderna'],
            'Local Comercial' => ['Local', 'Local Comercial'],
        ];

        $tipo = ucfirst(strtolower($tipoInmueble));
        $nombreBase = $prefijos[$tipo] ?? [$tipo];

        $nombre = $nombreBase[array_rand($nombreBase)];

        // Agregar habitaciones
        if ($habitaciones > 1 && !in_array(strtolower($tipoInmueble), ['oficina', 'local comercial'])) {
            $nombre .= " {$habitaciones}H";
        }

        // Acortar zona si es muy larga
        $zonaCorta = strlen($zona) > 20 ? substr($zona, 0, 20) : $zona;
        $nombre .= " - {$zonaCorta}";

        // Asegurar que no exceda 100 caracteres
        return substr($nombre, 0, 100);
    }

    /**
     * Genera una descripción detallada del inmueble (máx 250 caracteres)
     */
    private function generarDescripcionDetallada($tipoInmueble, $caracteristicas, $zona, $accesorios)
    {
        $descripciones = [
            "Hermoso {$tipoInmueble} en {$zona}. {$caracteristicas['habitaciones']} hab. Excelente ubicación y acabados de primera.",
            "Moderno {$tipoInmueble} en {$zona}. {$caracteristicas['habitaciones']} hab. Listo para habitar.",
            "{$tipoInmueble} equipado en {$zona}. {$caracteristicas['habitaciones']} hab. Ideal para familias.",
            "Amplio {$tipoInmueble} en {$zona}. {$caracteristicas['habitaciones']} hab. Muy iluminado.",
            "Excelente {$tipoInmueble} en {$zona}. {$caracteristicas['habitaciones']} hab. Bien ubicado.",
        ];

        $descripcion = $descripciones[array_rand($descripciones)];

        // Asegurar que no exceda 250 caracteres
        return substr($descripcion, 0, 250);
    }

    /**
     * Calcula el precio en ETH basado en características
     */
    private function calcularPrecio($tipoInmueble, $habitaciones, $zona, $numAccesorios)
    {
        // Precio base según tipo de inmueble (en ETH)
        $preciosBase = [
            'Casa' => 0.8,
            'Apartamento' => 0.5,
            'Departamento' => 0.5,
            'Duplex' => 0.7,
            'Estudio' => 0.3,
            'Monoambiente' => 0.25,
            'Oficina' => 0.6,
            'Local Comercial' => 0.7,
        ];

        $tipo = ucfirst(strtolower($tipoInmueble));
        $precioBase = $preciosBase[$tipo] ?? 0.5;

        // Multiplicador por habitaciones
        $precioHabitaciones = $precioBase + ($habitaciones * 0.15);

        // Multiplicador por zona (zonas premium tienen precio más alto)
        $zonasPremium = ['Equipetrol', 'Las Palmas', 'Urubó', 'Sirari'];
        $multiplicadorZona = in_array($zona, $zonasPremium) ? 1.3 : 1.0;

        // Añadir valor por accesorios
        $valorAccesorios = $numAccesorios * 0.02;

        // Calcular precio final
        $precioFinal = ($precioHabitaciones * $multiplicadorZona) + $valorAccesorios;

        // Añadir variación aleatoria (+/- 10%)
        $variacion = mt_rand(-10, 10) / 100;
        $precioFinal = $precioFinal * (1 + $variacion);

        // Redondear a 2 decimales
        return round($precioFinal, 2);
    }
}
