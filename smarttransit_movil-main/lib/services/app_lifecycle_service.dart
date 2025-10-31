// File: lib/services/app_lifecycle_service.dart
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/providers/turno_provider.dart';

class AppLifecycleService with WidgetsBindingObserver {
  static AppLifecycleService? _instance;
  static AppLifecycleService get instance => _instance ??= AppLifecycleService._();
  
  AppLifecycleService._();

  TurnoProvider? _turnoProvider;
  AuthProvider? _authProvider;
  bool _isInitialized = false;

  void initialize(TurnoProvider turnoProvider, AuthProvider authProvider) {
    if (_isInitialized) return;
    
    _turnoProvider = turnoProvider;
    _authProvider = authProvider;
    
    WidgetsBinding.instance.addObserver(this);
    _isInitialized = true;
    
    print('🔄 AppLifecycleService inicializado');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.detached:
        print('🔄 App DETACHED - la app se está cerrando completamente');
        _handleAppCompletelyShutdown();
        break;
      case AppLifecycleState.paused:
        print('🔄 App PAUSED - botón home/apps, va a background');
        _handleAppGoingToBackground();
        break;
      case AppLifecycleState.resumed:
        print('🔄 App RESUMED - regresando del background');
        _handleAppReturningFromBackground();
        break;
      case AppLifecycleState.inactive:
        print('🔄 App INACTIVE - transición temporal (llamada, notificación, etc.)');
        // No hacer nada especial, es solo una transición
        break;
      case AppLifecycleState.hidden:
        print('🔄 App HIDDEN - minimizada pero no cerrada');
        _handleAppMinimized();
        break;
    }
  }

  /// Maneja cuando la app se cierra completamente (detached)
  Future<void> _handleAppCompletelyShutdown() async {
    if (_turnoProvider?.hasTurnoActivo == true && _authProvider?.token != null) {
      try {
        print('⚠️ FINALIZANDO TURNO: App cerrada completamente');
        await _turnoProvider!.finalizarTurnoAutomatico(_authProvider!.token!);
        await _markTurnAsHandled();
      } catch (e) {
        print('🚨 Error al finalizar turno en cierre de app: $e');
      }
    }
  }

  /// Maneja cuando la app va a background (botón home, apps recientes)
  Future<void> _handleAppGoingToBackground() async {
    if (_turnoProvider?.hasTurnoActivo == true) {
      // SOLO guardar estado, NO finalizar turno
      await _saveAppState();
      print('💾 Turno pausado (background) - NO finalizado');
    }
  }

  /// Maneja cuando la app vuelve del background
  Future<void> _handleAppReturningFromBackground() async {
    await _checkAppStateAfterBackground();
  }

  /// Maneja cuando la app se minimiza
  Future<void> _handleAppMinimized() async {
    if (_turnoProvider?.hasTurnoActivo == true) {
      await _saveAppState();
      print('💾 Estado guardado: app minimizada');
    }
  }

  Future<void> _handleAppClosed() async {
    // Método legacy - redirigir al nuevo método
    await _handleAppCompletelyShutdown();
  }

  Future<void> _saveAppState() async {
    if (_turnoProvider?.hasTurnoActivo == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('turno_activo_id', _turnoProvider!.turnoActivo!.id);
      await prefs.setBool('app_went_to_background', true);
      await prefs.setInt('background_timestamp', DateTime.now().millisecondsSinceEpoch);
      print('💾 Estado guardado: turno activo ${_turnoProvider!.turnoActivo!.id}');
    }
  }

  Future<void> _checkAppState() async {
    // Método legacy - redirigir al nuevo método
    await _checkAppStateAfterBackground();
  }

  Future<void> _checkAppStateAfterBackground() async {
    final prefs = await SharedPreferences.getInstance();
    final wentToBackground = prefs.getBool('app_went_to_background') ?? false;
    final backgroundTimestamp = prefs.getInt('background_timestamp') ?? 0;
    
    if (wentToBackground && _authProvider?.token != null) {
      final timeInBackground = DateTime.now().millisecondsSinceEpoch - backgroundTimestamp;
      final minutesInBackground = timeInBackground / (1000 * 60);
      
      print('⚠️ App estuvo en background por ${minutesInBackground.toStringAsFixed(1)} minutos');
      
      // Si estuvo más de 30 minutos en background, considerar como abandonado
      if (minutesInBackground > 30) {
        print('⚠️ Turno considerado abandonado por tiempo en background');
        try {
          await _turnoProvider?.finalizarTurnoAbandonado(_authProvider!.token!);
          await _markTurnAsHandled();
          return;
        } catch (e) {
          print('🚨 Error finalizando turno abandonado: $e');
        }
      }
      
      // Si estuvo menos tiempo, intentar recuperar el turno
      print('🔄 Recuperando turno después de background...');
      
      // Dar tiempo para que la UI se establezca antes de verificar
      await Future.delayed(const Duration(milliseconds: 500));
      
      try {
        await _turnoProvider?.verificarTurnoActivo(
          _authProvider!.token!, 
          user: _authProvider?.user,
        );
        await prefs.remove('app_went_to_background');
        await prefs.remove('background_timestamp');
        
        print('✅ Turno recuperado exitosamente después de background');
      } catch (e) {
        print('🚨 Error verificando turno después del background: $e');
        await _markTurnAsHandled();
      }
    }
  }

  Future<void> _markTurnAsHandled() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_went_to_background');
    await prefs.remove('background_timestamp');
    await prefs.remove('turno_activo_id');
    // Legacy keys para compatibilidad
    await prefs.remove('app_closed_with_turn');
  }

  /// Verificar turno activo al iniciar la app
  Future<void> checkForActiveTurn() async {
    if (_authProvider?.token != null) {
      // ⚡ OPTIMIZACIÓN: Pasar usuario para datos estáticos al verificar turno
      await _turnoProvider?.verificarTurnoActivo(
        _authProvider!.token!, 
        user: _authProvider?.user, // Puede ser null si no se ha cargado aún
      );
    }
  }

  /// Verificar turnos abandonados al iniciar la app
  Future<void> checkForAbandonedTurn() async {
    if (_turnoProvider == null || _authProvider == null) return;
    
    try {
      final hasAbandonedTurn = await _turnoProvider!.verificarTurnoAbandonado(_authProvider!.token!);
      
      if (hasAbandonedTurn) {
        print('⚠️ Turno abandonado detectado, finalizando automáticamente...');
        await _turnoProvider!.finalizarTurnoAbandonado(_authProvider!.token!);
        
        // Mostrar notificación al usuario
        await _showAbandonedTurnNotification();
      }
    } catch (e) {
      print('🚨 Error al verificar turno abandonado: $e');
    }
  }

  Future<void> _showAbandonedTurnNotification() async {
    // Por ahora solo mostrar un print, más adelante se puede implementar notificaciones locales
    print('🔔 Notificación: Turno anterior finalizado automáticamente por inactividad');
    
    // TODO: Implementar notificación local real cuando sea necesario
    // await FlutterLocalNotificationsPlugin().show(
    //   0,
    //   'Turno Finalizado',
    //   'Tu turno anterior fue finalizado automáticamente por inactividad.',
    //   NotificationDetails(...)
    // );
  }

  void dispose() {
    if (_isInitialized) {
      WidgetsBinding.instance.removeObserver(this);
      _isInitialized = false;
    }
  }
}
