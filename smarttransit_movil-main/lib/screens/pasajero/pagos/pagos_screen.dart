import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/services/api_service.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:intl/intl.dart';

class PagosScreen extends StatefulWidget {
  const PagosScreen({super.key});

  @override
  State<PagosScreen> createState() => _PagosScreenState();
}

class _PagosScreenState extends State<PagosScreen> {
  List<Map<String, dynamic>> _pagos = [];
  Map<String, dynamic>? _estadisticas;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMoreData = true;
  int _currentPage = 1;
  final int _perPage = 15;

  final ScrollController _scrollController = ScrollController();
  bool _showNfcCode = false; // Para mostrar/ocultar código NFC

  // Método auxiliar para conversión robusta de valores boolean
  bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Cargar datos después del primer frame para mejor rendimiento
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Optimización: Solo verificar cuando estamos cerca del final
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      if (!_isLoadingMore && _hasMoreData && !_isLoading) {
        _loadMoreData();
      }
    }
  }

  Future<void> _loadInitialData() async {
    if (_isLoading) return; // Evitar múltiples llamadas simultáneas

    setState(() => _isLoading = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.token != null) {
        final response = await ApiService.getHistorialPagos(
          token: auth.token!,
          page: 1,
          perPage: _perPage,
        );

        if (response['success'] == true) {
          setState(() {
            _pagos = List<Map<String, dynamic>>.from(response['pagos']['data']);
            _estadisticas = response['estadisticas'];
            _currentPage = 1;
            _hasMoreData =
                response['pagos']['current_page'] <
                response['pagos']['last_page'];
          });
        } else {
          _showError(response['message'] ?? 'Error cargando historial');
        }
      }
    } catch (e) {
      _showError('Error de conexión: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMoreData() async {
    if (_isLoadingMore || !_hasMoreData || _isLoading)
      return; // Optimización adicional

    setState(() => _isLoadingMore = true);

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.token != null) {
        final response = await ApiService.getHistorialPagos(
          token: auth.token!,
          page: _currentPage + 1,
          perPage: _perPage,
        );

        if (response['success'] == true) {
          setState(() {
            _pagos.addAll(
              List<Map<String, dynamic>>.from(response['pagos']['data']),
            );
            _currentPage++;
            _hasMoreData =
                response['pagos']['current_page'] <
                response['pagos']['last_page'];
          });
        }
      }
    } catch (e) {
      _showError('Error cargando más datos: $e');
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _toggleTarjetaNfc(bool newStatus) async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.token != null) {
        final response = await ApiService.toggleTarjetaNfc(
          token: auth.token!,
          isActive: newStatus,
        );

        if (response['success'] == true) {
          // Actualizar el usuario en el provider
          await auth.fetchProfile();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Estado actualizado'),
              backgroundColor: SmartTransitColors.verdePrincipal,
            ),
          );
        } else {
          _showError(response['message'] ?? 'Error actualizando tarjeta');
        }
      }
    } catch (e) {
      _showError('Error de conexión: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: SmartTransitColors.rojo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.user;

          if (user == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: SmartTransitColors.verdePrincipal,
              ),
            );
          }

          return Column(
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
                      'Pagos y Tarjeta NFC',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // Contenido con scroll
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadInitialData,
                  color: SmartTransitColors.verdePrincipal,
                  backgroundColor: SmartTransitColors.verdeInput,
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      // Contenido principal
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Tarjeta NFC (si existe)
                              if (user.tarjetaNfc != null) ...[
                                RepaintBoundary(
                                  child: _buildNfcCard(user.tarjetaNfc!),
                                ),
                                const SizedBox(height: 20),
                              ],

                              // Estadísticas
                              if (_estadisticas != null) ...[
                                RepaintBoundary(
                                  child: _buildEstadisticas(_estadisticas!),
                                ),
                                const SizedBox(height: 20),
                              ],

                              // Título del historial
                              if (_pagos.isNotEmpty || _isLoading)
                                const Text(
                                  'Historial de pagos',
                                  style: TextStyle(
                                    color: SmartTransitColors.blanco,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),

                      // Lista de pagos
                      if (_isLoading)
                        const SliverFillRemaining(
                          child: Center(
                            child: CircularProgressIndicator(
                              color: SmartTransitColors.verdePrincipal,
                            ),
                          ),
                        )
                      else if (_pagos.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    color: SmartTransitColors.verdeLima,
                                    size: 48,
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No hay pagos registrados',
                                    style: TextStyle(
                                      color: SmartTransitColors.blanco,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Tus viajes aparecerán aquí una vez\nque comiences a usar el sistema',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: SmartTransitColors.verdeLima,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index < _pagos.length) {
                                return RepaintBoundary(
                                  key: ValueKey(_pagos[index]['id'] ?? index),
                                  child: _buildPagoItem(_pagos[index]),
                                );
                              } else if (_isLoadingMore) {
                                return const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: SmartTransitColors.verdePrincipal,
                                    ),
                                  ),
                                );
                              }
                              return null;
                            },
                            childCount:
                                _pagos.length + (_isLoadingMore ? 1 : 0),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNfcCard(Map<String, dynamic> tarjeta) {
    // Conversión robusta para manejar int (0/1) o bool
    final bool isActive = _parseBool(tarjeta['isActive']) ?? false;
    final String codigo = tarjeta['codigo'] ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isActive
              ? [
                  SmartTransitColors.verdePrincipal,
                  SmartTransitColors.verdeSecundario,
                ]
              : [Colors.grey.shade600, Colors.grey.shade800],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isActive ? SmartTransitColors.verdePrincipal : Colors.grey)
                .withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.nfc, color: Colors.white, size: 28),
              const SizedBox(width: 12),
              const Text(
                'Tarjeta NFC',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isActive ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isActive ? 'ACTIVA' : 'INACTIVA',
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

          // Código NFC
          Row(
            children: [
              const Text(
                'Código: ',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              Expanded(
                child: Text(
                  _showNfcCode ? codigo : '•' * 12,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _showNfcCode = !_showNfcCode),
                icon: Icon(
                  _showNfcCode ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white70,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Botón para activar/desactivar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _toggleTarjetaNfc(!isActive),
              icon: Icon(isActive ? Icons.pause : Icons.play_arrow),
              label: Text(isActive ? 'Desactivar Tarjeta' : 'Activar Tarjeta'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive
                    ? Colors.red.shade600
                    : Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstadisticas(Map<String, dynamic> estadisticas) {
    final ultimos30 = estadisticas['ultimos_30_dias'] ?? {};

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeInput.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Últimos 30 días',
            style: TextStyle(
              color: SmartTransitColors.verdePrincipal,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Viajes',
                  '${ultimos30['total_viajes'] ?? 0}',
                  Icons.directions_bus,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Gastado',
                  'Bs ${ultimos30['total_gastado']?.toStringAsFixed(2) ?? '0.00'}',
                  Icons.attach_money,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Con Tarjeta',
                  '${ultimos30['pagos_con_tarjeta'] ?? 0}',
                  Icons.nfc,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Con Celular',
                  '${ultimos30['pagos_con_celular'] ?? 0}',
                  Icons.phone_android,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: SmartTransitColors.verdeLima, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: SmartTransitColors.blanco,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: SmartTransitColors.verdeLima,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagoItem(Map<String, dynamic> pago) {
    final DateTime fecha = DateTime.parse(pago['fecha']);
    final String tipoPago = pago['tipoPago'] ?? '';
    final double costo = pago['costo']?.toDouble() ?? 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeInput.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: SmartTransitColors.verdePrincipal.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              tipoPago == 'nfc_card' ? Icons.nfc : Icons.phone_android,
              color: SmartTransitColors.verdePrincipal,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${pago['numeroLinea'] ?? 'N/A'}',
                  style: const TextStyle(
                    color: SmartTransitColors.blanco,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  DateFormat('dd/MM/yyyy HH:mm').format(fecha),
                  style: const TextStyle(
                    color: SmartTransitColors.verdeLima,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Bs ${costo.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: SmartTransitColors.verdePrincipal,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                tipoPago == 'nfc_card' ? 'Tarjeta' : 'Celular',
                style: const TextStyle(
                  color: SmartTransitColors.verdeLima,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
