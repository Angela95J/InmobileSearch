import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/pago_provider.dart';
import '../../../providers/contrato_provider.dart';
import '../../../../negocio/models/pago_model.dart';
import '../../../../negocio/models/contrato_model.dart';
import '../../components/Loading.dart';

class HistorialPagosScreen extends StatefulWidget {
  const HistorialPagosScreen({Key? key}) : super(key: key);

  @override
  State<HistorialPagosScreen> createState() => _HistorialPagosScreenState();
}

class _HistorialPagosScreenState extends State<HistorialPagosScreen> {
  List<PagoModel> _pagosCompletados = [];
  Map<int, ContratoModel> _contratosMap = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    try {
      final pagoProvider = context.read<PagoProvider>();
      final contratoProvider = context.read<ContratoProvider>();

      pagoProvider.isLoading = true;

      // Cargar contratos del cliente
      print('📋 [HistorialPagos] Cargando contratos del cliente...');
      await contratoProvider.loadContratosByClienteId();
      final contratos = contratoProvider.contratos;
      print('📋 [HistorialPagos] Contratos cargados: ${contratos.length}');

      // Crear mapa de contratos por ID
      _contratosMap = {for (var c in contratos) c.id: c};
      print('📋 [HistorialPagos] Mapa de contratos creado: ${_contratosMap.keys.toList()}');

      // Cargar pagos completados del cliente usando el provider
      print('💰 [HistorialPagos] Cargando pagos completados...');
      await pagoProvider.loadPagosCompletadosCliente();
      _pagosCompletados = pagoProvider.pagosCompletadosCliente;
      print('💰 [HistorialPagos] Pagos completados cargados: ${_pagosCompletados.length}');

      // 🔍 DEBUG: Si no hay pagos completados, cargar TODOS los pagos del cliente
      if (_pagosCompletados.isEmpty) {
        print('⚠️ [HistorialPagos] No hay pagos completados. Cargando TODOS los pagos del cliente para debugging...');
        await pagoProvider.loadPagosByClienteId();
        final todosPagos = pagoProvider.pagos;
        print('📊 [HistorialPagos] Total de pagos del cliente: ${todosPagos.length}');

        for (var pago in todosPagos) {
          print('   💰 Pago #${pago.id} - Estado: "${pago.estado}" - Monto: ${pago.monto} - ContratoID: ${pago.contratoId}');
        }

        // Filtrar manualmente los completados/pagados por si el endpoint falla
        _pagosCompletados = todosPagos.where((p) {
          final estado = p.estado.toLowerCase();
          return estado == 'completado' || estado == 'pagado';
        }).toList();
        print('🔍 [HistorialPagos] Pagos con estado "completado" o "pagado" (filtrado manual): ${_pagosCompletados.length}');
      }

      // Debug: Mostrar info de cada pago
      for (var pago in _pagosCompletados) {
        print('💰 [HistorialPagos] Pago #${pago.id} - ContratoID: ${pago.contratoId} - Monto: ${pago.monto} - Estado: ${pago.estado}');
        final contrato = _contratosMap[pago.contratoId];
        if (contrato != null) {
          print('   ✅ Contrato encontrado: ${contrato.inmueble?.nombre ?? "Sin nombre"}');
        } else {
          print('   ❌ Contrato NO encontrado para ID: ${pago.contratoId}');
        }
      }

      // Ordenar pagos por fecha (más reciente primero)
      _pagosCompletados.sort((a, b) => b.fechaPago.compareTo(a.fechaPago));

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('❌ [HistorialPagos] Error al cargar datos: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar los datos: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        context.read<PagoProvider>().isLoading = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Pagos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: context.watch<PagoProvider>().isLoading
          ? Loading(title: 'Cargando historial de pagos...')
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_pagosCompletados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No hay pagos completados',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'Tus pagos realizados aparecerán aquí',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _pagosCompletados.length,
      itemBuilder: (context, index) {
        final pago = _pagosCompletados[index];
        final contrato = _contratosMap[pago.contratoId];
        return _buildPagoCard(pago, contrato);
      },
    );
  }

  Widget _buildPagoCard(PagoModel pago, ContratoModel? contrato) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    // Determinar el texto del estado
    String estadoTexto = pago.estado.toLowerCase() == 'pagado' ? 'Pagado' : 'Completado';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con estado e ID
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: const Color(0xFF2E7D32),
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pago #${pago.id}',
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
                    color: const Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    estadoTexto,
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

            // Información de la propiedad o contrato
            Row(
              children: [
                const Icon(Icons.home, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Contrato',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      if (contrato != null && contrato.inmueble != null)
                        Text(
                          contrato.inmueble?.nombre ?? 'Inmueble sin nombre',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        )
                      else
                        Text(
                          'Contrato #${pago.contratoId}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      if (contrato != null && contrato.inmueble?.direccion != null)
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

            // Detalles del pago
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fecha de pago',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      dateFormat.format(pago.fechaPago),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(Icons.account_balance_wallet, size: 20, color: Colors.grey),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monto',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      '\$${pago.monto.toStringAsFixed(2)} ETH',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Blockchain ID si existe
            if (pago.blockChainId != null && pago.blockChainId!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.link, size: 20, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ID Blockchain',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blue[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            pago.blockChainId!.length > 20
                                ? '${pago.blockChainId!.substring(0, 10)}...${pago.blockChainId!.substring(pago.blockChainId!.length - 10)}'
                                : pago.blockChainId!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue[900],
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

}
