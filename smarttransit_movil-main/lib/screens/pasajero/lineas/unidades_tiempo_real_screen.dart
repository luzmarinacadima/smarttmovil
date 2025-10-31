// File: lib/screens/pasajero/lineas/unidades_tiempo_real_screen.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/services/websocket_service.dart';
import 'package:smarttransit/models/ubicacion_model.dart';
import 'package:smarttransit/config/app_config.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:smarttransit/widgets/eta_widget.dart';
import 'dart:math' as math;

class UnidadesTiempoRealScreen extends StatefulWidget {
  final int rutaId;
  final String rutaNombre;
  final List<LatLng> puntosRuta;

  const UnidadesTiempoRealScreen({
    super.key,
    required this.rutaId,
    required this.rutaNombre,
    required this.puntosRuta,
  });

  @override
  State<UnidadesTiempoRealScreen> createState() => _UnidadesTiempoRealScreenState();
}

class _UnidadesTiempoRealScreenState extends State<UnidadesTiempoRealScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _vehicleMarkers = {};
  final Set<Marker> _waitingPointMarkers = {};
  final Set<Polyline> _polylines = {};
  final Map<int, UbicacionVehiculoModel> _vehiculosActivos = {};
  BitmapDescriptor? _busIcon;
  BitmapDescriptor? _waitingPointIcon;

  @override
  void initState() {
    super.initState();
    _createBusIcon();
    _createWaitingPointIcon();
    _initializeWebSocket();
    _createRoutePolyline();
  }

  Future<void> _createBusIcon() async {
    try {
      _busIcon = await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(size: Size(52, 52)),
        'assets/bus_icon.png',
      );
      print('✅ Ícono de autobús cargado exitosamente');
    } catch (e) {
      print('⚠️ No se pudo cargar el ícono de autobús: $e');
      print('🔄 Usando marcador por defecto');
      _busIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    }
  }

  Future<void> _createWaitingPointIcon() async {
    try {
      // Crear un ícono personalizado para el punto de espera
      _waitingPointIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      print('✅ Ícono de punto de espera creado exitosamente');
    } catch (e) {
      print('⚠️ Error creando ícono de punto de espera: $e');
      _waitingPointIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    }
  }

  void _initializeWebSocket() async {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token == null) {
      print('❌ Token no disponible para WebSocket');
      return;
    }

    try {
      print('🔌 Iniciando configuración WebSocket para ruta ${widget.rutaId}');
      print('🔌 Host: ${AppConfig.reverbHost}:${AppConfig.reverbPort}');
      print('🔌 Token presente: ${token.isNotEmpty}');
      
      await WebSocketService.instance.connect(token);
      print('✅ WebSocket conectado exitosamente');
      
      WebSocketService.instance.joinRutaRoom(widget.rutaId);
      print('🚪 Suscrito al canal ruta.${widget.rutaId}');

      WebSocketService.instance.ubicacionStream.listen(
        (ubicacion) {
          print('📍 PASAJERO RECIBIDO: Turno ${ubicacion.turnoId} en ruta ${ubicacion.rutaId} - Ubicación: ${ubicacion.ubicacion.latLng}');
          if (ubicacion.rutaId == widget.rutaId) {
            print('✅ PASAJERO PROCESANDO: Ubicación es de la ruta actual (${widget.rutaId}), actualizando marker');
            _updateVehicleMarker(ubicacion);
          } else {
            print('ℹ️ PASAJERO IGNORANDO: Ubicación de otra ruta (${ubicacion.rutaId} ≠ ${widget.rutaId})');
          }
        },
        onError: (error) {
          print('🚨 Error crítico en stream de ubicaciones: $error');
          print('🚨 Tipo de error: ${error.runtimeType}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error en ubicaciones: $error')),
          );
        },
      );

      WebSocketService.instance.turnoFinalizadoStream.listen(
        (turnoFinalizado) {
          print('🏁 Turno finalizado recibido: ${turnoFinalizado['turno_id']} en ruta ${turnoFinalizado['ruta_id']}');
          if (turnoFinalizado['ruta_id'] == widget.rutaId) {
            print('✅ Turno finalizado es de la ruta actual, removiendo marker');
            _removeVehicleMarker(turnoFinalizado['turno_id']);
          } else {
            print('ℹ️ Turno finalizado de otra ruta (${turnoFinalizado['ruta_id']}), ignorando');
          }
        },
        onError: (error) {
          print('🚨 Error crítico en stream de turnos finalizados: $error');
        },
      );

      print('✅ WebSocket configurado completamente para ruta ${widget.rutaId}');
    } catch (e) {
      print('🚨 Error crítico al configurar WebSocket: $e');
      
      String errorMessage = 'Error de conexión desconocido';
      if (e.toString().contains('Connection refused')) {
        errorMessage = 'Servidor no disponible (Connection refused)';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'Timeout de conexión';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Error de red';
      } else {
        errorMessage = 'Error: ${e.toString()}';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 7),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () => _initializeWebSocket(),
          ),
        ),
      );
    }
  }

  void _createRoutePolyline() {
    if (widget.puntosRuta.isNotEmpty) {
      setState(() {
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('ruta'),
            points: widget.puntosRuta,
            color: SmartTransitColors.verdePrincipal,
            width: 4,
            patterns: [PatternItem.dash(10), PatternItem.gap(5)],
          ),
        );
      });
    }
  }

  void _updateVehicleMarker(UbicacionVehiculoModel vehiculo) {
    // 🛡️ PROTECCIÓN CRÍTICA: Verificar si el widget sigue montado
    if (!mounted) {
      print('⚠️ PASAJERO IGNORANDO: Widget no montado - Turno ${vehiculo.turnoId}');
      return;
    }
    
    print('🚌 PASAJERO MARCADOR: Actualizando para Turno ${vehiculo.turnoId}, Vehículo ${vehiculo.vehiculoId}');
    print('📍 PASAJERO UBICACIÓN: ${vehiculo.ubicacion.latLng} (timestamp: ${vehiculo.ubicacion.timestamp})');
    
    final existingVehicle = _vehiculosActivos[vehiculo.turnoId];
    if (existingVehicle != null) {
      final distance = _calculateDistance(existingVehicle.ubicacion.latLng, vehiculo.ubicacion.latLng);
      print('🎯 PASAJERO DISTANCIA: Cambio de ${distance.toStringAsFixed(2)}m desde última posición');
    } else {
      print('🎯 PASAJERO NUEVO: Primer marcador para turno ${vehiculo.turnoId}');
    }
    
    try {
      // 🛡️ DOBLE VERIFICACIÓN: Verificar mounted antes de setState
      if (!mounted) {
        print('⚠️ PASAJERO CANCELADO: Widget se desmontó durante procesamiento - Turno ${vehiculo.turnoId}');
        return;
      }
      
      setState(() {
        _vehiculosActivos[vehiculo.turnoId] = vehiculo;
        print('📊 Total vehículos activos: ${_vehiculosActivos.length}');
        
        final markerId = MarkerId('vehiculo_${vehiculo.turnoId}');
        final marker = Marker(
          markerId: markerId,
          position: vehiculo.ubicacion.latLng,
          icon: _busIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: 'Vehículo ${vehiculo.placaVehiculo ?? vehiculo.vehiculoId}',
            snippet: vehiculo.nombreConductor ?? 'Conductor: ${vehiculo.conductorId}',
          ),
          onTap: () => _showVehicleInfo(vehiculo),
        );

        _vehicleMarkers.removeWhere((m) => m.markerId == markerId);
        _vehicleMarkers.add(marker);
        print('✅ PASAJERO ACTUALIZADO: Marker para turno ${vehiculo.turnoId} - Nueva posición aplicada');
      });
    } catch (e) {
      print('🚨 PASAJERO ERROR: Error actualizando marcador de vehículo: $e');
      
      // 🛡️ FALLBACK SEGURO: Solo intentar fallback si sigue montado
      if (mounted) {
        try {
          setState(() {
            _vehiculosActivos[vehiculo.turnoId] = vehiculo;
            final markerId = MarkerId('vehiculo_${vehiculo.turnoId}');
            final marker = Marker(
              markerId: markerId,
              position: vehiculo.ubicacion.latLng,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
              infoWindow: InfoWindow(
                title: 'Vehículo ${vehiculo.placaVehiculo ?? vehiculo.vehiculoId}',
                snippet: vehiculo.nombreConductor ?? 'Conductor: ${vehiculo.conductorId}',
              ),
              onTap: () => _showVehicleInfo(vehiculo),
            );
            _vehicleMarkers.removeWhere((m) => m.markerId == markerId);
            _vehicleMarkers.add(marker);
          });
        } catch (e2) {
          print('🚨 Error crítico con marcador de vehículo (fallback): $e2');
        }
      } else {
        print('⚠️ PASAJERO FALLBACK CANCELADO: Widget no montado - Turno ${vehiculo.turnoId}');
      }
    }

    print('🚌 PASAJERO FINAL: Vehículo actualizado - Turno ${vehiculo.turnoId} en ${vehiculo.ubicacion.latLng} - Total activos: ${_vehiculosActivos.length}');
  }

  void _removeVehicleMarker(int turnoId) {
    // 🛡️ PROTECCIÓN CRÍTICA: Verificar si el widget sigue montado
    if (!mounted) {
      print('⚠️ PASAJERO IGNORANDO REMOCIÓN: Widget no montado - Turno $turnoId');
      return;
    }
    
    print('🗑️ Removiendo marker para turno: $turnoId');
    
    try {
      setState(() {
        _vehiculosActivos.remove(turnoId);
        print('📊 Total vehículos activos después de remover: ${_vehiculosActivos.length}');
        
        final markerId = MarkerId('vehiculo_$turnoId');
        _vehicleMarkers.removeWhere((m) => m.markerId == markerId);
        print('✅ Marker removido para turno $turnoId');
      });
    } catch (e) {
      print('🚨 Error removiendo marker: $e');
    }

    print('🗑️ Vehículo removido: Turno $turnoId ya no está activo');
  }

  void _showVehicleInfo(UbicacionVehiculoModel vehiculo) {
    showModalBottomSheet(
      context: context,
      backgroundColor: SmartTransitColors.verdeSecundario,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.directions_bus, color: SmartTransitColors.verdeLima, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vehiculo.placaVehiculo ?? 'Vehículo ${vehiculo.vehiculoId}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          if (vehiculo.nombreConductor != null && vehiculo.nombreConductor!.isNotEmpty)
                            Text(
                              vehiculo.nombreConductor!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildInfoRow(Icons.schedule, 'Última actualización', 
                  vehiculo.ubicacion.timestamp.toString().substring(11, 19)),
                if (vehiculo.ubicacion.velocidad != null)
                  _buildInfoRow(Icons.speed, 'Velocidad', '${vehiculo.ubicacion.velocidad!.toStringAsFixed(1)} km/h'),
                if (vehiculo.ubicacion.precision != null)
                  _buildInfoRow(Icons.gps_fixed, 'Precisión GPS', '±${vehiculo.ubicacion.precision!.toStringAsFixed(0)}m'),
                
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: SmartTransitColors.verdeLima.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: SmartTransitColors.verdeLima.withOpacity(0.3)),
                  ),
                  child: ETAWidget(
                    vehiculoUbicacion: vehiculo,
                    puntosRuta: widget.puntosRuta,
                    mostrarDetalles: true,
                    onPuntoEsperaCalculado: _actualizarPuntoEspera,
                  ),
                ),
                
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _centerMapOnVehicle(vehiculo.ubicacion.latLng);
                    },
                    icon: const Icon(Icons.center_focus_strong),
                    label: const Text('Centrar en mapa'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: SmartTransitColors.verdeLima),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  void _centerMapOnVehicle(LatLng position) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 16),
      ),
    );
  }

  void _fitRouteInMap() {
    if (widget.puntosRuta.isNotEmpty && _mapController != null) {
      final bounds = _boundsFromLatLngList(widget.puntosRuta);
      _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100),
      );
    }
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

  void _mostrarTiemposLlegada() {
    showModalBottomSheet(
      context: context,
      backgroundColor: SmartTransitColors.verdeSecundario,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: SmartTransitColors.verdeSecundario,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Handle para arrastrar
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white38,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: SmartTransitColors.verdeLima,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tiempos de Llegada',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_vehiculosActivos.length} unidades en tiempo real',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  
                  // Lista de unidades con ETA
                  Expanded(
                    child: _vehiculosActivos.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.directions_bus_outlined,
                                  size: 48,
                                  color: Colors.white38,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No hay unidades activas',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _vehiculosActivos.length,
                            itemBuilder: (context, index) {
                              final vehiculo = _vehiculosActivos.values.elementAt(index);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Card(
                                  elevation: 2,
                                  color: SmartTransitColors.fondoTarjeta.withOpacity(0.7),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                      _showVehicleInfo(vehiculo);
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          // Ícono del vehículo
                                          Container(
                                            width: 48,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              color: SmartTransitColors.verdeLima.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(24),
                                            ),
                                            child: const Icon(
                                              Icons.directions_bus,
                                              color: SmartTransitColors.verdeLima,
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          
                                          // Información del vehículo
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  vehiculo.placaVehiculo ?? 'Vehículo ${vehiculo.vehiculoId}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                if (vehiculo.nombreConductor != null && vehiculo.nombreConductor!.isNotEmpty)
                                                  Text(
                                                    vehiculo.nombreConductor!,
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          
                                          // Widget ETA
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                            child: ETAWidget(
                                              vehiculoUbicacion: vehiculo,
                                              puntosRuta: widget.puntosRuta,
                                              mostrarDetalles: false,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _actualizarPuntoEspera(LatLng puntoEspera) {
    // 🛡️ PROTECCIÓN CRÍTICA: Verificar si el widget sigue montado
    if (!mounted) {
      print('⚠️ PASAJERO IGNORANDO PUNTO ESPERA: Widget no montado');
      return;
    }
    
    print('🎯 Actualizando punto de espera: ${puntoEspera.latitude}, ${puntoEspera.longitude}');
    
    try {
      setState(() {
        // Limpiar marcadores de puntos de espera anteriores
        _waitingPointMarkers.clear();
        
        // Agregar nuevo marcador del punto de espera
        final markerId = MarkerId('punto_espera');
        final marker = Marker(
          markerId: markerId,
          position: puntoEspera,
          icon: _waitingPointIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
          infoWindow: InfoWindow(
            title: '🚏 Punto de espera sugerido',
            snippet: 'Aquí es donde debes esperar el autobús',
          ),
        );
        
        _waitingPointMarkers.add(marker);
      });
      
      print('✅ Punto de espera actualizado en el mapa');
    } catch (e) {
      print('🚨 Error actualizando punto de espera: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Stack(
        children: [
          // Mapa de pantalla completa
          GoogleMap(
            onMapCreated: (controller) {
              _mapController = controller;
              _fitRouteInMap();
            },
            initialCameraPosition: CameraPosition(
              target: widget.puntosRuta.isNotEmpty 
                  ? widget.puntosRuta.first 
                  : const LatLng(-17.3895, -66.1568), // Cochabamba default
              zoom: 13,
            ),
            markers: _vehicleMarkers.union(_waitingPointMarkers),
            polylines: _polylines,
            myLocationEnabled: true, // 🎯 PASAJERO: Mostrar ubicación actual + punto de espera
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),
          
          // Header compacto con información
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      tooltip: 'Volver',
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.rutaNombre,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_vehiculosActivos.length} unidades en vivo',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Botón de control para ver ruta completa
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: IconButton(
                        onPressed: _fitRouteInMap,
                        icon: const Icon(Icons.fullscreen, color: Colors.white, size: 20),
                        tooltip: 'Ver ruta completa',
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Panel flotante con unidades (solo si hay vehículos activos)
          if (_vehiculosActivos.isNotEmpty)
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
                    color: SmartTransitColors.fondoTarjeta.withOpacity(0.95),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header del panel
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.directions_bus, 
                              color: SmartTransitColors.verdeLima,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Unidades Activas',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${_vehiculosActivos.length}',
                              style: const TextStyle(
                                color: SmartTransitColors.verdeLima,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Botón para ver tiempos de llegada
                            Container(
                              decoration: BoxDecoration(
                                color: SmartTransitColors.verdeLima.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: IconButton(
                                onPressed: _mostrarTiemposLlegada,
                                icon: const Icon(
                                  Icons.access_time,
                                  color: SmartTransitColors.verdeLima,
                                  size: 18,
                                ),
                                tooltip: 'Ver tiempos de llegada',
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Lista horizontal de vehículos
                      Container(
                        height: 60,
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _vehiculosActivos.length,
                          itemBuilder: (context, index) {
                            final vehiculo = _vehiculosActivos.values.elementAt(index);
                            return Container(
                              width: 120,
                              margin: const EdgeInsets.only(right: 8),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => _showVehicleInfo(vehiculo),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: SmartTransitColors.verdePrincipal.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: SmartTransitColors.verdeLima.withOpacity(0.4),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        // Placa del vehículo
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.directions_bus,
                                              color: SmartTransitColors.verdeLima,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                vehiculo.placaVehiculo ?? 'V${vehiculo.vehiculoId}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                ),
                                                textAlign: TextAlign.center,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        
                                        // Conductor o ID
                                        if (vehiculo.nombreConductor != null && vehiculo.nombreConductor!.isNotEmpty)
                                          Text(
                                            vehiculo.nombreConductor!,
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 9,
                                            ),
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          )
                                        else
                                          Text(
                                            'ID: ${vehiculo.conductorId}',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 9,
                                            ),
                                            textAlign: TextAlign.center,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    print('🧹 PASAJERO DISPOSE: Limpiando recursos...');
    
    try {
      // 🛡️ CRÍTICO: Desconectar WebSocket ANTES de llamar super.dispose()
      print('🔌 PASAJERO DISPOSE: Desconectando WebSocket...');
      WebSocketService.instance.leaveRutaRoom(widget.rutaId);
      print('✅ PASAJERO DISPOSE: WebSocket desconectado');
    } catch (e) {
      print('🚨 PASAJERO DISPOSE: Error desconectando WebSocket: $e');
    }
    
    try {
      // Limpiar marcadores
      _vehicleMarkers.clear();
      _waitingPointMarkers.clear();
      _polylines.clear();
      _vehiculosActivos.clear();
      print('✅ PASAJERO DISPOSE: Marcadores limpiados');
    } catch (e) {
      print('🚨 PASAJERO DISPOSE: Error limpiando marcadores: $e');
    }
    
    try {
      // Limpiar controlador del mapa
      _mapController?.dispose();
      _mapController = null;
      print('✅ PASAJERO DISPOSE: Controlador de mapa limpiado');
    } catch (e) {
      print('🚨 PASAJERO DISPOSE: Error limpiando controlador: $e');
    }
    
    print('✅ PASAJERO DISPOSE: Recursos limpiados completamente');
    super.dispose();
  }
}
