// lib/models/user_model.dart
class UserModel {
  final int id;
  final String name;
  final String email;
  final String? sexo;
  final bool isConductor;
  final bool isPasajero;
  final double? saldo;
  final bool? isEstudiante;
  final String? fotoCarnet;
  final Map<String, dynamic>? verificacionEstudiante;
  final List<Map<String, dynamic>>? recargas;
  final Map<String, dynamic>? tarjetaNfc; // NUEVA: Información de tarjeta NFC
  
  // Datos del conductor - estructura actualizada según backend real
  final String? ci;
  final String? nroLicencia;
  final int? asociacionId;
  final String? asociacionNombre;
  final bool? asociacionActiva;
  final Map<String, dynamic>? vehiculo; // UN SOLO VEHÍCULO
  final Map<String, dynamic>? linea; // UNA LÍNEA CON SUS RUTAS

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.isConductor,
    required this.isPasajero,
    this.sexo,
    this.saldo,
    this.isEstudiante,
    this.fotoCarnet,
    this.verificacionEstudiante,
    this.recargas,
    this.tarjetaNfc,
    this.ci,
    this.nroLicencia,
    this.asociacionId,
    this.asociacionNombre,
    this.asociacionActiva,
    this.vehiculo,
    this.linea,
  });

  // Getters de conveniencia para compatibilidad con código existente
  List<Map<String, dynamic>>? get vehiculos => vehiculo != null ? [vehiculo!] : null;
  List<Map<String, dynamic>>? get rutas => linea?['rutas'] != null 
      ? List<Map<String, dynamic>>.from(linea!['rutas'])
      : null;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      isConductor: _parseBool(json['isConductor']) ?? false,
      isPasajero: _parseBool(json['isPasajero']) ?? false,
      sexo: json['sexo'],
      saldo: (json['saldo'] is int)
          ? (json['saldo'] as int).toDouble()
          : json['saldo'] != null ? double.tryParse(json['saldo'].toString()) : null,
      isEstudiante: _parseBool(json['isEstudiante']),
      fotoCarnet: json['fotoCarnet'],
      verificacionEstudiante: json['verificacionEstudiante'],
      recargas: json['recargas'] != null 
          ? List<Map<String, dynamic>>.from(json['recargas'])
          : null,
      tarjetaNfc: json['tarjeta_nfc'] != null 
          ? Map<String, dynamic>.from(json['tarjeta_nfc'])
          : null,
      // Datos del conductor - estructura actualizada
      ci: json['ci'],
      nroLicencia: json['nroLicencia'],
      asociacionId: json['asociacion_id'],
      asociacionNombre: json['asociacion_nombre'],
      asociacionActiva: _parseBool(json['asociacion_activa']),
      vehiculo: json['vehiculo'] != null 
          ? Map<String, dynamic>.from(json['vehiculo'])
          : null,
      linea: json['linea'] != null 
          ? Map<String, dynamic>.from(json['linea'])
          : null,
    );
  }

  /// Helper para convertir cualquier valor a bool de forma segura
  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return null;
  }
}
