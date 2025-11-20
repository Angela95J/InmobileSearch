import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/inmueble_provider.dart';
import '../../../providers/contrato_provider.dart';
import '../../../../negocio/models/inmueble_model.dart';
import '../../components/Loading.dart';
import '../../inmueble/inmueble_card.dart';
import '../contratos/contratos_cliente_screen.dart';

class InmueblesClienteScreen extends StatefulWidget {
  const InmueblesClienteScreen({super.key});

  @override
  State<InmueblesClienteScreen> createState() => _InmueblesClienteScreenState();
}

class _InmueblesClienteScreenState extends State<InmueblesClienteScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<InmuebleModel> _inmueblesDisponibles = [];
  List<InmuebleModel> _inmueblesOcupados = [];
  bool _isLoading = true;

  // Estado para filtros y búsqueda (Disponibles)
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filtroTipoInmueble = 'todos';
  int? _filtroHabitaciones;
  double? _precioMinimo;
  double? _precioMaximo;

  // Estado para filtros y búsqueda (Mis Alquileres)
  final TextEditingController _searchControllerOcupados = TextEditingController();
  String _searchQueryOcupados = '';
  String _filtroTipoInmuebleOcupados = 'todos';
  int? _filtroHabitacionesOcupados;
  double? _precioMinimoOcupados;
  double? _precioMaximoOcupados;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _searchControllerOcupados.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final inmuebleProvider = context.read<InmuebleProvider>();
      final contratoProvider = context.read<ContratoProvider>();

      print('🏠 [InmueblesCliente] Cargando inmuebles...');

      // Cargar todos los inmuebles disponibles
      await inmuebleProvider.loadInmuebles();
      final todosInmuebles = inmuebleProvider.inmuebles;
      print('🏠 [InmueblesCliente] Total inmuebles: ${todosInmuebles.length}');

      // Cargar contratos activos del cliente
      await contratoProvider.loadContratosByClienteId();
      final contratos = contratoProvider.contratos;
      print('📋 [InmueblesCliente] Contratos del cliente: ${contratos.length}');

      // Obtener IDs de inmuebles ocupados por el cliente (contratos activos)
      final inmueblesOcupadosIds = contratos
          .where((c) => c.estado.toLowerCase() == 'activo' || c.estado.toLowerCase() == 'aprobado')
          .map((c) => c.inmuebleId)
          .toSet();

      print('🔑 [InmueblesCliente] Inmuebles ocupados por cliente: $inmueblesOcupadosIds');

      // Separar inmuebles
      _inmueblesOcupados = [];
      _inmueblesDisponibles = [];

      for (var inmueble in todosInmuebles) {
        if (inmueblesOcupadosIds.contains(inmueble.id)) {
          // El cliente tiene este inmueble ocupado
          _inmueblesOcupados.add(inmueble);
          print('   ✅ Inmueble #${inmueble.id} - Ocupado por cliente');
        } else if (!inmueble.isOcupado) {
          // Inmueble disponible para alquilar
          _inmueblesDisponibles.add(inmueble);
          print('   🆓 Inmueble #${inmueble.id} - Disponible');
        }
      }

      print('📊 [InmueblesCliente] Disponibles: ${_inmueblesDisponibles.length}');
      print('📊 [InmueblesCliente] Ocupados: ${_inmueblesOcupados.length}');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ [InmueblesCliente] Error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar inmuebles: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Obtener tipos únicos de inmuebles disponibles
  List<String> _getTiposInmuebles() {
    final tipos = _inmueblesDisponibles
        .where((i) => i.tipoInmueble?.nombre != null)
        .map((i) => i.tipoInmueble!.nombre)
        .toSet()
        .toList();
    tipos.sort();
    return tipos;
  }

  // Obtener tipos únicos de inmuebles ocupados
  List<String> _getTiposInmueblesOcupados() {
    final tipos = _inmueblesOcupados
        .where((i) => i.tipoInmueble?.nombre != null)
        .map((i) => i.tipoInmueble!.nombre)
        .toSet()
        .toList();
    tipos.sort();
    return tipos;
  }

  // Limpiar todos los filtros (Disponibles)
  void _limpiarFiltros() {
    setState(() {
      _filtroTipoInmueble = 'todos';
      _filtroHabitaciones = null;
      _precioMinimo = null;
      _precioMaximo = null;
      _searchController.clear();
      _searchQuery = '';
    });
  }

  // Limpiar todos los filtros (Ocupados)
  void _limpiarFiltrosOcupados() {
    setState(() {
      _filtroTipoInmuebleOcupados = 'todos';
      _filtroHabitacionesOcupados = null;
      _precioMinimoOcupados = null;
      _precioMaximoOcupados = null;
      _searchControllerOcupados.clear();
      _searchQueryOcupados = '';
    });
  }

  // Verificar si hay filtros activos (Disponibles)
  bool _hayFiltrosActivos() {
    return _filtroTipoInmueble != 'todos' ||
        _filtroHabitaciones != null ||
        _precioMinimo != null ||
        _precioMaximo != null ||
        _searchQuery.isNotEmpty;
  }

  // Verificar si hay filtros activos (Ocupados)
  bool _hayFiltrosActivosOcupados() {
    return _filtroTipoInmuebleOcupados != 'todos' ||
        _filtroHabitacionesOcupados != null ||
        _precioMinimoOcupados != null ||
        _precioMaximoOcupados != null ||
        _searchQueryOcupados.isNotEmpty;
  }

  // Contar filtros activos (Disponibles)
  int _contarFiltrosActivos() {
    int count = 0;
    if (_filtroTipoInmueble != 'todos') count++;
    if (_filtroHabitaciones != null) count++;
    if (_precioMinimo != null || _precioMaximo != null) count++;
    return count;
  }

  // Contar filtros activos (Ocupados)
  int _contarFiltrosActivosOcupados() {
    int count = 0;
    if (_filtroTipoInmuebleOcupados != 'todos') count++;
    if (_filtroHabitacionesOcupados != null) count++;
    if (_precioMinimoOcupados != null || _precioMaximoOcupados != null) count++;
    return count;
  }

  // Obtener inmuebles filtrados
  List<InmuebleModel> _getInmueblesFiltrados() {
    var filtrados = _inmueblesDisponibles;

    // Filtro por búsqueda de texto
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtrados = filtrados.where((i) {
        final nombre = i.nombre.toLowerCase();
        final detalle = (i.detalle ?? '').toLowerCase();
        final direccion = (i.direccion ?? '').toLowerCase();
        final ciudad = (i.ciudad ?? '').toLowerCase();
        final pais = (i.pais ?? '').toLowerCase();
        final tipo = (i.tipoInmueble?.nombre ?? '').toLowerCase();

        return nombre.contains(query) ||
            detalle.contains(query) ||
            direccion.contains(query) ||
            ciudad.contains(query) ||
            pais.contains(query) ||
            tipo.contains(query);
      }).toList();
    }

    // Filtro por tipo de inmueble
    if (_filtroTipoInmueble != 'todos') {
      filtrados = filtrados
          .where((i) => i.tipoInmueble?.nombre == _filtroTipoInmueble)
          .toList();
    }

    // Filtro por número de habitaciones
    if (_filtroHabitaciones != null) {
      filtrados = filtrados.where((i) {
        final numHab = int.tryParse(i.numHabitacion) ?? 0;
        if (_filtroHabitaciones == 4) {
          return numHab >= 4; // 4+ habitaciones
        }
        return numHab == _filtroHabitaciones;
      }).toList();
    }

    // Filtro por rango de precio
    if (_precioMinimo != null) {
      filtrados = filtrados.where((i) => i.precio >= _precioMinimo!).toList();
    }
    if (_precioMaximo != null) {
      filtrados = filtrados.where((i) => i.precio <= _precioMaximo!).toList();
    }

    return filtrados;
  }

  // Obtener inmuebles ocupados filtrados
  List<InmuebleModel> _getInmueblesOcupadosFiltrados() {
    var filtrados = _inmueblesOcupados;

    // Filtro por búsqueda de texto
    if (_searchQueryOcupados.isNotEmpty) {
      final query = _searchQueryOcupados.toLowerCase();
      filtrados = filtrados.where((i) {
        final nombre = i.nombre.toLowerCase();
        final detalle = (i.detalle ?? '').toLowerCase();
        final direccion = (i.direccion ?? '').toLowerCase();
        final ciudad = (i.ciudad ?? '').toLowerCase();
        final pais = (i.pais ?? '').toLowerCase();
        final tipo = (i.tipoInmueble?.nombre ?? '').toLowerCase();

        return nombre.contains(query) ||
            detalle.contains(query) ||
            direccion.contains(query) ||
            ciudad.contains(query) ||
            pais.contains(query) ||
            tipo.contains(query);
      }).toList();
    }

    // Filtro por tipo de inmueble
    if (_filtroTipoInmuebleOcupados != 'todos') {
      filtrados = filtrados
          .where((i) => i.tipoInmueble?.nombre == _filtroTipoInmuebleOcupados)
          .toList();
    }

    // Filtro por número de habitaciones
    if (_filtroHabitacionesOcupados != null) {
      filtrados = filtrados.where((i) {
        final numHab = int.tryParse(i.numHabitacion) ?? 0;
        if (_filtroHabitacionesOcupados == 4) {
          return numHab >= 4; // 4+ habitaciones
        }
        return numHab == _filtroHabitacionesOcupados;
      }).toList();
    }

    // Filtro por rango de precio
    if (_precioMinimoOcupados != null) {
      filtrados = filtrados.where((i) => i.precio >= _precioMinimoOcupados!).toList();
    }
    if (_precioMaximoOcupados != null) {
      filtrados = filtrados.where((i) => i.precio <= _precioMaximoOcupados!).toList();
    }

    return filtrados;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Inmuebles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Actualizar',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              icon: const Icon(Icons.home_work, color: Colors.white),
              text: 'Disponibles (${_inmueblesDisponibles.length})',
            ),
            Tab(
              icon: const Icon(Icons.key, color: Colors.white),
              text: 'Mis Alquileres (${_inmueblesOcupados.length})',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? Loading(title: 'Cargando inmuebles...')
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDisponiblesTab(),
                _buildOcupadosTab(),
              ],
            ),
    );
  }

  Widget _buildDisponiblesTab() {
    if (_inmueblesDisponibles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.home_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No hay inmuebles disponibles',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'Los inmuebles disponibles aparecerán aquí',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final inmueblesFiltrados = _getInmueblesFiltrados();

    return Column(
      children: [
        // Barra de búsqueda y filtros
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            border: Border(
              bottom: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          child: Column(
            children: [
              // Buscador con botón de filtros
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Buscar inmuebles...',
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _searchController.clear();
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Botón de filtros
                  Material(
                    color: _hayFiltrosActivos() ? Colors.green : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    elevation: 2,
                    child: InkWell(
                      onTap: () => _mostrarModalFiltros(),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        child: Badge(
                          label: Text(_contarFiltrosActivos().toString()),
                          isLabelVisible: _contarFiltrosActivos() > 0,
                          child: Icon(
                            Icons.filter_list,
                            color: _hayFiltrosActivos() ? Colors.white : Colors.grey[700],
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Indicador de filtros activos
              if (_hayFiltrosActivos())
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (_searchQuery.isNotEmpty)
                                _buildActiveFilterChip(
                                  label: 'Búsqueda: "$_searchQuery"',
                                  onRemove: () {
                                    setState(() {
                                      _searchController.clear();
                                      _searchQuery = '';
                                    });
                                  },
                                ),
                              if (_filtroTipoInmueble != 'todos')
                                _buildActiveFilterChip(
                                  label: 'Tipo: $_filtroTipoInmueble',
                                  onRemove: () {
                                    setState(() {
                                      _filtroTipoInmueble = 'todos';
                                    });
                                  },
                                ),
                              if (_filtroHabitaciones != null)
                                _buildActiveFilterChip(
                                  label: 'Habitaciones: ${_filtroHabitaciones == 4 ? "4+" : _filtroHabitaciones}',
                                  onRemove: () {
                                    setState(() {
                                      _filtroHabitaciones = null;
                                    });
                                  },
                                ),
                              if (_precioMinimo != null || _precioMaximo != null)
                                _buildActiveFilterChip(
                                  label: 'Precio: ${_precioMinimo ?? 0} - ${_precioMaximo ?? "∞"} ETH',
                                  onRemove: () {
                                    setState(() {
                                      _precioMinimo = null;
                                      _precioMaximo = null;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _limpiarFiltros,
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: const Text('Limpiar'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Lista de inmuebles filtrados
        Expanded(
          child: inmueblesFiltrados.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No se encontraron inmuebles',
                        style: TextStyle(fontSize: 18),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Intenta con otros filtros',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: inmueblesFiltrados.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: InmuebleCard(
                          inmueble: inmueblesFiltrados[index],
                          onContractRequest: () {
                            // Navegar a solicitud de alquiler
                            Navigator.pushNamed(
                              context,
                              '/solicitudAlquiler',
                              arguments: inmueblesFiltrados[index],
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildOcupadosTab() {
    if (_inmueblesOcupados.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.key_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No tienes inmuebles alquilados',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              'Los inmuebles que alquiles aparecerán aquí',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final inmueblesFiltrados = _getInmueblesOcupadosFiltrados();

    return Column(
      children: [
        // Barra de búsqueda y filtros
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            border: Border(
              bottom: BorderSide(color: Colors.grey[300]!),
            ),
          ),
          child: Column(
            children: [
              // Buscador con botón de filtros
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchControllerOcupados,
                        onChanged: (value) {
                          setState(() {
                            _searchQueryOcupados = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Buscar mis alquileres...',
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          suffixIcon: _searchQueryOcupados.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () {
                                    setState(() {
                                      _searchControllerOcupados.clear();
                                      _searchQueryOcupados = '';
                                    });
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Botón de filtros
                  Material(
                    color: _hayFiltrosActivosOcupados() ? const Color(0xFF2E7D32) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    elevation: 2,
                    child: InkWell(
                      onTap: () => _mostrarModalFiltrosOcupados(),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        child: Badge(
                          label: Text(_contarFiltrosActivosOcupados().toString()),
                          isLabelVisible: _contarFiltrosActivosOcupados() > 0,
                          child: Icon(
                            Icons.filter_list,
                            color: _hayFiltrosActivosOcupados() ? Colors.white : Colors.grey[700],
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Indicador de filtros activos
              if (_hayFiltrosActivosOcupados())
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (_searchQueryOcupados.isNotEmpty)
                                _buildActiveFilterChipOcupados(
                                  label: 'Búsqueda: "$_searchQueryOcupados"',
                                  onRemove: () {
                                    setState(() {
                                      _searchControllerOcupados.clear();
                                      _searchQueryOcupados = '';
                                    });
                                  },
                                ),
                              if (_filtroTipoInmuebleOcupados != 'todos')
                                _buildActiveFilterChipOcupados(
                                  label: 'Tipo: $_filtroTipoInmuebleOcupados',
                                  onRemove: () {
                                    setState(() {
                                      _filtroTipoInmuebleOcupados = 'todos';
                                    });
                                  },
                                ),
                              if (_filtroHabitacionesOcupados != null)
                                _buildActiveFilterChipOcupados(
                                  label: 'Habitaciones: ${_filtroHabitacionesOcupados == 4 ? "4+" : _filtroHabitacionesOcupados}',
                                  onRemove: () {
                                    setState(() {
                                      _filtroHabitacionesOcupados = null;
                                    });
                                  },
                                ),
                              if (_precioMinimoOcupados != null || _precioMaximoOcupados != null)
                                _buildActiveFilterChipOcupados(
                                  label: 'Precio: ${_precioMinimoOcupados ?? 0} - ${_precioMaximoOcupados ?? "∞"} ETH',
                                  onRemove: () {
                                    setState(() {
                                      _precioMinimoOcupados = null;
                                      _precioMaximoOcupados = null;
                                    });
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _limpiarFiltrosOcupados,
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: const Text('Limpiar'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Lista de inmuebles filtrados
        Expanded(
          child: inmueblesFiltrados.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No se encontraron alquileres',
                        style: TextStyle(fontSize: 18),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Intenta con otros filtros',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: inmueblesFiltrados.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: InmuebleCard(
                          inmueble: inmueblesFiltrados[index],
                          isRentedByCurrentUser: true,
                          onContractRequest: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ContratosClienteScreen(),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // Widget para mostrar chips de filtros activos
  Widget _buildActiveFilterChip({
    required String label,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        onDeleted: onRemove,
        deleteIcon: const Icon(Icons.close, size: 16),
        backgroundColor: Colors.green.withOpacity(0.1),
        labelStyle: const TextStyle(color: Colors.green),
        deleteIconColor: Colors.green,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  // Modal de filtros
  void _mostrarModalFiltros() {
    final tiposInmuebles = _getTiposInmuebles();

    // Variables temporales para el modal
    String tempTipoInmueble = _filtroTipoInmueble;
    int? tempHabitaciones = _filtroHabitaciones;
    double? tempPrecioMin = _precioMinimo;
    double? tempPrecioMax = _precioMaximo;

    // Controladores para los campos de precio
    final precioMinController = TextEditingController(text: tempPrecioMin?.toString() ?? '');
    final precioMaxController = TextEditingController(text: tempPrecioMax?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Filtros',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Filtro por Tipo de Inmueble
                      const Text(
                        'Tipo de inmueble',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (tiposInmuebles.isEmpty)
                        const Text(
                          'No hay tipos disponibles',
                          style: TextStyle(color: Colors.grey),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Todos'),
                              selected: tempTipoInmueble == 'todos',
                              onSelected: (selected) {
                                setModalState(() {
                                  tempTipoInmueble = 'todos';
                                });
                              },
                            ),
                            ...tiposInmuebles.map((tipo) => ChoiceChip(
                                  label: Text(tipo),
                                  selected: tempTipoInmueble == tipo,
                                  onSelected: (selected) {
                                    setModalState(() {
                                      tempTipoInmueble = selected ? tipo : 'todos';
                                    });
                                  },
                                )),
                          ],
                        ),
                      const SizedBox(height: 24),

                      // Filtro por Número de Habitaciones
                      const Text(
                        'Número de habitaciones',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Todas'),
                            selected: tempHabitaciones == null,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('1'),
                            selected: tempHabitaciones == 1,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 1 : null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('2'),
                            selected: tempHabitaciones == 2,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 2 : null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('3'),
                            selected: tempHabitaciones == 3,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 3 : null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('4+'),
                            selected: tempHabitaciones == 4,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 4 : null;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Filtro por Rango de Precio
                      const Text(
                        'Rango de precio (ETH/mes)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Precio mínimo',
                                border: OutlineInputBorder(),
                                prefixText: '≥ ',
                                suffixText: 'ETH',
                              ),
                              controller: precioMinController,
                              onChanged: (value) {
                                tempPrecioMin = double.tryParse(value);
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Precio máximo',
                                border: OutlineInputBorder(),
                                prefixText: '≤ ',
                                suffixText: 'ETH',
                              ),
                              controller: precioMaxController,
                              onChanged: (value) {
                                tempPrecioMax = double.tryParse(value);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Botones de acción
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setModalState(() {
                                  tempTipoInmueble = 'todos';
                                  tempHabitaciones = null;
                                  tempPrecioMin = null;
                                  tempPrecioMax = null;
                                  precioMinController.clear();
                                  precioMaxController.clear();
                                });
                              },
                              child: const Text('Limpiar'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () {
                                // Cerrar el modal primero
                                Navigator.pop(context);
                                // Luego actualizar el estado
                                setState(() {
                                  _filtroTipoInmueble = tempTipoInmueble;
                                  _filtroHabitaciones = tempHabitaciones;
                                  _precioMinimo = tempPrecioMin;
                                  _precioMaximo = tempPrecioMax;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text('Aplicar filtros'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      // Limpiar los controladores cuando se cierra el modal
      precioMinController.dispose();
      precioMaxController.dispose();
    });
  }

  // Widget para mostrar chips de filtros activos (Mis Alquileres)
  Widget _buildActiveFilterChipOcupados({
    required String label,
    required VoidCallback onRemove,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        onDeleted: onRemove,
        deleteIcon: const Icon(Icons.close, size: 16),
        backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
        labelStyle: const TextStyle(color: Color(0xFF2E7D32)),
        deleteIconColor: const Color(0xFF2E7D32),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  // Modal de filtros para Mis Alquileres
  void _mostrarModalFiltrosOcupados() {
    final tiposInmuebles = _getTiposInmueblesOcupados();

    // Variables temporales para el modal
    String tempTipoInmueble = _filtroTipoInmuebleOcupados;
    int? tempHabitaciones = _filtroHabitacionesOcupados;
    double? tempPrecioMin = _precioMinimoOcupados;
    double? tempPrecioMax = _precioMaximoOcupados;

    // Controladores para los campos de precio
    final precioMinController = TextEditingController(text: tempPrecioMin?.toString() ?? '');
    final precioMaxController = TextEditingController(text: tempPrecioMax?.toString() ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Filtros - Mis Alquileres',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Filtro por Tipo de Inmueble
                      const Text(
                        'Tipo de inmueble',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (tiposInmuebles.isEmpty)
                        const Text(
                          'No hay tipos disponibles',
                          style: TextStyle(color: Colors.grey),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Todos'),
                              selected: tempTipoInmueble == 'todos',
                              onSelected: (selected) {
                                setModalState(() {
                                  tempTipoInmueble = 'todos';
                                });
                              },
                            ),
                            ...tiposInmuebles.map((tipo) => ChoiceChip(
                                  label: Text(tipo),
                                  selected: tempTipoInmueble == tipo,
                                  onSelected: (selected) {
                                    setModalState(() {
                                      tempTipoInmueble = selected ? tipo : 'todos';
                                    });
                                  },
                                )),
                          ],
                        ),
                      const SizedBox(height: 24),

                      // Filtro por Número de Habitaciones
                      const Text(
                        'Número de habitaciones',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Todas'),
                            selected: tempHabitaciones == null,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('1'),
                            selected: tempHabitaciones == 1,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 1 : null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('2'),
                            selected: tempHabitaciones == 2,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 2 : null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('3'),
                            selected: tempHabitaciones == 3,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 3 : null;
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('4+'),
                            selected: tempHabitaciones == 4,
                            onSelected: (selected) {
                              setModalState(() {
                                tempHabitaciones = selected ? 4 : null;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Filtro por Rango de Precio
                      const Text(
                        'Rango de precio (ETH/mes)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Precio mínimo',
                                border: OutlineInputBorder(),
                                prefixText: '≥ ',
                                suffixText: 'ETH',
                              ),
                              controller: precioMinController,
                              onChanged: (value) {
                                tempPrecioMin = double.tryParse(value);
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Precio máximo',
                                border: OutlineInputBorder(),
                                prefixText: '≤ ',
                                suffixText: 'ETH',
                              ),
                              controller: precioMaxController,
                              onChanged: (value) {
                                tempPrecioMax = double.tryParse(value);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Botones de acción
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                setModalState(() {
                                  tempTipoInmueble = 'todos';
                                  tempHabitaciones = null;
                                  tempPrecioMin = null;
                                  tempPrecioMax = null;
                                  precioMinController.clear();
                                  precioMaxController.clear();
                                });
                              },
                              child: const Text('Limpiar'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () {
                                // Cerrar el modal primero
                                Navigator.pop(context);
                                // Luego actualizar el estado
                                setState(() {
                                  _filtroTipoInmuebleOcupados = tempTipoInmueble;
                                  _filtroHabitacionesOcupados = tempHabitaciones;
                                  _precioMinimoOcupados = tempPrecioMin;
                                  _precioMaximoOcupados = tempPrecioMax;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text('Aplicar filtros'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      // Limpiar los controladores cuando se cierra el modal
      precioMinController.dispose();
      precioMaxController.dispose();
    });
  }
}
