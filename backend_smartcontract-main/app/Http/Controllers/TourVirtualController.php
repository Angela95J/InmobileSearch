<?php

namespace App\Http\Controllers;

use App\Models\TourVirtual;
use App\Models\Inmueble;
use App\Services\ResponseService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
// use Intervention\Image\ImageManager;
// use Intervention\Image\Drivers\Imagick\Driver;

class TourVirtualController extends Controller
{
    /**
     * Obtener todos los tours virtuales de un inmueble
     */
    public function getToursDeInmueble($inmuebleId)
    {
        try {
            $inmueble = Inmueble::findOrFail($inmuebleId);
            $tours = $inmueble->toursVirtuales()->ordenadas()->get();

            // Agregar URLs completas a las imágenes
            $tours->map(function ($tour) {
                $tour->imagen_panorama_url_completo = $tour->imagen_panorama_url_completo;
                return $tour;
            });

            return ResponseService::success(
                'Tours virtuales obtenidos correctamente',
                $tours
            );
        } catch (\Exception $e) {
            return ResponseService::error(
                'Error al obtener tours virtuales',
                $e->getMessage()
            );
        }
    }

    /**
     * Verificar si un inmueble tiene tours virtuales
     */
    public function tieneTourVirtual($inmuebleId)
    {
        try {
            $count = TourVirtual::where('inmueble_id', $inmuebleId)->count();
            return ResponseService::success(
                'Verificación completada',
                ['tiene_tour' => $count > 0, 'cantidad_escenas' => $count]
            );
        } catch (\Exception $e) {
            return ResponseService::error('Error al verificar tour', $e->getMessage());
        }
    }

