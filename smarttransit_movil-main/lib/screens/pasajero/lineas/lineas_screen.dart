// File: lib/screens/pasajero/lineas/lineas_screen.dart
import 'package:flutter/material.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/services/api_service.dart';
import 'package:smarttransit/config/app_config.dart';
import 'package:smarttransit/screens/pasajero/lineas/linea_detalle_screen.dart';

class LineasScreen extends StatefulWidget {
  const LineasScreen({super.key});

  @override
  State<LineasScreen> createState() => _LineasScreenState();
}

class _LineasScreenState extends State<LineasScreen> {
  List<dynamic> _lineas = [];
  List<dynamic> _filteredLineas = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchLineas();
  }

  Future<void> fetchLineas() async {
    setState(() => _loading = true);
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      if (token == null) throw Exception('Sesión expirada');
      
      print('🔑 Token disponible: ${token.substring(0, 20)}...');
      
      final lineas = await ApiService.getLineas(token: token);
      print('✅ Líneas obtenidas: ${lineas.length}');
      
      setState(() {
        _lineas = lineas;
        _filteredLineas = lineas;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error en fetchLineas: $e');
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar líneas: $e')),
        );
      }
    }
  }

  Future<void> _refreshData() async {
    try {
      // Actualizar datos locales del usuario
      await Provider.of<AuthProvider>(context, listen: false).fetchProfile();
      
      // Recargar líneas desde la API
      await fetchLineas();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterLineas(String value) {
    setState(() {
      _filteredLineas = _lineas.where((l) {
        final num = l['numero'].toString().toLowerCase();
        return num.contains(value.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: SafeArea(
        child: Column(
          children: [
            // Header moderno
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    SmartTransitColors.verdePrincipal,
                    SmartTransitColors.verdeSecundario,
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Líneas y rutas',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  // Barra de búsqueda moderna
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar línea...',
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      style: const TextStyle(color: Colors.black87),
                      onChanged: _filterLineas,
                    ),
                  ),
                ],
              ),
            ),
            
            // Contenido
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshData,
                color: SmartTransitColors.verdePrincipal,
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: SmartTransitColors.verdePrincipal,
                        ),
                      )
                    : _filteredLineas.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                              const Center(
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.directions_bus_outlined,
                                      size: 80,
                                      color: Colors.white54,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'No se encontraron líneas',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Desliza hacia abajo para actualizar',
                                      style: TextStyle(
                                        color: Colors.white54,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(20),
                            itemCount: _filteredLineas.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (context, i) {
                              final l = _filteredLineas[i];
                              return _buildLineaCard(l);
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLineaCard(Map<String, dynamic> linea) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartTransitColors.fondoTarjeta.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LineaDetalleScreen(lineaId: linea['id']),
              ),
            );
          },
          child: Row(
            children: [
              // Imagen o icono de la línea
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: SmartTransitColors.verdePrincipal.withOpacity(0.1),
                ),
                child: linea['foto'] != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          linea['foto'].toString().contains('http')
                              ? linea['foto']
                              : '${AppConfig.apiBaseUrl.replaceFirst('/api', '')}/storage/${linea['foto']}',
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.directions_bus,
                              color: SmartTransitColors.verdePrincipal,
                              size: 30,
                            );
                          },
                        ),
                      )
                    : const Icon(
                        Icons.directions_bus,
                        color: SmartTransitColors.verdePrincipal,
                        size: 30,
                      ),
              ),
              const SizedBox(width: 16),
              
              // Información de la línea
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${linea['numero']}',
                      style: const TextStyle(
                        color: SmartTransitColors.blanco,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          color: SmartTransitColors.verdeLima,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${linea['horaInicio']} - ${linea['horaFin']}',
                          style: TextStyle(
                            color: SmartTransitColors.blanco.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    if (linea['asociacion'] != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.business,
                            color: SmartTransitColors.verdeLima,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              linea['asociacion']['nombre'] ?? 'Sin asociación',
                              style: TextStyle(
                                color: SmartTransitColors.blanco.withOpacity(0.6),
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              
              // Flecha
              const Icon(
                Icons.arrow_forward_ios,
                color: SmartTransitColors.verdeLima,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
