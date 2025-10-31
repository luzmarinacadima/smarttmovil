// File: lib/screens/conductor/turnos/turno_activo_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/providers/turno_provider.dart';
import 'package:smarttransit/providers/conductor_provider.dart';
import 'package:smarttransit/services/location_service.dart';
import 'package:smarttransit/models/ubicacion_model.dart';
import 'package:smarttransit/models/turno_model.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:smarttransit/widgets/nfc_payment_compact_widget.dart';

class TurnoActivoScreen extends StatefulWidget {
  final TurnoModel turno;

  const TurnoActivoScreen({super.key, required this.turno});

  @override
  State<TurnoActivoScreen> createState() => _TurnoActivoScreenState();
}

class _TurnoActivoScreenState extends State<TurnoActivoScreen> {
  bool _loading = false;
  GoogleMapController? _mapController;
  UbicacionModel? _currentLocation;
  final Set<Polyline> _polylines = {};
  final Set<Marker> _markers = {};
  BitmapDescriptor? _busIcon;
  
  // 🧭 NAVEGACIÓN: Estado del modo de navegación
  bool _navigationMode = false;
  bool _navigationLoading = false;
  Timer? _navigationTimer;
  StreamSubscription<UbicacionModel>? _locationSubscription;
  
  // 🎯 OPTIMIZACIÓN ULTRA-AGRESIVA: Control de frames y memoria
  Timer? _cameraUpdateTimer;
  DateTime? _lastCameraUpdate;
  LatLng? _lastNavigationPosition;
  DateTime? _lastMarkerUpdate; // Control de actualizaciones de marcador
  bool _isUpdatingCamera = false; // Prevenir actualizaciones simultáneas
  bool _isUpdatingMarker = false; // Control de marcadores
  int _logCounter = 0; // Reducir logs debug drasticamente

  @override
  void initState() {
    super.initState();
    _createBusIcon();
    _initializeScreen();
    _startLocationListener();
  }

  /// Iniciar listener para actualizaciones de ubicación constantes
  void _startLocationListener() {
    // Escuchar cambios de ubicación para actualizar el marcador
    _locationSubscription = LocationService.instance.locationStream.listen((ubicacion) {
      if (mounted) {
        setState(() {
          _currentLocation = ubicacion;
        });
        
        // 🔍 DEBUG: Log de frecuencia de actualización (reducido)
        if (DateTime.now().millisecondsSinceEpoch % 10000 < 1000) { // Solo cada 10 segundos
          print('📍 UBICACIÓN CONDUCTOR: Nueva posición - GPS: ${ubicacion.latLng} - Modo navegación: $_navigationMode');
        }
        
        if (_navigationMode) {
          // Modo navegación activo: usar cámara especial y marcador
          _updateNavigationCamera(ubicacion);
        } else {
          // Modo normal: solo actualizar marcador
          _updateLocationMarker();
        }
      }
    });
    
    // Iniciar seguimiento de ubicación si no está activo
    if (!LocationService.instance.isTracking) {
      LocationService.instance.startLocationTracking();
    }
  }

