<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TourVirtual extends Model
{
    use HasFactory;

    protected $table = 'tours_virtuales';

    protected $fillable = [
        'inmueble_id',
        'escena_nombre',
        'imagen_panorama_url',
        'orden',
        'hotspots',
        'es_escena_inicial',
        'descripcion',
    ];

    protected $casts = [
        'hotspots' => 'array',
        'es_escena_inicial' => 'boolean',
        'orden' => 'integer',
    ];

    /**
     * Relación con Inmueble
     */
    public function inmueble(): BelongsTo
    {
        return $this->belongsTo(Inmueble::class);
    }

    /**
     * Scope para obtener escenas ordenadas
     */
    public function scopeOrdenadas($query)
    {
        return $query->orderBy('orden', 'asc');
    }

    /**
     * Scope para obtener la escena inicial
     */
    public function scopeEscenaInicial($query)
    {
        return $query->where('es_escena_inicial', true)->first();
    }

    /**
     * Obtener URL completa de la imagen panorámica
     */
    public function getImagenPanoramaUrlCompletoAttribute()
    {
        // Si ya es una URL completa (http/https), retornarla tal cual
        if (str_starts_with($this->imagen_panorama_url, 'http')) {
            return $this->imagen_panorama_url;
        }

        // Si es una ruta relativa, construir URL completa
        return url('storage/' . $this->imagen_panorama_url);
    }
}
