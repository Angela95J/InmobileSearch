<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Reporte extends Model
{
    use HasFactory;

    protected $table = 'reportes';

    protected $fillable = [
        'user_id',
        'tipo',
        'periodo',
        'datos',
        'predicciones_ml',
        'insights_ia',
        'pdf_url',
        'estado',
        'error_mensaje',
        'generado_en'
    ];

    protected $casts = [
        'datos' => 'array',
        'predicciones_ml' => 'array',
        'insights_ia' => 'array',
        'generado_en' => 'datetime'
    ];

    /**
     * Relación con el usuario (propietario)
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Scope para reportes completados
     */
    public function scopeCompletados($query)
    {
        return $query->where('estado', 'completado');
    }

    /**
     * Scope por tipo de reporte
     */
    public function scopeTipo($query, $tipo)
    {
        return $query->where('tipo', $tipo);
    }

    /**
     * Scope por periodo
     */
    public function scopePeriodo($query, $periodo)
    {
        return $query->where('periodo', $periodo);
    }

    /**
     * Scope para reportes del mes actual
     */
    public function scopeMesActual($query)
    {
        return $query->where('periodo', now()->format('Y-m'));
    }
}
