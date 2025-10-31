// File: lib/models/vehiculo_model.dart
class VehiculoModel {
  final int id;
  final String modelo;
  final int anio;
  final String placa;
  final String color;
  final String? fotoPlaca;
  final String? fotoFrontalLateral;
  final bool isActive;
  final bool isApproved;
  final int? lineaId;
  final int? conductorId;
  final String? lineaNumero;
  final String? asociacionNombre;
  final bool? puedeUsarse;
  final String? estado;

  VehiculoModel({
    required this.id,
    required this.modelo,
    required this.anio,
    required this.placa,
    required this.color,
    this.fotoPlaca,
    this.fotoFrontalLateral,
    required this.isActive,
    required this.isApproved,
    this.lineaId,
    this.conductorId,
    this.lineaNumero,
    this.asociacionNombre,
    this.puedeUsarse,
    this.estado,
  });

  // Getter que combina los estados para determinar si puede usarse
  bool get canUse => puedeUsarse ?? (isActive && isApproved);

  factory VehiculoModel.fromJson(Map<String, dynamic> json) {
    return VehiculoModel(
      id: _parseInt(json['id']) ?? 0,
      modelo: json['modelo']?.toString() ?? 'Sin modelo',
      anio: _parseInt(json['anio'] ?? json['año']) ?? 0,
      placa: json['placa']?.toString() ?? 'Sin placa',
      color: json['color']?.toString() ?? 'Sin color',
      fotoPlaca: json['foto_placa']?.toString() ?? json['fotoPlaca']?.toString(),
      fotoFrontalLateral: json['foto_frontal_lateral']?.toString() ?? json['fotoFrontalLateral']?.toString(),
      isActive: _parseBool(json['isActive']) ?? false,
      isApproved: _parseBool(json['isApproved']) ?? false,
      lineaId: _parseInt(json['linea_id']),
      conductorId: _parseInt(json['conductor_id']),
      lineaNumero: json['linea_numero']?.toString(),
      asociacionNombre: json['asociacion_nombre']?.toString(),
      puedeUsarse: _parseBool(json['puedeUsarse']),
      estado: json['estado']?.toString(),
    );
  }

  // Métodos auxiliares para conversión segura de tipos
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) return value == 1;
    return null;
  }
}
