// File: lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/providers/turno_provider.dart';
import 'package:smarttransit/providers/conductor_provider.dart';
import 'package:smarttransit/screens/auth/login_screen.dart';
import 'package:smarttransit/screens/conductor/home_conductor.dart';
import 'package:smarttransit/screens/pasajero/home_pasajero.dart';
import 'package:smarttransit/screens/pasajero/perfil/estudiante_verificacion_screen.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:smarttransit/services/app_lifecycle_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔊 1) crea (o asegura) el canal global **ya mismo**
  await _createHighImportanceChannel();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TurnoProvider()),
        ChangeNotifierProvider(create: (_) => ConductorProvider()),
      ],
      child: SmartTransitApp(),
    ),
  );
}

Future<void> _createHighImportanceChannel() async {
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'Notificaciones',
    description: 'Canal de notificaciones de SmartTransit',
    importance: Importance.high,
    playSound: true,
  );

  final plugin = FlutterLocalNotificationsPlugin();
  await plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

class SmartTransitApp extends StatelessWidget {
  const SmartTransitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartTransit',
      debugShowCheckedModeBanner: false,
      theme: smartTransitTheme,
      initialRoute: '/',
      routes: {
        '/': (_) => SplashScreen(),
        '/login': (_) => LoginScreen(),
        '/home_pasajero': (_) => HomePasajero(),
        '/home_conductor': (_) => HomeConductor(),
        '/verificacion': (_) => EstudianteVerificacionScreen(),
        // Las rutas dinámicas como TurnoActivoScreen se manejan con Navigator.push
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// Splash que decide a dónde ir según sesión
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  void _init() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final turno = Provider.of<TurnoProvider>(context, listen: false);
      
      await auth.loadSession();
      
      if (auth.isLoggedIn) {
        // Inicializar el servicio de lifecycle
        AppLifecycleService.instance.initialize(turno, auth);
        
        // Verificar turno activo si es conductor
        if (auth.userRole == 'conductor') {
          // Verificar turnos abandonados primero
          await AppLifecycleService.instance.checkForAbandonedTurn();
          
          // Luego verificar turno activo normal
          await AppLifecycleService.instance.checkForActiveTurn();
          
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/home_conductor');
          }
        } else if (auth.userRole == 'pasajero') {
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/home_pasajero');
          }
        } else {
          await auth.logout();
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        }
      } else {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    } catch (e) {
      print('🚨 Error en inicialización: $e');
      // En caso de error, ir al login de forma segura
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E7D32), // Verde SmartTransit
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.directions_bus,
              size: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            const Text(
              'SmartTransit',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
            const SizedBox(height: 16),
            const Text(
              'Iniciando...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
