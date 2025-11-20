import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../providers/inmueble_provider.dart';
import '../../../../negocio/models/inmueble_model.dart';
import '../../components/Loading.dart';
import '../../components/image_profile_inmueble.dart';
import 'detalle_inmuebles.dart';
import '../../../../core/constants/crypto_constants.dart';

class MyInmueblesScreen extends StatefulWidget {
  const MyInmueblesScreen({Key? key}) : super(key: key);

  @override
  State<MyInmueblesScreen> createState() => _MyInmueblesScreenState();
}

class _MyInmueblesScreenState extends State<MyInmueblesScreen> {
  // Estado para los filtros
  String _filtroEstado = 'todos'; // 'todos', 'disponibles', 'ocupados'
  String? _filtroTipoInmueble; // null = todos, o el tipo específico
  int? _filtroHabitaciones; // null = todos, 1, 2, 3, 4+
  double? _precioMinimo;
  double? _precioMaximo;

  // Estado para la búsqueda
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Initialize provider and load properties belonging to the current user
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<InmuebleProvider>();

      // CRÍTICO: SIEMPRE llamar a initialize() para recargar el usuario actual
      // Esto es necesario cuando diferentes usuarios inician sesión
      await provider.initialize();

      // Load properties for current user
      await provider.loadInmueblesByPropietarioId();
    });
  }

  // Obtener tipos únicos de inmuebles
  List<String> _getTiposInmuebles(List<InmuebleModel> inmuebles) {
    final tipos = inmuebles
        .where((i) => i.tipoInmueble?.nombre != null)
        .map((i) => i.tipoInmueble!.nombre)
        .toSet()
        .toList();
    tipos.sort();
    return tipos;
  }

  // Limpiar todos los filtros
  void _limpiarFiltros() {
    setState(() {
      _filtroEstado = 'todos';
      _filtroTipoInmueble = null;
      _filtroHabitaciones = null;
      _precioMinimo = null;
      _precioMaximo = null;
      _searchController.clear();
      _searchQuery = '';
    });
  }

  // Verificar si hay filtros activos (además del estado y búsqueda)
  bool _hayFiltrosActivos() {
    return _filtroEstado != 'todos' ||
        _filtroTipoInmueble != null ||
        _filtroHabitaciones != null ||
        _precioMinimo != null ||
        _precioMaximo != null ||
        _searchQuery.isNotEmpty;
  }

  // Contar filtros activos
  int _contarFiltrosActivos() {
    int count = 0;
    if (_filtroEstado != 'todos') count++;
    if (_filtroTipoInmueble != null) count++;
    if (_filtroHabitaciones != null) count++;
    if (_precioMinimo != null || _precioMaximo != null) count++;
    return count;
  }

  // Obtener inmuebles filtrados con TODOS los filtros incluyendo búsqueda
  List<InmuebleModel> _getInmueblesFiltrados(List<InmuebleModel> inmuebles) {
    var filtrados = inmuebles;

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

    // Filtro por estado (disponible/ocupado)
    switch (_filtroEstado) {
      case 'disponibles':
        filtrados = filtrados.where((i) => !i.isOcupado).toList();
        break;
      case 'ocupados':
        filtrados = filtrados.where((i) => i.isOcupado).toList();
        break;
    }

    // Filtro por tipo de inmueble
    if (_filtroTipoInmueble != null) {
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

  @override
  Widget build(BuildContext context) {
    // No usar Scaffold aquí porque ya está dentro del Scaffold de home_propietario_screen
    // Esto evita conflictos con FloatingActionButton y AppBar
    return Consumer<InmuebleProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return Loading(title: 'Cargando inmuebles...');
        }

        if (provider.message != null && provider.myInmuebles.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  provider.message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    provider.loadInmueblesByPropietarioId();
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (provider.myInmuebles.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'No tienes inmuebles registrados',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    provider.loadInmueblesByPropietarioId();
                  },
                  child: const Text('Recargar Inmuebles'),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Usa el botón + para crear tu primer inmueble',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        // Aplicar filtros
        final inmueblesFiltrados = _getInmueblesFiltrados(provider.myInmuebles);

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
                        color: _hayFiltrosActivos() ? Colors.blue : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        elevation: 2,
                        child: InkWell(
                          onTap: () => _mostrarModalFiltros(context, provider.myInmuebles),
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
                                  if (_filtroEstado != 'todos')
                                    _buildActiveFilterChip(
                                      label: 'Estado: ${_filtroEstado.capitalize()}',
                                      onRemove: () {
                                        setState(() {
                                          _filtroEstado = 'todos';
                                        });
                                      },
                                    ),
                                  if (_filtroTipoInmueble != null)
                                    _buildActiveFilterChip(
                                      label: 'Tipo: $_filtroTipoInmueble',
                                      onRemove: () {
                                        setState(() {
                                          _filtroTipoInmueble = null;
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
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _filtroEstado == 'disponibles'
                                ? Icons.home_outlined
                                : Icons.lock_outline,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _filtroEstado == 'disponibles'
                                ? 'No hay inmuebles disponibles'
                                : _filtroEstado == 'ocupados'
                                    ? 'No hay inmuebles ocupados'
                                    : 'No hay inmuebles',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _filtroEstado = 'todos';
                              });
                            },
                            child: const Text('Ver todos los inmuebles'),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => provider.loadInmueblesByPropietarioId(),
                      child: ListView.builder(
                        itemCount: inmueblesFiltrados.length,
                        itemBuilder: (context, index) {
                          final inmueble = inmueblesFiltrados[index];
                          return _buildInmuebleCard(context, inmueble, provider);
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInmuebleCard(
    BuildContext context,
    InmuebleModel inmueble,
    InmuebleProvider provider,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 600;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Property image or placeholder
              Container(
                height: isSmallScreen ? 180 : 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
                child:
                    inmueble.tipoInmueble?.nombre != null
                        ? Center(
                          child: Text(
                            inmueble.tipoInmueble!.nombre,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 20 : 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                        : ImageProfileInmueble(
                          imageUrl: "",
                          isIcon: false,
                          inmuebleId: inmueble.id,
                          galeriaInmueble: inmueble.galeria, // ✅ Usar galería del backend
                        ),
              ),
              Padding(
                padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inmueble.nombre,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 18 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  inmueble.detalle ?? 'Sin detalles',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    color: Colors.grey[700],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.hotel, size: isSmallScreen ? 14 : 16),
                        const SizedBox(width: 4),
                        Text(
                          '${inmueble.numHabitacion} hab.',
                          style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stairs, size: isSmallScreen ? 14 : 16),
                        const SizedBox(width: 4),
                        Text(
                          'Piso ${inmueble.numPiso}',
                          style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(CupertinoIcons.money_dollar_circle, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${inmueble.precio.toStringAsFixed(2)} ETH/mes',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '≈ ${CryptoConstants.formatUsdFromEth(inmueble.precio)}/mes',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: inmueble.isOcupado ? Colors.red : Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        inmueble.isOcupado ? 'Ocupado' : 'Disponible',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Botones de acciones - Diseño responsivo
                if (isSmallScreen)
                  // Para pantallas pequeñas: Grid 2x2
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.lock,
                              label: 'Chapa',
                              color: Colors.blue,
                              onPressed: () => _launchURL(dotenv.env['URL_CONTROL_CHAPA'] ?? ''),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.lightbulb,
                              label: 'Luces',
                              color: Colors.amber,
                              onPressed: () => _launchURL(dotenv.env['URL_CONTROL_LUCES'] ?? ''),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.edit,
                              label: 'Editar',
                              color: Colors.green,
                              onPressed: () {
                                provider.selectInmueble(inmueble);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetalleInmueblesScreen(
                                      isEditing: true,
                                      inmueble: inmueble,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.delete,
                              label: 'Eliminar',
                              color: Colors.red,
                              onPressed: () => _showDeleteConfirmationDialog(
                                context,
                                inmueble,
                                provider,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  // Para pantallas grandes: Wrap horizontal
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      _buildActionButton(
                        icon: Icons.lock,
                        label: 'Control Chapa',
                        color: Colors.blue,
                        onPressed: () => _launchURL(dotenv.env['URL_CONTROL_CHAPA'] ?? ''),
                      ),
                      _buildActionButton(
                        icon: Icons.lightbulb,
                        label: 'Control Luces',
                        color: Colors.amber,
                        onPressed: () => _launchURL(dotenv.env['URL_CONTROL_LUCES'] ?? ''),
                      ),
                      _buildActionButton(
                        icon: Icons.edit,
                        label: 'Editar',
                        color: Colors.green,
                        onPressed: () {
                          provider.selectInmueble(inmueble);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetalleInmueblesScreen(
                                isEditing: true,
                                inmueble: inmueble,
                              ),
                            ),
                          );
                        },
                      ),
                      _buildActionButton(
                        icon: Icons.delete,
                        label: 'Eliminar',
                        color: Colors.red,
                        onPressed: () => _showDeleteConfirmationDialog(
                          context,
                          inmueble,
                          provider,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      },
    );
  }

  // Widget para chips de filtro
  Widget _buildFilterChip({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.3) : color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget para botones de acción responsivos
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 13),
        overflow: TextOverflow.ellipsis,
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: color.withOpacity(0.3)),
        ),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('URL no configurada')),
      );
      return;
    }

    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir $url')),
      );
    }
  }

  void _showDeleteConfirmationDialog(
    BuildContext context,
    InmuebleModel inmueble,
    InmuebleProvider provider,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Confirmar eliminación'),
            content: Text(
              '¿Estás seguro de que deseas eliminar el inmueble "${inmueble.nombre}"?',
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
                  await provider.deleteInmueble(inmueble.id);
                },
                child: const Text(
                  'Eliminar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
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
        backgroundColor: Colors.blue.withOpacity(0.1),
        labelStyle: const TextStyle(color: Colors.blue),
        deleteIconColor: Colors.blue,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }

  // Modal de filtros
  void _mostrarModalFiltros(BuildContext context, List<InmuebleModel> inmuebles) {
    final tiposInmuebles = _getTiposInmuebles(inmuebles);

    // Variables temporales para el modal
    String tempEstado = _filtroEstado;
    String? tempTipoInmueble = _filtroTipoInmueble;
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

                      // Filtro por Estado
                      const Text(
                        'Estado del inmueble',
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
                            label: const Text('Todos'),
                            selected: tempEstado == 'todos',
                            onSelected: (selected) {
                              setModalState(() {
                                tempEstado = 'todos';
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Disponibles'),
                            selected: tempEstado == 'disponibles',
                            onSelected: (selected) {
                              setModalState(() {
                                tempEstado = 'disponibles';
                              });
                            },
                            selectedColor: Colors.green.withOpacity(0.3),
                          ),
                          ChoiceChip(
                            label: const Text('Ocupados'),
                            selected: tempEstado == 'ocupados',
                            onSelected: (selected) {
                              setModalState(() {
                                tempEstado = 'ocupados';
                              });
                            },
                            selectedColor: Colors.red.withOpacity(0.3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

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
                              selected: tempTipoInmueble == null,
                              onSelected: (selected) {
                                setModalState(() {
                                  tempTipoInmueble = null;
                                });
                              },
                            ),
                            ...tiposInmuebles.map((tipo) => ChoiceChip(
                                  label: Text(tipo),
                                  selected: tempTipoInmueble == tipo,
                                  onSelected: (selected) {
                                    setModalState(() {
                                      tempTipoInmueble = selected ? tipo : null;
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
                                  tempEstado = 'todos';
                                  tempTipoInmueble = null;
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
                                  _filtroEstado = tempEstado;
                                  _filtroTipoInmueble = tempTipoInmueble;
                                  _filtroHabitaciones = tempHabitaciones;
                                  _precioMinimo = tempPrecioMin;
                                  _precioMaximo = tempPrecioMax;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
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

// Extensión para capitalizar strings
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
