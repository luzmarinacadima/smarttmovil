// File: lib/services/backup_original/websocket_service_original.dart
// VERSIÓN ORIGINAL - Para desarrollo local con WebSocket directo
import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'package:smarttransit/config/app_config.dart';
import 'package:smarttransit/models/ubicacion_model.dart';

class WebSocketService {
  static WebSocketService? _instance;
  static WebSocketService get instance {
    _instance ??= WebSocketService._internal();
    return _instance!;
  }

  WebSocketService._internal();

  io.WebSocket? _socket;
  final StreamController<UbicacionVehiculoModel> _ubicacionController = 
      StreamController<UbicacionVehiculoModel>.broadcast();
  final StreamController<Map<String, dynamic>> _turnoFinalizadoController = 
      StreamController<Map<String, dynamic>>.broadcast();
  
  Stream<UbicacionVehiculoModel> get ubicacionStream => _ubicacionController.stream;
  Stream<Map<String, dynamic>> get turnoFinalizadoStream => _turnoFinalizadoController.stream;
  
  bool get isConnected => _socket != null;
  String? _token;

  Future<void> connect(String token) async {
    _token = token;
    
    if (_socket != null) {
      print('🔌 WebSocket ya está conectado');
      return;
    }

    try {
      // URL para Laravel Reverb - VERSIÓN ORIGINAL SIN CONVERSIÓN
      final wsUrl = '${AppConfig.reverbScheme}://${AppConfig.reverbHost}:${AppConfig.reverbPort}/app/${AppConfig.reverbAppKey}?protocol=7&client=flutter&version=1.0';
      
      print('🔌 Intentando conectar a WebSocket: $wsUrl');
      print('🔌 Host: ${AppConfig.reverbHost}');
      print('🔌 Puerto: ${AppConfig.reverbPort}');
      print('🔌 Esquema: ${AppConfig.reverbScheme}');
      print('🔌 App ID: ${AppConfig.reverbAppId}');
      print('🔌 App Key: ${AppConfig.reverbAppKey}');
      
      _socket = await io.WebSocket.connect(wsUrl);
      print('✅ WebSocket conectado exitosamente a: $wsUrl');

      _socket!.listen(
        (message) {
          print('📨 Mensaje RAW recibido del WebSocket: $message');
          _handleMessage(message);
        },
        onError: (error) {
          print('🚨 Error WebSocket crítico: $error');
          print('🚨 Tipo de error: ${error.runtimeType}');
          _socket = null;
          // Intentar reconectar después de un delay
          Timer(Duration(seconds: 5), () {
            print('🔄 Intentando reconectar WebSocket después de error...');
            connect(token);
          });
        },
        onDone: () {
          print('❌ WebSocket desconectado (onDone)');
          _socket = null;
        },
      );

      print('✅ WebSocket configurado con listener activo');
    } catch (e) {
      print('🚨 Error crítico al conectar WebSocket: $e');
      print('🚨 Stack trace: ${StackTrace.current}');
      print('🚨 Verifica que Laravel Reverb esté corriendo en ${AppConfig.reverbHost}:${AppConfig.reverbPort}');
      _socket = null;
      rethrow;
    }
  }

  void _handleMessage(dynamic message) {
    try {
      print('📨 Mensaje RAW recibido: $message');
      final data = jsonDecode(message);
      print('📨 Mensaje JSON procesado: $data');
      
      // Resto del código de manejo de mensajes igual...
      if (data['event'] != null) {
        print('🔔 Evento: ${data['event']}');
        switch (data['event']) {
          case 'pusher:connection_established':
            print('🔗 Conexión establecida con Reverb');
            final connectionData = jsonDecode(data['data']);
            print('🔗 Socket ID: ${connectionData['socket_id']}');
            break;
          case 'ubicacion.actualizada':
            print('📍 ¡¡¡EVENTO DE UBICACIÓN RECIBIDO!!! 🎉');
            if (data['data'] != null) {
              try {
                dynamic ubicacionData = data['data'];
                if (ubicacionData is String) {
                  ubicacionData = jsonDecode(ubicacionData);
                }
                final ubicacion = UbicacionVehiculoModel.fromJson(ubicacionData);
                _ubicacionController.add(ubicacion);
                print('✅ UBICACIÓN PROCESADA: Turno ${ubicacion.turnoId}');
              } catch (e) {
                print('🚨 Error al procesar ubicación: $e');
              }
            }
            break;
          // ... otros casos
        }
      }
    } catch (e) {
      print('🚨 Error al procesar mensaje: $e');
    }
  }

  void joinRutaRoom(int rutaId) {
    if (_socket != null) {
      final channel = 'ruta.$rutaId';
      final subscribeMessage = {
        'event': 'pusher:subscribe',
        'data': {'channel': channel}
      };
      _socket!.add(jsonEncode(subscribeMessage));
      print('✅ Suscripción enviada para canal: $channel');
    }
  }

  void leaveRutaRoom(int rutaId) {
    if (_socket != null) {
      final channel = 'ruta.$rutaId';
      final unsubscribeMessage = {
        'event': 'pusher:unsubscribe',
        'data': {'channel': channel}
      };
      _socket!.add(jsonEncode(unsubscribeMessage));
    }
  }

  void disconnect() {
    if (_socket != null) {
      _socket!.close();
      _socket = null;
    }
  }

  void dispose() {
    _ubicacionController.close();
    _turnoFinalizadoController.close();
    disconnect();
    _instance = null;
  }
}
