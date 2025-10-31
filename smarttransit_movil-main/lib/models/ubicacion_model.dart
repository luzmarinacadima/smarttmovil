// File: lib/models/ubicacion_model.dart
import 'package:google_maps_flutter/google_maps_flutter.dart';

class UbicacionModel {
  final double latitud;
  final double longitud;
  final DateTime timestamp;
  final double? velocidad;
  final double? precision;

  UbicacionModel({
    required this.latitud,
    required this.longitud,
    required this.timestamp,
    this.velocidad,
    this.precision,
  });

  LatLng get latLng => LatLng(latitud, longitud);

  Map<String, dynamic> toJson() {
    return {
      'latitud': latitud,
      'longitud': longitud,
      'timestamp': timestamp.toIso8601String(),
      if (velocidad != null) 'velocidad': velocidad,
      if (precision != null) 'precision': precision,
    };
  }

  factory UbicacionModel.fromJson(Map<String, dynamic> json) {
    return UbicacionModel(
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      velocidad: json['velocidad']?.toDouble(),
      precision: json['precision']?.toDouble(),
    );
  }

  // Helper constructor para map matching
  factory UbicacionModel.fromLatLng(LatLng latLng) {
    return UbicacionModel(
      latitud: latLng.latitude,
      longitud: latLng.longitude,
      timestamp: DateTime.now(),
    );
  }
}

class UbicacionVehiculoModel {
  final int turnoId;
  final int conductorId;
  final int vehiculoId;
  final int rutaId;
  final UbicacionModel ubicacion;
  final String? nombreConductor;
  final String? placaVehiculo;

  UbicacionVehiculoModel({
    required this.turnoId,
    required this.conductorId,
    required this.vehiculoId,
    required this.rutaId,
    required this.ubicacion,
    this.nombreConductor,
    this.placaVehiculo,
  });

  factory UbicacionVehiculoModel.fromJson(Map<String, dynamic> json) {
    return UbicacionVehiculoModel(
      turnoId: json['turno_id'],
      conductorId: json['conductor_id'],
      vehiculoId: json['vehiculo_id'],
      rutaId: json['ruta_id'],
      ubicacion: UbicacionModel.fromJson(json['ubicacion']),
      nombreConductor: json['nombre_conductor'],
      placaVehiculo: json['placa_vehiculo'],
    );
  }
}