  Future<void> _createBusIcon() async {
    try {
      // 🎯 OPTIMIZACIÓN: Tamaño más pequeño para mejor rendimiento
      _busIcon = await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(size: Size(48, 48)), // Reducido de 52 a 48
        'assets/bus_icon.png',
      );
      print('✅ Ícono de autobús cargado exitosamente (48x48)');
    } catch (e) {
      print('⚠️ No se pudo cargar el ícono de autobús: $e');
      print('🔄 Intentando con ícono de respaldo...');
      
      // Intentar con el ícono anterior como respaldo
      try {
        _busIcon = await BitmapDescriptor.fromAssetImage(
          const ImageConfiguration(size: Size(48, 48)),
          'assets/bus_icon96.png',
        );
        print('✅ Ícono de respaldo cargado exitosamente');
      } catch (e2) {
        print('⚠️ Tampoco se pudo cargar el ícono de respaldo: $e2');
        print('🔄 Usando marcador por defecto');
        // Usar un marcador por defecto
        _busIcon = BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueBlue,
        );
      }
    }
  }

  @override
  void dispose() {
    print('🧹 Limpiando recursos ULTRA-OPTIMIZADOS...');
    
    // 🧭 NAVEGACIÓN: Limpiar modo de navegación
    _stopNavigationMode();
    
    // 🎯 OPTIMIZACIÓN EXTREMA: Limpiar TODOS los timers
    _cameraUpdateTimer?.cancel();
    _cameraUpdateTimer = null;
    _navigationTimer?.cancel();
    _navigationTimer = null;
    
    // Resetear flags de control
    _isUpdatingCamera = false;
    _isUpdatingMarker = false;
    
    // Limpiar referencias de optimización
    _lastCameraUpdate = null;
    _lastNavigationPosition = null;
    _lastMarkerUpdate = null;
    
    // Limpiar suscripción de ubicación principal
    _locationSubscription?.cancel();
    _locationSubscription = null;
    
    // Limpiar controlador del mapa de forma segura
    try {
      _mapController?.dispose();
      _mapController = null;
      print('✅ GoogleMapController limpiado');
    } catch (e) {
      print('⚠️ Error limpiando GoogleMapController: $e');
    }
    
    // Limpiar marcadores y polylines
    try {
      _markers.clear();
      _polylines.clear();
      print('✅ Marcadores y polylines limpiados');
    } catch (e) {
      print('⚠️ Error limpiando marcadores: $e');
    }
    
    // Limpiar ícono personalizado
    try {
      _busIcon = null;
      print('✅ Ícono de autobús limpiado');
    } catch (e) {
      print('⚠️ Error limpiando ícono: $e');
    }
    
    print('✅ Recursos ULTRA-OPTIMIZADOS limpiados completamente');
    super.dispose();
  }

  Future<void> _initializeScreen() async {
    await _initializeLocation();
    // No cargar ruta aquí, se carga cuando el mapa esté listo
  }

  Future<void> _initializeLocation() async {
    if (!mounted) return;

    try {
      print('📍 Obteniendo ubicación inicial...');
      final location = await LocationService.instance.getCurrentLocation();
      if (location != null && mounted) {
        print('✅ Ubicación inicial obtenida: ${location.latLng}');
        setState(() {
          _currentLocation = location;
          _updateLocationMarker();
        });
      } else {
        print('⚠️ No se pudo obtener ubicación inicial');
        // Intentar obtener ubicación de respaldo después de un delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _retryLocationInitialization();
        });
      }
    } catch (e) {
      print('🚨 Error obteniendo ubicación inicial: $e');
      if (mounted) {
        // Intentar obtener ubicación de respaldo
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) _retryLocationInitialization();
        });
      }
    }
  }

  Future<void> _retryLocationInitialization() async {
    if (!mounted) return;

    try {
      print('🔄 Reintentando obtener ubicación...');
      final location = await LocationService.instance.getCurrentLocation();
      if (location != null && mounted) {
        print('✅ Ubicación obtenida en reintento: ${location.latLng}');
        setState(() {
          _currentLocation = location;
          _updateLocationMarker();
        });
      }
    } catch (e) {
      print('🚨 Error en reintento de ubicación: $e');
      // Si falla completamente, usar ubicación por defecto de Cochabamba
      if (mounted) {
        setState(() {
          _currentLocation = UbicacionModel(
            latitud: -17.3895,
            longitud: -66.1568,
            timestamp: DateTime.now(),
          );
          _updateLocationMarker();
        });
        print('🔄 Usando ubicación por defecto de Cochabamba');
      }
    }
  }

  Future<void> _loadRoutePolyline() async {
    if (!mounted || _mapController == null) {
      print(
        '⚠️ No se puede cargar polyline: widget desmontado o mapa no inicializado',
      );
      return;
    }

    try {
      final conductorProvider = Provider.of<ConductorProvider>(
        context,
        listen: false,
      );
      final rutas = conductorProvider.rutas;

      print('🔍 Buscando ruta con ID: ${widget.turno.rutaId}');
      print(
        '🔍 Rutas disponibles: ${rutas.map((r) => '${r['id']}: ${r['descripcion']}').toList()}',
      );

      final ruta = rutas.firstWhere(
        (r) => r['id'] == widget.turno.rutaId,
        orElse: () => <String, dynamic>{},
      );

      if (ruta.isNotEmpty && mounted) {
        final puntos = ruta['puntos'] as List<dynamic>? ?? [];
        print(
          '📍 Ruta encontrada: ${ruta['descripcion']} - ${puntos.length} puntos',
        );

        if (puntos.isEmpty) {
          print('⚠️ PROBLEMA: Ruta activa sin puntos. Datos: $ruta');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('⚠️ La ruta activa no tiene puntos definidos'),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }

        print('📍 Cargando ruta con ${puntos.length} puntos');
        if (mounted) {
          _updateRoutePolyline(puntos.cast<Map<String, dynamic>>());
          
          // 🗺️ MAP MATCHING: Configurar puntos de ruta en el provider
          final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
          turnoProvider.configurarPuntosRuta(puntos.cast<Map<String, dynamic>>());
        }
      } else if (mounted) {
        print('⚠️ No se encontró la ruta con ID: ${widget.turno.rutaId}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '⚠️ No se encontró la ruta ID: ${widget.turno.rutaId}',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('🚨 Error cargando ruta: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando ruta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _updateLocationMarker() {
    if (_currentLocation == null) return;

    try {
      // 🗺️ MAP MATCHING: Usar ubicación con map matching si está disponible
      final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
      LatLng markerPosition = _currentLocation!.latLng;
      
      // Intentar map matching si hay puntos de ruta disponibles
      if (turnoProvider.routePoints != null && turnoProvider.routePoints!.isNotEmpty) {
        final snappedLocation = LocationService.instance.snapToRoute(
          _currentLocation!.latLng,
          turnoProvider.routePoints!,
          toleranceMeters: 12.0,
        );
        
        if (snappedLocation != null) {
          markerPosition = snappedLocation;
          final distance = _calculateDistance(_currentLocation!.latLng, snappedLocation);
          print('🗺️ CONDUCTOR MAP MATCHING: GPS: ${_currentLocation!.latLng} → Corregido: $snappedLocation (${distance.toStringAsFixed(2)}m)');
        } else {
          print('🗺️ CONDUCTOR FUERA RUTA: GPS: ${_currentLocation!.latLng} - Usando posición real');
        }
      }

      // Usar método unificado para actualizar marcador del autobús
      _updateBusMarkerLocation(markerPosition);
      
    } catch (e) {
      print('🚨 Error actualizando marcador: $e');
      // En caso de error, usar ubicación GPS sin procesar
      if (_currentLocation != null) {
        _updateBusMarkerLocation(_currentLocation!.latLng);
      }
    }
  }

  void _updateRoutePolyline(List<Map<String, dynamic>> puntos) {
    if (!mounted) {
      print('⚠️ No se puede actualizar polyline: widget desmontado');
      return;
    }

    try {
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
              }
            } catch (e) {
              print('❌ Error parsing punto: $e');
            }
          }

          if (routePoints.isNotEmpty) {
            print('🗺️ Polyline creado con ${routePoints.length} puntos');
            _polylines.add(
              Polyline(
                polylineId: const PolylineId('active_route'),
                points: routePoints,
                color: SmartTransitColors.verdePrincipal,
                width: 5,
                patterns: [PatternItem.dash(15), PatternItem.gap(5)],
              ),
            );

            // Centrar mapa en la ruta con validación adicional
            if (routePoints.length > 1 && _mapController != null && mounted) {
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted && _mapController != null) {
                  try {
                    final bounds = _boundsFromLatLngList(routePoints);
                    _mapController!.animateCamera(
                      CameraUpdate.newLatLngBounds(bounds, 100),
                    );
                    print('✅ Mapa centrado en la ruta');
                  } catch (e) {
                    print('⚠️ Error centrando mapa: $e');
                  }
                }
              });
            }
          }
        }
      });
    } catch (e) {
      print('🚨 Error actualizando polyline: $e');
    }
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
    return LatLngBounds(southwest: LatLng(x0, y0), northeast: LatLng(x1, y1));
  }

  Future<void> _finalizarTurno() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SmartTransitColors.verdeSecundario,
        title: const Text(
          'Finalizar Turno',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '¿Estás seguro de que quieres finalizar el turno?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartTransitColors.rojo,
            ),
            child: const Text(
              'Finalizar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _loading = true);

      try {
        final token = Provider.of<AuthProvider>(context, listen: false).token!;
        await Provider.of<TurnoProvider>(
          context,
          listen: false,
        ).finalizarTurno(token: token);

        if (mounted) {
          // Navegar de vuelta al HomeConductor
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/home_conductor', // Ruta específica del HomeConductor
            (route) => false, // Limpiar toda la pila de navegación
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Turno finalizado exitosamente'),
              backgroundColor: SmartTransitColors.verdePrincipal,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        }
      } finally {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    }
  }

  Future<void> _finalizarTurnoForzado() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: SmartTransitColors.verdeSecundario,
        title: const Text(
          'Finalizar Turno Forzado',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Esto finalizará el turno forzadamente. ¿Estás seguro?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartTransitColors.rojo,
            ),
            child: const Text(
              'Finalizar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _loading = true);

      try {
        final token = Provider.of<AuthProvider>(context, listen: false).token!;
        final turnoProvider = Provider.of<TurnoProvider>(
          context,
          listen: false,
        );

        await turnoProvider.finalizarTurnoForzado(token: token);

        if (mounted) {
          // Navegar de vuelta al HomeConductor
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/home_conductor', // Ruta específica del HomeConductor
            (route) => false, // Limpiar toda la pila de navegación
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Turno finalizado forzadamente'),
              backgroundColor: SmartTransitColors.verdePrincipal,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        }
      } finally {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
    }
  }

  /// 🧭 NAVEGACIÓN: Activar/desactivar modo de navegación
  void _toggleNavigationMode() async {
    // Prevenir múltiples activaciones simultáneas
    if (_navigationLoading) return;
    
    if (_navigationMode) {
      // Desactivar navegación
      _stopNavigationMode();
      _showNavigationMessage('Modo navegación desactivado');
      return;
    }
    
    // Activar navegación
    setState(() => _navigationLoading = true);
    _showNavigationMessage('Activando modo navegación...');
    
    try {
      // Verificar que tenemos datos de ruta
      final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
      if (turnoProvider.routePoints == null || turnoProvider.routePoints!.isEmpty) {
        throw 'No hay datos de ruta disponibles';
      }
      
      // Verificar ubicación actual
      final ubicacion = await LocationService.instance.getCurrentLocation();
      if (ubicacion == null) {
        throw 'No se pudo obtener la ubicación actual';
      }
      
      // Verificar que estamos cerca de la ruta (CORREGIDO: misma tolerancia que map matching)
      final snappedLocation = LocationService.instance.snapToRoute(
        ubicacion.latLng,
        turnoProvider.routePoints!,
        toleranceMeters: 12.0, // CORREGIDO: misma tolerancia que map matching continuo
      );
      
      if (snappedLocation == null) {
        throw 'Debe estar cerca de la ruta para activar la navegación (máximo 12 metros)';
      }
      
      // Todo OK - activar navegación
      setState(() {
        _navigationMode = true;
        _navigationLoading = false;
      });
      
      _startNavigationMode();
      
      // 📢 MEJORA: Mostrar mensaje después de primera actualización exitosa
      // No mostrar inmediatamente, esperar a que funcione realmente
      
    } catch (error) {
      print('🚨 Error activando navegación: $error');
      setState(() {
        _navigationMode = false;
        _navigationLoading = false;
      });
      _showNavigationMessage('Error: $error');
    }
  }

  /// 📢 Mostrar mensaje de navegación con overlay personalizado
  void _showNavigationMessage(String message) {
    print('🧭 NAVEGACIÓN: $message');
    
    // Mostrar un toast-like message en la parte superior de la pantalla
    if (mounted) {
      final overlay = Overlay.of(context);
      late OverlayEntry overlayEntry;
      
      overlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          top: MediaQuery.of(context).padding.top + 90, // Debajo del header
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: SmartTransitColors.verdeSecundario.withOpacity(0.95),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.navigation,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      
      overlay.insert(overlayEntry);
      
      // Remover el overlay después de 3 segundos
      Timer(const Duration(seconds: 3), () {
        if (overlayEntry.mounted) {
          overlayEntry.remove();
        }
      });
    }
  }

  /// Iniciar modo de navegación
  void _startNavigationMode() {
    print('🧭 Activando modo de navegación');
    
    // 🔄 MEJORA: Resetear contador para feedback inmediato
    _logCounter = 0;
    
    // 🚀 PRIMERA ACTUALIZACIÓN INMEDIATA: Forzar actualización inicial
    Future.delayed(const Duration(milliseconds: 500), () async {
      if (mounted && _navigationMode && _currentLocation != null) {
        print('🎯 Ejecutando primera actualización de navegación...');
        _updateNavigationCamera(_currentLocation!);
      }
    });
    
    // La suscripción de ubicación ya está activa desde initState
    // El modo navegación usará la misma suscripción pero procesará
    // las ubicaciones de manera diferente en _updateNavigationCamera
    
    // Iniciar seguimiento de ubicación si no está activo
    if (!LocationService.instance.isTracking) {
      LocationService.instance.startLocationTracking();
    }
  }

  /// Detener modo de navegación  
  void _stopNavigationMode() {
    print('🧭 Desactivando modo de navegación');
    
    setState(() {
      _navigationMode = false;
      _navigationLoading = false;
    });
    
    _navigationTimer?.cancel();
    _navigationTimer = null;
    
    // 🎯 OPTIMIZACIÓN: Cancelar timer de cámara y resetear posición
    _cameraUpdateTimer?.cancel();
    _cameraUpdateTimer = null;
    _lastNavigationPosition = null;
    
    // No cancelamos _locationSubscription aquí porque es usada tanto para
    // navegación como para actualización normal del marcador
    
    // Resetear cámara del mapa cuando se desactive (sin inclinación)
    _resetMapCamera();
  }

  /// Resetear cámara del mapa a vista normal
  void _resetMapCamera() async {
    if (_mapController == null) return;
    
    try {
      // Obtener ubicación actual para resetear el mapa
      final ubicacion = await LocationService.instance.getCurrentLocation();
      if (ubicacion != null) {
        await _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: ubicacion.latLng,
              zoom: 16.0,
              bearing: 0.0,
              tilt: 0.0, // Vista 2D normal
            ),
          ),
        );
      }
    } catch (e) {
      print('⚠️ Error reseteando cámara del mapa: $e');
    }
  }

  /// 🎯 NAVEGACIÓN INTELIGENTE: Debounce balanceado para responsividad vs rendimiento
  void _updateNavigationCamera(UbicacionModel ubicacion) async {
    if (_mapController == null || !_navigationMode || _isUpdatingCamera) return;
    
    // 🎯 PRIMERA ACTUALIZACIÓN: Sin debounce para respuesta inmediata
    if (_lastCameraUpdate == null) {
      print('🚀 Primera actualización de navegación - SIN debounce');
      _performNavigationCameraUpdate(ubicacion);
      return;
    }
    
    // 🎯 DEBOUNCE INTELIGENTE: 2 segundos para balance entre fluidez y rendimiento
    final now = DateTime.now();
    if (now.difference(_lastCameraUpdate!).inMilliseconds < 2000) {
      // Programar actualización diferida más rápida (1 segundo)
      _cameraUpdateTimer?.cancel();
      _cameraUpdateTimer = Timer(const Duration(seconds: 1), () {
        if (mounted && _navigationMode && !_isUpdatingCamera) {
          _performNavigationCameraUpdate(ubicacion);
        }
      });
      return;
    }
    
    // Ejecutar inmediatamente con protección
    _performNavigationCameraUpdate(ubicacion);
  }
  
  /// 🚀 ULTRA-OPTIMIZADO: Ejecutar actualización de cámara con máxima protección
  void _performNavigationCameraUpdate(UbicacionModel ubicacion) async {
    if (_mapController == null || !_navigationMode || !mounted || _isUpdatingCamera) return;
    
    _isUpdatingCamera = true; // Bloquear actualizaciones simultáneas
    
    try {
      final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
      
      // Verificar si está dentro del margen de map matching
      LatLng targetLocation = ubicacion.latLng;
      
      if (turnoProvider.routePoints != null && turnoProvider.routePoints!.isNotEmpty) {
        final snappedLocation = LocationService.instance.snapToRoute(
          ubicacion.latLng,
          turnoProvider.routePoints!,
          toleranceMeters: 12.0,
        );
        
        if (snappedLocation != null) {
          targetLocation = snappedLocation;
        } else {
          // Fuera de margen - desactivar navegación
          _logCounter++;
          if (_logCounter % 20 == 0) { // Solo log cada 20 veces
            print('🧭 NAVEGACIÓN: Fuera de margen - desactivando');
          }
          _stopNavigationMode();
          _showNavigationMessage('Navegación desactivada: fuera de ruta');
          return;
        }
      }
      
      // 🎯 OPTIMIZACIÓN INTELIGENTE: Verificar cambio mínimo de 4 metros (reducido)
      if (_lastNavigationPosition != null) {
        final distance = _calculateDistance(_lastNavigationPosition!, targetLocation);
        if (distance < 4.0) { // Reducido de 8 a 4 metros para mayor responsividad
          // Solo actualizar marcador sin cámara
          _updateBusMarkerLocation(targetLocation);
          return;
        }
      }
      
      // Calcular bearing (dirección) basado en la ruta
      double bearing = 0.0;
      if (turnoProvider.routePoints != null && turnoProvider.routePoints!.length > 1) {
        bearing = _calculateBearing(targetLocation, turnoProvider.routePoints!);
      }
      
      // 🎯 LOGS MODERADOS: Solo cada 10 actualizaciones (reducido para mejor feedback)
      _logCounter++;
      if (_logCounter % 10 == 0) {
        print('🧭 NAVEGACIÓN: Actualización #$_logCounter - Pos: $targetLocation, Bearing: ${bearing.toStringAsFixed(1)}°');
      }
      
      // 🚀 NAVEGACIÓN BALANCEADA: Zoom ligeramente mayor para mejor contexto
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: targetLocation,
            zoom: 18.0, // Zoom aumentado para mejor navegación
            bearing: bearing,
            tilt: 0.0,
          ),
        ),
      );
      
      // Actualizar marcador con protección
      _updateBusMarkerLocation(targetLocation);
      
      // Actualizar referencias
      _lastCameraUpdate = DateTime.now();
      _lastNavigationPosition = targetLocation;
      
      // 📢 FEEDBACK: Mostrar mensaje de navegación activa solo en la primera actualización exitosa
      if (_logCounter == 1) {
        _showNavigationMessage('🧭 Navegación activa - Siguiendo ruta');
      }
      
      if (_logCounter % 10 == 0) {
        print('✅ NAVEGACIÓN: Cámara actualizada eficientemente');
      }
      
    } catch (e) {
      print('🚨 Error en navegación: $e');
    } finally {
      _isUpdatingCamera = false; // Liberar bloqueo
    }
  }

  /// Calcular bearing basado en la ruta
  double _calculateBearing(LatLng currentPos, List<LatLng> routePoints) {
    // Encontrar el punto más cercano en la ruta
    double minDistance = double.infinity;
    int closestIndex = 0;
    
    for (int i = 0; i < routePoints.length; i++) {
      final distance = _calculateDistance(currentPos, routePoints[i]);
      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }
    
    // Usar el siguiente punto para calcular bearing
    if (closestIndex < routePoints.length - 1) {
      return _calculateBearingBetweenPoints(
        routePoints[closestIndex],
        routePoints[closestIndex + 1],
      );
    }
    
    return 0.0;
  }

  /// Calcular bearing entre dos puntos
  double _calculateBearingBetweenPoints(LatLng start, LatLng end) {
    final lat1 = start.latitude * (math.pi / 180);
    final lat2 = end.latitude * (math.pi / 180);
    final deltaLng = (end.longitude - start.longitude) * (math.pi / 180);
    
    final y = math.sin(deltaLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) - math.sin(lat1) * math.cos(lat2) * math.cos(deltaLng);
    
    final bearing = math.atan2(y, x) * (180 / math.pi);
    return (bearing + 360) % 360;
  }

  /// Calcular distancia entre dos puntos
  double _calculateDistance(LatLng point1, LatLng point2) {
    final lat1 = point1.latitude;
    final lon1 = point1.longitude;
    final lat2 = point2.latitude;
    final lon2 = point2.longitude;
    
    const double earthRadius = 6371000; // metros
    final double dLat = (lat2 - lat1) * (math.pi / 180);
    final double dLon = (lon2 - lon1) * (math.pi / 180);
    
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * (math.pi / 180)) * math.cos(lat2 * (math.pi / 180)) *
        math.sin(dLon / 2) * math.sin(dLon / 2);
    
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  /// 🚀 ULTRA-OPTIMIZACIÓN: Actualizar marcador con mínimos setState y protección
  void _updateBusMarkerLocation(LatLng location) {
    if (_busIcon == null || _isUpdatingMarker) return;
    
    // 🎯 EXTREMA OPTIMIZACIÓN: Verificar si la posición cambió significativamente
    final existingMarker = _markers.firstWhere(
      (marker) => marker.markerId.value == 'bus_location',
      orElse: () => Marker(markerId: const MarkerId('empty')),
    );
    
    // Verificar cambio de posición con margen moderado
    if (existingMarker.markerId.value == 'bus_location') {
      final distance = _calculateDistance(existingMarker.position, location);
      if (distance < 3.0) { // Reducido de 5 a 3 metros para mejor responsividad
        print('🎯 CONDUCTOR MARCADOR: Sin actualizar - Cambio muy pequeño (${distance.toStringAsFixed(2)}m < 3.0m) - Pos: $location');
        return; // No actualizar para evitar setState innecesario
      } else {
        print('🎯 CONDUCTOR MARCADOR: Actualizando - Cambio significativo (${distance.toStringAsFixed(2)}m ≥ 3.0m) - Nueva pos: $location');
      }
    } else {
      print('🎯 CONDUCTOR MARCADOR: Primer marcador - Pos: $location');
    }
    
    // Control de tiempo para marcadores (reducido)
    final now = DateTime.now();
    if (_lastMarkerUpdate != null && 
        now.difference(_lastMarkerUpdate!).inMilliseconds < 1000) { // Reducido a 1 segundo
      print('🎯 CONDUCTOR MARCADOR: Sin actualizar - Muy frecuente (< 1s desde última actualización) - Pos: $location');
      return; // Evitar actualizaciones muy frecuentes de marcadores
    }
    
    _isUpdatingMarker = true;
    
    // 🎯 Solo actualizar si realmente es necesario
    if (mounted) {
      setState(() {
        // Remover marcador anterior del autobús
        _markers.removeWhere((marker) => 
          marker.markerId.value == 'bus_location' || 
          marker.markerId.value == 'current_location'
        );
        
        // Agregar nuevo marcador del autobús
        _markers.add(
          Marker(
            markerId: const MarkerId('bus_location'),
            position: location,
            icon: _busIcon!,
            infoWindow: InfoWindow(
              title: 'Mi Autobús',
              snippet: 'Turno ${widget.turno.id}',
            ),
          ),
        );
      });
      
      _lastMarkerUpdate = now;
    }
    
    _isUpdatingMarker = false;
  }

  /// 🎯 OPTIMIZACIÓN: Centrar mapa en ubicación actual con animación suave
  void _centerOnCurrentLocation() async {
    if (_mapController == null) return;
    
    try {
      final ubicacion = await LocationService.instance.getCurrentLocation();
      if (ubicacion != null) {
        // 🎯 Animación más suave y rápida
        await _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: ubicacion.latLng,
              zoom: 16.0, // Zoom moderado para ver contexto
              bearing: 0.0, // Reset bearing
              tilt: 0.0, // Vista 2D
            ),
          ),
        );
      }
    } catch (e) {
      print('🚨 Error centrando ubicación: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevenir navegación hacia atrás
      onPopInvoked: (didPop) async {
        if (didPop) return;

        // Mostrar diálogo de confirmación para finalizar turno
        final shouldFinalize = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: SmartTransitColors.verdeSecundario,
            title: const Text(
              'Turno Activo',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              'Tienes un turno activo. Para salir de esta pantalla debes finalizar el turno. ¿Deseas finalizarlo ahora?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'Cancelar',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SmartTransitColors.verdePrincipal,
                ),
                child: const Text(
                  'Finalizar Turno',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        );

        if (shouldFinalize == true) {
          _finalizarTurno();
        }
      },
      child: Scaffold(
        backgroundColor: SmartTransitColors.verdeFondo,
        body: Consumer<TurnoProvider>(
          builder: (context, turnoProvider, child) {
            final isTransmitting = turnoProvider.isTransmittingLocation;

            return Stack(
              children: [
                // Mapa de pantalla completa
                _currentLocation != null
                    ? GoogleMap(
                        key: ValueKey(
                          'turno_mapa_${widget.turno.id}',
                        ), // Clave única para cada turno
                        onMapCreated: (controller) {
                          if (mounted) {
                            _mapController = controller;
                            print(
                              '🗺️ GoogleMap creado en TurnoActivo para turno ${widget.turno.id}',
                            );
                            // Cargar ruta después de que el mapa esté listo, con validación
                            Future.delayed(
                              const Duration(milliseconds: 800),
                              () {
                                if (mounted && _mapController != null) {
                                  _loadRoutePolyline();
                                }
                              },
                            );
                          }
                        },
                        initialCameraPosition: CameraPosition(
                          target: _currentLocation!.latLng,
                          zoom: 16,
                        ),
                        markers: _markers,
                        polylines: _polylines,
                        myLocationEnabled: false, // 🎯 CONDUCTOR: Solo mostrar marcador de bus personalizado
                        myLocationButtonEnabled: false, // Deshabilitar botón por defecto
                        mapType: MapType.normal,
                        compassEnabled: true,
                        rotateGesturesEnabled: true,
                        scrollGesturesEnabled: true,
                        tiltGesturesEnabled: true, // ✅ Habilitado para navegación optimizada
                        zoomGesturesEnabled: true,
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                        trafficEnabled: false,
                        buildingsEnabled: false,
                        // 🎯 OPTIMIZACIÓN: Configuraciones para mejor rendimiento
                        indoorViewEnabled: false,
                        liteModeEnabled: false,
                        // Padding para que los controles no queden debajo del header
                        padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 80, // Header height + buffer
                          right: 16, // Reducido para ubicación en esquina
                          bottom: 200, // Espacio para panel inferior y botón NFC
                        ),
                      )
                    : Container(
                        color: SmartTransitColors.verdeFondo,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: SmartTransitColors.verdePrincipal,
                          ),
                        ),
                      ),

                // Header compacto
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top,
                      left: 16,
                      right: 16,
                      bottom: 12,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          SmartTransitColors.verdePrincipal.withOpacity(0.95),
                          SmartTransitColors.verdePrincipal.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () async {
                            // Mostrar diálogo de confirmación para finalizar turno
                            final shouldFinalize = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor:
                                    SmartTransitColors.verdeSecundario,
                                title: const Text(
                                  'Turno Activo',
                                  style: TextStyle(color: Colors.white),
                                ),
                                content: const Text(
                                  'Tienes un turno activo. Para salir de esta pantalla debes finalizar el turno. ¿Deseas finalizarlo ahora?',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text(
                                      'Cancelar',
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          SmartTransitColors.verdePrincipal,
                                    ),
                                    child: const Text(
                                      'Finalizar Turno',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            if (shouldFinalize == true) {
                              _finalizarTurno();
                            }
                          },
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          tooltip: 'Volver',
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Turno Activo',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isTransmitting
                                          ? Colors.green
                                          : Colors.orange,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isTransmitting
                                        ? 'GPS activo'
                                        : 'GPS desconectado',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Panel flotante con información compacta
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: SmartTransitColors.fondoTarjeta.withOpacity(
                          0.95,
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Información del turno
                          Row(
                            children: [
                              const Icon(
                                Icons.assignment,
                                color: SmartTransitColors.verdeLima,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Turno ${widget.turno.id}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      'Vehículo ${widget.turno.vehiculoId}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    // Contador de pagos NFC
                                    Consumer<TurnoProvider>(
                                      builder: (context, turnoProvider, child) {
                                        return Row(
                                          children: [
                                            Icon(
                                              Icons.payment,
                                              color:
                                                  SmartTransitColors.verdeLima,
                                              size: 14,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Pagos: ${turnoProvider.cantidadPagos}',
                                              style: const TextStyle(
                                                color: SmartTransitColors
                                                    .verdeLima,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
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
                                  color: isTransmitting
                                      ? SmartTransitColors.verdeLima
                                      : Colors.orange,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isTransmitting
                                          ? Icons.gps_fixed
                                          : Icons.gps_off,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isTransmitting ? 'GPS' : 'Off',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Botones de acción
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _loading ? null : _finalizarTurno,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        SmartTransitColors.verdePrincipal,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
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
                                      : const Icon(
                                          Icons.check_circle,
                                          size: 18,
                                        ),
                                  label: Text(
                                    _loading ? 'Finalizando...' : 'Finalizar',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _loading
                                      ? null
                                      : _finalizarTurnoForzado,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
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
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // NFC Payment Widget - Abajo a la derecha, arriba del panel
                Positioned(
                  bottom: 200, // Arriba del panel flotante
                  right: 16,
                  child: NFCPaymentCompactWidget(),
                ),

                // Botón de navegación - Arriba del botón NFC
                Positioned(
                  bottom: 270, // Arriba del botón NFC
                  right: 16,
                  child: FloatingActionButton(
                    heroTag: "navigation",
                    onPressed: _navigationLoading ? null : _toggleNavigationMode,
                    backgroundColor: _navigationLoading
                        ? Colors.grey
                        : (_navigationMode 
                            ? SmartTransitColors.verdeLima 
                            : SmartTransitColors.verdePrincipal),
                    child: _navigationLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            _navigationMode ? Icons.navigation : Icons.navigation_outlined,
                            color: Colors.white,
                          ),
                  ),
                ),

                // Botón de centrar ubicación - Arriba del botón de navegación
                Positioned(
                  bottom: 340, // Arriba del botón de navegación
                  right: 16,
                  child: FloatingActionButton(
                    heroTag: "location",
                    onPressed: _centerOnCurrentLocation,
                    backgroundColor: Colors.blue[600],
                    child: const Icon(
                      Icons.my_location,
                      color: Colors.white,
                    ),
                  ),
                ),


              ],
            );
          },
        ),
      ), // Cierre del PopScope
    ); // Cierre del build method
  }
}
