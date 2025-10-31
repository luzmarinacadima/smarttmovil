// File: lib/services/location_service.dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarttransit/models/ubicacion_model.dart';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance {
    _instance ??= LocationService._internal();
    return _instance!;
  }

  LocationService._internal();

  StreamSubscription<Position>? _positionSubscription;
  final StreamController<UbicacionModel> _locationController = 
      StreamController<UbicacionModel>.broadcast();

  Stream<UbicacionModel> get locationStream => _locationController.stream;

  bool get isTracking => _positionSubscription != null;

  // 🎯 OPTIMIZACIÓN: Contador para reducir logs
  int _locationLogCounter = 0;

  Future<bool> requestPermissions() async {
    try {
      // Pedir permisos de ubicación
      var status = await Permission.location.request();
      if (status.isDenied) {
        status = await Permission.locationWhenInUse.request();
      }
      
      if (status.isPermanentlyDenied) {
        await openAppSettings();
        return false;
      }

      // Verificar que el GPS esté habilitado
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Los servicios de ubicación están deshabilitados');
      }

      return status.isGranted;
    } catch (e) {
      print('🚨 Error al solicitar permisos de ubicación: $e');
      return false;
    }
  }

  Future<UbicacionModel?> getCurrentLocation() async {
    try {
      final hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('Permisos de ubicación no concedidos');
      }

      // 🔧 FIX: Usar last known position primero para evitar timeout
      Position? position;
      
      try {
        // Intentar obtener la última ubicación conocida primero
        position = await Geolocator.getLastKnownPosition();
        if (position != null) {
          // Verificar si la ubicación es reciente (menos de 60 segundos para ser más permisivo)
          final timeSinceLastUpdate = DateTime.now().millisecondsSinceEpoch - position.timestamp.millisecondsSinceEpoch;
          if (timeSinceLastUpdate < 60000) {
            print('📍 Usando última ubicación conocida (${timeSinceLastUpdate}ms atrás)');
            return UbicacionModel(
              latitud: position.latitude,
              longitud: position.longitude,
              timestamp: DateTime.now(),
              velocidad: position.speed,
              precision: position.accuracy,
            );
          }
        }
      } catch (e) {
        print('⚠️ No se pudo obtener última ubicación conocida: $e');
      }

      // Si no hay ubicación reciente, obtener nueva con múltiples intentos
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 10), // Reducir timeout inicial
        );
      } catch (e) {
        print('⚠️ Primer intento falló: $e, intentando con menor precisión');
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 8),
          );
        } catch (e2) {
          print('⚠️ Segundo intento falló: $e2, intentando con baja precisión');
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 5),
          );
        }
      }

      return UbicacionModel(
        latitud: position.latitude,
        longitud: position.longitude,
        timestamp: DateTime.now(),
        velocidad: position.speed,
        precision: position.accuracy,
      );
    } catch (e) {
      print('🚨 Error al obtener ubicación actual: $e');
      return null;
    }
  }

  Future<void> startLocationTracking() async {
    if (isTracking) {
      print('📍 El seguimiento de ubicación ya está activo');
      return;
    }

    final hasPermission = await requestPermissions();
    if (!hasPermission) {
      throw Exception('Permisos de ubicación no concedidos');
    }

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // Actualizar cada 5 metros
    );

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (Position position) {
        final ubicacion = UbicacionModel(
          latitud: position.latitude,
          longitud: position.longitude,
          timestamp: DateTime.now(),
          velocidad: position.speed,
          precision: position.accuracy,
        );
        
        _locationController.add(ubicacion);
        
        // 🎯 OPTIMIZACIÓN EXTREMA: Solo log cada 30 ubicaciones
        _locationLogCounter++;
        if (_locationLogCounter % 30 == 0) {
          print('📍 Ubicación #$_locationLogCounter: ${position.latitude}, ${position.longitude}');
        }
      },
      onError: (error) {
        // Solo log de errores cada 10 veces
        _locationLogCounter++;
        if (_locationLogCounter % 10 == 0) {
          print('🚨 Error en stream de ubicación: $error');
        }
      },
    );

    print('✅ Seguimiento de ubicación iniciado');
  }

  void stopLocationTracking() {
    _positionSubscription?.cancel();
    _positionSubscription = null;
    print('⏹️ Seguimiento de ubicación detenido');
  }

  // Map-matching: Encuentra el punto más cercano en la ruta
  LatLng? snapToRoute(LatLng currentLocation, List<LatLng> routePoints, {double toleranceMeters = 12.0}) {
    if (routePoints.isEmpty) return null;

    double minDistance = double.infinity;
    LatLng? closestPoint;

    // 🚀 OPTIMIZACIÓN: Solo revisar segmentos cercanos para mejorar rendimiento
    for (int i = 0; i < routePoints.length - 1; i++) {
      final segmentStart = routePoints[i];
      final segmentEnd = routePoints[i + 1];
      
      // Pre-filtro: solo revisar segmentos que podrían estar cerca
      final distanceToStart = _calculateDistance(currentLocation, segmentStart);
      final distanceToEnd = _calculateDistance(currentLocation, segmentEnd);
      
      // Skip si ambos extremos están muy lejos (optimización)
      if (distanceToStart > toleranceMeters * 3 && distanceToEnd > toleranceMeters * 3) {
        continue;
      }
      
      final projectedPoint = _projectPointOnSegment(
        currentLocation, 
        segmentStart, 
        segmentEnd,
      );
      
      final distance = _calculateDistance(currentLocation, projectedPoint);
      
      if (distance < minDistance) {
        minDistance = distance;
        closestPoint = projectedPoint;
      }
    }

    // Solo snap si está dentro de la tolerancia
    if (minDistance <= toleranceMeters) {
      print('📍 Map matching: ${minDistance.toStringAsFixed(1)}m de distancia');
      return closestPoint;
    }

    print('📍 Map matching: Fuera de tolerancia (${minDistance.toStringAsFixed(1)}m > ${toleranceMeters}m)');
    return null; // Fuera de la ruta
  }

  // Obtener ubicación con map matching opcional
  Future<UbicacionModel?> getCurrentLocationWithMapMatching({
    List<LatLng>? routePoints,
    double toleranceMeters = 12.0,
  }) async {
    final rawLocation = await getCurrentLocation();
    if (rawLocation == null) return null;

    // Si no hay ruta o no se requiere map matching, devolver ubicación raw
    if (routePoints == null || routePoints.isEmpty) {
      return rawLocation;
    }

    // Intentar hacer map matching
    final snappedLatLng = snapToRoute(
      rawLocation.latLng, 
      routePoints, 
      toleranceMeters: toleranceMeters,
    );

    // Si hay snap exitoso, crear nueva ubicación
    if (snappedLatLng != null) {
      return UbicacionModel(
        latitud: snappedLatLng.latitude,
        longitud: snappedLatLng.longitude,
        timestamp: rawLocation.timestamp,
        velocidad: rawLocation.velocidad,
        precision: rawLocation.precision,
      );
    }

    // Si no hay snap, devolver ubicación original
    return rawLocation;
  }

  // Proyectar punto en un segmento de línea
  LatLng _projectPointOnSegment(LatLng point, LatLng segmentStart, LatLng segmentEnd) {
    final dx = segmentEnd.latitude - segmentStart.latitude;
    final dy = segmentEnd.longitude - segmentStart.longitude;
    
    if (dx == 0 && dy == 0) {
      return segmentStart;
    }
    
    final t = ((point.latitude - segmentStart.latitude) * dx + 
              (point.longitude - segmentStart.longitude) * dy) / 
             (dx * dx + dy * dy);
    
    final clampedT = t.clamp(0.0, 1.0);
    
    return LatLng(
      segmentStart.latitude + clampedT * dx,
      segmentStart.longitude + clampedT * dy,
    );
  }

  // Calcular distancia en metros entre dos puntos
  double _calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  void dispose() {
    stopLocationTracking();
    _locationController.close();
    _instance = null;
  }
}
