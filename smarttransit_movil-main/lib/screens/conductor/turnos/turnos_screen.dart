// File: lib/screens/conductor/turnos/turnos_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/providers/turno_provider.dart';
import 'package:smarttransit/providers/conductor_provider.dart';
import 'package:smarttransit/services/location_service.dart';
import 'package:smarttransit/models/ubicacion_model.dart';
import 'package:smarttransit/screens/conductor/turnos/turno_activo_screen.dart';
import 'package:smarttransit/theme/theme.dart';

class TurnosScreen extends StatefulWidget {
  const TurnosScreen({super.key});

  @override
  State<TurnosScreen> createState() => _TurnosScreenState();
}

class _TurnosScreenState extends State<TurnosScreen> {
  bool _loading = false;
  int? _selectedVehiculoId;
  int? _selectedRutaId;
  GoogleMapController? _mapController;
  UbicacionModel? _currentLocation;
  final Set<Polyline> _polylines = {};
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initializeLocation();
    // Usar addPostFrameCallback para evitar el error de setState durante build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkExistingTurno();
    });
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Solo verificar turno activo si no se está cargando algo
    if (!_loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkExistingTurnoSilent();
      });
    }
  }

  Future<void> _checkExistingTurnoSilent() async {
    // Verificación silenciosa que no navega automáticamente
    final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
    
    // Solo navegar si realmente no hay turno activo conocido
    if (turnoProvider.hasTurnoActivo && turnoProvider.turnoActivo != null) {
      // Solo navegar si no estamos ya en proceso de navegación
      if (ModalRoute.of(context)?.isCurrent == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _navigateToTurnoActivo();
        });
      }
    }
  }

  @override
  void dispose() {
    // 🔧 FIX: Limpiar recursos de GoogleMaps para evitar memory leaks
    _mapController?.dispose();
    _markers.clear();
    _polylines.clear();
    super.dispose();
  }

  Future<void> _checkExistingTurno() async {
    // Verificar si hay un turno activo al inicializar la pantalla
    final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (authProvider.token != null && !turnoProvider.hasTurnoActivo) {
      try {
        // ⚡ OPTIMIZACIÓN: Pasar usuario para datos estáticos al recuperar turno
        await turnoProvider.verificarTurnoActivo(
          authProvider.token!, 
          user: authProvider.user, // Puede ser null si no se ha cargado aún
        );
        print('🔍 Verificación de turno completada');
        
        // Si después de verificar hay un turno activo, navegar automáticamente
        if (turnoProvider.hasTurnoActivo && turnoProvider.turnoActivo != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _navigateToTurnoActivo();
          });
        }
      } catch (e) {
        print('🚨 Error verificando turno: $e');
      }
    } else if (turnoProvider.hasTurnoActivo && turnoProvider.turnoActivo != null) {
      // Si ya hay un turno activo, navegar inmediatamente
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToTurnoActivo();
      });
    }
  }

  void _navigateToTurnoActivo() {
    final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
    if (turnoProvider.turnoActivo != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => TurnoActivoScreen(turno: turnoProvider.turnoActivo!),
        ),
      );
    }
  }

  Future<void> _initializeLocation() async {
    try {
      final location = await LocationService.instance.getCurrentLocation();
      if (location != null && mounted) {
        setState(() {
          _currentLocation = location;
          _updateLocationMarker();
        });
      }
    } catch (e) {
      print('🚨 Error obteniendo ubicación: $e');
    }
  }

  void _updateLocationMarker() {
    // 🔧 REMOVED: Eliminado marcador azul manual ya que GoogleMaps ya tiene punto azul por defecto
    // El punto azul por defecto de Google Maps es suficiente
    print('📍 Ubicación actualizada: ${_currentLocation?.latLng}');
  }

  void _onRutaSelected(int rutaId, List<Map<String, dynamic>> rutas) {
    setState(() {
      _selectedRutaId = rutaId;
    });

    // Encontrar la ruta seleccionada y dibujar polyline
    final selectedRuta = rutas.firstWhere(
      (ruta) => ruta['id'] == rutaId,
      orElse: () => <String, dynamic>{},
    );

    if (selectedRuta.isNotEmpty) {
      final puntos = selectedRuta['puntos'] as List<dynamic>? ?? [];
      print('📍 Ruta seleccionada: ${selectedRuta['descripcion']} - ID: $rutaId');
      print('📍 Puntos encontrados: ${puntos.length}');
      
      if (puntos.isEmpty) {
        print('⚠️ PROBLEMA: Ruta sin puntos. Datos de la ruta: $selectedRuta');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ La ruta seleccionada no tiene puntos definidos'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      
      print('📍 Dibujando ruta con ${puntos.length} puntos');
      _updateRoutePolyline(puntos.cast<Map<String, dynamic>>());
    } else {
      print('⚠️ No se encontró la ruta con ID: $rutaId');
    }
  }

  void _updateRoutePolyline(List<Map<String, dynamic>> puntos) {
    setState(() {
      _polylines.clear();
      
      if (puntos.isNotEmpty) {
        final routePoints = <LatLng>[];
        for (final punto in puntos) {
          try {
            final lat = _parseToDouble(punto['latitud']);
            final lng = _parseToDouble(punto['longitud']);
            if (lat != null && lng != null) {
              routePoints.add(LatLng(lat, lng));
              print('✅ Punto añadido: $lat, $lng');
            }
          } catch (e) {
            print('❌ Error parsing punto: $e');
          }
        }

        if (routePoints.isNotEmpty) {
          print('🗺️ Creando polyline con ${routePoints.length} puntos');
          _polylines.add(
            Polyline(
              polylineId: const PolylineId('selected_route'),
              points: routePoints,
              color: SmartTransitColors.verdePrincipal,
              width: 4,
              patterns: [PatternItem.dash(10), PatternItem.gap(5)],
            ),
          );

          // Centrar mapa en la ruta
          if (routePoints.length > 1) {
            final bounds = _boundsFromLatLngList(routePoints);
            _mapController?.animateCamera(
              CameraUpdate.newLatLngBounds(bounds, 100),
            );
          }
        } else {
          print('❌ No se pudieron crear puntos de ruta');
        }
      }
    });
  }

  double? _parseToDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double x0 = list.first.latitude, x1 = list.first.latitude;
    double y0 = list.first.longitude, y1 = list.first.longitude;
    for (final latLng in list) {
      if (latLng.latitude > x1) x1 = latLng.latitude;
      if (latLng.latitude < x0) x0 = latLng.latitude;
      if (latLng.longitude > y1) y1 = latLng.longitude;
      if (latLng.longitude < y0) y0 = latLng.longitude;
    }
    return LatLngBounds(
      southwest: LatLng(x0, y0),
      northeast: LatLng(x1, y1),
    );
  }

  Future<void> _iniciarTurno() async {
    if (_selectedVehiculoId == null || _selectedRutaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona vehículo y ruta')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final token = authProvider.token!;
      final user = authProvider.user!; // Necesitamos el usuario para datos estáticos
      
      await Provider.of<TurnoProvider>(context, listen: false).iniciarTurno(
        token: token,
        vehiculoId: _selectedVehiculoId!,
        rutaId: _selectedRutaId!,
        user: user, // ⚡ OPTIMIZACIÓN: Pasar usuario para datos estáticos
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Turno iniciado exitosamente'),
            backgroundColor: SmartTransitColors.verdePrincipal,
          ),
        );
        
        // Navegar a la pantalla de turno activo
        _navigateToTurnoActivo();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _finalizarTurnoForzado() async {
    // Mostrar diálogo de confirmación
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SmartTransitColors.verdeSecundario,
        title: const Text(
          'Finalizar Turno Forzado',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Esto finalizará cualquier turno activo que pueda existir. ¿Estás seguro?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: SmartTransitColors.rojo),
            child: const Text('Finalizar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _loading = true);

      try {
        final token = Provider.of<AuthProvider>(context, listen: false).token!;
        final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
        
        // Usar el método del provider
        await turnoProvider.finalizarTurnoForzado(token: token);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Turno finalizado forzadamente'),
              backgroundColor: SmartTransitColors.verdePrincipal,
            ),
          );

          // Resetear selecciones
          setState(() {
            _selectedVehiculoId = null;
            _selectedRutaId = null;
            _polylines.clear();
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    }
  }

  Future<void> _handleAbandonedTurn() async {
    final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (authProvider.token == null) return;
    
    try {
      // Verificar si hay un turno abandonado
      final hasAbandonedTurn = await turnoProvider.verificarTurnoAbandonado(authProvider.token!);
      
      if (hasAbandonedTurn) {
        // Mostrar dialog de confirmación
        final shouldFinalize = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Turno Abandonado'),
            content: const Text(
              'Se detectó un turno activo que fue abandonado anteriormente. '
              '¿Deseas finalizarlo automáticamente?'
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Finalizar'),
              ),
            ],
          ),
        );
        
        if (shouldFinalize == true) {
          setState(() => _loading = true);
          
          try {
            await turnoProvider.finalizarTurnoAbandonado(authProvider.token!);
            
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Turno abandonado finalizado exitosamente'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error al finalizar turno: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          } finally {
            if (mounted) setState(() => _loading = false);
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No hay turnos abandonados'),
              backgroundColor: Colors.blue,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al verificar turnos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildCompactPreparationCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SmartTransitColors.fondoTarjeta.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: SmartTransitColors.verdePrincipal.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.directions_car,
            size: 24,
            color: SmartTransitColors.verdePrincipal,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Configurar turno de trabajo',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactRutaSelector(List<Map<String, dynamic>> rutas, ConductorProvider conductorProvider) {
    return Container(
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeInput.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<int>(
        value: _selectedRutaId,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          hintText: 'Seleccionar ruta',
          hintStyle: TextStyle(color: Colors.white70),
        ),
        dropdownColor: SmartTransitColors.verdeSecundario,
        style: const TextStyle(color: Colors.white),
        items: rutas.map((ruta) {
          final descripcion = ruta['descripcion']?.toString() ?? 'Sin descripción';
          final sentido = ruta['sentido']?.toString() ?? '';
          final linea = conductorProvider.linea;
          final numeroLinea = linea?['numero']?.toString() ?? '';

          String displayText = descripcion;
          if (numeroLinea.isNotEmpty) {
            displayText = '$numeroLinea - $descripcion';
            if (sentido.isNotEmpty) {
              displayText += ' ($sentido)';
            }
          }

          return DropdownMenuItem<int>(
            value: int.tryParse(ruta['id'].toString()) ?? 0,
            child: Text(displayText),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            _onRutaSelected(value, rutas);
          }
        },
      ),
    );
  }

  Widget _buildCompactIniciarTurnoButton(bool canStart) {
    return ElevatedButton.icon(
      onPressed: (_loading || !canStart) ? null : _iniciarTurno,
      style: ElevatedButton.styleFrom(
        backgroundColor: SmartTransitColors.verdePrincipal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: _loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.play_arrow, size: 18),
      label: Text(
        _loading ? 'Iniciando...' : 'Iniciar',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCompactFinalizarForzadoButton() {
    return ElevatedButton.icon(
      onPressed: _loading ? null : _finalizarTurnoForzado,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: _loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.warning, size: 18),
      label: Text(
        _loading ? 'Forzando...' : 'Forzar',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCompactVerificarAbandonadoButton() {
    return ElevatedButton.icon(
      onPressed: _loading ? null : _handleAbandonedTurn,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: _loading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.find_replace, size: 18),
      label: Text(
        _loading ? 'Verificando...' : 'Verificar',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCompactWarningMessages(List<dynamic> vehiculosDisponibles, List<dynamic> rutas) {
    return Column(
      children: [
        if (vehiculosDisponibles.isEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning, color: Colors.orange, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No tienes vehículos disponibles',
                    style: TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (rutas.isEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning, color: Colors.orange, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No hay rutas disponibles',
                    style: TextStyle(color: Colors.orange, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Column(
        children: [
          // Header compacto
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            //padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
            child: const Text(
              'Configuración de Turno',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Contenido principal
          Expanded(
            child: Consumer2<TurnoProvider, ConductorProvider>(
              builder: (context, turnoProvider, conductorProvider, child) {
                final isRecovering = turnoProvider.isRecovering;
                final vehiculosDisponibles = conductorProvider.vehiculosDisponibles;
                final rutas = conductorProvider.rutas;

                // Establecer vehículo automáticamente si hay solo uno
                if (_selectedVehiculoId == null && vehiculosDisponibles.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _selectedVehiculoId = vehiculosDisponibles.first.id;
                    });
                  });
                }

                // Mostrar loading si está recuperando turno
                if (isRecovering) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: SmartTransitColors.verdePrincipal),
                        SizedBox(height: 16),
                        Text(
                          'Verificando turno activo...',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  );
                }

                // Mostrar loading si está cargando datos
                if (conductorProvider.loading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: SmartTransitColors.verdePrincipal),
                        SizedBox(height: 16),
                        Text(
                          'Cargando datos del conductor...',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  );
                }

                // Mostrar error si hay problemas
                if (conductorProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${conductorProvider.error}',
                          style: const TextStyle(color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () async {
                            final authProvider = Provider.of<AuthProvider>(context, listen: false);
                            try {
                              await authProvider.fetchProfile();
                              final user = authProvider.user;
                              if (user != null && user.isConductor) {
                                conductorProvider.loadFromUser(user);
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error al actualizar: $e')),
                              );
                            }
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    // Mapa optimizado - más espacio
                    Expanded(
                      flex: 5, // Aumentado de 3 a 5
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(12, 8, 12, 8), // Márgenes más compactos
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12), // Bordes más pequeños
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _currentLocation != null
                              ? GoogleMap(
                                  onMapCreated: (controller) {
                                    _mapController = controller;
                                    print('🗺️ GoogleMap creado en TurnosScreen');
                                  },
                                  initialCameraPosition: CameraPosition(
                                    target: _currentLocation!.latLng,
                                    zoom: 14,
                                  ),
                                  markers: _markers,
                                  polylines: _polylines,
                                  myLocationEnabled: true,
                                  myLocationButtonEnabled: true,
                                  mapType: MapType.normal,
                                  // Configuraciones optimizadas
                                  compassEnabled: true,
                                  rotateGesturesEnabled: true,
                                  scrollGesturesEnabled: true,
                                  tiltGesturesEnabled: false,
                                  zoomGesturesEnabled: true,
                                  zoomControlsEnabled: false,
                                  mapToolbarEnabled: false,
                                  trafficEnabled: false,
                                  buildingsEnabled: false,
                                )
                              : const Center(
                                  child: CircularProgressIndicator(
                                    color: SmartTransitColors.verdePrincipal,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    // Panel de control compacto - scroll habilitado
                    Expanded(
                      flex: 3, // Reducido de 2 a 3 para mejor balance
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Card de preparación más compacto
                              //_buildCompactPreparationCard(),
                              //const SizedBox(height: 12),
                              
                              if (rutas.isNotEmpty) ...[
                                _buildCompactRutaSelector(rutas, conductorProvider),
                                const SizedBox(height: 12),
                              ],
                              
                              _buildCompactIniciarTurnoButton(
                                vehiculosDisponibles.isNotEmpty && 
                                rutas.isNotEmpty && 
                                _selectedRutaId != null
                              ),
                              
                              const SizedBox(height: 8),
                              
                              // Botones secundarios en fila para ahorrar espacio
                              Row(
                                children: [
                                  Expanded(child: _buildCompactFinalizarForzadoButton()),
                                  const SizedBox(width: 8),
                                  Expanded(child: _buildCompactVerificarAbandonadoButton()),
                                ],
                              ),
                              
                              // Mensajes de advertencia compactos
                              if (vehiculosDisponibles.isEmpty || rutas.isEmpty) ...[
                                const SizedBox(height: 12),
                                _buildCompactWarningMessages(vehiculosDisponibles, rutas),
                              ],
                              
                              const SizedBox(height: 8), // Padding final
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
