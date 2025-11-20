<?php

use App\Http\Controllers\{AuthenticatedController,
    ContratoController,
    GaleriaInmuebleController,
    InmuebleController,
    InmuebleDeviceController,
    MenuController,
    PagoController,
    PermissionsController,
    RolesController,
    SolicitudAlquilerModelController,
    TipoInmuebleController,
    TourVirtualController,
    UserController,
    BlockchainController,
    DeviceController};
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

$controllers = [
    'tipoinmueble' => TipoInmuebleController::class,
    'menus' => MenuController::class,
    'inmuebles' => InmuebleController::class,
    'contratos' => ContratoController::class,
    'pagos' => PagoController::class,
    'roles' => RolesController::class,
    'permissions' => PermissionsController::class,
    'users' => UserController::class,
    'galeria-inmuebles' => GaleriaInmuebleController::class,
    'solicitudes-alquiler' => SolicitudAlquilerModelController::class
];

// Ruta protegida por autenticación
Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

Route::post('/app/galeria-inmueble/upload', [GaleriaInmuebleController::class, 'upload'])->name('app.galeria.inmueble.upload');
Route::post('/app/login', [AuthenticatedController::class, 'store'])->name('app.login');
Route::post('/app/logout', [AuthenticatedController::class, 'destroy'])->name('app.logout');
Route::post('/app/create/user', [AuthenticatedController::class, 'createUser'])->name('app.create.user');
foreach ($controllers as $key => $controller) {
    Route::post("/app/$key/store", [$controller, 'store'])->name("app.$key.store");
    Route::post("/app/$key/query", [$controller, 'query'])->name("app.$key.query");
}

// Rutas PUT específicas para cada controlador con sus propios parámetros
Route::put('/app/inmuebles/{inmueble}', [InmuebleController::class, 'update'])->name('app.inmuebles.update');
Route::put('/app/contratos/{contrato}', [ContratoController::class, 'update'])->name('app.contratos.update');
Route::put('/app/pagos/{pago}', [PagoController::class, 'update'])->name('app.pagos.update');
Route::put('/app/users/{user}', [UserController::class, 'update'])->name('app.users.update');

// Ruta inmuebles dispositivos
Route::prefix('/app/inmuebles/{inmueble}')->group(function () {
    Route::post('/dispositivos', [InmuebleDeviceController::class, 'store'])->name('inmueble.device.store');
    Route::get('/dispositivos', [InmuebleDeviceController::class, 'index'])->name('inmueble.device.index');
    Route::post('/control-dispositivo', [InmuebleDeviceController::class, 'controlDevice'])->name('inmueble.device.control');
});

// Ruta inmuebles por propietario
Route::get('/app/inmuebles/propietario/{userId}', [InmuebleController::class, 'getInmueblesByPropietario'])->name('app.inmuebles.inmueblesPorPropietario');
Route::post('/app/inmuebles/subir-imagen', [InmuebleController::class, 'subirImagen'])->name('app.inmuebles.subirImagen');
Route::get('/app/inmuebles/{inmueble}', [InmuebleController::class, 'getInmuebleById'])->name('app.inmuebles.getInmuebleById');
Route::get('/app/inmuebles/{inmueble}/galeria', [InmuebleController::class, 'getGaleriaImagenes'])->name('app.inmuebles.galeria');
Route::get('/app/inmuebles/{inmueble}/galeria/first', [GaleriaInmuebleController::class, 'firstImage'])->name('app.inmuebles.galeria.first');
Route::delete('/app/inmuebles/{inmueble}/galeria/{imagenId}', [GaleriaInmuebleController::class, 'destroy'])->name('app.inmuebles.galeria.destroy');
Route::delete('/app/inmuebles/{inmueble}', [InmuebleController::class, 'destroy'])->name('app.inmuebles.destroy');

// Rutas de ubicación y búsqueda de inmuebles
Route::get('/app/inmuebles/cercanos/buscar', [InmuebleController::class, 'getInmueblesCercanos'])->name('app.inmuebles.cercanos');
Route::get('/app/inmuebles/mapa/todos', [InmuebleController::class, 'getInmueblesParaMapa'])->name('app.inmuebles.mapa');
Route::get('/app/inmuebles/ciudad/{ciudad}', [InmuebleController::class, 'getInmueblesPorCiudad'])->name('app.inmuebles.ciudad');

