<?php

use Illuminate\Support\Facades\Route;
use Inertia\Inertia;
use App\Http\Controllers\{
    ContratoController,
    GaleriaInmuebleController,
    InmuebleController,
    MenuController,
    PagoController,
    PermissionsController,
    RolesController,
    TipoInmuebleController,
    UserController
};

$resources = [
    'contrato' => ContratoController::class,
    'galeria-inmueble' => GaleriaInmuebleController::class,
    'inmueble' => InmuebleController::class,
    'menu' => MenuController::class,
    'pago' => PagoController::class,
    'permissions' => PermissionsController::class,
    'roles' => RolesController::class,
    'tipo-inmueble' => TipoInmuebleController::class,
    'users' => UserController::class,
];

Route::get('/', function () {
    return Inertia::render('Welcome');
})->name('home');

Route::get('dashboard', function () {
    return Inertia::render('Dashboard');
})->middleware(['auth', 'verified'])->name('dashboard');

require __DIR__.'/settings.php';
require __DIR__.'/auth.php';

foreach ($resources as $key => $controller) {
    Route::resource("/$key", $controller);
    Route::post("/$key/query", [$controller, 'query'])->name("$key.query");
}

// Servir archivos de storage con CORS headers
Route::get('/storage/{path}', function ($path) {
    $filePath = storage_path('app/public/' . $path);

    if (!file_exists($filePath)) {
        abort(404);
    }

    $file = file_get_contents($filePath);
    $mimeType = mime_content_type($filePath);

    return response($file, 200)
        ->header('Content-Type', $mimeType)
        ->header('Access-Control-Allow-Origin', '*')
        ->header('Access-Control-Allow-Methods', 'GET, OPTIONS')
        ->header('Access-Control-Allow-Headers', 'Origin, Content-Type, Accept, Authorization')
        ->header('Access-Control-Expose-Headers', 'Content-Type, Content-Length')
        ->header('Cache-Control', 'public, max-age=3600');
})->where('path', '.*');
