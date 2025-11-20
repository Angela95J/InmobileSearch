import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../negocio/models/contrato_model.dart';
import '../../../providers/contrato_provider.dart';
import '../../components/Loading.dart';
import 'detalle_contrato_screen.dart';

class HistorialContratosScreen extends StatefulWidget {
  const HistorialContratosScreen({Key? key}) : super(key: key);

  @override
  State<HistorialContratosScreen> createState() => _HistorialContratosScreenState();
}

class _HistorialContratosScreenState extends State<HistorialContratosScreen> {
  List<ContratoModel> _contratosHistoricos = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadContratos();
    });
  }

  Future<void> _loadContratos() async {
    try {
      context.read<ContratoProvider>().isLoading = true;
      // Cargar todos los contratos del usuario
      await context.read<ContratoProvider>().loadContratosByClienteId();
      final contratos = context.read<ContratoProvider>().contratos;

      // Filtrar solo contratos históricos (finalizados o cancelados)
      _contratosHistoricos = contratos.where((c) =>
        c.estado.toLowerCase() == 'finalizado' ||
        c.estado.toLowerCase() == 'terminado' ||
        c.estado.toLowerCase() == 'cancelado' ||
        c.estado.toLowerCase() == 'expirado' ||
        (c.estado.toLowerCase() == 'activo' && c.fechaFin.isBefore(DateTime.now()))
      ).toList();

      // Ordenar por fecha de fin (más reciente primero)
      _contratosHistoricos.sort((a, b) => b.fechaFin.compareTo(a.fechaFin));

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar los contratos: $e')),
      );
    } finally {
      if(!mounted) return;
      context.read<ContratoProvider>().isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Contratos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadContratos,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: context.watch<ContratoProvider>().isLoading
          ? Loading(title: 'Cargando historial de contratos...')
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_contratosHistoricos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No tienes contratos finalizados',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _contratosHistoricos.length,
      itemBuilder: (context, index) {
        final contrato = _contratosHistoricos[index];
        return _buildContratoCard(context, contrato);
      },
    );
  }

  Widget _buildContratoCard(BuildContext context, ContratoModel contrato) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    // Determinar el estado real del contrato
    String estadoMostrado = contrato.estado;
    if (contrato.estado.toLowerCase() == 'activo' && contrato.fechaFin.isBefore(DateTime.now())) {
      estadoMostrado = 'Finalizado';
    }

    // Get status color
    Color statusColor;
    IconData statusIcon;
    switch (estadoMostrado.toLowerCase()) {
      case 'finalizado':
      case 'terminado':
        statusColor = const Color(0xFF2E7D32);
        statusIcon = Icons.check_circle;
        break;
      case 'cancelado':
        statusColor = const Color(0xFFF44336);
        statusIcon = Icons.cancel;
        break;
      case 'expirado':
        statusColor = Colors.orange;
        statusIcon = Icons.event_busy;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.info;
    }

    // Calcular duración
    int meses = ((contrato.fechaFin.difference(contrato.fechaInicio).inDays) / 30).ceil();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      child: InkWell(
        onTap: () {
          context.read<ContratoProvider>().selectContrato(contrato);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetalleContratoScreen(contrato: contrato),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con estado
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(statusIcon, color: statusColor, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Contrato #${contrato.id}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      estadoMostrado.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Información de la propiedad
              if (contrato.inmueble != null) ...[
                Row(
                  children: [
                    const Icon(Icons.home, size: 20, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Propiedad',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            contrato.inmueble?.nombre ?? 'Inmueble sin nombre',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (contrato.inmueble?.direccion != null)
                            Text(
                              contrato.inmueble!.direccion!,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
              ],

              // Fechas y duración
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            const Text(
                              'Inicio',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(contrato.fechaInicio),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.event, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            const Text(
                              'Fin',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(contrato.fechaFin),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Monto y duración
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.schedule, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            const Text(
                              'Duración',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$meses meses',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.account_balance_wallet, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            const Text(
                              'Monto Mensual',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${contrato.monto.toStringAsFixed(2)} ETH',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Botón para ver detalles
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<ContratoProvider>().selectContrato(contrato);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetalleContratoScreen(
                          contrato: contrato,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('Ver Detalles'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