    /**
     * Crear una nueva escena de tour virtual
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'inmueble_id' => 'required|exists:inmuebles,id',
            'escena_nombre' => 'required|string|max:100',
            'imagen_panorama' => 'required|file|mimes:jpg,jpeg,png|max:20480', // Máx 20MB
            'orden' => 'nullable|integer|min:0',
            'es_escena_inicial' => 'nullable|boolean',
            'descripcion' => 'nullable|string|max:500',
        ]);

        if ($validator->fails()) {
            return ResponseService::error(
                'Error de validación',
                $validator->errors()->first()
            );
        }

        try {
            // Si es escena inicial, quitar flag de otras escenas
            if ($request->es_escena_inicial) {
                TourVirtual::where('inmueble_id', $request->inmueble_id)
                    ->update(['es_escena_inicial' => false]);
            }

            // Procesar y guardar imagen panorámica
            $imagenPanorama = $request->file('imagen_panorama');
            $nombreArchivo = time() . '_' . $imagenPanorama->getClientOriginalName();

            // Crear directorio si no existe
            if (!file_exists(storage_path('app/public/tours_virtuales'))) {
                mkdir(storage_path('app/public/tours_virtuales'), 0755, true);
            }

            // Guardar la imagen directamente sin redimensionar
            // (El redimensionamiento se hará en el cliente antes de subir)
            $rutaImagen = $imagenPanorama->storeAs(
                'tours_virtuales',
                $nombreArchivo,
                'public'
            );

            // Si no se especifica orden, usar el siguiente disponible
            $orden = $request->orden ?? TourVirtual::where('inmueble_id', $request->inmueble_id)
                ->max('orden') + 1;

            // Crear tour virtual
            $tour = TourVirtual::create([
                'inmueble_id' => $request->inmueble_id,
                'escena_nombre' => $request->escena_nombre,
                'imagen_panorama_url' => $rutaImagen,
                'orden' => $orden,
                'hotspots' => [],
                'es_escena_inicial' => $request->es_escena_inicial ?? false,
                'descripcion' => $request->descripcion,
            ]);

            $tour->imagen_panorama_url_completo = $tour->imagen_panorama_url_completo;

            return ResponseService::success(
                'Tour virtual creado exitosamente',
                $tour
            );
        } catch (\Exception $e) {
            return ResponseService::error(
                'Error al crear tour virtual',
                $e->getMessage()
            );
        }
    }

    /**
     * Actualizar una escena de tour virtual
     */
    public function update(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'escena_nombre' => 'sometimes|string|max:100',
            'imagen_panorama' => 'sometimes|file|mimes:jpg,jpeg,png|max:20480',
            'orden' => 'sometimes|integer|min:0',
            'es_escena_inicial' => 'sometimes|boolean',
            'descripcion' => 'sometimes|string|max:500',
            'hotspots' => 'sometimes|array',
        ]);

        if ($validator->fails()) {
            return ResponseService::error(
                'Error de validación',
                $validator->errors()->first()
            );
        }

        try {
            $tour = TourVirtual::findOrFail($id);

            // Si es escena inicial, quitar flag de otras escenas
            if ($request->has('es_escena_inicial') && $request->es_escena_inicial) {
                TourVirtual::where('inmueble_id', $tour->inmueble_id)
                    ->where('id', '!=', $id)
                    ->update(['es_escena_inicial' => false]);
            }

            // Si hay nueva imagen, subir y eliminar la anterior
            if ($request->hasFile('imagen_panorama')) {
                // Eliminar imagen anterior
                if (Storage::disk('public')->exists($tour->imagen_panorama_url)) {
                    Storage::disk('public')->delete($tour->imagen_panorama_url);
                }

                // Subir nueva imagen
                $imagenPanorama = $request->file('imagen_panorama');
                $nombreArchivo = time() . '_' . $imagenPanorama->getClientOriginalName();
                $rutaImagen = $imagenPanorama->storeAs(
                    'tours_virtuales',
                    $nombreArchivo,
                    'public'
                );

                $tour->imagen_panorama_url = $rutaImagen;
            }

            // Actualizar otros campos
            if ($request->has('escena_nombre')) {
                $tour->escena_nombre = $request->escena_nombre;
            }
            if ($request->has('orden')) {
                $tour->orden = $request->orden;
            }
            if ($request->has('es_escena_inicial')) {
                $tour->es_escena_inicial = $request->es_escena_inicial;
            }
            if ($request->has('descripcion')) {
                $tour->descripcion = $request->descripcion;
            }
            if ($request->has('hotspots')) {
                $tour->hotspots = $request->hotspots;
            }

            $tour->save();

            $tour->imagen_panorama_url_completo = $tour->imagen_panorama_url_completo;

            return ResponseService::success(
                'Tour virtual actualizado exitosamente',
                $tour
            );
        } catch (\Exception $e) {
            return ResponseService::error(
                'Error al actualizar tour virtual',
                $e->getMessage()
            );
        }
    }

    /**
     * Eliminar una escena de tour virtual
     */
    public function destroy($id)
    {
        try {
            $tour = TourVirtual::findOrFail($id);

            // Eliminar imagen del storage
            if (Storage::disk('public')->exists($tour->imagen_panorama_url)) {
                Storage::disk('public')->delete($tour->imagen_panorama_url);
            }

            $tour->delete();

            return ResponseService::success('Tour virtual eliminado exitosamente');
        } catch (\Exception $e) {
            return ResponseService::error(
                'Error al eliminar tour virtual',
                $e->getMessage()
            );
        }
    }

    /**
     * Agregar hotspot a una escena
     */
    public function agregarHotspot(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'tipo' => 'required|in:info,scene', // info: información, scene: cambio de escena
            'pitch' => 'required|numeric|between:-90,90',
            'yaw' => 'required|numeric|between:-180,180',
            'texto' => 'nullable|string|max:200',
            'escena_destino_id' => 'nullable|exists:tours_virtuales,id',
        ]);

        if ($validator->fails()) {
            return ResponseService::error(
                'Error de validación',
                $validator->errors()->first()
            );
        }

        try {
            $tour = TourVirtual::findOrFail($id);

            $hotspots = $tour->hotspots ?? [];

            $nuevoHotspot = [
                'tipo' => $request->tipo,
                'pitch' => $request->pitch,
                'yaw' => $request->yaw,
                'texto' => $request->texto,
            ];

            if ($request->tipo === 'scene' && $request->escena_destino_id) {
                $nuevoHotspot['escena_destino_id'] = $request->escena_destino_id;
            }

            $hotspots[] = $nuevoHotspot;

            $tour->hotspots = $hotspots;
            $tour->save();

            return ResponseService::success(
                'Hotspot agregado exitosamente',
                $tour
            );
        } catch (\Exception $e) {
            return ResponseService::error(
                'Error al agregar hotspot',
                $e->getMessage()
            );
        }
    }

    /**
     * Servir imagen panorámica con headers CORS apropiados
     */
    public function servePanorama($filename)
    {
        try {
            // Sanitizar el nombre del archivo para evitar path traversal
            $filename = basename($filename);
            $path = storage_path('app/public/tours_virtuales/' . $filename);

            if (!file_exists($path)) {
                return response()->json(['error' => 'Archivo no encontrado'], 404)
                    ->header('Access-Control-Allow-Origin', '*');
            }

            $file = file_get_contents($path);
            $mimeType = mime_content_type($path);

            return response($file, 200)
                ->header('Content-Type', $mimeType)
                ->header('Access-Control-Allow-Origin', '*')
                ->header('Access-Control-Allow-Methods', 'GET, OPTIONS')
                ->header('Access-Control-Allow-Headers', 'Origin, Content-Type, Accept, Authorization, X-Requested-With')
                ->header('Access-Control-Expose-Headers', 'Content-Type, Content-Length')
                ->header('Access-Control-Max-Age', '86400')
                ->header('Cache-Control', 'public, max-age=3600');
        } catch (\Exception $e) {
            return response()->json(['error' => 'Error al servir archivo: ' . $e->getMessage()], 500)
                ->header('Access-Control-Allow-Origin', '*');
        }
    }
}
