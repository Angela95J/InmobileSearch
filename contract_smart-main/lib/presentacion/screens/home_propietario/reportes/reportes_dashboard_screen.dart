import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/reporte_provider.dart';
import '../../../providers/user_global_provider.dart';

class ReportesDashboardScreen extends StatefulWidget {
  const ReportesDashboardScreen({Key? key}) : super(key: key);

  @override
  State<ReportesDashboardScreen> createState() =>
      _ReportesDashboardScreenState();
}

class _ReportesDashboardScreenState extends State<ReportesDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  Future<void> _cargarDatos() async {
    final userProvider = context.read<UserGlobalProvider>();
    final reporteProvider = context.read<ReporteProvider>();

    if (userProvider.currentUser != null) {
      await reporteProvider.cargarDashboard(userProvider.currentUser!.id);
      await reporteProvider.verificarML();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes Inteligentes'),
        actions: [
          Consumer<ReporteProvider>(
            builder: (context, provider, _) {
              return IconButton(
                icon: Icon(
                  Icons.analytics,
                  color: provider.mlDisponible ? Colors.green : Colors.grey,
                ),
                onPressed: () {
                  _mostrarEstadoML(context, provider.mlDisponible);
                },
                tooltip: provider.mlDisponible
                    ? 'ML Service: Disponible'
                    : 'ML Service: No disponible',
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarDatos,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Consumer<ReporteProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando reportes...'),
                ],
              ),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${provider.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _cargarDatos,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _cargarDatos,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Header con estadísticas rápidas
                _buildEstadisticasRapidas(provider),
                const SizedBox(height: 24),

                // Botones de acción
                _buildBotonesAccion(context, provider),
                const SizedBox(height: 24),

                // Sección de insights IA (si están disponibles)
                if (provider.mlDisponible) ...[
                  _buildSeccionML(context),
                  const SizedBox(height: 24),
                ],

                // Lista de reportes recientes
                _buildReportesRecientes(context, provider),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogoNuevoReporte(context),
        icon: const Icon(Icons.add_chart),
        label: const Text('Nuevo Reporte'),
      ),
    );
  }

  Widget _buildEstadisticasRapidas(ReporteProvider provider) {
    final stats = provider.estadisticasRapidas;

    if (stats == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No hay datos disponibles'),
        ),
      );
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen del Mes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Ingresos',
                    '\$${stats['ingresos_mes']?.toStringAsFixed(2) ?? '0.00'}',
                    Icons.attach_money,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Ocupación',
                    '${stats['tasa_ocupacion']?.toStringAsFixed(1) ?? '0.0'}%',
                    Icons.home,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Utilidad',
                    '\$${stats['utilidad_neta']?.toStringAsFixed(2) ?? '0.00'}',
                    Icons.trending_up,
                    Colors.purple,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _buildStatCard(
                    'Morosidad',
                    '${stats['morosidad']?.toStringAsFixed(1) ?? '0.0'}%',
                    Icons.warning,
                    (stats['morosidad'] ?? 0) > 15
                        ? Colors.red
                        : Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBotonesAccion(BuildContext context, ReporteProvider provider) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _generarReporteRapido(context, false),
            icon: const Icon(Icons.description),
            label: const Text('Reporte Simple'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: provider.mlDisponible
                ? () => _generarReporteRapido(context, true)
                : null,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Con IA'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: provider.mlDisponible ? Colors.purple : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeccionML(BuildContext context) {
    return Card(
      color: Colors.purple.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: Colors.purple),
                const SizedBox(width: 8),
                const Text(
                  'Inteligencia Artificial',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Los reportes con IA incluyen predicciones ML y análisis profesionales generados por GPT-4.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text('Predicciones de ingresos', style: TextStyle(fontSize: 12)),
                SizedBox(width: 16),
                Icon(Icons.check_circle, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text('Análisis profesional', style: TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            const Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text('Recomendaciones', style: TextStyle(fontSize: 12)),
                SizedBox(width: 16),
                Icon(Icons.check_circle, size: 16, color: Colors.green),
                SizedBox(width: 4),
                Text('Alertas inteligentes', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportesRecientes(
      BuildContext context, ReporteProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reportes Recientes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (provider.reportes.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(Icons.insert_drive_file, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No hay reportes generados',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...provider.reportes.take(5).map((reporte) {
                return ListTile(
                  leading: Icon(
                    _getIconoTipo(reporte.tipo),
                    color: Colors.blue,
                  ),
                  title: Text(
                    _getNombreTipo(reporte.tipo),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${reporte.periodo} • ${reporte.estado}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (reporte.insightsIA != null)
                        const Icon(Icons.auto_awesome, size: 16, color: Colors.purple),
                      if (reporte.prediccionesML != null)
                        const Icon(Icons.show_chart, size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () {
                    // Navigator.push para ver detalle del reporte
                  },
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  IconData _getIconoTipo(String tipo) {
    switch (tipo) {
      case 'financiero':
        return Icons.account_balance;
      case 'propiedad':
        return Icons.home;
      case 'mercado':
        return Icons.trending_up;
      case 'inquilinos':
        return Icons.people;
      case 'prediccion':
        return Icons.insights;
      default:
        return Icons.description;
    }
  }

  String _getNombreTipo(String tipo) {
    switch (tipo) {
      case 'financiero':
        return 'Reporte Financiero';
      case 'propiedad':
        return 'Reporte de Propiedades';
      case 'mercado':
        return 'Análisis de Mercado';
      case 'inquilinos':
        return 'Reporte de Inquilinos';
      case 'prediccion':
        return 'Predicciones';
      default:
        return 'Reporte';
    }
  }

  void _mostrarEstadoML(BuildContext context, bool disponible) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Estado del Servicio ML'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  disponible ? Icons.check_circle : Icons.cancel,
                  color: disponible ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  disponible ? 'Disponible' : 'No disponible',
                  style: TextStyle(
                    color: disponible ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              disponible
                  ? 'El servicio de Machine Learning está activo. Puedes generar reportes con predicciones e insights IA.'
                  : 'El servicio de ML no está disponible actualmente. Solo puedes generar reportes simples.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _generarReporteRapido(BuildContext context, bool conML) async {
    final userProvider = context.read<UserGlobalProvider>();
    final reporteProvider = context.read<ReporteProvider>();

    if (userProvider.currentUser == null) return;

    final periodo = DateTime.now();
    final periodoStr = '${periodo.year}-${periodo.month.toString().padLeft(2, '0')}';

    bool success;
    if (conML) {
      success = await reporteProvider.generarReporteConML(
        userId: userProvider.currentUser!.id,
        tipo: 'financiero',
        periodo: periodoStr,
      );
    } else {
      success = await reporteProvider.generarReporteSinML(
        userId: userProvider.currentUser!.id,
        tipo: 'financiero',
        periodo: periodoStr,
      );
    }

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              conML
                  ? 'Reporte con IA generado exitosamente'
                  : 'Reporte generado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Navegar a pantalla de detalle del reporte
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(reporteProvider.error ?? 'Error al generar reporte'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _mostrarDialogoNuevoReporte(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text('Nuevo Reporte'),
        content: Text('Funcionalidad en desarrollo'),
      ),
    );
  }
}
