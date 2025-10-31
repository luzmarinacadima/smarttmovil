// File: lib/providers/turno_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarttransit/models/turno_model.dart';
import 'package:smarttransit/models/ubicacion_model.dart';
import 'package:smarttransit/models/user_model.dart';
import 'package:smarttransit/services/api_service.dart';
import 'package:smarttransit/services/location_service.dart';
import 'package:smarttransit/config/app_config.dart';

class TurnoProvider with ChangeNotifier {
  TurnoModel? _turnoActivo;
  bool _isTransmittingLocation = false;
  bool _isRecovering = false;
  Timer? _locationTimer;
  StreamSubscription<UbicacionModel>? _locationSubscription;

  // ⚡ OPTIMIZACIÓN: Datos estáticos para evitar consultas DB en cada transmisión
  String? _nombreConductor;
  String? _placaVehiculo;

  // 🗺️ MAP MATCHING: Puntos de ruta para map matching
  List<LatLng>? _routePoints;
  bool _isMapMatchingActive = true;

  TurnoModel? get turnoActivo => _turnoActivo;
  bool get hasTurnoActivo => _turnoActivo != null;
  bool get isTransmittingLocation => _isTransmittingLocation;
  bool get isRecovering => _isRecovering;

  // 🗺️ MAP MATCHING: Getters para estado de map matching
  List<LatLng>? get routePoints => _routePoints;
  bool get isMapMatchingActive => _isMapMatchingActive;

  /// Verificar si hay un turno activo al iniciar la app
  Future<void> verificarTurnoActivo(String token, {UserModel? user}) async {
    _isRecovering = true;

    try {
      print('🔍 Verificando turno activo...');
      final turnoData = await ApiService.verificarTurnoActivo(token: token);

      if (turnoData != null) {
        final turnoRecuperado = TurnoModel.fromJson(turnoData['turno']);

        // Si ya tenemos un turno local activo, verificar si es el mismo
        if (_turnoActivo != null && _turnoActivo!.id == turnoRecuperado.id) {
          print('✅ Turno local ${_turnoActivo!.id} ya está sincronizado');
          // Solo actualizar el contador de pagos si viene del servidor
          if (turnoRecuperado.cantidadPasaje != null) {
            _turnoActivo!.cantidadPasaje = turnoRecuperado.cantidadPasaje;
            print(
              '🔄 Contador de pagos sincronizado: ${turnoRecuperado.cantidadPasaje}',
            );
          }
        } else {
          // Establecer o reemplazar el turno activo
          _turnoActivo = turnoRecuperado;
          print(
            '🔄 Turno activo recuperado: ${_turnoActivo!.id} con ${_turnoActivo!.cantidadPasaje ?? 0} pagos',
          );
        }

        // ⚡ OPTIMIZACIÓN: Si tenemos usuario, configurar datos estáticos
        if (user != null) {
          configurarDatosEstaticos(user);
        }

        // Reanudar transmisión de ubicación solo si no está ya transmitiendo
        if (!_isTransmittingLocation) {
          await _startLocationTransmission(token);
        }
      } else {
        print('ℹ️ No hay turno activo en el servidor');
        // Si no hay turno en el servidor pero sí local, limpiar estado local
        if (_turnoActivo != null) {
          print('🧹 Limpiando turno local huérfano');
          _turnoActivo = null;
          _limpiarDatosEstaticos();
          await _stopLocationTransmission();
        }
      }
    } catch (e) {
      print('🚨 Error al verificar turno activo: $e');
      // En caso de error, no limpiar estado local para evitar perder datos válidos
    } finally {
      _isRecovering = false;
      // Usar post-frame callback para notificar después del build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  Future<void> iniciarTurno({
    required String token,
    required int vehiculoId,
    required int rutaId,
    required UserModel
    user, // ⚡ OPTIMIZACIÓN: Recibir usuario para datos estáticos
  }) async {
    try {
      final response = await ApiService.iniciarTurno(
        token: token,
        vehiculoId: vehiculoId,
        rutaId: rutaId,
      );

      _turnoActivo = TurnoModel.fromJson(response['turno']);

      // ⚡ OPTIMIZACIÓN: Configurar datos estáticos para evitar consultas DB
      configurarDatosEstaticos(user);

      notifyListeners();

      // Iniciar transmisión de ubicación automáticamente
      await _startLocationTransmission(token);

      print('✅ Turno iniciado: ${_turnoActivo!.id}');
    } catch (e) {
      print('🚨 Error al iniciar turno: $e');
      rethrow;
    }
  }

