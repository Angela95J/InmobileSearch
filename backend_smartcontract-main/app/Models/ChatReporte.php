<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ChatReporte extends Model
{
    use HasFactory;

    protected $table = 'chat_reportes';

    protected $fillable = [
        'user_id',
        'sesion_id',
        'rol',
        'contenido',
        'metadata'
    ];

    protected $casts = [
        'metadata' => 'array',
        'created_at' => 'datetime',
        'updated_at' => 'datetime'
    ];

    /**
     * Relación con el usuario
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Scope para obtener mensajes de una sesión
     */
    public function scopeDeSesion($query, string $sesionId)
    {
        return $query->where('sesion_id', $sesionId)->orderBy('created_at', 'asc');
    }

    /**
     * Scope para obtener mensajes de un usuario
     */
    public function scopeDeUsuario($query, int $userId)
    {
        return $query->where('user_id', $userId);
    }

    /**
     * Obtener las últimas N sesiones de un usuario
     */
    public static function obtenerSesionesRecientes(int $userId, int $limite = 10): array
    {
        return self::where('user_id', $userId)
            ->select('sesion_id')
            ->distinct()
            ->orderBy('created_at', 'desc')
            ->limit($limite)
            ->pluck('sesion_id')
            ->toArray();
    }

    /**
     * Obtener mensajes de una sesión específica
     */
    public static function obtenerMensajesDeSesion(string $sesionId): \Illuminate\Database\Eloquent\Collection
    {
        return self::deSesion($sesionId)->get();
    }
}
