// File: lib/services/eta_service.dart
// SERVICIO ETA - SANTA CRUZ DE LA SIERRA
// Implementación inicial client-side con datos locales específicos
// TODO: FUTURO ML - Migrar a modelos de Machine Learning (GBDT/LSTM) con backend
// TODO: FUTURO BACKEND - Procesar ETA en servidor con datos históricos y patrones complejos

import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:smarttransit/models/ubicacion_model.dart';

/// Modelo para representar el resultado del map matching
class MapMatchingResult {
  final LatLng puntoMasCercano;
  final double distanciaAlPunto;
  final int indicePuntoRuta;
  
  const MapMatchingResult({
    required this.puntoMasCercano,
    required this.distanciaAlPunto,
    required this.indicePuntoRuta,
  });
}

/// Datos específicos de Santa Cruz de la Sierra obtenidos de investigación local
class SantaCruzTransitData {
  // TODO: FUTURO ML - Estos valores estáticos serán reemplazados por modelos entrenados
  // que aprendan patrones dinámicos, clima, eventos especiales, etc.
  
  /// Velocidades promedio por anillo (km/h) según investigación local
  static const Map<String, Map<String, double>> velocidadesPorAnillo = {
    'primer_anillo': {
      'pico': 14.0,      // Centro congestionado en hora pico
      'valle': 20.0,     // Condiciones normales
      'nocturno': 30.0,  // Tráfico reducido
    },
    'segundo_anillo': {
      'pico': 18.0,
      'valle': 25.0,
      'nocturno': 35.0,
    },
    'tercer_anillo': {
      'pico': 20.0,
      'valle': 28.0,
      'nocturno': 38.0,
    },
    'cuarto_anillo': {
      'pico': 25.0,
      'valle': 35.0,
      'nocturno': 42.0,
    },
    'radiales': {
      'pico': 22.0,
      'valle': 30.0,
      'nocturno': 38.0,
    },
    'secundarias': {
      'pico': 15.0,
      'valle': 20.0,
      'nocturno': 25.0,
    }
  };

  /// Factores de corrección por día de la semana (multiplicadores de tiempo)
  // TODO: FUTURO ML - Estos factores serán calculados dinámicamente basado en patrones históricos
  static const Map<int, double> factoresDiaSemana = {
    1: 1.0,   // Lunes - base
    2: 1.05,  // Martes - +5%
    3: 1.05,  // Miércoles - +5%
    4: 1.08,  // Jueves - +8%
    5: 1.15,  // Viernes - +15% (más congestionado)
    6: 0.9,   // Sábado - -10%
    7: 0.8,   // Domingo - -20%
  };

  /// Factores climáticos (multiplicadores de tiempo)
  // TODO: FUTURO BACKEND - Integrar con API meteorológica para ajuste automático
  static const Map<String, double> factoresClimaticos = {
    'soleado': 1.0,
    'lluvia_ligera': 1.15,  // +15% tiempo
    'lluvia_fuerte': 1.8,   // +80% tiempo (inundaciones locales)
    'neblina': 1.2,         // +20% tiempo
  };

  /// Tiempos de parada promedio (segundos) según investigación
  // TODO: FUTURO ML - Predecir tiempo de parada basado en horario, zona, ocupación
  static const Map<String, int> tiemposParada = {
    'base_subida': 15,        // 1 pasajero sube
    'base_bajada': 12,        // 1 pasajero baja
    'multiple_2_3': 25,       // 2-3 pasajeros
    'multiple_4_plus': 40,    // 4+ pasajeros (hora pico)
    'adicional_anciano': 8,   // Tiempo extra para movilidad reducida
    'adicional_bultos': 8,    // Tiempo extra para equipaje voluminoso
  };

  /// Frecuencia de paradas por zona (paradas por km)
  static const Map<String, double> frecuenciaParadas = {
    'centro': 3.4,           // ~290m entre paradas (muy alta densidad)
    'segundo_anillo': 1.85,  // ~540m entre paradas
    'tercer_anillo': 1.4,    // ~700m entre paradas (estimado)
    'periferia': 1.0,        // ~1000m entre paradas (estimado)
  };