// Ruta solicitudes por cliente
Route::get('/app/solicitudes-alquiler/cliente/{clienteId}', [SolicitudAlquilerModelController::class, 'solicitudesPorClienteId'])->name('app.solicitudes-alquiler.solicitudesPorClienteId');
Route::get('/app/solicitudes-alquiler/propietario/{propietarioId}', [SolicitudAlquilerModelController::class, 'solicitudesPorPropietario'])->name('app.solicitudes-alquiler.solicitudesPorPropietario');
Route::put('/app/solicitudes-alquiler/{solicitudAlquilerModel}/estado', [SolicitudAlquilerModelController::class, 'updateEstado'])->name('app.solicitudes-alquiler.updateEstado');

//Pagos
Route::get('/app/pagos/contrato/{contratoId}', [PagoController::class, 'getPagosContrato'])->name('app.pagos.contrato');
Route::get('/app/pagos/cliente/{userId}', [PagoController::class, 'getPagosContratoCliente'])->name('app.pagos.contrato.cliente');
Route::get('/app/pagos/pendientes/cliente/{userId}', [PagoController::class, 'getPagosPendientesCliente'])->name('app.pagos.pendientes.cliente');
Route::get('/app/pagos/completados/cliente/{userId}', [PagoController::class, 'getPagosCompletadosCliente'])->name('app.pagos.completados.cliente');
Route::put('/app/pagos/{pago}/estado', [PagoController::class, 'updateEstado'])->name('app.pagos.update.estado');
Route::put('/app/pagos/{pago}/blockchain', [PagoController::class, 'updateBlockchain'])->name('app.pagos.update.blockchain');

//contratos
Route::get('/app/contratos/{contrato}', [ContratoController::class, 'show'])->name('app.contratos.show');
Route::get('/app/contratos/cliente/{userId}', [ContratoController::class, 'getContratosByClienteId'])->name('app.contratos.cliente');
Route::get('/app/contratos/propietario/{userId}', [ContratoController::class, 'getContratosByPropietarioId'])->name('app.contratos.propietario');
Route::get('/app/contratos/{contratoId}/calcular-monto-pago', [BlockchainController::class, 'calcularMontoPago'])->name('app.contratos.calcular.monto');
Route::put('/app/contratos/{contrato}/estado', [ContratoController::class, 'updateEstado'])->name('app.contratos.update.estado');
Route::put('/app/contratos/{contrato}/blockchain', [ContratoController::class, 'updateBlockchain'])->name('app.contratos.update.blockchain');
Route::put('/app/contratos/{contrato}/pago', [ContratoController::class, 'updatePago'])->name('app.contratos.update.pago');
Route::put('/app/contratos/{contrato}/cliente-aprobado', [ContratoController::class, 'updateClienteAprobado'])->name('app.contratos.update.cliente.aprobado');
Route::put('/app/contratos/{contrato}/fecha-pago', [ContratoController::class, 'updateFechaPago'])->name('app.contratos.update.fecha.pago');

//user
Route::put('/app/users/{user}', [UserController::class, 'update'])->name('app.users.update');
Route::get('/app/users/{user}', [UserController::class, 'show'])->name('app.users.show');
Route::get('/app/users/{id}/private-key', [UserController::class, 'getPrivateKey'])->name('app.users.privateKey');

// ============================================================================
// BLOCKCHAIN ROUTES
// ============================================================================

// Status and Connection
Route::get('/app/blockchain/status', [BlockchainController::class, 'status'])->name('app.blockchain.status');

// Wallet Management
Route::get('/app/blockchain/balance/{userId}', [BlockchainController::class, 'getBalance'])->name('app.blockchain.balance');
Route::post('/app/blockchain/wallet/assign/{userId}', [BlockchainController::class, 'assignWallet'])->name('app.blockchain.wallet.assign');

// Contract Operations
Route::post('/app/blockchain/contract/create', [BlockchainController::class, 'createContract'])->name('app.blockchain.contract.create');
Route::post('/app/blockchain/contract/approve', [BlockchainController::class, 'approveContract'])->name('app.blockchain.contract.approve');
Route::get('/app/blockchain/contract/{contractId}', [BlockchainController::class, 'getContractDetails'])->name('app.blockchain.contract.details');
Route::post('/app/blockchain/contract/terminate', [BlockchainController::class, 'terminateContract'])->name('app.blockchain.contract.terminate');
Route::post('/app/blockchain/contract/check-expiration/{contractId}', [BlockchainController::class, 'checkExpiration'])->name('app.blockchain.contract.expiration');

// Payment Operations
Route::post('/app/blockchain/payment/create', [BlockchainController::class, 'makePayment'])->name('app.blockchain.payment.create');

// ============================================================================
// IOT DEVICE ROUTES (migrated from Node.js Socket Server)
// ============================================================================


