<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('chat_reportes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->string('sesion_id')->index(); // Para agrupar mensajes de una conversación
            $table->enum('rol', ['usuario', 'asistente']); // Quién envió el mensaje
            $table->text('contenido'); // El texto del mensaje
            $table->json('metadata')->nullable(); // Datos extra: tipo_consulta, gráficos, etc.
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('chat_reportes');
    }
};
