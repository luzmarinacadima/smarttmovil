// File: lib/models/eta_config_model.dart
// Modelo de configuración para el sistema ETA
// TODO: FUTURO ML - Este modelo se expandirá para incluir parámetros de modelos ML

class ETAConfigModel {
  final String climaActual;
  final bool modoConservador;
  final double margenSeguridad; // Porcentaje extra agregado al ETA
  final bool usarDatosTraficoTiempoReal;
  final bool aplicarFactoresConductor;
  
  // TODO: FUTURO ML - Agregar configuraciones para modelos ML
  final String? tipoModeloML; // 'gbdt', 'lstm', 'hybrid', null
  final double? confianzaModelo; // 0.0 - 1.0
  final Map<String, dynamic>? parametrosPersonalizados;

  const ETAConfigModel({
    this.climaActual = 'soleado',
    this.modoConservador = true,
    this.margenSeguridad = 0.15, // 15% extra por defecto
    this.usarDatosTraficoTiempoReal = false, // Por ahora false, futuro true
    this.aplicarFactoresConductor = true,
    this.tipoModeloML,
    this.confianzaModelo,
    this.parametrosPersonalizados,
  });

  /// Configuración por defecto para Santa Cruz de la Sierra
  static const ETAConfigModel santaCruzDefault = ETAConfigModel(
    climaActual: 'soleado',
    modoConservador: true,
    margenSeguridad: 0.15,
    usarDatosTraficoTiempoReal: false,
    aplicarFactoresConductor: true,
  );

  /// Configuración optimista (ETAs más agresivos)
  static const ETAConfigModel optimista = ETAConfigModel(
    climaActual: 'soleado',
    modoConservador: false,
    margenSeguridad: 0.05, // Solo 5% extra
    usarDatosTraficoTiempoReal: false,
    aplicarFactoresConductor: false,
  );

  /// Configuración conservadora (ETAs más seguros)
  static const ETAConfigModel conservadora = ETAConfigModel(
    climaActual: 'soleado',
    modoConservador: true,
    margenSeguridad: 0.25, // 25% extra
    usarDatosTraficoTiempoReal: false,
    aplicarFactoresConductor: true,
  );

  /// TODO: FUTURO ML - Configuración cuando esté disponible ML
  /// ETAConfigModel get conML => ETAConfigModel(
  ///   climaActual: climaActual,
  ///   modoConservador: false, // ML es más preciso
  ///   margenSeguridad: 0.08, // Menos margen con ML
  ///   usarDatosTraficoTiempoReal: true,
  ///   aplicarFactoresConductor: true,
  ///   tipoModeloML: 'gbdt', // O el modelo entrenado
  ///   confianzaModelo: 0.85,
  /// );

  ETAConfigModel copyWith({
    String? climaActual,
    bool? modoConservador,
    double? margenSeguridad,
    bool? usarDatosTraficoTiempoReal,
    bool? aplicarFactoresConductor,
    String? tipoModeloML,
    double? confianzaModelo,
    Map<String, dynamic>? parametrosPersonalizados,
  }) {
    return ETAConfigModel(
      climaActual: climaActual ?? this.climaActual,
      modoConservador: modoConservador ?? this.modoConservador,
      margenSeguridad: margenSeguridad ?? this.margenSeguridad,
      usarDatosTraficoTiempoReal: usarDatosTraficoTiempoReal ?? this.usarDatosTraficoTiempoReal,
      aplicarFactoresConductor: aplicarFactoresConductor ?? this.aplicarFactoresConductor,
      tipoModeloML: tipoModeloML ?? this.tipoModeloML,
      confianzaModelo: confianzaModelo ?? this.confianzaModelo,
      parametrosPersonalizados: parametrosPersonalizados ?? this.parametrosPersonalizados,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clima_actual': climaActual,
      'modo_conservador': modoConservador,
      'margen_seguridad': margenSeguridad,
      'usar_trafico_tiempo_real': usarDatosTraficoTiempoReal,
      'aplicar_factores_conductor': aplicarFactoresConductor,
      if (tipoModeloML != null) 'tipo_modelo_ml': tipoModeloML,
      if (confianzaModelo != null) 'confianza_modelo': confianzaModelo,
      if (parametrosPersonalizados != null) 'parametros_personalizados': parametrosPersonalizados,
    };
  }

