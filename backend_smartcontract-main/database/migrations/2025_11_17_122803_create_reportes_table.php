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
        Schema::create('reportes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->enum('tipo', ['financiero', 'propiedad', 'mercado', 'inquilinos', 'prediccion', 'eficiencia']);
            $table->string('periodo', 20); // "2025-11", "Q4-2025"
            $table->json('datos')->nullable(); // Datos calculados por Laravel
            $table->json('predicciones_ml')->nullable(); // Datos del ML Service
            $table->json('insights_ia')->nullable(); // Insights de IA (OpenAI via n8n)
            $table->string('pdf_url')->nullable(); // URL del PDF en Cloudinary
            $table->enum('estado', ['generando', 'completado', 'error'])->default('generando');
            $table->text('error_mensaje')->nullable();
            $table->timestamp('generado_en')->nullable();
            $table->timestamps();

            // Índices para búsquedas rápidas
            $table->index(['user_id', 'tipo', 'periodo']);
            $table->index('estado');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('reportes');
    }
};