  Future<void> finalizarTurno({required String token}) async {
    if (_turnoActivo == null) {
      throw Exception('No hay turno activo para finalizar');
    }

    try {
      await ApiService.finalizarTurno(token: token, turnoId: _turnoActivo!.id);

      // Detener transmisión de ubicación
      await _stopLocationTransmission();

      _turnoActivo = null;
      _limpiarDatosEstaticos();
      notifyListeners();

      print('✅ Turno finalizado');
    } catch (e) {
      print('🚨 Error al finalizar turno: $e');
      rethrow;
    }
  }

  /// Finalizar turno de forma forzada (emergencia)
  Future<void> finalizarTurnoForzado({required String token}) async {
    try {
      // Intentar usar el método nuevo que no requiere ID
      await ApiService.finalizarTurnoActivoForzado(token: token);

      // Si hay un turno local, también limpiarlo
      if (_turnoActivo != null) {
        try {
          await ApiService.finalizarTurnoForzado(
            token: token,
            turnoId: _turnoActivo!.id,
          );
        } catch (e) {
          print('⚠️ Error al finalizar turno específico, pero continuando: $e');
        }
      }

      // Detener transmisión de ubicación
      await _stopLocationTransmission();

      _turnoActivo = null;
      _limpiarDatosEstaticos();
      notifyListeners();

      print('⚠️ Turno finalizado forzadamente');
    } catch (e) {
      print('🚨 Error al finalizar turno forzado: $e');
      // En caso de error, limpiar estado local de todas formas
      await _stopLocationTransmission();
      _turnoActivo = null;
      _limpiarDatosEstaticos();
      notifyListeners();
      rethrow;
    }
  }

  /// Limpiar estado local (para casos de emergencia)
  void limpiarEstado() {
    _stopLocationTransmission();
    _turnoActivo = null;
    _limpiarDatosEstaticos();
    _isTransmittingLocation = false;
    _isRecovering = false;
    notifyListeners();
    print('🧹 Estado del turno limpiado');
  }

  /// Finalizar turno automáticamente (por cierre de app)
  Future<void> finalizarTurnoAutomatico(String token) async {
    if (_turnoActivo == null) return;

    try {
      print('🔄 Finalizando turno automáticamente por cierre de app...');

      // Intentar finalización normal primero
      await ApiService.finalizarTurno(token: token, turnoId: _turnoActivo!.id);

      print('✅ Turno finalizado automáticamente');
    } catch (e) {
      print('⚠️ Error en finalización automática, intentando forzada: $e');

      try {
        await ApiService.finalizarTurnoForzado(
          token: token,
          turnoId: _turnoActivo!.id,
        );
        print('✅ Turno finalizado forzadamente');
      } catch (e2) {
        print('🚨 Error en finalización forzada: $e2');
      }
    } finally {
      _stopLocationTransmission();
      _turnoActivo = null;
      _limpiarDatosEstaticos();
    }
  }

