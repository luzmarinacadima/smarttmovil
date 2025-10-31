// File: lib/models/turno_model.dart
class TurnoModel {
  final int id;
  final int conductorId;
  final int vehiculoId;
  final int rutaId;
  final DateTime fechaInicio;
  final DateTime? fechaFin;
  final bool isActive;
  int? cantidadPasaje; // Campo mutable para el contador de pagos

  TurnoModel({
    required this.id,
    required this.conductorId,
    required this.vehiculoId,
    required this.rutaId,
    required this.fechaInicio,
    this.fechaFin,
    required this.isActive,
    this.cantidadPasaje,
  });

  factory TurnoModel.fromJson(Map<String, dynamic> json) {
    return TurnoModel(
      id: json['id'],
      conductorId: json['conductor_id'],
      vehiculoId: json['vehiculo_id'],
      rutaId: json['ruta_id'],
      fechaInicio: DateTime.parse(json['fechaInicio']),
      fechaFin: json['fechaFin'] != null ? DateTime.parse(json['fechaFin']) : null,
      isActive: json['isActive'] ?? false,
      cantidadPasaje: json['cantidadPasaje'],
    );
  }
}
