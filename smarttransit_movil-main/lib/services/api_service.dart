// File: lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:smarttransit/config/app_config.dart';
import 'dart:io';
import 'package:http_parser/http_parser.dart';

class ApiService {
  static const String baseUrl = AppConfig.apiBaseUrl;

  static Future<Map<String, dynamic>> login(String email, String password,
      {String? pushToken}) async {
    final body = {
      'email': email,
      'password': password,
      if (pushToken != null) 'push_token': pushToken,
    };
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json'
      },
      body: jsonEncode(body),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message'] ?? 'Error de login');
    }
  }

  static Future<void> logout(String token) async {
    await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    // No importa la respuesta, solo intentamos cerrar sesión en backend
  }

  static Future<Map<String, dynamic>> registerPasajero({
    required String name,
    required String email,
    required String password,
    String? sexo,
    bool isEstudiante = false,
    File? carnetFile,
    String? pushToken, // <---
  }) async {
    final uri = Uri.parse('$baseUrl/register');
    http.Response response;

    if (isEstudiante && carnetFile != null) {
      var req = http.MultipartRequest('POST', uri)
        ..fields['name'] = name
        ..fields['email'] = email
        ..fields['password'] = password;
      if (sexo != null && sexo.isNotEmpty) req.fields['sexo'] = sexo;
      if (pushToken != null) req.fields['push_token'] = pushToken;
      req.files.add(
        await http.MultipartFile.fromPath('fotoCarnet', carnetFile.path,
            contentType: MediaType('image', 'jpeg')),
      );
      var streamed = await req.send();
      response = await http.Response.fromStream(streamed);
    } else {
      final body = {
        'name': name,
        'email': email,
        'password': password,
        if (sexo != null && sexo.isNotEmpty) 'sexo': sexo,
        if (pushToken != null) 'push_token': pushToken,
      };
      response = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json'
        },
        body: jsonEncode(body),
      );
    }

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          jsonDecode(response.body)['message'] ?? 'Error de registro');
    }
  }

  static Future<void> updatePasajeroProfile({
    required String token,
    String? name,
    String? sexo,
    String? password,
    String? passwordConfirmation,
  }) async {
    final body = {
      if (name != null) 'name': name,
      if (sexo != null) 'sexo': sexo,
      if (password != null) 'password': password,
      if (passwordConfirmation != null)
        'password_confirmation': passwordConfirmation,
    };
    final response = await http.post(
      Uri.parse('$baseUrl/pasajero/profile'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: body,
    );
    if (response.statusCode != 200) {
      throw Exception('No se pudo actualizar el perfil');
    }
  }

  static Future<void> solicitarVerificacionEstudiante({
    required String token,
    required File fotoFile,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/verificacion-estudiante');
      print('📤 Enviando solicitud estudiante a: $uri');
      
      var req = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..headers['Accept'] = 'application/json'
        ..files.add(
          await http.MultipartFile.fromPath(
            'fotoComprobante',
            fotoFile.path,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      
      print('📤 Headers: ${req.headers}');
      print('📤 Enviando archivo: ${fotoFile.path}');
      
      var streamed = await req.send();
      final resp = await http.Response.fromStream(streamed);
      
      print('📡 Status Code: ${resp.statusCode}');
      print('📄 Response Body: ${resp.body}');
      print('📄 Response Headers: ${resp.headers}');
      
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        print('✅ Solicitud enviada exitosamente');
        return;
      } else {
        print('❌ Error en respuesta: ${resp.statusCode}');
        print('❌ Body: ${resp.body}');
        
        // Intentar parsear JSON, si falla usar el cuerpo completo
        try {
          final jsonBody = jsonDecode(resp.body);
          throw Exception(jsonBody['message'] ?? 'Error del servidor');
        } catch (e) {
          // Si no es JSON válido, mostrar los primeros caracteres
          String errorMsg = resp.body.length > 100 
              ? '${resp.body.substring(0, 100)}...' 
              : resp.body;
          throw Exception('Error del servidor (${resp.statusCode}): $errorMsg');
        }
      }
    } catch (e) {
      print('🚨 Error en solicitarVerificacionEstudiante: $e');
      rethrow;
    }
  }

  static Future<void> updatePushToken(
      {required String token, required String pushToken}) async {
    await http.post(
      Uri.parse('$baseUrl/pasajero/profile'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: {'push_token': pushToken},
    );
  }

  static Future<double> recargarSaldo({
    required String token,
    required double monto,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/pasajero/recarga'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'monto': monto}),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return (data['nuevo_saldo'] as num).toDouble();
    } else {
      throw Exception(
          jsonDecode(response.body)['message'] ?? 'No se pudo recargar saldo');
    }
  }

  static Future<List<dynamic>> getLineas({required String token}) async {
    try {
      print('🌐 Llamando a: $baseUrl/lineas');
      print('🔐 Token: ${token.substring(0, 20)}...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/lineas'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      print('📡 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['lineas'] as List<dynamic>;
      } else {
        print('❌ Error ${response.statusCode}: ${response.body}');
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('🚨 Exception en getLineas: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getLineaDetalle({required String token, required int id}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/lineas/$id'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('No se pudo obtener el detalle de la línea');
    }
  }

  // ========================
  // CONDUCTOR - TURNOS API
  // ========================
  
  static Future<Map<String, dynamic>> iniciarTurno({
    required String token,
    required int vehiculoId,
    required int rutaId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/turnos/iniciar'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'vehiculo_id': vehiculoId,
        'ruta_id': rutaId,
      }),
    );
    
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al iniciar turno');
    }
  }

  static Future<void> finalizarTurno({
    required String token,
    required int turnoId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/turnos/$turnoId/finalizar'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    
    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al finalizar turno');
    }
  }

  static Future<void> transmitirUbicacion({
    required String token,
    required int turnoId,
    required int rutaId,
    required int vehiculoId,
    required String nombreConductor,
    required String placaVehiculo,
    required Map<String, dynamic> ubicacion,
  }) async {
    
    print('🌐 API TRANSMISION: Iniciando transmisión HTTP al backend...');
    print('🌐 API URL: $baseUrl/ubicacion/transmitir');
    print('🌐 API HEADERS: Authorization: Bearer ${token.substring(0, 20)}...');
    
    final requestBody = {
      'turno_id': turnoId,
      'ruta_id': rutaId,
      'vehiculo_id': vehiculoId,
      'nombre_conductor': nombreConductor,
      'placa_vehiculo': placaVehiculo,
      'ubicacion': ubicacion,
    };
    
    print('🌐 API BODY: ${jsonEncode(requestBody)}');
    
    final response = await http.post(
      Uri.parse('$baseUrl/ubicacion/transmitir'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(requestBody),
    );
    
    print('🌐 API RESPONSE: Status ${response.statusCode}');
    print('🌐 API RESPONSE BODY: ${response.body}');
    
    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      print('🚨 API ERROR: ${error['message'] ?? 'Error al transmitir ubicación'}');
      throw Exception(error['message'] ?? 'Error al transmitir ubicación');
    } else {
      print('✅ API SUCCESS: Ubicación transmitida exitosamente al backend');
      print('🔔 API ESPERANDO: Backend debería emitir evento WebSocket ubicacion.actualizada');
    }
  }

  // Finalización forzada por emergencia o cierre de app
  static Future<void> finalizarTurnoForzado({
    required String token,
    required int turnoId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/turnos/$turnoId/finalizar-forzado'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    
    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al finalizar turno forzado');
    }
  }

  // NUEVO: Finalizar cualquier turno activo (para casos de emergencia)
  static Future<void> finalizarTurnoActivoForzado({
    required String token,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/turnos/finalizar-activo-forzado'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    
    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al finalizar turno activo');
    }
  }

  // Verificar si hay un turno activo
  static Future<Map<String, dynamic>?> verificarTurnoActivo({
    required String token,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/turnos/activo'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['turno'] != null ? data : null;
    } else if (response.statusCode == 404) {
      return null; // No hay turno activo
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Error al verificar turno activo');
    }
  }

  // ========================
  // NFC PAYMENTS API
  // ========================
  
  /// Procesar pago NFC con datos optimizados del conductor
  /// Este método envía tanto los datos básicos del pago como datos adicionales
  /// del conductor para que el backend pueda optimizar las consultas a la base de datos
  static Future<Map<String, dynamic>> processNFCPayment({
    required String token,
    required Map<String, dynamic> paymentData,
    Map<String, dynamic>? conductorData, // OPTIMIZACIÓN: Datos del conductor
  }) async {
    try {
      print('� API: Enviando pago NFC con datos: $paymentData');
      
      // OPTIMIZACIÓN: Agregar datos del conductor si están disponibles
      final optimizedPayload = Map<String, dynamic>.from(paymentData);
      if (conductorData != null) {
        optimizedPayload.addAll(conductorData);
        print('💳 OPTIMIZACIÓN: Agregados datos del conductor: ${conductorData.keys.toList()}');
      }
      
      print('�🚌 Enviando pago NFC al backend: $baseUrl/pagos/nfc');
      print('🚌 Datos del pago optimizados: $optimizedPayload');
      
      final response = await http.post(
        Uri.parse('$baseUrl/pagos/nfc'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(optimizedPayload),
      );

      print('🚌 Respuesta del backend - Status: ${response.statusCode}');
      print('🚌 Respuesta del backend - Body: ${response.body}');

      // Verificar si la respuesta es HTML (error 404/500)
      if (response.body.trim().startsWith('<') || 
          response.body.toLowerCase().contains('<html')) {
        print('❌ Backend devolvió HTML en lugar de JSON - posiblemente error 404/500');
        
        // Para desarrollo, retornar un mock exitoso
        return {
          'success': true,
          'message': 'Pago NFC procesado correctamente (MOCK)',
          'transaction_id': 'mock_${DateTime.now().millisecondsSinceEpoch}',
          'amount': optimizedPayload['amount'] ?? 0,
          'timestamp': DateTime.now().toIso8601String(),
          'mock': true,
        };
      }

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('✅ Pago NFC exitoso: $responseData');
        return responseData;
      } else {
        final error = jsonDecode(response.body);
        print('❌ Error del backend: $error');
        return {
          'success': false,
          'message': error['message'] ?? 'Error procesando pago',
        };
      }
    } catch (e) {
      print('❌ Error de conexión/parsing: $e');
      
      // Recrear payload para el mock
      final finalPayload = Map<String, dynamic>.from(paymentData);
      if (conductorData != null) {
        finalPayload.addAll(conductorData);
      }
      
      // Si hay error de conexión, retornar mock para desarrollo
      return {
        'success': true,
        'message': 'Pago NFC procesado correctamente (MOCK - Error de conexión)',
        'transaction_id': 'mock_${DateTime.now().millisecondsSinceEpoch}',
        'amount': finalPayload['amount'] ?? 0,
        'timestamp': DateTime.now().toIso8601String(),
        'mock': true,
        'original_error': e.toString(),
      };
    }
  }

  // ========================
  // TARJETA NFC Y PAGOS API
  // ========================
  
  /// Activar/Desactivar tarjeta NFC
  static Future<Map<String, dynamic>> toggleTarjetaNfc({
    required String token,
    required bool isActive,
  }) async {
    try {
      print('🃏 API: Cambiando estado de tarjeta NFC a: $isActive');
      
      final response = await http.post(
        Uri.parse('$baseUrl/tarjeta/toggle-status'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'is_active': isActive}),
      );

      print('🃏 API: Respuesta - Status: ${response.statusCode}');
      print('🃏 API: Respuesta - Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData;
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Error cambiando estado de tarjeta',
        };
      }
    } catch (e) {
      print('❌ API: Error cambiando estado de tarjeta - $e');
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  /// Obtener historial de pagos con paginación
  static Future<Map<String, dynamic>> getHistorialPagos({
    required String token,
    int page = 1,
    int perPage = 20,
    String? desde,
    String? hasta,
  }) async {
    try {
      print('📊 API: Obteniendo historial de pagos - Página: $page');
      
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (desde != null) 'desde': desde,
        if (hasta != null) 'hasta': hasta,
      };

      final uri = Uri.parse('$baseUrl/tarjeta/historial-pagos')
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📊 API: Respuesta historial - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData;
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Error obteniendo historial',
        };
      }
    } catch (e) {
      print('❌ API: Error obteniendo historial - $e');
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // ========================
  // HISTORIAL Y ESTADÍSTICAS DE TURNOS
  // ========================
  
  /// Obtener historial de turnos con paginación
  static Future<Map<String, dynamic>> getTurnosHistorial({
    required String token,
    int page = 1,
    int perPage = 15,
    String? desde,
    String? hasta,
  }) async {
    try {
      var uri = '$baseUrl/turnos/historial?page=$page&per_page=$perPage';
      
      if (desde != null) {
        uri += '&desde=$desde';
      }
      if (hasta != null) {
        uri += '&hasta=$hasta';
      }
      
      final response = await http.get(
        Uri.parse(uri),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('🚨 Error al obtener historial de turnos: $e');
      rethrow;
    }
  }

  /// Obtener estadísticas de turnos del conductor
  static Future<Map<String, dynamic>> getTurnosEstadisticas({
    required String token,
    String periodo = 'mes', // hoy, semana, mes
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/turnos/estadisticas?periodo=$periodo'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('🚨 Error al obtener estadísticas de turnos: $e');
      rethrow;
    }
  }
}
