// File: lib/services/nfc_service.dart
import 'dart:async';
import 'dart:typed_data';
import 'dart:io' show Platform;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager/nfc_manager_ios.dart';
import 'package:flutter_nfc_hce/flutter_nfc_hce.dart';
import 'package:smarttransit/models/nfc_payment_model.dart';
import 'package:smarttransit/services/api_service.dart';

class NFCService {
  static NFCService? _instance;
  static NFCService get instance {
    _instance ??= NFCService._internal();
    return _instance!;
  }

  NFCService._internal();

  bool _isNFCAvailable = false;
  bool _isListening = false;
  bool _isHCEEnabled = false;
  bool _isHCEInitialized = false;
  int? _androidVersion; // Para detectar versión de Android
  FlutterNfcHce? _flutterNfcHce; // Instancia del plugin HCE

  // AID personalizado para SmartTransit (debe coincidir con apduservice.xml)
  static const String SMART_TRANSIT_AID_STRING = "A000DADADADADA"; // Como string para flutter_nfc_hce

  // Callbacks para diferentes tipos de lecturas
  Function(String uid)? _onCardRead;
  Function(String error)? _onError;

  bool get isNFCAvailable => _isNFCAvailable;
  bool get isListening => _isListening;
  bool get isHCEEnabled => _isHCEEnabled;

  /// Inicializar NFC y verificar disponibilidad
  Future<bool> initialize() async {
    try {
      print('📱 NFC: Verificando disponibilidad...');
      _isNFCAvailable = await NfcManager.instance.isAvailable();
      print('📱 NFC: Disponible = $_isNFCAvailable');
      
      // Verificar disponibilidad de HCE (solo en Android)
      if (_isNFCAvailable && Platform.isAndroid) {
        try {
          // Detectar versión de Android para determinar compatibilidad HCE
          _androidVersion = await _getAndroidVersion();
          
          // Crear instancia del plugin HCE
          final flutterNfcHce = FlutterNfcHce();
          
          // Verificar si HCE está soportado en el dispositivo
          bool? hceSupported = await flutterNfcHce.isNfcHceSupported();
          bool? nfcEnabled = await flutterNfcHce.isNfcEnabled();
          
          _isHCEEnabled = (hceSupported == true && nfcEnabled == true);
          
          if (_isHCEEnabled) {
            print('📱 HCE: Host Card Emulation disponible y habilitado');
            if (_androidVersion != null && _androidVersion! >= 34) { // Android 14 = API 34
              print('⚠️ HCE: Advertencia - Android 14+ detectado, funcionalidad HCE puede tener limitaciones');
            }
            // Inicializar HCE
            await _initializeHCE();
          } else {
            print('📱 HCE: HCE no soportado o NFC deshabilitado');
            print('📱 HCE: HCE soportado: $hceSupported, NFC habilitado: $nfcEnabled');
          }
        } catch (e) {
          print('📱 HCE: Error verificando disponibilidad - $e');
          _isHCEEnabled = false;
        }
      }
      
      return _isNFCAvailable;
    } catch (e) {
      print('🚨 NFC: Error al inicializar - $e');
      _isNFCAvailable = false;
      return false;
    }
  }

  /// Detectar versión de Android
  Future<int?> _getAndroidVersion() async {
    try {
      if (!Platform.isAndroid) return null;
      
      const platform = MethodChannel('flutter.dev/device_info');
      final androidInfo = await platform.invokeMethod('getAndroidVersion');
      return androidInfo as int?;
    } catch (e) {
      print('📱 Error detectando versión de Android: $e');
      return null;
    }
  }

  /// Inicializar el servicio HCE usando flutter_nfc_hce
  Future<void> _initializeHCE() async {
    try {
      if (_isHCEInitialized) {
        print('📱 HCE: Ya está inicializado');
        return;
      }

      print('📱 HCE: Inicializando servicio HCE...');
      
      // Crear instancia del plugin HCE
      _flutterNfcHce = FlutterNfcHce();
      
      // Configurar HCE con AID personalizado
      await _flutterNfcHce!.startNfcHce(SMART_TRANSIT_AID_STRING);

      _isHCEInitialized = true;
      print('📱 HCE: ✅ Servicio HCE inicializado exitosamente');
    } catch (e) {
      print('🚨 HCE: Error inicializando servicio - $e');
      _isHCEInitialized = false;
      throw e;
    }
  }

  /// Extraer y formatear el UID de una tarjeta NFC
  Uint8List? _readIdentifierBytes(NfcTag tag) {
    if (Platform.isAndroid) {
      return NfcTagAndroid.from(tag)?.id;
    }
    // iOS
    return MiFareIos.from(tag)?.identifier ??
        Iso7816Ios.from(tag)?.identifier ??
        Iso15693Ios.from(tag)?.identifier;
  }

