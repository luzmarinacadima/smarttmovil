// File: lib/services/websocket_service.dart
// VERSIÓN PRODUCCIÓN - Con conversión automática HTTP->WebSocket para compatibilidad con servidor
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
      print('🔌 WebSocket ya conectado');
      return;
    }

    try {
      // Determinar el esquema correcto para WebSocket
      String wsScheme;
      if (AppConfig.reverbScheme == 'http') {
        wsScheme = 'ws';
      } else if (AppConfig.reverbScheme == 'https') {
        wsScheme = 'wss';
      } else {
        wsScheme = AppConfig.reverbScheme;
      }
      
      // URL para Laravel Reverb usando configuración actualizada
      final wsUrl = '$wsScheme://${AppConfig.reverbHost}:${AppConfig.reverbPort}/app/${AppConfig.reverbAppKey}?protocol=7&client=flutter&version=1.0';
      
      print('🔌 Conectando WebSocket: ${AppConfig.reverbHost}:${AppConfig.reverbPort}');
      
      _socket = await io.WebSocket.connect(wsUrl);
      print('✅ WebSocket conectado exitosamente');

      _socket!.listen(
        (message) {
          _handleMessage(message);
        },
        onError: (error) {
          print('🚨 Error WebSocket: $error');
          _socket = null;
          // Intentar reconectar después de un delay
          Timer(Duration(seconds: 5), () {
            print('🔄 Reconectando WebSocket...');
            connect(token);
          });
        },
        onDone: () {
          print('❌ WebSocket desconectado');
          _socket = null;
        },
      );
    } catch (e) {
      print('🚨 Error al conectar WebSocket: $e');
      _socket = null;
      rethrow;
    }
  }

  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message);
      
      // Manejar diferentes tipos de mensajes de Reverb
      if (data['event'] != null) {
        switch (data['event']) {
          case 'pusher:connection_established':
            print('🔗 Conexión WebSocket establecida');
            break;
          case 'pusher:subscription_succeeded':
            print('✅ Suscrito al canal: ${data['channel']}');
            break;
          case 'pusher_internal:subscription_succeeded':
            print('✅ Suscripción confirmada: ${data['channel']}');
            break;
          case 'pusher:subscription_error':
            print('❌ Error en suscripción: ${data['data']}');
            break;
          case 'pusher:ping':
            _sendPong();
            break;
          case 'ubicacion.actualizada':
            print('📍 Ubicación recibida - Canal: ${data['channel']}');
            // Procesar ubicación actualizada
            if (data['data'] != null) {
              try {
                dynamic ubicacionData = data['data'];
                
                if (ubicacionData is String) {
                  ubicacionData = jsonDecode(ubicacionData);
                }
                
                final ubicacion = UbicacionVehiculoModel.fromJson(ubicacionData);
                _ubicacionController.add(ubicacion);
                print('✅ Ubicación procesada: Turno ${ubicacion.turnoId}, Ruta ${ubicacion.rutaId}');
              } catch (e) {
                print('🚨 Error al procesar ubicación: $e');
              }
            }
            break;
          case 'turno.finalizado':
            print('🏁 Turno finalizado recibido');
            if (data['data'] != null) {
              try {
                dynamic turnoData = data['data'];
                
                if (turnoData is String) {
                  turnoData = jsonDecode(turnoData);
                }
                
                _turnoFinalizadoController.add(turnoData);
                print('✅ Turno finalizado: ${turnoData['turno_id']}');
              } catch (e) {
                print('🚨 Error al procesar turno finalizado: $e');
              }
            }
            break;
          default:
            // Solo mostrar eventos no manejados que podrían ser importantes
            if (data['event'].toString().contains('ubicacion') || 
                data['event'].toString().contains('location') ||
                data['event'].toString().contains('turno')) {
              print('� Evento no manejado: ${data['event']}');
            }
        }
      }
    } catch (e) {
      print('🚨 Error al procesar mensaje WebSocket: $e');
    }
  }

  void _sendPong() {
    if (_socket != null) {
      final pongMessage = {
        'event': 'pusher:pong',
        'data': {}
      };
      _socket!.add(jsonEncode(pongMessage));
    }
  }

  void joinRutaRoom(int rutaId) {
    if (_socket != null) {
      final channel = 'ruta.$rutaId';
      print('🚪 Suscribiéndose al canal: $channel');
      
      // Mensaje de suscripción para Laravel Reverb usando protocolo Pusher
      final subscribeMessage = {
        'event': 'pusher:subscribe',
        'data': {
          'channel': channel,
        }
      };
      
      _socket!.add(jsonEncode(subscribeMessage));
    } else {
      print('❌ WebSocket no conectado para suscribirse');
    }
  }

  void leaveRutaRoom(int rutaId) {
    if (_socket != null) {
      final channel = 'ruta.$rutaId';
      print('🚪 Desuscribiéndose del canal: $channel');
      
      final unsubscribeMessage = {
        'event': 'pusher:unsubscribe',
        'data': {
          'channel': channel,
        }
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
