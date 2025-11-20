import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/authenticated_provider.dart';
import '../../providers/inmueble_provider.dart';
import '../../providers/contrato_provider.dart';
import '../../providers/pago_provider.dart';
import '../../widgets/notification_badge.dart';
import 'pagos/pagos_pendientes_screen.dart';
import 'pagos/historial_pagos_screen.dart';
import 'contratos/contratos_cliente_screen.dart';
import 'contratos/historial_contratos_screen.dart';
import 'solicitudes/solicitudes_screen.dart';
import 'inmuebles/inmuebles_cliente_screen.dart';
import '../components/Loading.dart';
import '../blockchain/blockchain_control_screen.dart';
import '../mapa/mapa_inmuebles_screen.dart';
import '../../../datos/reverb_service.dart';

class HomeClienteScreen extends StatefulWidget {
  const HomeClienteScreen({super.key});

  @override
  State<HomeClienteScreen> createState() => _HomeClienteScreenState();
}

class _HomeClienteScreenState extends State<HomeClienteScreen> {
  bool _isLoading = false;
  int _contratosActivos = 0;
  int _pagosPendientes = 0;
  int _inmueblesDisponibles = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEstadisticas();
    });
  }

  Future<void> _loadEstadisticas() async {
    setState(() {
      _isLoadingStats = true;
    });

    try {
      final inmuebleProvider = context.read<InmuebleProvider>();
      final contratoProvider = context.read<ContratoProvider>();
      final pagoProvider = context.read<PagoProvider>();

      // Cargar datos en paralelo
      await Future.wait([
        inmuebleProvider.loadInmuebles(),
        contratoProvider.loadContratosByClienteId(),
        pagoProvider.loadPagosPendientesCliente(),
      ]);

      // Calcular estadísticas
      final contratos = contratoProvider.contratos
          .where((c) => c.estado.toLowerCase() == 'activo' || c.estado.toLowerCase() == 'aprobado')
          .length;

      final pagos = pagoProvider.pagosPendientesCliente.length;

      final disponibles = inmuebleProvider.inmuebles
          .where((i) => !i.isOcupado)
          .length;

      if (mounted) {
        setState(() {
          _contratosActivos = contratos;
          _pagosPendientes = pagos;
          _inmueblesDisponibles = disponibles;
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      print('❌ Error cargando estadísticas: $e');
      if (mounted) {
        setState(() {
          _isLoadingStats = false;
        });
      }
    }
  }

  Future<void> _cerrarSession() async {
    setState(() {
      _isLoading = true;
    });

    print('🧹 LIMPIANDO PROVIDERS ANTES DE LOGOUT (CLIENTE)');

    // Limpiar InmuebleProvider completamente (sin keepUser)
    try {
      await context.read<InmuebleProvider>().clear(keepUser: false);
      print('   - InmuebleProvider limpiado');
    } catch (e) {
      print('   - InmuebleProvider no disponible o error: $e');
    }

    // Limpiar ContratoProvider si existe
    try {
      await context.read<ContratoProvider>().clear();
      print('   - ContratoProvider limpiado');
    } catch (e) {
      print('   - ContratoProvider no disponible o error: $e');
    }

    bool result = await context.read<AuthenticatedProvider>().logout();
    if (!result) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al cerrar sesión')),
      );
      return;
    }
    setState(() {
      _isLoading = false;
    });
    Navigator.of(context).pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthenticatedProvider>();
    final userName = authProvider.userActual?.name ?? 'Cliente';
    final firstName = userName.split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          Builder(
            builder: (context) {
              try {
                Provider.of<ReverbService>(context, listen: false);
                return const NotificationBadge();
              } catch (e) {
                return const Icon(Icons.notifications_off);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEstadisticas,
            tooltip: 'Actualizar',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu),
            onSelected: (value) {
              switch (value) {
                case 'blockchain':
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const BlockchainControlScreen()));
                  break;
                case 'logout':
                  _cerrarSession();
                  break;
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(value: 'blockchain', child: ListTile(leading: Icon(Icons.account_balance_wallet), title: Text('Blockchain'), dense: true)),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'logout', child: ListTile(leading: Icon(Icons.logout), title: Text('Cerrar Sesión'), dense: true)),
            ],
          ),
        ],
      ),
      body: _isLoading || _isLoadingStats
          ? Loading(title: 'Cargando información...')
          : SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadEstadisticas,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header con bienvenida
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  const Color(0xFF2E7D32),
                                  const Color(0xFF2E7D32).withOpacity(0.8),
                                ],
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: constraints.maxWidth > 600 ? 32 : 20,
                              vertical: 20,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.home_work, color: Colors.white, size: 32),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            '¡Bienvenid@!',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            firstName,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: constraints.maxWidth > 600 ? 28 : 24,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Encuentra tu Inmobiliaria Ideal',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: constraints.maxWidth > 600 ? 16 : 14,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Estadísticas rápidas
                          Padding(
                            padding: EdgeInsets.all(constraints.maxWidth > 600 ? 20 : 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.key,
                              label: 'Alquileres',
                              value: '$_contratosActivos',
                              color: const Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.payment,
                              label: 'Pagos Pendientes',
                              value: '$_pagosPendientes',
                              color: _pagosPendientes > 0 ? Colors.orange : const Color(0xFF2E7D32),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.home_outlined,
                              label: 'Disponibles',
                              value: '$_inmueblesDisponibles',
                              color: const Color(0xFF1976D2),
                            ),
                          ),
                        ],
                      ),
                    ),

                          // Botón destacado del mapa
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: constraints.maxWidth > 600 ? 20 : 16,
                            ),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const MapaInmueblesScreen()),
                                );
                              },
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF1976D2),
                                      Color(0xFF1565C0),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF1976D2).withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: EdgeInsets.all(constraints.maxWidth > 600 ? 24 : 16),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.map, color: Colors.white, size: 32),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Explorar Inmobiliarios en Mapa',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: constraints.maxWidth > 600 ? 20 : 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Vista estilo Maps con ubicaciones GPS',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: constraints.maxWidth > 600 ? 14 : 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Título de sección
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: constraints.maxWidth > 600 ? 20 : 16,
                            ),
                            child: Text(
                              'Accesos Rápidos',
                              style: TextStyle(
                                fontSize: constraints.maxWidth > 600 ? 22 : 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Grid de acciones principales
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: constraints.maxWidth > 600 ? 20 : 16,
                            ),
                            child: GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: constraints.maxWidth > 600 ? 3 : 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: constraints.maxWidth > 600 ? 1.4 : 1.2,
                        children: [
                          _buildQuickAccessCard(
                            context,
                            icon: Icons.home_work,
                            title: 'Inmuebles',
                            subtitle: '$_inmueblesDisponibles propiedades',
                            color: const Color(0xFF2E7D32),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const InmueblesClienteScreen()),
                              );
                            },
                          ),
                          _buildQuickAccessCard(
                            context,
                            icon: Icons.description,
                            title: 'Mis Contratos',
                            subtitle: '$_contratosActivos activos',
                            color: const Color(0xFF388E3C),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const ContratosClienteScreen()),
                              );
                            },
                          ),
                          _buildQuickAccessCard(
                            context,
                            icon: Icons.payment,
                            title: 'Pagos Pendientes',
                            subtitle: '$_pagosPendientes pagos',
                            color: _pagosPendientes > 0 ? Colors.orange : const Color(0xFF2E7D32),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const PagosPendientesScreen()),
                              );
                            },
                          ),
                          _buildQuickAccessCard(
                            context,
                            icon: Icons.history,
                            title: 'Historial de Pagos',
                            subtitle: 'Ver todos',
                            color: const Color(0xFF1976D2),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const HistorialPagosScreen()),
                              );
                            },
                          ),
                          _buildQuickAccessCard(
                            context,
                            icon: Icons.request_page,
                            title: 'Solicitudes',
                            subtitle: 'Mis solicitudes',
                            color: const Color(0xFF7B1FA2),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const SolicitudesScreen()),
                              );
                            },
                          ),
                          _buildQuickAccessCard(
                            context,
                            icon: Icons.folder_open,
                            title: 'Historial Contratos',
                            subtitle: 'Ver todos',
                            color: const Color(0xFF0288D1),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const HistorialContratosScreen()),
                              );
                            },
                          ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 100;
        return Container(
          padding: EdgeInsets.all(isSmall ? 12 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: isSmall ? 24 : 28),
              SizedBox(height: isSmall ? 6 : 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: isSmall ? 20 : 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: isSmall ? 10 : 12,
                  color: Colors.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickAccessCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 150;
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.all(isSmall ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(isSmall ? 6 : 8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: isSmall ? 24 : 28),
                ),
                SizedBox(height: isSmall ? 8 : 12),
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: isSmall ? 13 : 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: isSmall ? 11 : 12,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