  /// Coordenadas del centro de Santa Cruz (para cálculos de distancia a anillos)
  static const double centroLat = -17.7892;
  static const double centroLng = -63.1825;

  /// Radios aproximados de los anillos (km) según investigación
  static const Map<String, double> radiosAnillos = {
    'primer_anillo': 1.1,    // ~7km circunferencia
    'segundo_anillo': 2.1,   // ~13km circunferencia
    'tercer_anillo': 3.5,    // Estimado
    'cuarto_anillo': 5.5,    // Estimado
  };

  /// Puntos críticos de congestión (agregan tiempo extra)
  // TODO: FUTURO BACKEND - Monitorear estos puntos en tiempo real con cámaras/sensores
  static const Map<String, Map<String, dynamic>> puntosCriticos = {
    'plaza_24_septiembre': {
      'lat': -17.7892,
      'lng': -63.1825,
      'retraso_pico': 180,     // 3 minutos extra en hora pico
      'radio_afectacion': 0.5, // 500m de radio
    },
    'cristo_redentor_2do': {
      'lat': -17.7669,
      'lng': -63.1821,
      'retraso_pico': 120,     // 2 minutos extra
      'radio_afectacion': 0.3,
    },
    'mercado_los_pozos': {
      'lat': -17.7845,
      'lng': -63.1707,
      'retraso_pico': 150,     // 2.5 minutos extra
      'radio_afectacion': 0.4,
    },
    // TODO: Agregar los otros 7 puntos críticos identificados
  };
}

/// Servicio principal para cálculo de ETA
class ETAService {
  static ETAService? _instance;
  static ETAService get instance {
    _instance ??= ETAService._internal();
    return _instance!;
  }

  ETAService._internal();

  /// Encuentra el punto más cercano de la ruta al pasajero (Map Matching)
  /// 
  /// [puntosRuta] - Lista de puntos que definen la ruta
  /// [pasajeroLat] - Latitud del pasajero
  /// [pasajeroLng] - Longitud del pasajero
  /// 
  /// Returns: Resultado del map matching con el punto más cercano
  MapMatchingResult encontrarPuntoMasCercanoEnRuta({
    required List<LatLng> puntosRuta,
    required double pasajeroLat,
    required double pasajeroLng,
  }) {
    if (puntosRuta.isEmpty) {
      throw ArgumentError('La ruta no puede estar vacía');
    }

    double distanciaMinima = double.infinity;
    LatLng puntoMasCercano = puntosRuta.first;
    int indiceMasCercano = 0;

    // Buscar el punto más cercano en la ruta
    for (int i = 0; i < puntosRuta.length; i++) {
      final punto = puntosRuta[i];
      final distancia = _calcularDistancia(
        pasajeroLat,
        pasajeroLng,
        punto.latitude,
        punto.longitude,
      );

      if (distancia < distanciaMinima) {
        distanciaMinima = distancia;
        puntoMasCercano = punto;
        indiceMasCercano = i;
      }
    }

    // Si hay más de un punto, también verificar segmentos entre puntos
    if (puntosRuta.length > 1) {
      for (int i = 0; i < puntosRuta.length - 1; i++) {
        final puntoA = puntosRuta[i];
        final puntoB = puntosRuta[i + 1];
        
        // Encontrar el punto más cercano en el segmento A-B
        final puntoEnSegmento = _puntoMasCercanoEnSegmento(
          LatLng(pasajeroLat, pasajeroLng),
          puntoA,
          puntoB,
        );
        
        final distanciaAlSegmento = _calcularDistancia(
          pasajeroLat,
          pasajeroLng,
          puntoEnSegmento.latitude,
          puntoEnSegmento.longitude,
        );

        if (distanciaAlSegmento < distanciaMinima) {
          distanciaMinima = distanciaAlSegmento;
          puntoMasCercano = puntoEnSegmento;
          indiceMasCercano = i; // Usar el índice del primer punto del segmento
        }
      }
    }

    return MapMatchingResult(
      puntoMasCercano: puntoMasCercano,
      distanciaAlPunto: distanciaMinima,
      indicePuntoRuta: indiceMasCercano,
    );
  }

