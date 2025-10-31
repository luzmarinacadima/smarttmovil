// File: lib/screens/pasajero/lineas/linea_detalle_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/services/api_service.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarttransit/config/app_config.dart';
import 'package:smarttransit/screens/pasajero/lineas/unidades_tiempo_real_screen.dart';

class LineaDetalleScreen extends StatefulWidget {
  final int lineaId;
  const LineaDetalleScreen({super.key, required this.lineaId});

  @override
  State<LineaDetalleScreen> createState() => _LineaDetalleScreenState();
}

class _LineaDetalleScreenState extends State<LineaDetalleScreen> {
  Map<String, dynamic>? _linea;
  int _rutaIndex = 0;
  bool _loading = true;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _fetchDetalle();
  }

  Future<void> _fetchDetalle() async {
    setState(() => _loading = true);
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      if (token == null) throw Exception('Sesión expirada');
      final data = await ApiService.getLineaDetalle(token: token, id: widget.lineaId);
      if (mounted) {
        setState(() {
          _linea = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo cargar el detalle de la línea')),
        );
      }
    }
  }

  void _onRutaChanged(int idx) {
    setState(() {
      _rutaIndex = idx;
    });
  }

  // Método para parsing seguro de coordenadas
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Stack(
        children: [
          // Contenido principal
          Column(
            children: [
              // Header compacto
              Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 8,
                  left: 16,
                  right: 16,
                  bottom: 12,
                ),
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
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: SmartTransitColors.blanco),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        _loading || _linea == null ? 'Cargando...' : '${_linea!['numero']}',
                        style: const TextStyle(
                          color: SmartTransitColors.blanco,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48), // Para balancear el botón de atrás
                  ],
                ),
              ),
              
              // Content expandido
              if (_loading || _linea == null)
                const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: SmartTransitColors.verdePrincipal),
                        SizedBox(height: 16),
                        Text(
                          'Cargando detalle de la línea...',
                          style: TextStyle(color: SmartTransitColors.blanco, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(child: _buildContentOptimized()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContentOptimized() {
    final rutas = _linea!['rutas'] as List;
    
    // Si no hay rutas, mostrar mensaje
    if (rutas.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCompactInfoCard(),
            const SizedBox(height: 16),
            Card(
              color: SmartTransitColors.fondoTarjeta.withOpacity(0.3),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.route_outlined, size: 48, color: SmartTransitColors.verdeLima),
                    const SizedBox(height: 12),
                    const Text(
                      'Sin rutas configuradas',
                      style: TextStyle(
                        color: SmartTransitColors.blanco,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Contacta con la administración',
                      style: TextStyle(
                        color: SmartTransitColors.blanco.withOpacity(0.7),
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Recargar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SmartTransitColors.verdePrincipal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _fetchDetalle,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Información compacta en la parte superior
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildCompactInfoCard(),
              const SizedBox(height: 12),
              _buildCompactRutasSelector(rutas),
            ],
          ),
        ),
        
        // Mapa expandido
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _buildOptimizedMap(),
            ),
          ),
        ),
        
        // Panel de controles en la parte inferior
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SmartTransitColors.fondoTarjeta.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: SmartTransitColors.verdeLima.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _buildCompactActionButtons(),
        ),
      ],
    );
  }

  Widget _buildCompactInfoCard() {
    return Card(
      color: SmartTransitColors.fondoTarjeta.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
              ),
              child: _linea!['foto'] != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _linea!['foto'].toString().contains('http')
                            ? _linea!['foto']
                            : '${AppConfig.apiBaseUrl.replaceFirst('/api', '')}/storage/${_linea!['foto']}',
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.directions_bus,
                            size: 30,
                            color: SmartTransitColors.verdePrincipal,
                          );
                        },
                      ),
                    )
                  : const Icon(
                      Icons.directions_bus,
                      size: 30,
                      color: SmartTransitColors.verdePrincipal,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_linea!['numero']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: SmartTransitColors.blanco,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.business, size: 14, color: SmartTransitColors.verdeLima),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _linea!['asociacion']['nombre'],
                          style: TextStyle(
                            color: SmartTransitColors.blanco.withOpacity(0.8),
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 14, color: SmartTransitColors.verdeLima),
                        const SizedBox(width: 4),
                        Text(
                          '${_linea!['horaInicio']} - ${_linea!['horaFin']}',
                          style: TextStyle(
                            color: SmartTransitColors.blanco.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: SmartTransitColors.verdeLima.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.directions_bus,
                                size: 10,
                                color: SmartTransitColors.verdeLima,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${(_linea!['rutas'] as List).length} rutas',
                                style: const TextStyle(
                                  color: SmartTransitColors.verdeLima,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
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
    );
  }

  Widget _buildCompactRutasSelector(List rutas) {
    return Card(
      color: SmartTransitColors.fondoTarjeta.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.route, color: SmartTransitColors.verdeLima, size: 18),
                const SizedBox(width: 6),
                const Text(
                  'Rutas',
                  style: TextStyle(
                    color: SmartTransitColors.blanco,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: SmartTransitColors.verdePrincipal.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${rutas.length}',
                    style: const TextStyle(
                      color: SmartTransitColors.verdePrincipal,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: rutas.length,
                itemBuilder: (context, i) {
                  final rutaColor = Colors.primaries[i % Colors.primaries.length];
                  final isSelected = _rutaIndex == i;
                  
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _onRutaChanged(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? rutaColor.withOpacity(0.2)
                              : SmartTransitColors.verdeSecundario.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? rutaColor : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: rutaColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              rutas[i]['descripcion'] ?? 'Ruta ${i + 1}',
                              style: TextStyle(
                                color: isSelected ? rutaColor : SmartTransitColors.blanco.withOpacity(0.8),
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                fontSize: 12,
                              ),
                            ),
                          ],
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
    );
  }

  Widget _buildOptimizedMap() {
    final rutas = _linea!['rutas'] as List;
    final ruta = rutas[_rutaIndex];
    final puntosRaw = ruta['puntos'] as List? ?? [];
    
    // Conversión segura de puntos con validación
    final puntos = <LatLng>[];
    for (final p in puntosRaw) {
      try {
        final lat = _parseToDouble(p['latitud']);
        final lng = _parseToDouble(p['longitud']);
        
        if (lat != null && lng != null) {
          puntos.add(LatLng(lat, lng));
        }
      } catch (e) {
        // Ignorar puntos con errores de parsing
      }
    }
    
    final inicio = puntos.isNotEmpty ? puntos.first : null;
    final fin = puntos.length > 1 ? puntos.last : null;
    final bounds = puntos.isNotEmpty ? _boundsFromLatLngList(puntos) : null;
    final rutaColor = Colors.primaries[_rutaIndex % Colors.primaries.length];

    if (puntos.isEmpty) {
      return Container(
        color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.location_off, size: 48, color: SmartTransitColors.verdeLima),
              SizedBox(height: 12),
              Text(
                'No hay datos de ruta disponibles',
                style: TextStyle(
                  color: SmartTransitColors.blanco,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: puntos.first,
        zoom: 14,
      ),
      polylines: {
        Polyline(
          polylineId: const PolylineId('ruta'),
          color: rutaColor,
          width: 5,
          points: puntos,
        ),
      },
      markers: {
        if (inicio != null)
          Marker(
            markerId: const MarkerId('inicio'),
            position: inicio,
            infoWindow: const InfoWindow(title: 'Inicio'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          ),
        if (fin != null)
          Marker(
            markerId: const MarkerId('fin'),
            position: fin,
            infoWindow: const InfoWindow(title: 'Fin'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
      },
      onMapCreated: (c) async {
        _mapController = c;
        if (bounds != null) {
          await Future.delayed(const Duration(milliseconds: 300));
          _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
        }
      },
      myLocationEnabled: true,
      myLocationButtonEnabled: true,
      zoomControlsEnabled: false,
      scrollGesturesEnabled: true,
      zoomGesturesEnabled: true,
      tiltGesturesEnabled: false,
      rotateGesturesEnabled: false,
      mapType: MapType.normal,
      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
        Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
      },
    );
  }

  Widget _buildCompactActionButtons() {
    final rutas = _linea!['rutas'] as List;
    final ruta = rutas[_rutaIndex];
    final puntosRaw = ruta['puntos'] as List? ?? [];
    
    // Conversión segura de puntos
    final puntos = <LatLng>[];
    for (final p in puntosRaw) {
      try {
        final lat = _parseToDouble(p['latitud']);
        final lng = _parseToDouble(p['longitud']);
        
        if (lat != null && lng != null) {
          puntos.add(LatLng(lat, lng));
        }
      } catch (e) {
        // Ignorar puntos con errores de parsing
      }
    }
    
    final bounds = puntos.isNotEmpty ? _boundsFromLatLngList(puntos) : null;

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.center_focus_strong, size: 18),
            label: const Text('Centrar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartTransitColors.verdePrincipal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
            ),
            onPressed: puntos.isEmpty ? null : () {
              if (bounds != null && _mapController != null) {
                _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.directions_bus, size: 18),
            label: const Text('Ver unidades'),
            style: OutlinedButton.styleFrom(
              foregroundColor: SmartTransitColors.verdeLima,
              side: const BorderSide(color: SmartTransitColors.verdeLima, width: 2),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: puntos.isEmpty ? null : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UnidadesTiempoRealScreen(
                    rutaId: ruta['id'],
                    rutaNombre: '${_linea!['numero']} - ${ruta['descripcion']}',
                    puntosRuta: puntos,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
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
}