// Device Registration (for ESP32)
Route::post('/register-device', [DeviceController::class, 'registerDevice'])->name('device.register');

// Device Control for Properties
Route::post('/inmuebles/{inmuebleId}/control-dispositivo', [DeviceController::class, 'controlDevice'])->name('device.control');

// Get Devices by Property
Route::get('/inmuebles/{inmuebleId}/dispositivos', [DeviceController::class, 'getDevicesByProperty'])->name('device.list');

// Assign Device to Property
Route::post('/inmuebles/{inmuebleId}/dispositivos', [DeviceController::class, 'assignDeviceToProperty'])->name('device.assign');

// ============================================================================
// TOURS VIRTUALES ROUTES
// ============================================================================

// Obtener tours de un inmueble
Route::get('/app/tours-virtuales/inmueble/{inmuebleId}', [TourVirtualController::class, 'getToursDeInmueble'])->name('app.tours.inmueble');

// Verificar si tiene tour virtual
Route::get('/app/tours-virtuales/inmueble/{inmuebleId}/tiene-tour', [TourVirtualController::class, 'tieneTourVirtual'])->name('app.tours.tiene');

// Crear nueva escena de tour
Route::post('/app/tours-virtuales/store', [TourVirtualController::class, 'store'])->name('app.tours.store');

// Actualizar escena de tour
Route::post('/app/tours-virtuales/{id}/update', [TourVirtualController::class, 'update'])->name('app.tours.update');

// Eliminar escena de tour
Route::delete('/app/tours-virtuales/{id}', [TourVirtualController::class, 'destroy'])->name('app.tours.destroy');

// Agregar hotspot a una escena
Route::post('/app/tours-virtuales/{id}/hotspot', [TourVirtualController::class, 'agregarHotspot'])->name('app.tours.hotspot');

// Servir imagen panorámica con CORS headers

// ============================================================================
// DASHBOARD PROPIETARIO
// ============================================================================
Route::get('/app/dashboard/propietario/{userId}', function($userId) {
    $service = new \App\Services\DashboardPropietarioService();
    $estadisticas = $service->obtenerEstadisticas($userId);
    return response()->json([
        'success' => true,
        'data' => $estadisticas
    ]);
})->name('dashboard.propietario');
Route::get('/panorama/{filename}', [TourVirtualController::class, 'servePanorama'])->name('panorama.serve');


// ============================================================================
// REPORTES CON ML - ENDPOINTS (Integración con ml-reportes-service)
// ============================================================================

use App\Http\Controllers\Api\ReportesController;

// Rutas protegidas con Sanctum
Route::middleware('auth:sanctum')->prefix('reportes')->group(function () {
    // Dashboard principal
    Route::get('/dashboard/{userId}', [ReportesController::class, 'dashboard']);

    // Reporte financiero (sin ML)
    Route::get('/financiero/{userId}/{mes}', [ReportesController::class, 'financiero']);

    // Generar reporte CON ML
    Route::post('/generar-ml', [ReportesController::class, 'generarConML']);

    // Ver reporte específico
    Route::get('/{id}', [ReportesController::class, 'show']);

    // Listar reportes de un usuario
    Route::get('/usuario/{userId}', [ReportesController::class, 'listarPorUsuario']);
});

// Webhook para n8n (sin auth - proteger con API key en producción)
Route::post('/webhooks/n8n/reporte-completado', [ReportesController::class, 'reporteCompletado']);

// ============================================================================
// CHAT DE REPORTES - ENDPOINTS PARA n8n (Agente Conversacional)
// ============================================================================

use App\Http\Controllers\Api\ChatReportesController;
use App\Http\Controllers\Api\DashboardPropietarioController;

// Endpoint genérico para consultas del chat (llamado por n8n)
Route::post('/chat-reportes/consulta', [ChatReportesController::class, 'consulta'])
    ->name('chat.reportes.consulta');

// Endpoints específicos alternativos
Route::prefix('chat-reportes')->group(function () {
    Route::post('/ingresos', [ChatReportesController::class, 'ingresos']);
    Route::post('/ocupacion', [ChatReportesController::class, 'ocupacion']);
    Route::post('/morosidad', [ChatReportesController::class, 'morosidad']);
    Route::post('/reporte-completo', [ChatReportesController::class, 'reporteCompleto']);
    Route::post('/historico', [ChatReportesController::class, 'historico']);
    Route::post('/ranking', [ChatReportesController::class, 'ranking']);

    // Generar PDF desde datos del chat
    Route::post('/generar-pdf', [ChatReportesController::class, 'generarPdf'])
        ->name('chat.reportes.generar.pdf');
});

