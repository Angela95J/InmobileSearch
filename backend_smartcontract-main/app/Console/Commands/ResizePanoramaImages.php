<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Intervention\Image\Facades\Image;

class ResizePanoramaImages extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'panorama:resize';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Redimensionar imágenes panorámicas existentes a máximo 8192px de ancho';

    /**
     * Execute the console command.
     */
    public function handle()
    {
        $this->info('Buscando imágenes panorámicas en storage/app/public/tours_virtuales...');

        $directorioTours = storage_path('app/public/tours_virtuales');

        if (!is_dir($directorioTours)) {
            $this->error('El directorio de tours virtuales no existe');
            return 1;
        }

        $archivos = glob($directorioTours . '/*.{jpg,jpeg,png,JPG,JPEG,PNG}', GLOB_BRACE);

        if (empty($archivos)) {
            $this->info('No se encontraron imágenes para redimensionar');
            return 0;
        }

        $this->info('Encontradas ' . count($archivos) . ' imágenes');

        $procesadas = 0;
        $redimensionadas = 0;

        foreach ($archivos as $rutaArchivo) {
            try {
                $nombreArchivo = basename($rutaArchivo);
                $img = Image::make($rutaArchivo);
                $anchoOriginal = $img->width();

                if ($anchoOriginal > 8192) {
                    $this->line("Redimensionando $nombreArchivo ({$anchoOriginal}px -> 8192px)...");

                    // Redimensionar manteniendo proporción
                    $img->resize(8192, null, function ($constraint) {
                        $constraint->aspectRatio();
                        $constraint->upsize();
                    });

                    // Guardar imagen redimensionada
                    $img->save($rutaArchivo, 85);

                    $redimensionadas++;
                } else {
                    $this->line("✓ $nombreArchivo ya tiene tamaño compatible ({$anchoOriginal}px)");
                }

                $procesadas++;
            } catch (\Exception $e) {
                $this->error("Error procesando $nombreArchivo: " . $e->getMessage());
            }
        }

        $this->info("\n✅ Proceso completado:");
        $this->info("   - Imágenes procesadas: $procesadas");
        $this->info("   - Imágenes redimensionadas: $redimensionadas");

        return 0;
    }
}
