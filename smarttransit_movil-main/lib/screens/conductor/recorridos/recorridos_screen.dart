import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:smarttransit/services/api_service.dart';

class RecorridosScreen extends StatefulWidget {
  const RecorridosScreen({super.key});

  @override
  State<RecorridosScreen> createState() => _RecorridosScreenState();
}

class _RecorridosScreenState extends State<RecorridosScreen> with TickerProviderStateMixin {
  List<Map<String, dynamic>> _turnos = [];
  Map<String, dynamic>? _estadisticas;
  bool _loading = true;
  bool _loadingEstadisticas = true;
  String? _error;
  int _currentPage = 1;
  bool _hasMoreData = true;
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;
  String _periodoSeleccionado = 'mes'; // mes, semana, año

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      if (!_loading && _hasMoreData) {
        _loadMoreTurnos();
      }
    }
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadTurnos(isRefresh: true),
      _loadEstadisticas(),
    ]);
  }

  Future<void> _loadTurnos({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _currentPage = 1;
        _hasMoreData = true;
        _turnos.clear();
      });
    }

    setState(() => _loading = true);

    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      if (token == null) throw Exception('No hay token de autenticación');

      final data = await ApiService.getTurnosHistorial(
        token: token,
        page: _currentPage,
        perPage: 15,
      );
      
      final List<dynamic> nuevosTurnos = data['data'] ?? [];
      
      setState(() {
        if (isRefresh) {
          _turnos = List<Map<String, dynamic>>.from(nuevosTurnos);
        } else {
          _turnos.addAll(List<Map<String, dynamic>>.from(nuevosTurnos));
        }
        _hasMoreData = nuevosTurnos.length >= 15;
        _currentPage++;
        _error = null;
      });
    } catch (e) {
      setState(() => _error = 'Error al cargar historial: $e');
      print('🚨 Error al cargar turnos: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadMoreTurnos() async {
    await _loadTurnos(isRefresh: false);
  }

  Future<void> _loadEstadisticas() async {
    setState(() => _loadingEstadisticas = true);

    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      if (token == null) throw Exception('No hay token de autenticación');

      final estadisticas = await ApiService.getTurnosEstadisticas(
        token: token,
        periodo: _periodoSeleccionado,
      );

      setState(() {
        _estadisticas = estadisticas;
      });
    } catch (e) {
      print('🚨 Error al cargar estadísticas: $e');
    } finally {
      setState(() => _loadingEstadisticas = false);
    }
  }

  Future<void> _refresh() async {
    await _loadInitialData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Column(
        children: [
          // Header moderno
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  SmartTransitColors.verdePrincipal,
                  SmartTransitColors.verdeSecundario,
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: const Column(
              children: [
                Text(
                  'Historial de Turnos',
                  style: TextStyle(
                    color: SmartTransitColors.blanco,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
              borderRadius: BorderRadius.circular(25),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: SmartTransitColors.verdePrincipal,
                borderRadius: BorderRadius.circular(25),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: SmartTransitColors.verdeLima,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              labelPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              tabs: const [
                Tab(
                  child: Text(
                    'Resumen',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                Tab(
                  child: Text(
                    'Historial',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildEstadisticasTab(),
                _buildHistorialTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstadisticasTab() {
    if (_loadingEstadisticas) {
      return const Center(
        child: CircularProgressIndicator(
          color: SmartTransitColors.verdePrincipal,
        ),
      );
    }

    if (_estadisticas == null) {
      return const Center(
        child: Text(
          'No se pudieron cargar las estadísticas',
          style: TextStyle(color: SmartTransitColors.verdeLima),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      color: SmartTransitColors.verdePrincipal,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con título y selector de periodo
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Estadísticas',
                  style: TextStyle(
                    color: SmartTransitColors.blanco,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: DropdownButton<String>(
                    value: _periodoSeleccionado,
                    dropdownColor: SmartTransitColors.verdeSecundario,
                    style: const TextStyle(color: SmartTransitColors.blanco, fontSize: 12),
                    underline: Container(),
                    icon: const Icon(Icons.keyboard_arrow_down, color: SmartTransitColors.verdeLima),
                    items: const [
                      DropdownMenuItem(value: 'semana', child: Text('Esta semana')),
                      DropdownMenuItem(value: 'mes', child: Text('Este mes')),
                      DropdownMenuItem(value: 'año', child: Text('Este año')),
                    ],
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _periodoSeleccionado = newValue;
                        });
                        _loadEstadisticas();
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Grid de estadísticas
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildStatCard(
                  'Turnos Completados',
                  _estadisticas!['turnos_completados']?.toString() ?? '0',
                  Icons.assignment_turned_in,
                  SmartTransitColors.verdePrincipal,
                ),
                _buildStatCard(
                  'Total Pasajeros',
                  _estadisticas!['total_pasajeros']?.toString() ?? '0',
                  Icons.people,
                  SmartTransitColors.verdeLima,
                ),
                _buildStatCard(
                  'Total Ingresos',
                  'Bs. ${_formatMoney(_estadisticas!['total_ingresos'])}',
                  Icons.attach_money,
                  SmartTransitColors.verdePrincipal,
                ),
                _buildStatCard(
                  'Duración Promedio',
                  '${_formatDuration(_estadisticas!['promedio_duracion'])}',
                  Icons.schedule,
                  SmartTransitColors.verdeLima,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeSecundario.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: SmartTransitColors.blanco,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: SmartTransitColors.verdeLima,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHistorialTab() {
    if (_loading && _turnos.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: SmartTransitColors.verdePrincipal,
        ),
      );
    }

    if (_error != null && _turnos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: SmartTransitColors.rojo,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: const TextStyle(color: SmartTransitColors.rojo),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _refresh,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_turnos.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        color: SmartTransitColors.verdePrincipal,
        child: const SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: 400,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    color: SmartTransitColors.verdePrincipal,
                    size: 64,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No hay turnos en el historial',
                    style: TextStyle(
                      color: SmartTransitColors.blanco,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Los turnos completados aparecerán aquí',
                    style: TextStyle(color: SmartTransitColors.verdeLima),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      color: SmartTransitColors.verdePrincipal,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: _turnos.length + (_hasMoreData ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _turnos.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(
                  color: SmartTransitColors.verdePrincipal,
                ),
              ),
            );
          }

          return _buildTurnoCard(_turnos[index]);
        },
      ),
    );
  }

  Widget _buildTurnoCard(Map<String, dynamic> turno) {
    final fechaInicio = DateTime.tryParse(turno['fechaInicio'] ?? '');
    final fechaFin = DateTime.tryParse(turno['fechaFin'] ?? '');
    final totalPasaje = turno['totalPasaje']?.toString() ?? '0';
    final cantidadPasaje = turno['cantidadPasaje']?.toString() ?? '0';
    final vehiculoPlaca = turno['vehiculo']?['placa'] ?? 'Sin placa';
    final rutaDescripcion = turno['ruta']?['descripcion'] ?? 'Sin descripción';

    final duracion = fechaInicio != null && fechaFin != null
        ? fechaFin.difference(fechaInicio)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeSecundario.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: SmartTransitColors.verdePrincipal.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con fecha y placa
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(fechaInicio),
                style: const TextStyle(
                  color: SmartTransitColors.blanco,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: SmartTransitColors.verdePrincipal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  vehiculoPlaca,
                  style: const TextStyle(
                    color: SmartTransitColors.verdePrincipal,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Ruta
          Text(
            rutaDescripcion,
            style: const TextStyle(
              color: SmartTransitColors.verdeLima,
              fontSize: 14,
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Stats del turno
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTurnoStat(
                'Pasajeros',
                cantidadPasaje,
                Icons.people,
              ),
              _buildTurnoStat(
                'Ingresos',
                'Bs. ${_formatMoney(totalPasaje)}',
                Icons.attach_money,
              ),
              if (duracion != null)
                _buildTurnoStat(
                  'Duración',
                  _formatDurationFromDuration(duracion),
                  Icons.schedule,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTurnoStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: SmartTransitColors.verdePrincipal, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: SmartTransitColors.blanco,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: SmartTransitColors.verdeLima,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Fecha desconocida';
    
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Hoy ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Ayer ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else {
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }

  String _formatMoney(dynamic amount) {
    if (amount == null) return '0.00';
    final double value = double.tryParse(amount.toString()) ?? 0.0;
    return value.toStringAsFixed(2);
  }

  String _formatDuration(dynamic minutes) {
    if (minutes == null) return '0 min';
    final int mins = (double.tryParse(minutes.toString()) ?? 0).round();
    if (mins >= 60) {
      final hours = mins ~/ 60;
      final remainingMins = mins % 60;
      return '${hours}h ${remainingMins}m';
    }
    return '${mins} min';
  }

  String _formatDurationFromDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes} min';
  }
}