  Future<void> _startLocationTransmission(String token) async {
    if (_isTransmittingLocation || _turnoActivo == null) return;

    try {
      // Iniciar seguimiento de ubicación
      await LocationService.instance.startLocationTracking();

      _isTransmittingLocation = true;

      // Configurar timer para transmisión periódica
      _locationTimer = Timer.periodic(
        Duration(milliseconds: AppConfig.locationUpdateIntervalMs),
        (_) => _transmitCurrentLocation(token),
      );

      print('📡 Transmisión de ubicación iniciada');
      notifyListeners();
    } catch (e) {
      print('🚨 Error al iniciar transmisión de ubicación: $e');
      _isTransmittingLocation = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _stopLocationTransmission() async {
    _locationTimer?.cancel();
    _locationTimer = null;

    _locationSubscription?.cancel();
    _locationSubscription = null;

    LocationService.instance.stopLocationTracking();

    _isTransmittingLocation = false;
    notifyListeners();

    print('⏹️ Transmisión de ubicación detenida');
  }

  Future<void> _transmitCurrentLocation(String token) async {
    if (!_isTransmittingLocation || _turnoActivo == null) return;

    try {
      // ⚡ DEBUG: Log detallado del estado de transmisión
      print('🔄 CONDUCTOR TRANSMISION: Iniciando transmisión de ubicación...');
      print('📊 CONDUCTOR ESTADO: Turno ${_turnoActivo!.id}, Ruta ${_turnoActivo!.rutaId}, Vehículo ${_turnoActivo!.vehiculoId}');
      print('📊 CONDUCTOR DATOS: $_nombreConductor - $_placaVehiculo');

      // 🗺️ MAP MATCHING: Usar ubicación con map matching si está disponible
      final ubicacion = await LocationService.instance
          .getCurrentLocationWithMapMatching(
            routePoints: _routePoints,
            toleranceMeters: 12.0,
          );

      if (ubicacion == null) {
        print('❌ CONDUCTOR ERROR: No se pudo obtener ubicación actual');
        return;
      }

      print('📍 CONDUCTOR UBICACION: ${ubicacion.latitud}, ${ubicacion.longitud} (timestamp: ${ubicacion.timestamp})');

      // ⚡ OPTIMIZACIÓN: Datos estáticos se guardan en el provider para evitar consultas DB
      final locationData = {
        'turno_id': _turnoActivo!.id,
        'ruta_id': _turnoActivo!.rutaId,
        'vehiculo_id': _turnoActivo!.vehiculoId,
        'nombre_conductor': _nombreConductor ?? 'Sin nombre',
        'placa_vehiculo': _placaVehiculo ?? 'Sin placa',
        'ubicacion': ubicacion.toJson(),
      };
      
      print('📤 CONDUCTOR ENVIANDO: ${locationData.toString()}');
      
      await ApiService.transmitirUbicacion(
        token: token,
        turnoId: _turnoActivo!.id,
        rutaId: _turnoActivo!.rutaId,
        vehiculoId: _turnoActivo!.vehiculoId,
        nombreConductor: _nombreConductor ?? 'Sin nombre',
        placaVehiculo: _placaVehiculo ?? 'Sin placa',
        ubicacion: ubicacion.toJson(),
      );

      print('✅ CONDUCTOR EXITO: Ubicación transmitida exitosamente a backend');
      print('🔔 CONDUCTOR ESPERANDO: WebSocket debería emitir evento ubicacion.actualizada para ruta ${_turnoActivo!.rutaId}');
      
    } catch (e) {
      print('🚨 CONDUCTOR ERROR: Error crítico al transmitir ubicación: $e');
      print('🚨 CONDUCTOR STACK: ${StackTrace.current}');
      // No relanzar error para no interrumpir el timer
    }
  }

  /// Verificar y manejar turnos abandonados
  Future<bool> verificarTurnoAbandonado(String token) async {
    try {
      print('🔍 Verificando turnos abandonados...');
      final turnoData = await ApiService.verificarTurnoActivo(token: token);

      if (turnoData != null) {
        final turnoRemoto = TurnoModel.fromJson(turnoData['turno']);
        print('🔍 Turno remoto encontrado: ${turnoRemoto.id}');

        // Casos en los que consideramos un turno como abandonado:
        // 1. Hay turno en el servidor pero no hay turno local activo
        // 2. El turno remoto es diferente al turno local
        // 3. Hay turno local pero no está transmitiendo ubicación y tiene más de 5 minutos

        if (_turnoActivo == null) {
          // Caso 1: Turno remoto pero no local - definitivamente abandonado
          print(
            '⚠️ Turno abandonado detectado: Turno remoto ${turnoRemoto.id} sin turno local',
          );
          return true;
        }

        if (_turnoActivo!.id != turnoRemoto.id) {
          // Caso 2: Diferentes turnos - hay inconsistencia
          print(
            '⚠️ Turno abandonado detectado: Inconsistencia entre turno local ${_turnoActivo!.id} y remoto ${turnoRemoto.id}',
          );
          return true;
        }

        if (!_isTransmittingLocation) {
          final ahora = DateTime.now();
          final tiempoDesdeInicio = ahora
              .difference(turnoRemoto.fechaInicio)
              .inMinutes;

          // Caso 3: No está transmitiendo y tiene más de 5 minutos
          if (tiempoDesdeInicio > 5) {
            print(
              '⚠️ Turno abandonado detectado: Turno ${turnoRemoto.id} sin transmisión por $tiempoDesdeInicio minutos',
            );
            return true;
          }
        }

        print('✅ Turno ${turnoRemoto.id} está en estado correcto');
      } else {
        print('ℹ️ No hay turno activo en el servidor');
      }

      return false;
    } catch (e) {
      print('🚨 Error al verificar turno abandonado: $e');
      return false;
    }
  }

  /// Finalizar turno abandonado de forma forzada
  Future<void> finalizarTurnoAbandonado(String token) async {
    try {
      print('🔄 Finalizando turno abandonado...');

      // Usar el endpoint de finalización forzada para turnos activos
      await ApiService.finalizarTurnoActivoForzado(token: token);

      // Limpiar estado local
      _stopLocationTransmission();
      _turnoActivo = null;
      _limpiarDatosEstaticos();
      notifyListeners();

      print('✅ Turno abandonado finalizado exitosamente');
    } catch (e) {
      print('🚨 Error al finalizar turno abandonado: $e');
      rethrow;
    }
  }

  /// Incrementar contador de pagos en el turno activo
  void incrementarContadorPagos() {
    if (_turnoActivo != null) {
      _turnoActivo!.cantidadPasaje = (_turnoActivo!.cantidadPasaje ?? 0) + 1;
      notifyListeners();
      print(
        '💰 Contador de pagos incrementado: ${_turnoActivo!.cantidadPasaje}',
      );
    }
  }

  /// Obtener cantidad de pagos del turno activo
  int get cantidadPagos => _turnoActivo?.cantidadPasaje ?? 0;

  /// ⚡ OPTIMIZACIÓN: Configurar datos estáticos para evitar consultas DB
  void configurarDatosEstaticos(UserModel user) {
    _nombreConductor = user.name;
    _placaVehiculo = user.vehiculo?['placa'] ?? 'Sin placa';
    print(
      '⚡ Datos estáticos configurados: $_nombreConductor - $_placaVehiculo',
    );
  }

  /// Limpiar datos estáticos al finalizar turno
  void _limpiarDatosEstaticos() {
    _nombreConductor = null;
    _placaVehiculo = null;
    // Limpiar también puntos de ruta
    _routePoints = null;
    _isMapMatchingActive = true;
  }

  /// 🗺️ MAP MATCHING: Configurar puntos de ruta para map matching
  void configurarPuntosRuta(List<Map<String, dynamic>> puntos) {
    try {
      _routePoints = puntos
          .map((punto) {
            final lat = _parseToDouble(punto['latitud']);
            final lng = _parseToDouble(punto['longitud']);
            if (lat != null && lng != null) {
              return LatLng(lat, lng);
            }
            return null;
          })
          .where((point) => point != null)
          .cast<LatLng>()
          .toList();

      print(
        '🗺️ Map matching configurado con ${_routePoints?.length ?? 0} puntos',
      );
    } catch (e) {
      print('🚨 Error configurando puntos de ruta: $e');
      _routePoints = null;
    }
  }

  /// Helper para parsear coordenadas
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
}
