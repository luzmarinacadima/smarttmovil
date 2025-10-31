// File: lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smarttransit/models/user_model.dart';
import 'package:smarttransit/services/api_service.dart';
import 'package:smarttransit/config/app_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();

  String? _token;
  UserModel? _user;
  String? _userRole;

  bool get isLoggedIn => _token != null;
  String? get userRole => _userRole;
  UserModel? get user => _user;
  String? get token => _token;

  Future<void> loadSession() async {
    _token = await _storage.read(key: 'token');
    _userRole = await _storage.read(key: 'role');
    if (_token != null) {
      try {
        await fetchProfile(); // <-- Esto carga el perfil del usuario
      } catch (e) {
        // Si falla, puedes limpiar la sesión o mostrar un error
        _user = null;
      }
    }
    // Opcional: puedes cargar el usuario completo de local o pedirlo al backend
    notifyListeners();
  }

  Future<void> saveSession(String token, String role) async {
    await _storage.write(key: 'token', value: token);
    await _storage.write(key: 'role', value: role);
    _token = token;
    _userRole = role;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      // Llama a la API para cerrar sesión si tienes endpoint
      if (_token != null) {
        await ApiService.logout(_token!);
      }
    } catch (e) {
      // Ignora errores de logout remoto
    }
    await _storage.deleteAll();
    _token = null;
    _userRole = null;
    _user = null;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    // OBTENER TOKEN FCM
    final fcmToken = await FirebaseMessaging.instance.getToken();
    print('FCM TOKEN login: $fcmToken');
    
    try {
      print('🔐 [AuthProvider] Iniciando login para: $email');
      
      // MANDAR EL TOKEN AL LOGIN
      final data = await ApiService.login(email, password, pushToken: fcmToken);
      print('📡 [AuthProvider] Respuesta del login recibida');
      
      final userJson = data['user'] as Map<String, dynamic>;
      final token = data['access_token'] as String;
      
      // DEBUG: Imprimir datos del usuario antes de crear el modelo
      print('🔍 [AuthProvider] Datos del usuario JSON:');
      print('🔍 isConductor: ${userJson['isConductor']} (tipo: ${userJson['isConductor'].runtimeType})');
      print('🔍 isPasajero: ${userJson['isPasajero']} (tipo: ${userJson['isPasajero'].runtimeType})');
      if (userJson['asociacion_activa'] != null) {
        print('🔍 asociacion_activa: ${userJson['asociacion_activa']} (tipo: ${userJson['asociacion_activa'].runtimeType})');
      }
      if (userJson['vehiculo'] != null) {
        print('🔍 vehiculo: ${userJson['vehiculo']}');
      }
      
      _token = token;
      _user = UserModel.fromJson(userJson); // Ya incluye vehículos y rutas si es conductor
      _userRole = _user!.isConductor ? 'conductor' : 'pasajero';
      
      await _storage.write(key: 'token', value: token);
      await _storage.write(key: 'role', value: _userRole);
      
      print('✅ [AuthProvider] Login exitoso para ${_userRole}: ${_user!.name}');
      notifyListeners();
    } catch (e) {
      print('❌ [AuthProvider] Error en login: $e');
      rethrow;
    }
  }

  Future<void> registerPasajero({
    required String name,
    required String email,
    required String password,
    String? sexo,
    bool isEstudiante = false,
    File? carnetFile,
  }) async {
    final fcmToken = await FirebaseMessaging.instance.getToken();
    print('FCM TOKEN register: $fcmToken');
    final data = await ApiService.registerPasajero(
      name: name,
      email: email,
      password: password,
      sexo: sexo,
      isEstudiante: isEstudiante,
      carnetFile: carnetFile,
      pushToken: fcmToken, // <---- importante
    );
    final userJson = data['user'] as Map<String, dynamic>;
    final token = data['access_token'] as String;
    _user = UserModel.fromJson(userJson);
    _userRole = 'pasajero';
    _token = token;
    await _storage.write(key: 'token', value: token);
    await _storage.write(key: 'role', value: _userRole);
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    print('🔄 [AuthProvider] Obteniendo perfil desde: ${AppConfig.apiBaseUrl}/user');
    
    // Usar el endpoint unificado /user para ambos roles
    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/user'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    
    print('📡 [AuthProvider] Status Code: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print('📄 [AuthProvider] Response received');
      
      // 🔍 DEBUG: Verificar datos de verificacionEstudiante
      if (data['user'] != null && data['user']['verificacionEstudiante'] != null) {
        final verif = data['user']['verificacionEstudiante'];
        print('🎓 [AuthProvider] Verificación estudiante encontrada:');
        print('🎓 [AuthProvider] - isPending: ${verif['isPending']} (${verif['isPending'].runtimeType})');
        print('🎓 [AuthProvider] - isApproved: ${verif['isApproved']} (${verif['isApproved'].runtimeType})');
        print('🎓 [AuthProvider] - fotoComprobante: ${verif['fotoComprobante']}');
        print('🎓 [AuthProvider] - observacion: ${verif['observacion']}');
      } else if (data['user'] != null) {
        print('🎓 [AuthProvider] No hay verificacionEstudiante en la respuesta');
      }
      
      // 🔍 DEBUG: Verificar datos de conductor
      if (data['user'] != null && data['user']['isConductor'] == true) {
        final user = data['user'];
        print('🔍 [AuthProvider] Conductor data received');
        print('🔍 [AuthProvider] Tiene linea: ${user['linea'] != null}');
        
        if (user['linea'] != null) {
          final linea = user['linea'];
          final rutas = linea['rutas'] as List<dynamic>? ?? [];
          print('🔍 [AuthProvider] Rutas en linea: ${rutas.length}');
          
          if (rutas.isNotEmpty) {
            final primeraRuta = rutas[0];
            final puntos = primeraRuta['puntos'] as List<dynamic>? ?? [];
            print('🔍 [AuthProvider] Primera ruta: ${primeraRuta['descripcion']}');
            print('🔍 [AuthProvider] Puntos en primera ruta: ${puntos.length}');
            
            if (rutas.length > 1) {
              final segundaRuta = rutas[1];
              final puntos2 = segundaRuta['puntos'] as List<dynamic>? ?? [];
              print('🔍 [AuthProvider] Segunda ruta: ${segundaRuta['descripcion']}');
              print('🔍 [AuthProvider] Puntos en segunda ruta: ${puntos2.length}');
            }
          }
        }
      }
      
      _user = UserModel.fromJson(data['user']);
      print('✅ [AuthProvider] Usuario actualizado exitosamente');
    } else {
      print('❌ [AuthProvider] Error: ${response.statusCode} - ${response.body}');
      throw Exception('Error al obtener el perfil');
    }
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? sexo,
    String? password,
    String? passwordConfirmation,
  }) async {
    await ApiService.updatePasajeroProfile(
      token: token!,
      name: name,
      sexo: sexo,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    await fetchProfile();
    notifyListeners();
  }

  Future<void> updateAfterRecarga(double nuevoSaldo, Map<String, dynamic> nuevaRecarga) async {
    if (_user != null) {
      // Crear nueva lista de recargas con la recarga reciente al inicio
      List<Map<String, dynamic>> recargasActualizadas = [];
      recargasActualizadas.add(nuevaRecarga);
      
      // Agregar las recargas existentes
      if (_user!.recargas != null) {
        recargasActualizadas.addAll(_user!.recargas!);
      }
      
      // Crear nuevo usuario con datos actualizados
      _user = UserModel(
        id: _user!.id,
        name: _user!.name,
        email: _user!.email,
        isConductor: _user!.isConductor,
        isPasajero: _user!.isPasajero,
        sexo: _user!.sexo,
        saldo: nuevoSaldo, // Nuevo saldo
        isEstudiante: _user!.isEstudiante,
        fotoCarnet: _user!.fotoCarnet,
        verificacionEstudiante: _user!.verificacionEstudiante,
        recargas: recargasActualizadas, // Recargas actualizadas
        ci: _user!.ci,
        nroLicencia: _user!.nroLicencia,
        asociacionId: _user!.asociacionId,
        asociacionNombre: _user!.asociacionNombre,
        asociacionActiva: _user!.asociacionActiva,
      );
      
      notifyListeners();
    }
  }

  Future<String?> setupPushNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    // Pide permisos
    await messaging.requestPermission();

    // Obtiene el token del dispositivo
    String? token = await messaging.getToken();
    print('FCM TOKEN: $token');
    return token;
  }

  /// Fuerza una actualización completa del perfil, útil para debug
  Future<void> forceRefreshProfile() async {
    print('🔄 [AuthProvider] FORZANDO actualización completa del perfil...');
    _user = null; // Limpiar usuario actual
    await fetchProfile();
    print('✅ [AuthProvider] Actualización forzada completada');
  }
}