  /// Encuentra el punto más cercano en un segmento de línea
  LatLng _puntoMasCercanoEnSegmento(LatLng punto, LatLng segmentoA, LatLng segmentoB) {
    final A = segmentoA;
    final B = segmentoB;
    final P = punto;

    // Vector AB
    final ABx = B.longitude - A.longitude;
    final ABy = B.latitude - A.latitude;

    // Vector AP
    final APx = P.longitude - A.longitude;
    final APy = P.latitude - A.latitude;

    // Producto punto AB · AP
    final AB_AP = ABx * APx + ABy * APy;
    
    // Magnitud cuadrada de AB
    final AB_squared = ABx * ABx + ABy * ABy;

    if (AB_squared == 0) {
      // A y B son el mismo punto
      return A;
    }

    // Parámetro t para la proyección
    final t = math.max(0, math.min(1, AB_AP / AB_squared));

    // Punto proyectado
    return LatLng(
      A.latitude + t * ABy,
      A.longitude + t * ABx,
    );
  }

  /// Calcula ETA usando map matching para encontrar el punto de espera óptimo
  /// 
  /// [vehiculoUbicacion] - Ubicación actual del vehículo
  /// [pasajeroLat] - Latitud del pasajero
  /// [pasajeroLng] - Longitud del pasajero
  /// [puntosRuta] - Puntos de la ruta
  /// [rutaId] - ID de la ruta para ajustes específicos
  /// [climaActual] - Condición climática actual (opcional)
  /// 
  /// Returns: Map con 'eta' (minutos) y 'puntoEspera' (LatLng)
  /// 
  /// TODO: FUTURO ML - Este método será reemplazado por un modelo que considere:
  /// - Patrones históricos de la ruta específica
  /// - Comportamiento del conductor individual
  /// - Eventos en tiempo real (accidentes, manifestaciones)
  /// - Datos de sensores IoT en semáforos y cruces
  /// - Análisis predictivo de demanda de pasajeros
  Future<Map<String, dynamic>> calcularETAConMapMatching({
    required UbicacionVehiculoModel vehiculoUbicacion,
    required double pasajeroLat,
    required double pasajeroLng,
    required List<LatLng> puntosRuta,
    required int rutaId,
    String climaActual = 'soleado',
  }) async {
    try {
      // 1. Encontrar el punto más cercano de la ruta (Map Matching)
      final mapMatchingResult = encontrarPuntoMasCercanoEnRuta(
        puntosRuta: puntosRuta,
        pasajeroLat: pasajeroLat,
        pasajeroLng: pasajeroLng,
      );

      final puntoEspera = mapMatchingResult.puntoMasCercano;

      // 2. Calcular distancia del vehículo al punto de espera
      final distanciaKm = _calcularDistancia(
        vehiculoUbicacion.ubicacion.latitud,
        vehiculoUbicacion.ubicacion.longitud,
        puntoEspera.latitude,
        puntoEspera.longitude,
      );

      // 3. Determinar zona/anillo basado en ubicaciones
      final zonaVehiculo = _determinarZona(vehiculoUbicacion.ubicacion.latitud, vehiculoUbicacion.ubicacion.longitud);
      final zonaPuntoEspera = _determinarZona(puntoEspera.latitude, puntoEspera.longitude);

      // 4. Calcular velocidad promedio considerando el recorrido
      final velocidadPromedio = _calcularVelocidadPromedio(zonaVehiculo, zonaPuntoEspera);

      // 5. Estimar número de paradas en el trayecto
      final paradasEstimadas = _estimarParadas(distanciaKm, zonaVehiculo, zonaPuntoEspera);

      // 6. Calcular tiempo base de viaje
      double tiempoViajeHoras = distanciaKm / velocidadPromedio;

      // 7. Agregar tiempo de paradas
      final tiempoParadas = _calcularTiempoParadas(paradasEstimadas);
      tiempoViajeHoras += tiempoParadas / 3600.0; // Convertir segundos a horas

      // 8. Aplicar factores de corrección
      final factorDia = SantaCruzTransitData.factoresDiaSemana[DateTime.now().weekday] ?? 1.0;
      final factorClima = SantaCruzTransitData.factoresClimaticos[climaActual] ?? 1.0;

      tiempoViajeHoras *= factorDia * factorClima;

      // 9. Verificar puntos criticos de congestion
      final retrasoCongestion = _calcularRetrasoCongestion(
        vehiculoUbicacion.ubicacion.latitud,
        vehiculoUbicacion.ubicacion.longitud,
        puntoEspera.latitude,
        puntoEspera.longitude,
      );
      tiempoViajeHoras += retrasoCongestion / 3600.0;

      // 10. Convertir a minutos
      final etaMinutos = tiempoViajeHoras * 60;

      // 11. Aplicar límites de sanidad
      final etaFinal = math.max(0.5, math.min(etaMinutos, 120)); // Entre 0.5 y 120 minutos

      print('🎯 ETA con Map Matching: ${etaFinal.toStringAsFixed(1)} min');
      print('📍 Punto de espera: ${puntoEspera.latitude}, ${puntoEspera.longitude}');
      print('📏 Distancia pasajero-punto: ${mapMatchingResult.distanciaAlPunto.toStringAsFixed(0)}m');

      return {
        'eta': etaFinal,
        'puntoEspera': puntoEspera,
        'distanciaAlPuntoEspera': mapMatchingResult.distanciaAlPunto,
        'indicePuntoRuta': mapMatchingResult.indicePuntoRuta,
      };
      
    } catch (e) {
      print('❌ Error calculando ETA con map matching: $e');
      
      // Fallback al método original
      final etaOriginal = await calcularETA(
        vehiculoUbicacion: vehiculoUbicacion,
        pasajeroLat: pasajeroLat,
        pasajeroLng: pasajeroLng,
        rutaId: rutaId,
        climaActual: climaActual,
      );

      return {
        'eta': etaOriginal,
        'puntoEspera': LatLng(pasajeroLat, pasajeroLng), // Usar ubicación del pasajero como fallback
        'distanciaAlPuntoEspera': 0.0,
        'indicePuntoRuta': 0,
      };
    }
  }

