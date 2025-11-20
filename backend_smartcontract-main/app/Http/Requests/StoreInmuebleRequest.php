<?php

namespace App\Http\Requests;

use App\Services\PermissionService;
use Illuminate\Foundation\Http\FormRequest;

class StoreInmuebleRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, \Illuminate\Contracts\Validation\ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'user_id' => 'required|exists:users,id',
            'nombre' => 'required|string|max:255',
            'direccion' => 'nullable|string|max:500',
            'ciudad' => 'nullable|string|max:100',
            'pais' => 'nullable|string|max:100',
            'latitude' => 'required|numeric|between:-90,90',
            'longitude' => 'required|numeric|between:-180,180',
            'detalle' => 'nullable|string|max:1000',
            'num_habitacion' => 'nullable|string|max:10',
            'num_piso' => 'nullable|string|max:10',
            'precio' => 'required|numeric|min:0',
            'isOcupado' => 'nullable|boolean',
            'tipo_inmueble_id' => 'nullable|exists:tipo_inmuebles,id',
            'accesorios' => 'nullable|array',
            'servicios_basicos' => 'nullable|array',
        ];
    }

    /**
     * Get custom messages for validator errors.
     *
     * @return array
     */
    public function messages(): array
    {
        return [
            'latitude.required' => 'La ubicación GPS es obligatoria. Por favor, selecciona la ubicación del inmueble en el mapa.',
            'latitude.between' => 'La latitud debe estar entre -90 y 90 grados.',
            'longitude.required' => 'La ubicación GPS es obligatoria. Por favor, selecciona la ubicación del inmueble en el mapa.',
            'longitude.between' => 'La longitud debe estar entre -180 y 180 grados.',
            'direccion.required' => 'La dirección es obligatoria.',
            'ciudad.required' => 'La ciudad es obligatoria.',
        ];
    }

    /**
     * Configure the validator instance.
     *
     * @param  \Illuminate\Validation\Validator  $validator
     * @return void
     */
    public function withValidator($validator)
    {
        $validator->after(function ($validator) {
            // Validar que las coordenadas no sean exactamente 0,0 (probablemente un valor por defecto)
            if ($this->latitude == 0 && $this->longitude == 0) {
                $validator->errors()->add('location', 'Por favor, selecciona una ubicación válida en el mapa. Las coordenadas 0,0 no son válidas.');
            }

            // Validar que la ubicación esté dentro de rangos razonables
            // Por ejemplo, si solo operas en Bolivia, validar que esté dentro de sus límites
            if ($this->pais === 'Bolivia' && !$this->isLocationInBolivia($this->latitude, $this->longitude)) {
                $validator->errors()->add('location', 'La ubicación GPS no corresponde a Bolivia. Por favor, verifica las coordenadas.');
            }
        });
    }

    /**
     * Verificar si las coordenadas están dentro de Bolivia
     *
     * @param float $latitude
     * @param float $longitude
     * @return bool
     */
    private function isLocationInBolivia($latitude, $longitude): bool
    {
        // Límites aproximados de Bolivia:
        // Latitud: -9.67 (norte) a -22.90 (sur)
        // Longitud: -69.64 (este) a -57.45 (oeste)
        return $latitude >= -22.90 && $latitude <= -9.67
            && $longitude >= -69.64 && $longitude <= -57.45;
    }
}
