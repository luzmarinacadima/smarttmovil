// File: lib/widgets/eta_widget.dart
// Widget para mostrar ETA de unidades en tiempo real

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarttransit/services/eta_service.dart';
import 'package:smarttransit/models/ubicacion_model.dart';
import 'package:smarttransit/services/location_service.dart';
import 'package:smarttransit/theme/theme.dart';

/// Widget que muestra el ETA calculado para una unidad específica
class ETAWidget extends StatefulWidget {
  final UbicacionVehiculoModel vehiculoUbicacion;
  final List<LatLng> puntosRuta;
  final String? climaActual;
  final bool mostrarDetalles;
  final Function(LatLng)? onPuntoEsperaCalculado;

  const ETAWidget({
    Key? key,
    required this.vehiculoUbicacion,
    required this.puntosRuta,
    this.climaActual = 'soleado',
    this.mostrarDetalles = false,
    this.onPuntoEsperaCalculado,
  }) : super(key: key);

  @override
  State<ETAWidget> createState() => _ETAWidgetState();
}

class _ETAWidgetState extends State<ETAWidget> {
  final ETAService _etaService = ETAService.instance;
  final LocationService _locationService = LocationService.instance;
  
  double? _etaMinutos;
  LatLng? _puntoEspera;
  bool _calculando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _calcularETA();
  }

  @override
  void didUpdateWidget(ETAWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Recalcular si cambió la ubicación del vehículo
    if (oldWidget.vehiculoUbicacion.ubicacion.latitud != widget.vehiculoUbicacion.ubicacion.latitud ||
        oldWidget.vehiculoUbicacion.ubicacion.longitud != widget.vehiculoUbicacion.ubicacion.longitud) {
      _calcularETA();
    }
  }

  Future<void> _calcularETA() async {
    if (_calculando) return;
    
    // 🛡️ VALIDACIÓN CRÍTICA: Verificar si el widget sigue montado
    if (!mounted) {
      print('⚠️ ETA WIDGET: Widget no montado, cancelando cálculo');
      return;
    }
    
    setState(() {
      _calculando = true;
      _error = null;
    });

    try {
      // 🛡️ VALIDACIÓN: Verificar datos básicos antes de proceder
      if (widget.puntosRuta.isEmpty) {
        throw 'No hay puntos de ruta disponibles';
      }
      
      if (widget.vehiculoUbicacion.ubicacion.latLng.latitude == 0.0 && 
          widget.vehiculoUbicacion.ubicacion.latLng.longitude == 0.0) {
        throw 'Ubicación del vehículo inválida';
      }

      // Obtener ubicación actual del pasajero
      final ubicacionPasajero = await _locationService.getCurrentLocation();
      
      if (ubicacionPasajero == null) {
        if (mounted) {
          setState(() {
            _error = 'No se pudo obtener ubicación';
            _calculando = false;
          });
        }
        return;
      }

      // 🛡️ DOBLE VERIFICACIÓN: Verificar mounted antes de continuar
      if (!mounted) {
        print('⚠️ ETA WIDGET: Widget se desmontó durante obtención de ubicación');
        return;
      }

      print('🎯 ETA CÁLCULO: Vehículo ${widget.vehiculoUbicacion.vehiculoId} en ${widget.vehiculoUbicacion.ubicacion.latLng}');
      print('🎯 ETA CÁLCULO: Pasajero en ${ubicacionPasajero.latLng}');
      print('🎯 ETA CÁLCULO: Puntos de ruta: ${widget.puntosRuta.length}');

      // Calcular ETA con map matching
      final resultado = await _etaService.calcularETAConMapMatching(
        vehiculoUbicacion: widget.vehiculoUbicacion,
        pasajeroLat: ubicacionPasajero.latitud,
        pasajeroLng: ubicacionPasajero.longitud,
        puntosRuta: widget.puntosRuta,
        rutaId: widget.vehiculoUbicacion.rutaId,
        climaActual: widget.climaActual ?? 'soleado',
      );

      // 🛡️ TRIPLE VERIFICACIÓN: Verificar mounted antes de setState
      if (!mounted) {
        print('⚠️ ETA WIDGET: Widget se desmontó durante cálculo de ETA');
        return;
      }

      setState(() {
        _etaMinutos = resultado['eta'];
        _puntoEspera = resultado['puntoEspera'];
        _calculando = false;
      });

      // Notificar al padre sobre el punto de espera calculado
      if (_puntoEspera != null && widget.onPuntoEsperaCalculado != null) {
        widget.onPuntoEsperaCalculado!(_puntoEspera!);
      }

    } catch (e) {
      // 🛡️ VERIFICACIÓN FINAL: Verificar mounted antes de mostrar error
      if (mounted) {
        setState(() {
          _error = 'Error calculando ETA';
          _calculando = false;
        });
      }
      print('🚨 Error calculando ETA: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mostrarDetalles) {
      // Vista con detalles - mejor alineación y diseño más claro
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _getETAColor().withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getETAColor().withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.access_time,
                  color: _getETAColor(),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tiempo de llegada',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildETATextDetailed(),
          ],
        ),
      );
    }
    
    // Vista compacta original
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: _getETAColor().withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: _getETAColor().withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.access_time,
            color: _getETAColor(),
            size: 12,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: _buildETAText(),
          ),
        ],
      ),
    );
  }

  Widget _buildETAText() {
    if (_calculando) {
      return const SizedBox(
        width: 10,
        height: 10,
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      );
    }

    if (_error != null) {
      return const Text(
        'N/A',
        style: TextStyle(
          fontSize: 9,
          color: Colors.red,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    if (_etaMinutos == null) {
      return const Text(
        'Sin datos',
        style: TextStyle(fontSize: 9, color: Colors.grey),
      );
    }

    return Text(
      _etaService.formatearETA(_etaMinutos!),
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.bold,
        color: _getETAColor(),
      ),
      maxLines: 1,
      overflow: TextOverflow.clip,
    );
  }

  Widget _buildETATextDetailed() {
    if (_calculando) {
      return Column(
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Calculando...',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    if (_error != null) {
      return Column(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[400],
            size: 32,
          ),
          const SizedBox(height: 8),
          const Text(
            'No disponible',
            style: TextStyle(
              fontSize: 13,
              color: Colors.red,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    if (_etaMinutos == null) {
      return Column(
        children: [
          Icon(
            Icons.help_outline,
            color: Colors.grey[400],
            size: 32,
          ),
          const SizedBox(height: 8),
          const Text(
            'Sin datos',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return Column(
      children: [
        Text(
          _etaService.formatearETA(_etaMinutos!),
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: _getETAColor(),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          _etaMinutos! <= 1 ? 'Llegando ahora' : 'hasta tu parada',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Color _getETAColor() {
    if (_etaMinutos == null) return Colors.grey;
    
    if (_etaMinutos! <= 3) {
      return Colors.green; // Muy cerca
    } else if (_etaMinutos! <= 8) {
      return Colors.orange; // Cerca
    } else if (_etaMinutos! <= 15) {
      return Colors.blue; // Distancia media
    } else {
      return Colors.red; // Lejos
    }
  }
}

/// Widget que muestra ETA para múltiples unidades
class MultiETAWidget extends StatelessWidget {
  final List<UbicacionVehiculoModel> vehiculos;
  final String? climaActual;

  const MultiETAWidget({
    Key? key,
    required this.vehiculos,
    this.climaActual,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (vehiculos.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_bus_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No hay unidades activas',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: vehiculos.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final vehiculo = vehiculos[index];
        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SmartTransitColors.fondoTarjeta.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
            ),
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
                      const SizedBox(height: 4),
                      if (vehiculo.nombreConductor != null && vehiculo.nombreConductor!.isNotEmpty)
                        Text(
                          vehiculo.nombreConductor!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        _formatearTiempo(vehiculo.ubicacion.timestamp),
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Widget ETA
                ETAWidget(
                  vehiculoUbicacion: vehiculo,
                  puntosRuta: [], // Ruta vacía para este ejemplo
                  climaActual: climaActual,
                  mostrarDetalles: false,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatearTiempo(DateTime timestamp) {
    final now = DateTime.now();
    final diferencia = now.difference(timestamp);
    
    if (diferencia.inMinutes < 1) {
      return 'Ahora';
    } else if (diferencia.inMinutes < 60) {
      return 'Hace ${diferencia.inMinutes}m';
    } else {
      return 'Hace ${diferencia.inHours}h';
    }
  }
}