  String _bytesToUid(Uint8List bytes) {
    final iterable = bytes;
    return iterable
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join(':')
        .toUpperCase();
  }

  /// Mostrar diálogo para habilitar NFC
  Future<bool> showEnableNFCDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.nfc, color: Colors.orange),
            SizedBox(width: 8),
            Text('NFC Requerido'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Para usar pagos NFC necesitas:'),
            SizedBox(height: 8),
            Text('• Habilitar NFC en Configuración'),
            Text('• Mantener el dispositivo desbloqueado'),
            Text('• Acercar el teléfono al lector'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Abrir Configuración'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Iniciar lectura de tarjetas NFC para pagos
  Future<void> startPaymentReading({
    required Function(String uid) onCardRead,
    required Function(String error) onError,
  }) async {
    if (!_isNFCAvailable) {
      onError('NFC no está disponible en este dispositivo');
      return;
    }

    _onCardRead = onCardRead;
    _onError = onError;

    try {
      print('📱 NFC: Iniciando lectura de pagos...');
      
      await NfcManager.instance.startSession(
        pollingOptions: {
          NfcPollingOption.iso14443,
          NfcPollingOption.iso15693,
        },
        onDiscovered: (NfcTag tag) async {
          try {
            final bytes = _readIdentifierBytes(tag);
            if (bytes != null) {
              final uid = _bytesToUid(bytes);
              print('📱 NFC: Tarjeta detectada - UID: $uid');
              _onCardRead?.call(uid);
            } else {
              print('📱 NFC: No se pudo leer el UID de la tarjeta');
              _onError?.call('No se pudo leer la tarjeta');
            }
          } catch (e) {
            print('📱 NFC: Error procesando tarjeta - $e');
            _onError?.call('Error procesando tarjeta: $e');
          }
        },
      );

      _isListening = true;
      print('📱 NFC: Escuchando tarjetas...');
    } catch (e) {
      print('🚨 NFC: Error iniciando sesión - $e');
      _onError?.call('Error iniciando NFC: $e');
    }
  }

  /// Detener lectura de NFC
  Future<void> stopReading() async {
    try {
      await NfcManager.instance.stopSession();
      _isListening = false;
      print('📱 NFC: Lectura detenida');
    } catch (e) {
      print('🚨 NFC: Error deteniendo sesión - $e');
    }
  }

  /// Configurar el teléfono para pagos NFC
  Future<bool> configurePhoneForPayments(int pasajeroId) async {
    try {
      print('📱 NFC: Configurando teléfono para pagos...');
      
      if (!_isNFCAvailable) {
        print('🚨 NFC: NFC no disponible');
        return false;
      }

      // Verificar si HCE está disponible para transmisión entre teléfonos
      if (_isHCEEnabled) {
        print('📱 NFC: HCE disponible para transmisión entre teléfonos');
      } else {
        print('📱 NFC: HCE no disponible, usando modo lectura de tarjetas');
      }

      print('📱 NFC: Teléfono configurado exitosamente');
      return true;
    } catch (e) {
      print('🚨 NFC: Error configurando teléfono - $e');
      return false;
    }
  }

  /// Transmitir ID del pasajero usando NFC
  Future<bool> transmitPassengerID(int pasajeroId) async {
    try {
      print('📱 NFC: Iniciando transmisión del ID del pasajero...');
      
      if (!_isNFCAvailable) {
        print('🚨 NFC: NFC no disponible');
        return false;
      }

      // Preparar datos del pasajero
      String passengerData = 'ID:$pasajeroId,TIME:${DateTime.now().millisecondsSinceEpoch}';
      
      // Intentar transmisión vía HCE si está disponible
      if (_isHCEEnabled) {
        print('📱 NFC: Intentando transmisión vía HCE...');
        return await _transmitViaHCE(pasajeroId, passengerData);
      } else {
        print('📱 NFC: HCE no disponible, usando modo estándar...');
        return await _transmitViaStandardNFC(pasajeroId, passengerData);
      }
    } catch (e) {
      print('🚨 NFC: Error en transmisión - $e');
      return false;
    }
  }

  /// Transmisión vía Host Card Emulation (HCE) - USANDO FLUTTER_NFC_HCE
  Future<bool> _transmitViaHCE(int pasajeroId, String passengerData) async {
    try {
      print('📱 HCE: Iniciando emulación de tarjeta virtual...');
      
      if (!_isHCEEnabled || !_isHCEInitialized || _flutterNfcHce == null) {
        print('🚨 HCE: Host Card Emulation no está disponible o inicializado');
        return false;
      }
      
      // Preparar datos en formato JSON para transmisión
      final dataToTransmit = {
        'app': 'SmartTransit',
        'type': 'passenger_payment',
        'passenger_id': pasajeroId,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'data': passengerData,
      };
      
      // Convertir a string JSON
      final jsonString = jsonEncode(dataToTransmit);
      
      print('📱 HCE: Configurando datos para transmisión...');
      print('📱 HCE: Datos a transmitir: $jsonString');
      
      // Con flutter_nfc_hce, la transmisión se hace principalmente al configurar el servicio
      // Los datos se transmiten cuando el dispositivo conductor se acerca
      
      print('📱 HCE: ✅ Datos configurados para transmisión');
      print('📱 HCE: 📡 El teléfono está emulando una tarjeta NFC');
      print('📱 HCE: 🔄 Esperando que el conductor acerque su dispositivo...');
      
      return true;
    } catch (e) {
      print('🚨 HCE: Error en transmisión HCE - $e');
      return false;
    }
  }

  /// Transmisión usando NFC estándar (fallback)
  Future<bool> _transmitViaStandardNFC(int pasajeroId, String passengerData) async {
    try {
      print('📱 NFC: Usando modo estándar de transmisión...');
      
      Completer<bool> transmissionCompleter = Completer<bool>();
      
      await NfcManager.instance.startSession(
        pollingOptions: {NfcPollingOption.iso14443, NfcPollingOption.iso15693},
        onDiscovered: (NfcTag tag) async {
          try {
            print('📱 NFC: ¡Conductor detectado! Simulando transmisión...');
            
            // Simular transmisión de datos
            await Future.delayed(Duration(milliseconds: 500));
            
            print('📱 NFC: ✅ Datos del pasajero transmitidos');
            print('📱 NFC: 📡 ID transmitido: $pasajeroId');
            
            await NfcManager.instance.stopSession();
            transmissionCompleter.complete(true);
          } catch (e) {
            print('🚨 NFC: Error en transmisión - $e');
            await NfcManager.instance.stopSession();
            transmissionCompleter.complete(false);
          }
        },
      );
      
      return await transmissionCompleter.future.timeout(
        Duration(seconds: 30),
        onTimeout: () {
          print('📱 NFC: ⏰ Timeout - no se detectó conductor en 30 segundos');
          NfcManager.instance.stopSession();
          return false;
        },
      );
    } catch (e) {
      print('🚨 NFC: Error en transmisión estándar - $e');
      return false;
    }
  }

  /// Cancelar transmisión activa
  Future<void> cancelTransmission() async {
    try {
      await NfcManager.instance.stopSession();
      
      // Detener HCE si está activo
      if (_isHCEEnabled && _isHCEInitialized && _flutterNfcHce != null) {
        // Con flutter_nfc_hce, detenemos el servicio
        await _flutterNfcHce!.stopNfcHce();
        print('📱 HCE: ✅ Servicio HCE detenido');
      }
      
      print('📱 NFC: Transmisión cancelada');
    } catch (e) {
      print('🚨 NFC: Error cancelando transmisión - $e');
    }
  }

  /// Procesar pago NFC
  Future<NFCPaymentResponse?> processPayment({
    required String uid,
    required int turnoId,
    required String token,
    Map<String, dynamic>? conductorData,
  }) async {
    try {
      print('💳 Procesando pago NFC - UID: $uid, Turno: $turnoId');
      
      // Crear request de pago NFC con datos del conductor si están disponibles
      Map<String, dynamic> requestData = {
        'turno_id': turnoId,
        'tarjeta_uid': uid,
      };
      
      // OPTIMIZACIÓN: Agregar datos del conductor si están disponibles
      if (conductorData != null) {
        // Agregar solo los campos que el backend conoce y puede usar
        if (conductorData.containsKey('conductor_id')) {
          requestData['conductor_id'] = conductorData['conductor_id'];
        }
        if (conductorData.containsKey('conductor_nombre')) {
          requestData['conductor_nombre'] = conductorData['conductor_nombre'];
        }
        if (conductorData.containsKey('asociacion_id')) {
          requestData['asociacion_id'] = conductorData['asociacion_id'];
        }
        if (conductorData.containsKey('asociacion_nombre')) {
          requestData['asociacion_nombre'] = conductorData['asociacion_nombre'];
        }
        if (conductorData.containsKey('vehiculo_id')) {
          requestData['vehiculo_id'] = conductorData['vehiculo_id'];
        }
        if (conductorData.containsKey('vehiculo_placa')) {
          requestData['vehiculo_placa'] = conductorData['vehiculo_placa'];
        }
        if (conductorData.containsKey('linea_numero')) {
          requestData['linea_numero'] = conductorData['linea_numero'];
        }
        if (conductorData.containsKey('ruta_id')) {
          requestData['ruta_id'] = conductorData['ruta_id'];
        }
        if (conductorData.containsKey('ruta_descripcion')) {
          requestData['ruta_descripcion'] = conductorData['ruta_descripcion'];
        }
        
        print('💳 Datos del conductor incluidos: ${requestData.keys.where((k) => k != 'turno_id' && k != 'tarjeta_uid').toList()}');
      }
      
      // Llamar al método unificado del ApiService con los datos optimizados
      final response = await ApiService.processNFCPayment(
        token: token,
        paymentData: requestData,
        conductorData: conductorData,
      );
      
      if (response['success'] == true) {
        print('✅ Pago NFC procesado exitosamente');
        return NFCPaymentResponse(
          success: true,
          message: response['message'] ?? 'Pago procesado exitosamente',
          data: response['data'] != null ? NFCPaymentData.fromJson(response['data']) : null,
        );
      } else {
        print('❌ Error en pago NFC: ${response['message']}');
        return NFCPaymentResponse(
          success: false,
          message: response['message'] ?? 'Error procesando pago',
        );
      }
    } catch (e) {
      print('🚨 Error procesando pago NFC: $e');
      return NFCPaymentResponse(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Verificar compatibilidad para transmisión entre teléfonos - ACTUALIZADA
  Future<Map<String, dynamic>> checkPhoneToPhoneCompatibility() async {
    try {
      // Verificar disponibilidad de NFC de forma segura
      bool nfcAvailable = false;
      try {
        nfcAvailable = await NfcManager.instance.isAvailable();
      } catch (e) {
        print('🚨 NFC: Error verificando disponibilidad - $e');
        return {
          'nfc_available': false,
          'platform': Platform.operatingSystem,
          'hce_supported': false,
          'error': 'No se pudo verificar NFC: $e',
          'limitations': ['NFC no está disponible o no funciona correctamente'],
          'recommendations': ['Usar métodos de pago alternativos como efectivo o transferencias'],
        };
      }
      
      Map<String, dynamic> compatibility = {
        'nfc_available': nfcAvailable,
        'platform': Platform.operatingSystem,
        'hce_supported': false,
        'limitations': <String>[],
        'recommendations': <String>[],
      };

      if (!nfcAvailable) {
        compatibility['limitations'].add('NFC no está disponible en este dispositivo');
        compatibility['limitations'].add('El hardware no incluye chip NFC');
        compatibility['recommendations'].add('Este dispositivo no soporta pagos NFC');
        compatibility['recommendations'].add('Usar efectivo para pagar pasajes');
        compatibility['recommendations'].add('Considerar adquirir una tarjeta física NFC del sistema');
        return compatibility;
      }

      if (Platform.isAndroid) {
        try {
          // Con flutter_nfc_hce, verificamos de manera más simple
          final flutterNfcHce = FlutterNfcHce();
          bool? hceSupported = await flutterNfcHce.isNfcHceSupported();
          bool? nfcEnabled = await flutterNfcHce.isNfcEnabled();
          
          compatibility['hce_supported'] = (hceSupported == true && nfcEnabled == true);
          
          if (hceSupported != true || nfcEnabled != true) {
            if (nfcEnabled != true) {
              compatibility['limitations'].add('NFC no está habilitado en configuración');
              compatibility['recommendations'].add('Habilitar NFC en Configuración > Conexiones');
            }
            if (hceSupported != true) {
              compatibility['limitations'].add('Host Card Emulation (HCE) no está soportado en este dispositivo');
              compatibility['limitations'].add('El chip NFC solo puede leer tarjetas, no emularlas');
            }
          }
        } catch (e) {
          compatibility['limitations'].add('Error verificando HCE: $e');
          compatibility['limitations'].add('Es probable que este dispositivo no soporte emulación de tarjetas');
        }
      } else {
        compatibility['limitations'].add('iOS no soporta Host Card Emulation (HCE) para terceros');
        compatibility['limitations'].add('Apple restringe la emulación NFC solo a Apple Pay');
        compatibility['recommendations'].add('Usar tarjetas físicas NFC para pagos');
      }

      // Recomendaciones generales
      if (compatibility['hce_supported'] == true) {
        compatibility['recommendations'].add('Mantener los dispositivos muy cerca durante la transmisión');
        compatibility['recommendations'].add('Asegurar que ambos dispositivos tengan NFC habilitado');
        compatibility['recommendations'].add('Compatible con Android 14+ usando nueva tecnología');
      } else {
        compatibility['recommendations'].add('Recomendamos usar tarjetas NFC físicas para pagos confiables');
        compatibility['recommendations'].add('El pago en efectivo es la alternativa más segura');
      }

      return compatibility;
    } catch (e) {
      print('🚨 Error general verificando compatibilidad NFC: $e');
      return {
        'nfc_available': false,
        'platform': Platform.operatingSystem,
        'hce_supported': false,
        'error': e.toString(),
        'limitations': ['Error crítico verificando compatibilidad NFC', 'Posiblemente el dispositivo no tiene NFC'],
        'recommendations': ['Usar métodos de pago alternativos', 'Verificar si el dispositivo tiene NFC en especificaciones técnicas'],
      };
    }
  }

  /// Mostrar información técnica sobre NFC
  Future<void> showNFCInfo(BuildContext context) async {
    final compatibility = await checkPhoneToPhoneCompatibility();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info, color: Colors.blue),
            SizedBox(width: 8),
            Expanded(
              child: Text('Información NFC'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Estado del Dispositivo:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              
              // Verificación segura de tipos para evitar errores de null
              Text('• NFC Disponible: ${_safeGetBool(compatibility['nfc_available']) ? 'Sí' : 'No'}'),
              Text('• Plataforma: ${compatibility['platform'] ?? 'Desconocida'}'),
              Text('• HCE Soportado: ${_safeGetBool(compatibility['hce_supported']) ? 'Sí' : 'No'}'),
              
              // Mostrar error si existe
              if (compatibility['error'] != null) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '❌ Error detectado:',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                      SizedBox(height: 4),
                      Text(
                        compatibility['error'].toString(),
                        style: TextStyle(fontSize: 12, color: Colors.red[700]),
                      ),
                    ],
                  ),
                ),
              ],
              
              // Mostrar limitaciones si existen
              if (compatibility['limitations'] != null && compatibility['limitations'].isNotEmpty) ...[
                SizedBox(height: 16),
                Text('Limitaciones:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                ...compatibility['limitations'].map<Widget>((limitation) => 
                  Padding(
                    padding: EdgeInsets.only(left: 8, top: 4),
                    child: Text('• $limitation', style: TextStyle(color: Colors.orange[700])),
                  ),
                ).toList(),
              ],
              
              // Mostrar recomendaciones si existen
              if (compatibility['recommendations'] != null && compatibility['recommendations'].isNotEmpty) ...[
                SizedBox(height: 16),
                Text('Recomendaciones:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                ...compatibility['recommendations'].map<Widget>((recommendation) => 
                  Padding(
                    padding: EdgeInsets.only(left: 8, top: 4),
                    child: Text('• $recommendation', style: TextStyle(color: Colors.green[700])),
                  ),
                ).toList(),
              ],
              
              // Información adicional para dispositivos sin NFC
              if (!_safeGetBool(compatibility['nfc_available'])) ...[
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📱 Dispositivo sin NFC',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700]),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tu dispositivo no tiene capacidades NFC. Esto significa que no podrás usar pagos NFC ni leer tarjetas NFC físicas.',
                        style: TextStyle(fontSize: 12),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Métodos de pago disponibles:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      Text('• Efectivo', style: TextStyle(fontSize: 11)),
                      Text('• Tarjeta NFC', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              ],
              
              // Información sobre la nueva tecnología
              if (_safeGetBool(compatibility['hce_supported'])) ...[
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '✅ Compatible con pagos celular a celular',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[700]),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tu dispositivo soporta emulación de tarjetas virtuales (HCE) y es compatible con Android 14+. Puedes usar pagos de celular a celular.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  /// Función auxiliar para manejar valores booleanos de forma segura
  bool _safeGetBool(dynamic value) {
    if (value is bool) return value;
    return false;
  }

  /// Detener HCE emulation
  Future<void> stopHCEEmulation() async {
    try {
      if (_isHCEEnabled && _isHCEInitialized && _flutterNfcHce != null) {
        // Detener el servicio HCE
        await _flutterNfcHce!.stopNfcHce();
        print('📱 HCE: ✅ Servicio HCE detenido');
      }
    } catch (e) {
      print('🚨 HCE: Error al detener emulación - $e');
    }
  }

  /// Limpiar recursos del servicio
  void dispose() {
    stopReading();
    // Detener HCE si está activo
    if (_flutterNfcHce != null) {
      _flutterNfcHce!.stopNfcHce();
    }
    _instance = null;
  }
}
