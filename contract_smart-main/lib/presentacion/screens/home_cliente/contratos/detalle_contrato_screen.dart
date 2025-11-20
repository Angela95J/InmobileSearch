import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../negocio/models/condicional_model.dart';
import '../../../../negocio/models/contrato_model.dart';
import '../../../../negocio/models/pago_model.dart';
import '../../../providers/contrato_provider.dart';
import '../../../providers/pago_provider.dart';

class DetalleContratoScreen extends StatefulWidget {
  final ContratoModel contrato;

  const DetalleContratoScreen({
    Key? key,
    required this.contrato,
  }) : super(key: key);

  @override
  State<DetalleContratoScreen> createState() => _DetalleContratoScreenState();
}

class _DetalleContratoScreenState extends State<DetalleContratoScreen> with SingleTickerProviderStateMixin {
  final dateFormat = DateFormat('dd/MM/yyyy');
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Load payments for this contract
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPagos();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPagos() async {
    await context.read<PagoProvider>().loadPagosContratoId(widget.contrato.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Contrato'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Detalles'),
            Tab(text: 'Pagos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDetallesTab(),
          _buildPagosTab(),
        ],
      ),
    );
  }

  Widget _buildDetallesTab() {
    return Consumer<ContratoProvider>(
      builder: (context, provider, child) {
        final contrato = widget.contrato;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Contract header
              _buildContractHeader(contrato),
              const SizedBox(height: 24),

              // Property information
              _buildSectionTitle('Información del Inmueble'),
              _buildPropertyInfo(contrato),
              const SizedBox(height: 24),

              // Contract details
              _buildSectionTitle('Detalles del Contrato'),
              _buildContractDetails(contrato),
              const SizedBox(height: 24),

              // Contract conditions
              _buildSectionTitle('Condiciones del Contrato'),
              _buildContractConditions(contrato),
              const SizedBox(height: 24),

              // Blockchain information
              _buildSectionTitle('Información Blockchain'),
              _buildBlockchainInfo(contrato),
              const SizedBox(height: 24),

              // Action buttons
              _buildActionButtons(contrato, provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPagosTab() {
    return Consumer<PagoProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.pagosContrato.isEmpty) {
          return const Center(
            child: Text('No hay pagos registrados para este contrato'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.pagosContrato.length,
          itemBuilder: (context, index) {
            final pago = provider.pagosContrato[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                title: Text('Pago #${pago.id}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fecha: ${dateFormat.format(pago.fechaPago)}'),
                    Text('Monto: \$${pago.monto.toStringAsFixed(2)}'),
                    Text('Estado: ${pago.estado}'),
                  ],
                ),
                trailing: pago.blockChainId != null
                    ? const Tooltip(
                        message: 'Verificado en blockchain',
                        child: Icon(Icons.verified, color: Colors.green),
                      )
                    : null,
                onTap: () {
                  // Show payment details
                  _showPaymentDetailsDialog(pago);
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContractHeader(ContratoModel contrato) {
    // Get status color
    Color statusColor;
    switch (contrato.estado.toLowerCase()) {
      case 'pendiente':
        statusColor = Colors.orange;
        break;
      case 'aprobado':
        statusColor = Colors.green;
        break;
      case 'activo':
        statusColor = Colors.blue;
        break;
      case 'rechazado':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    contrato.inmueble?.nombre ?? 'Inmueble sin nombre',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getStatusText(contrato.estado),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Contrato #${contrato.id}',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildPropertyInfo(ContratoModel contrato) {
    final inmueble = contrato.inmueble;

    if (inmueble == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Información del inmueble no disponible'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              inmueble.nombre,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              inmueble.detalle.toString(),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Tipo: ${inmueble.tipoInmueble}',
              style: const TextStyle(fontSize: 16),
            ),
            if (inmueble.detalle != null && inmueble.detalle!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                inmueble.detalle!,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContractDetails(ContratoModel contrato) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fecha Inicio:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        dateFormat.format(contrato.fechaInicio),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fecha Fin:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        dateFormat.format(contrato.fechaFin),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Monto Mensual: \$${contrato.monto.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            if (contrato.fechaPago != null) ...[
              const SizedBox(height: 12),
              Text(
                'Fecha de Pago: ${dateFormat.format(contrato.fechaPago!)}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.blue,
                ),
              ),
            ],
            if (contrato.detalle != null && contrato.detalle!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Detalles Adicionales:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                contrato.detalle!,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContractConditions(ContratoModel contrato) {
    if (contrato.condicionales.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay condiciones especiales para este contrato.'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < contrato.condicionales.length; i++) ...[
              if (i > 0) const Divider(),
              _buildConditionItem(contrato.condicionales[i], i + 1),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConditionItem(CondicionalModel condicion, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Condición $index: ${condicion.tipoCondicion}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            condicion.descripcion,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Acción: ${condicion.accion}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockchainInfo(ContratoModel contrato) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (contrato.blockchainAddress != null && contrato.blockchainAddress!.isNotEmpty) ...[
              const Text(
                'Dirección del Smart Contract:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                contrato.blockchainAddress!,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  // TODO: Implement view on blockchain explorer
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Funcionalidad en desarrollo: Ver en explorador blockchain'),
                    ),
                  );
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Ver en Explorador'),
              ),
            ] else ...[
              const Text(
                'Este contrato aún no está registrado en la blockchain.',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Una vez que el contrato sea aprobado y se realice el pago, se generará automáticamente un smart contract en la blockchain.',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(ContratoModel contrato, ContratoProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (contrato.estado.toLowerCase() == 'pendiente') ...[
              ElevatedButton.icon(
                onPressed: () {
                  _showApprovalDialog(context, contrato, provider);
                },
                icon: const Icon(Icons.check_circle),
                label: const Text('Responder al Contrato'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ] else if (contrato.estado.toLowerCase() == 'aprobado' && contrato.fechaPago == null) ...[
              ElevatedButton.icon(
                onPressed: () {
                  _showPaymentDialog(context, contrato, provider);
                },
                icon: const Icon(Icons.payment),
                label: const Text('Realizar Pago Inicial'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ] else if (contrato.estado.toLowerCase() == 'activo') ...[
              ElevatedButton.icon(
                onPressed: () {
                  _showPaymentDialog(context, contrato, provider);
                },
                icon: const Icon(Icons.payment),
                label: const Text('Realizar Pago Mensual'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  _tabController.animateTo(1); // Switch to payments tab
                },
                icon: const Icon(Icons.history),
                label: const Text('Ver Historial de Pagos'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pendiente':
        return 'Pendiente';
      case 'aprobado':
        return 'Aprobado';
      case 'activo':
        return 'Activo';
      case 'rechazado':
        return 'Rechazado';
      default:
        return status;
    }
  }

  void _showApprovalDialog(
      BuildContext context, ContratoModel contrato, ContratoProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Responder al Contrato'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '¿Deseas aceptar o rechazar el contrato para "${contrato.inmueble?.nombre ?? 'este inmueble'}"?',
            ),
            const SizedBox(height: 16),
            const Text(
              'Al aceptar, deberás realizar el pago del primer mes para activar el contrato.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.updateContratoClienteAprobado(contrato.id, false, context: context);
              Navigator.pop(context); // Return to contracts list
            },
            child: const Text(
              'Rechazar',
              style: TextStyle(color: Colors.red),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              // PASO 1: Guardar el contexto del Scaffold correctamente
              // Usamos el BuildContext del widget padre (NO del diálogo)
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              // Cerrar diálogo de confirmación primero
              navigator.pop();

              // PASO 2: Mostrar indicador de carga de forma segura
              // Esperamos un frame para asegurar que el diálogo anterior se cerró
              await Future.delayed(const Duration(milliseconds: 100));

              // Verificar que el widget sigue montado antes de mostrar el loading
              if (!mounted) return;

              // Mostrar loading dialog y guardar referencia
              showDialog(
                context: context,
                barrierDismissible: false,
                useRootNavigator: false, // Cambiado a false para mejor control
                builder: (loadingContext) => PopScope(
                  canPop: false, // Reemplaza WillPopScope
                  child: const Center(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Procesando aprobación...\nEsto puede tomar unos segundos'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );

              // PASO 3: Ejecutar la operación de blockchain con timeout
              bool success = false;
              bool timedOut = false;

              try {
                success = await provider.updateContratoClienteAprobado(
                  contrato.id,
                  true,
                  context: context
                ).timeout(
                  const Duration(seconds: 60), // Timeout de 60 segundos
                  onTimeout: () {
                    print('⏱️ Timeout: La operación tardó más de 60 segundos');
                    timedOut = true;
                    return false;
                  },
                );
              } catch (e) {
                print('❌ Error en updateContratoClienteAprobado: $e');
                success = false;
              }

              // PASO 4: Cerrar indicador de carga de forma segura
              if (mounted) {
                try {
                  // Cerrar el loading dialog
                  Navigator.of(context, rootNavigator: false).pop();

                  // Esperar un frame para que se cierre completamente
                  await Future.delayed(const Duration(milliseconds: 100));
                } catch (e) {
                  print('⚠️ Error al cerrar loading dialog: $e');
                  // Si falla, intentar cerrar con rootNavigator
                  try {
                    Navigator.of(context, rootNavigator: true).pop();
                  } catch (e2) {
                    print('⚠️ Error crítico al cerrar dialogs: $e2');
                  }
                }
              }

              // PASO 5: Mostrar resultado
              if (mounted) {
                if (success) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('✅ Contrato aprobado exitosamente'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 3),
                    ),
                  );
                } else if (timedOut) {
                  // Mostrar mensaje específico de timeout
                  showDialog(
                    context: context,
                    builder: (errorContext) => AlertDialog(
                      title: const Row(
                        children: [
                          Icon(Icons.access_time, color: Colors.orange, size: 28),
                          SizedBox(width: 8),
                          Text('Tiempo Agotado'),
                        ],
                      ),
                      content: const SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'La operación tardó más de 60 segundos y fue cancelada.',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Por favor verifica:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '• Que Ganache esté ejecutándose\n'
                              '• Tu conexión a internet\n'
                              '• El estado de la blockchain\n'
                              '• Intenta nuevamente en unos momentos',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(errorContext).pop();
                          },
                          child: const Text('Entendido'),
                        ),
                      ],
                    ),
                  );
                } else {
                  // Mostrar diálogo con error detallado
                  showDialog(
                    context: context,
                    builder: (errorContext) => AlertDialog(
                      title: Row(
                        children: const [
                          Icon(Icons.error_outline, color: Colors.red, size: 28),
                          SizedBox(width: 8),
                          Text('Error al Aprobar'),
                        ],
                      ),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.message ?? 'No se pudo aprobar el contrato',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Posibles causas:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '• Fondos insuficientes en tu billetera\n'
                              '• Problema de conexión con blockchain\n'
                              '• Error en la red Ganache\n'
                              '• Tiempo de espera agotado',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(errorContext).pop();
                          },
                          child: const Text('Entendido'),
                        ),
                      ],
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  void _showPaymentDialog(
      BuildContext context, ContratoModel contrato, ContratoProvider provider) {
    // Calcular monto según sea primer pago o mensual
    final esPrimerPago = contrato.estado == 'aprobado';
    final montoCalculado = esPrimerPago
        ? (contrato.monto * 0.5) + contrato.monto  // Primer pago: Depósito + Renta
        : contrato.monto;                           // Pagos mensuales: Solo renta

    final montoController = TextEditingController(text: montoCalculado.toString());
    final fechaPagoController = TextEditingController(
      text: dateFormat.format(DateTime.now()),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Realizar Pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              esPrimerPago
                  ? 'Vas a realizar el PRIMER PAGO del alquiler'
                  : 'Vas a realizar el pago mensual del alquiler',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // Mostrar desglose si es primer pago
            if (esPrimerPago) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Primer Pago',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Depósito (50%): \$${(contrato.monto * 0.5).toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                    Text('Primer mes: \$${contrato.monto.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                    const Divider(),
                    Text('TOTAL: \$${montoCalculado.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              contrato.fechaPago == null
                  ? 'Este pago activará tu contrato de alquiler.'
                  : 'Este pago se registrará como un pago mensual de tu contrato.',
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: montoController,
              decoration: InputDecoration(
                labelText: esPrimerPago ? 'Monto (calculado automáticamente)' : 'Monto',
                border: const OutlineInputBorder(),
                prefixText: '\$ ',
                helperText: esPrimerPago ? 'Incluye depósito + primer mes' : null,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            const Text(
              'Selecciona el método de pago:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Payment methods
            ListTile(
              title: const Text('Pago Convencional'),
              leading: Radio<String>(
                value: 'convencional',
                groupValue: 'convencional', // Default selected
                onChanged: (value) {},
              ),
            ),
            ListTile(
              title: const Text('Pago con Blockchain'),
              leading: Radio<String>(
                value: 'blockchain',
                groupValue: 'convencional',
                onChanged: (value) {}, // Disabled for now
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Guardar referencias al contexto de forma segura
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              // Cerrar el diálogo de pago
              navigator.pop();

              // Esperar un frame
              await Future.delayed(const Duration(milliseconds: 100));

              if (!mounted) return;

              // Mostrar loading
              showDialog(
                context: context,
                barrierDismissible: false,
                useRootNavigator: false,
                builder: (loadingContext) => PopScope(
                  canPop: false,
                  child: const Center(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Procesando pago...\nEsto puede tomar unos segundos'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );

              bool success = false;
              bool timedOut = false;

              try {
                if (contrato.fechaPago == null) {
                  // Initial payment to activate contract con timeout
                  success = await provider.registrarPagoContrato(
                    contrato.id,
                    DateTime.now(),
                    context: context
                  ).timeout(
                    const Duration(seconds: 60),
                    onTimeout: () {
                      print('⏱️ Timeout: Pago inicial tardó más de 60 segundos');
                      timedOut = true;
                      return false;
                    },
                  );

                  if (success) {
                    // Refresh the contract
                    await provider.loadContratosByClienteId();
                  }
                } else {
                  // Regular monthly payment con timeout
                  final pagoProvider = Provider.of<PagoProvider>(context, listen: false);

                  final pago = PagoModel(
                    contratoId: contrato.id,
                    fechaPago: DateTime.now(),
                    monto: double.tryParse(montoController.text) ?? contrato.monto,
                    estado: 'completado',
                  );

                  success = await pagoProvider.createPago(pago).timeout(
                    const Duration(seconds: 60),
                    onTimeout: () {
                      print('⏱️ Timeout: Pago mensual tardó más de 60 segundos');
                      timedOut = true;
                      return false;
                    },
                  );

                  if (success) {
                    // Refresh payments
                    await _loadPagos();
                    // Switch to payments tab
                    _tabController.animateTo(1);
                  }
                }
              } catch (e) {
                print('❌ Error al registrar el pago: $e');
                success = false;
              }

              // Cerrar loading de forma segura
              if (mounted) {
                try {
                  Navigator.of(context, rootNavigator: false).pop();
                  await Future.delayed(const Duration(milliseconds: 100));
                } catch (e) {
                  print('⚠️ Error al cerrar loading dialog: $e');
                  try {
                    Navigator.of(context, rootNavigator: true).pop();
                  } catch (e2) {
                    print('⚠️ Error crítico al cerrar dialogs: $e2');
                  }
                }
              }

              // Mostrar resultado
              if (mounted) {
                if (success) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        contrato.fechaPago == null
                            ? 'Pago inicial registrado exitosamente'
                            : 'Pago mensual registrado exitosamente'
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else if (timedOut) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('⏱️ Tiempo agotado. Verifica la conexión con blockchain e intenta nuevamente.'),
                      backgroundColor: Colors.orange,
                      duration: Duration(seconds: 5),
                    ),
                  );
                } else {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text('Error al registrar el pago: ${provider.message ?? "Error desconocido"}'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 5),
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar Pago'),
          ),
        ],
      ),
    );
  }

  void _showPaymentDetailsDialog(PagoModel pago) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Detalles del Pago #${pago.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fecha: ${dateFormat.format(pago.fechaPago)}'),
            const SizedBox(height: 8),
            Text('Monto: \$${pago.monto.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text('Estado: ${pago.estado}'),
            const SizedBox(height: 8),
            if (pago.blockChainId != null) ...[
              const Text(
                'ID de Blockchain:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                pago.blockChainId!,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