  factory ETAConfigModel.fromJson(Map<String, dynamic> json) {
    return ETAConfigModel(
      climaActual: json['clima_actual'] ?? 'soleado',
      modoConservador: json['modo_conservador'] ?? true,
      margenSeguridad: (json['margen_seguridad'] as num?)?.toDouble() ?? 0.15,
      usarDatosTraficoTiempoReal: json['usar_trafico_tiempo_real'] ?? false,
      aplicarFactoresConductor: json['aplicar_factores_conductor'] ?? true,
      tipoModeloML: json['tipo_modelo_ml'],
      confianzaModelo: (json['confianza_modelo'] as num?)?.toDouble(),
      parametrosPersonalizados: json['parametros_personalizados'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() {
    return 'ETAConfigModel('
        'clima: $climaActual, '
        'conservador: $modoConservador, '
        'margen: ${(margenSeguridad * 100).round()}%, '
        'tráfico: $usarDatosTraficoTiempoReal, '
        'factores: $aplicarFactoresConductor'
        '${tipoModeloML != null ? ', ML: $tipoModeloML' : ''}'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ETAConfigModel &&
        other.climaActual == climaActual &&
        other.modoConservador == modoConservador &&
        other.margenSeguridad == margenSeguridad &&
        other.usarDatosTraficoTiempoReal == usarDatosTraficoTiempoReal &&
        other.aplicarFactoresConductor == aplicarFactoresConductor &&
        other.tipoModeloML == tipoModeloML &&
        other.confianzaModelo == confianzaModelo;
  }

  @override
  int get hashCode {
    return Object.hash(
      climaActual,
      modoConservador,
      margenSeguridad,
      usarDatosTraficoTiempoReal,
      aplicarFactoresConductor,
      tipoModeloML,
      confianzaModelo,
    );
  }
}

/// Resultado de cálculo ETA con metadatos adicionales
class ETAResultModel {
  final double etaMinutos;
  final double confianza; // 0.0 - 1.0
  final String metodoCalculo; // 'heuristic', 'ml_gbdt', 'ml_lstm', etc.
  final DateTime calculadoEn;
  final Map<String, dynamic> factoresAplicados;
  final String? advertencias; // Ej: "Lluvia fuerte detectada"

  const ETAResultModel({
    required this.etaMinutos,
    required this.confianza,
    required this.metodoCalculo,
    required this.calculadoEn,
    required this.factoresAplicados,
    this.advertencias,
  });

  /// Constructor para resultados del método heurístico actual
  factory ETAResultModel.heuristico({
    required double etaMinutos,
    required Map<String, dynamic> factoresAplicados,
    String? advertencias,
  }) {
    return ETAResultModel(
      etaMinutos: etaMinutos,
      confianza: 0.75, // Confianza fija para método heurístico
      metodoCalculo: 'heuristic_santa_cruz',
      calculadoEn: DateTime.now(),
      factoresAplicados: factoresAplicados,
      advertencias: advertencias,
    );
  }

  /// TODO: FUTURO ML - Constructor para resultados de ML
  /// factory ETAResultModel.machineLearning({
  ///   required double etaMinutos,
  ///   required double confianzaModelo,
  ///   required String tipoModelo,
  ///   required Map<String, dynamic> features,
  ///   String? advertencias,
  /// }) {
  ///   return ETAResultModel(
  ///     etaMinutos: etaMinutos,
  ///     confianza: confianzaModelo,
  ///     metodoCalculo: 'ml_$tipoModelo',
  ///     calculadoEn: DateTime.now(),
  ///     factoresAplicados: features,
  ///     advertencias: advertencias,
  ///   );
  /// }

  String get descripcionConfianza {
    if (confianza >= 0.9) return 'Muy alta';
    if (confianza >= 0.8) return 'Alta';
    if (confianza >= 0.7) return 'Buena';
    if (confianza >= 0.6) return 'Moderada';
    return 'Baja';
  }

  String get rangoETA {
    final margenError = etaMinutos * (1 - confianza);
    final minimo = (etaMinutos - margenError).round();
    final maximo = (etaMinutos + margenError).round();
    return '$minimo - $maximo min';
  }

  Map<String, dynamic> toJson() {
    return {
      'eta_minutos': etaMinutos,
      'confianza': confianza,
      'metodo_calculo': metodoCalculo,
      'calculado_en': calculadoEn.toIso8601String(),
      'factores_aplicados': factoresAplicados,
      if (advertencias != null) 'advertencias': advertencias,
    };
  }

  factory ETAResultModel.fromJson(Map<String, dynamic> json) {
    return ETAResultModel(
      etaMinutos: (json['eta_minutos'] as num).toDouble(),
      confianza: (json['confianza'] as num).toDouble(),
      metodoCalculo: json['metodo_calculo'],
      calculadoEn: DateTime.parse(json['calculado_en']),
      factoresAplicados: json['factores_aplicados'] as Map<String, dynamic>,
      advertencias: json['advertencias'],
    );
  }

  @override
  String toString() {
    return 'ETAResult(${etaMinutos.round()}min, ${(confianza * 100).round()}% confianza, $metodoCalculo)';
  }
}