  /// Calcula ETA entre la ubicación del vehículo y la posición del pasajero
  /// 
  /// [vehiculoUbicacion] - Ubicación actual del vehículo
  /// [pasajeroLat] - Latitud del pasajero
  /// [pasajeroLng] - Longitud del pasajero
  /// [rutaId] - ID de la ruta para ajustes específicos
  /// [climaActual] - Condición climática actual (opcional)
  /// 
  /// Returns: ETA en minutos
  /// 
  /// TODO: FUTURO ML - Este método será reemplazado por un modelo que considere:
  /// - Patrones históricos de la ruta específica
  /// - Comportamiento del conductor individual
  /// - Eventos en tiempo real (accidentes, manifestaciones)
  /// - Datos de sensores IoT en semáforos y cruces
  /// - Análisis predictivo de demanda de pasajeros
  Future<double> calcularETA({
    required UbicacionVehiculoModel vehiculoUbicacion,
    required double pasajeroLat,
    required double pasajeroLng,
    required int rutaId,
    String climaActual = 'soleado',
  }) async {
    try {
      // 1. Calcular distancia directa
      final distanciaKm = _calcularDistancia(
        vehiculoUbicacion.ubicacion.latitud,
        vehiculoUbicacion.ubicacion.longitud,
        pasajeroLat,
        pasajeroLng,
      );

      // 2. Determinar zona/anillo basado en ubicaciones
      final zonaVehiculo = _determinarZona(vehiculoUbicacion.ubicacion.latitud, vehiculoUbicacion.ubicacion.longitud);
      final zonaPasajero = _determinarZona(pasajeroLat, pasajeroLng);

      // 3. Calcular velocidad promedio considerando el recorrido
      final velocidadPromedio = _calcularVelocidadPromedio(zonaVehiculo, zonaPasajero);

      // 4. Estimar número de paradas en el trayecto
      final paradasEstimadas = _estimarParadas(distanciaKm, zonaVehiculo, zonaPasajero);

      // 5. Calcular tiempo base de viaje
      double tiempoViajeHoras = distanciaKm / velocidadPromedio;

      // 6. Agregar tiempo de paradas
      final tiempoParadas = _calcularTiempoParadas(paradasEstimadas);
      tiempoViajeHoras += tiempoParadas / 3600.0; // Convertir segundos a horas

      // 7. Aplicar factores de corrección
      final factorDia = SantaCruzTransitData.factoresDiaSemana[DateTime.now().weekday] ?? 1.0;
      final factorClima = SantaCruzTransitData.factoresClimaticos[climaActual] ?? 1.0;

      tiempoViajeHoras *= factorDia * factorClima;

      // 8. Verificar puntos criticos de congestion
      final retrasoCongestion = _calcularRetrasoCongestion(
        vehiculoUbicacion.ubicacion.latitud,
        vehiculoUbicacion.ubicacion.longitud,
        pasajeroLat,
        pasajeroLng,
      );
      tiempoViajeHoras += retrasoCongestion / 3600.0;

      // 9. Aplicar factor de incertidumbre conservador (+15% buffer)
      // TODO: FUTURO ML - Este buffer se reducirá con modelos más precisos
      tiempoViajeHoras *= 1.15;

      // Convertir a minutos y redondear
      final etaMinutos = (tiempoViajeHoras * 60).round().toDouble();

      // Mínimo 2 minutos (tiempo realista mínimo)
      return math.max(etaMinutos, 2.0);

    } catch (e) {
      print('🚨 Error calculando ETA: $e');
      // Fallback conservador: 15 minutos
      return 15.0;
    }
  }

