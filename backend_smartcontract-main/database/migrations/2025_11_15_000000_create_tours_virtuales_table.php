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
        Schema::create('tours_virtuales', function (Blueprint $table) {
            $table->id();
            $table->foreignId('inmueble_id')->constrained('inmuebles')->onDelete('cascade');
            $table->string('escena_nombre', 100); // Nombre de la escena (ej: "Sala Principal", "Cocina")
            $table->text('imagen_panorama_url'); // URL de la imagen 360°
            $table->integer('orden')->default(0); // Orden de visualización
            $table->json('hotspots')->nullable(); // Puntos interactivos en la escena
            $table->boolean('es_escena_inicial')->default(false); // Si es la primera escena al abrir el tour
            $table->text('descripcion')->nullable(); // Descripción de la escena
            $table->timestamps();

            // Índices para mejorar rendimiento
            $table->index('inmueble_id');
            $table->index('orden');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('tours_virtuales');
    }
};
