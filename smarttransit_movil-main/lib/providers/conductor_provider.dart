// File: lib/providers/conductor_provider.dart
import 'package:flutter/material.dart';
import 'package:smarttransit/models/user_model.dart';
import 'package:smarttransit/models/vehiculo_model.dart';

class ConductorProvider with ChangeNotifier {
  Map<String, dynamic>? _vehiculo;
  Map<String, dynamic>? _linea;
  List<Map<String, dynamic>> _rutas = [];
  bool _loading = false;
  String? _error;

  // Getters compatibles con la estructura antigua
  List<VehiculoModel> get vehiculos => _vehiculo != null 
      ? [VehiculoModel.fromJson(_vehiculo!)] 
      : [];
  List<VehiculoModel> get vehiculosDisponibles => 
      vehiculos.where((v) => v.canUse).toList();
  List<Map<String, dynamic>> get rutas => _rutas;
  bool get loading => _loading;
  String? get error => _error;
  bool get hasVehiculosDisponibles => vehiculosDisponibles.isNotEmpty;

  // Nuevos getters para la estructura actualizada
  Map<String, dynamic>? get vehiculoData => _vehiculo;
  VehiculoModel? get vehiculo => _vehiculo != null 
      ? VehiculoModel.fromJson(_vehiculo!) 
      : null;
  Map<String, dynamic>? get linea => _linea;
  bool get hasVehiculo => _vehiculo != null;
  bool get hasLinea => _linea != null;

  /// Carga datos del conductor desde el usuario local (ya vienen con el login)
  void loadFromUser(UserModel user) {
    if (!user.isConductor) return;
    
    _loading = false;
    _error = null;
    
    // Cargar vehículo desde datos locales (estructura nueva: UN solo vehículo)
    _vehiculo = user.vehiculo;
    print('🚛 Vehículo cargado: $_vehiculo');
    
    // Cargar línea desde datos locales (estructura nueva: UNA línea con rutas)
    _linea = user.linea;
    print('🛤️ Línea cargada: $_linea');
    
    // Cargar rutas desde la línea
    if (_linea != null && _linea!['rutas'] != null) {
      _rutas = List<Map<String, dynamic>>.from(_linea!['rutas']);
      print('🗺️ Rutas cargadas: ${_rutas.length}');
      
      // Verificar puntos de cada ruta
      for (int i = 0; i < _rutas.length; i++) {
        final ruta = _rutas[i];
        final puntos = ruta['puntos'] as List<dynamic>? ?? [];
        final nombre = ruta['descripcion'] ?? 'Sin nombre';
        print('📍 Ruta ${ruta['id']}: $nombre - ${puntos.length} puntos');
        print('🔍 Debug Ruta data: ${ruta.keys.toList()}');
        
        if (puntos.isEmpty) {
          print('⚠️ RUTA SIN PUNTOS: ${ruta['id']} - $nombre');
          print('🔍 Estructura completa de la ruta: $ruta');
        } else {
          print('✅ Ruta con puntos: ${ruta['id']} - $nombre - ${puntos.length} puntos');
        }
      }
    } else {
      _rutas = [];
      print('⚠️ No hay línea o rutas en los datos del usuario');
    }
    
    notifyListeners();
    print('✅ Datos del conductor cargados localmente: ${_vehiculo != null ? 1 : 0} vehículo, ${_rutas.length} rutas');
  }

  // 🔧 OPTIMIZACIÓN: Ya no necesitamos cargar rutas por separado
  // Los datos del conductor (incluidas las rutas con puntos) ya vienen desde
  // el login/me del backend, eliminando la necesidad de llamadas adicionales
}