  /// Calcula distancia en kilómetros entre dos puntos usando fórmula de Haversine
  double _calcularDistancia(double lat1, double lng1, double lat2, double lng2) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2) / 1000.0;
  }

  /// Determina en qué zona/anillo se encuentra una coordenada
  String _determinarZona(double lat, double lng) {
    final distanciaAlCentro = _calcularDistancia(
      lat,
      lng,
      SantaCruzTransitData.centroLat,
      SantaCruzTransitData.centroLng,
    );

    if (distanciaAlCentro <= SantaCruzTransitData.radiosAnillos['primer_anillo']!) {
      return 'primer_anillo';
    } else if (distanciaAlCentro <= SantaCruzTransitData.radiosAnillos['segundo_anillo']!) {
      return 'segundo_anillo';
    } else if (distanciaAlCentro <= SantaCruzTransitData.radiosAnillos['tercer_anillo']!) {
      return 'tercer_anillo';
    } else if (distanciaAlCentro <= SantaCruzTransitData.radiosAnillos['cuarto_anillo']!) {
      return 'cuarto_anillo';
    } else {
      return 'periferia';
    }
  }

  /// Calcula velocidad promedio considerando el recorrido entre zonas
  double _calcularVelocidadPromedio(String zonaOrigen, String zonaDestino) {
    final horaActual = DateTime.now().hour;
    
    // Determinar período del día
    String periodo;
    if ((horaActual >= 7 && horaActual <= 9) || (horaActual >= 18 && horaActual <= 20)) {
      periodo = 'pico';
    } else if (horaActual >= 21 || horaActual <= 6) {
      periodo = 'nocturno';
    } else {
      periodo = 'valle';
    }

    // Si el recorrido cruza múltiples zonas, promediar velocidades
    final velocidades = <double>[];
    
    for (final zona in [zonaOrigen, zonaDestino]) {
      String tipoZona = zona;
      if (!SantaCruzTransitData.velocidadesPorAnillo.containsKey(zona)) {
        tipoZona = 'secundarias'; // Fallback
      }
      
      final velocidadZona = SantaCruzTransitData.velocidadesPorAnillo[tipoZona]?[periodo] ?? 20.0;
      velocidades.add(velocidadZona);
    }

    // Promedio ponderado (favorece la zona más lenta para ser conservador)
    return velocidades.reduce((a, b) => math.min(a, b)) * 0.7 + 
           velocidades.reduce((a, b) => math.max(a, b)) * 0.3;
  }

  /// Estima número de paradas en el trayecto
  int _estimarParadas(double distanciaKm, String zonaOrigen, String zonaDestino) {
    // Usar la frecuencia de la zona más densa (más paradas)
    double frecuencia = 1.0; // Fallback
    
    for (final zona in [zonaOrigen, zonaDestino]) {
      String key = zona.contains('anillo') ? zona : 'periferia';
      if (zona.contains('primer') || zona.contains('segundo')) {
        key = zona.contains('primer') ? 'centro' : 'segundo_anillo';
      }
      
      final frecuenciaZona = SantaCruzTransitData.frecuenciaParadas[key] ?? 1.0;
      frecuencia = math.max(frecuencia, frecuenciaZona);
    }

    return (distanciaKm * frecuencia).round();
  }

  /// Calcula tiempo total de paradas basado en número estimado
  int _calcularTiempoParadas(int numeroParadas) {
    if (numeroParadas == 0) return 0;

    final horaActual = DateTime.now().hour;
    final esHoraPico = (horaActual >= 7 && horaActual <= 9) || (horaActual >= 18 && horaActual <= 20);

    // En hora pico, más pasajeros por parada
    if (esHoraPico) {
      // Mix de paradas: algunas con muchos pasajeros, otras normales
      final paradasComplejas = (numeroParadas * 0.4).round(); // 40% son complejas
      final paradasNormales = numeroParadas - paradasComplejas;
      
      return paradasComplejas * SantaCruzTransitData.tiemposParada['multiple_4_plus']! +
             paradasNormales * SantaCruzTransitData.tiemposParada['base_subida']!;
    } else {
      // Hora valle: mayoría de paradas simples
      return numeroParadas * SantaCruzTransitData.tiemposParada['base_subida']!;
    }
  }

  /// Calcula retraso adicional por puntos criticos de congestion
  int _calcularRetrasoCongestion(double latOrigen, double lngOrigen, double latDestino, double lngDestino) {
    final horaActual = DateTime.now().hour;
    final esHoraPico = (horaActual >= 7 && horaActual <= 9) || (horaActual >= 18 && horaActual <= 20);
    
    if (!esHoraPico) return 0; // Solo aplica en hora pico

    int retrasoTotal = 0;

    for (final punto in SantaCruzTransitData.puntosCriticos.values) {
      final puntoLat = punto['lat'] as double;
      final puntoLng = punto['lng'] as double;
      final radioAfectacion = punto['radio_afectacion'] as double;
      final retrasoPico = punto['retraso_pico'] as int;

      // Verificar si el trayecto pasa cerca del punto crítico
      final distanciaAlPunto = math.min(
        _calcularDistancia(latOrigen, lngOrigen, puntoLat, puntoLng),
        _calcularDistancia(latDestino, lngDestino, puntoLat, puntoLng),
      );

      if (distanciaAlPunto <= radioAfectacion) {
        retrasoTotal += retrasoPico;
      }
    }

    return retrasoTotal;
  }

  /// Obtiene descripción textual del ETA para mostrar al usuario
  String formatearETA(double etaMinutos) {
    if (etaMinutos < 1) {
      return 'Llegando ahora';
    } else if (etaMinutos < 2) {
      return 'Menos de 2 min';
    } else if (etaMinutos <= 60) {
      return '${etaMinutos.round()} min';
    } else {
      final horas = (etaMinutos / 60).floor();
      final minutos = (etaMinutos % 60).round();
      return '${horas}h ${minutos}min';
    }
  }

  /// TODO: FUTURO ML - Método para entrenar modelo con datos históricos
  /// Este método se implementará cuando se migre a Machine Learning
  /// 
  /// Entrenará modelos GBDT o LSTM con características como:
  /// - Datos históricos de GPS de vehículos
  /// - Patrones de tráfico por hora/día/mes
  /// - Eventos especiales y su impacto
  /// - Comportamiento individual de conductores
  /// - Datos meteorológicos históricos
  /// - Feedback de precisión de predicciones anteriores
  Future<void> entrenarModeloML({
    required List<Map<String, dynamic>> datosHistoricos,
    required String tipoModelo, // 'gbdt', 'lstm', 'hybrid'
  }) async {
    // TODO: Implementar cuando se migre a ML
    throw UnimplementedError('Funcionalidad ML pendiente de implementar');
  }

  /// TODO: FUTURO BACKEND - Método para sincronizar con servidor ETA
  /// Este método se implementará cuando se migre el procesamiento al backend
  Future<double> obtenerETADesdeBackend({
    required UbicacionVehiculoModel vehiculoUbicacion,
    required double pasajeroLat,
    required double pasajeroLng,
    required int rutaId,
  }) async {
    // TODO: Implementar llamada HTTP al backend
    throw UnimplementedError('Backend ETA pendiente de implementar');
  }

  /// Encuentra el punto más cercano de la ruta al pasajero usando map matching
  /// 
  /// [ruta] - Lista de puntos que representan la ruta
  /// [ubicacionPasajero] - Ubicación actual del pasajero
  /// 
  /// Returns: Resultado del map matching con el punto más cercano
  /// 
  /// TODO: FUTURO BACKEND - Este método será reemplazado por un servicio de map matching en el backend
  Future<MapMatchingResult> encontrarPuntoCercanoRuta({
    required List<LatLng> ruta,
    required LatLng ubicacionPasajero,
  }) async {
    try {
      LatLng puntoMasCercano = ruta.first;
      double distanciaMinima = double.infinity;
      int indicePuntoRuta = 0;
      
      for (int i = 0; i < ruta.length; i++) {
        final puntoRuta = ruta[i];
        final distancia = await _calcularDistanciaRuta(puntoRuta, ubicacionPasajero);
        
        if (distancia < distanciaMinima) {
          distanciaMinima = distancia;
          puntoMasCercano = puntoRuta;
          indicePuntoRuta = i;
        }
      }
      
      return MapMatchingResult(
        puntoMasCercano: puntoMasCercano,
        distanciaAlPunto: distanciaMinima,
        indicePuntoRuta: indicePuntoRuta,
      );
    } catch (e) {
      print('🚨 Error en map matching: $e');
      // Retorno por defecto en caso de error
      return MapMatchingResult(
        puntoMasCercano: ruta.first,
        distanciaAlPunto: double.infinity,
        indicePuntoRuta: 0,
      );
    }
  }

  /// Calcula la distancia entre un punto de la ruta y la ubicación del pasajero
  /// usando la proyección del punto en la línea definida por el segmento de ruta
  Future<double> _calcularDistanciaRuta(LatLng puntoRuta, LatLng ubicacionPasajero) async {
    final lat1 = puntoRuta.latitude;
    final lng1 = puntoRuta.longitude;
    final lat2 = ubicacionPasajero.latitude;
    final lng2 = ubicacionPasajero.longitude;

    // Radio de la Tierra en kilómetros
    const R = 6371.0;

    // Convertir grados a radianes
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLng = _degreesToRadians(lng2 - lng1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
              math.cos(_degreesToRadians(lat1)) * math.cos(_degreesToRadians(lat2)) *
              math.sin(dLng / 2) * math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    // Distancia en línea recta
    final distancia = R * c;

    return distancia;
  }

  /// Convierte grados a radianes
  double _degreesToRadians(double grados) {
    return grados * (math.pi / 180);
  }
}
