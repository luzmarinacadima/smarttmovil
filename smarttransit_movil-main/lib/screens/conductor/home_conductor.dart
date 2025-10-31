// File: lib/screens/conductor/home_conductor.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/providers/conductor_provider.dart';
import 'package:smarttransit/screens/conductor/turnos/turnos_screen.dart';
import 'package:smarttransit/screens/conductor/recorridos/recorridos_screen.dart';
import 'package:smarttransit/screens/conductor/vehiculo/vehiculo_screen.dart';
import 'package:smarttransit/screens/conductor/perfil/perfil_conductor_screen.dart';
import 'package:smarttransit/utils/push_notifications.dart';

class HomeConductor extends StatefulWidget {
  const HomeConductor({super.key});

  @override
  State<HomeConductor> createState() => _HomeConductorState();
}

class _HomeConductorState extends State<HomeConductor> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  static final List<Widget> _screens = [
    TurnosScreen(),
    RecorridosScreen(),
    VehiculoScreen(),
    PerfilConductorScreen(),
  ];

  @override
  void initState() {
    super.initState();
    setupPushNotifications(context);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConductorDataFromLocalUser();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Refrescar datos cuando la app vuelve al primer plano
    if (state == AppLifecycleState.resumed) {
      _refreshProfileData();
    }
  }

  /// Carga datos del conductor desde el usuario local (sin API call)
  void _loadConductorDataFromLocalUser() async {
    try {
      print('🔄 [HomeConductor] Iniciando carga de datos del conductor...');
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final user = authProvider.user;
      
      print('👤 [HomeConductor] Usuario: ${user?.name ?? 'null'}');
      print('🚗 [HomeConductor] Es conductor: ${user?.isConductor ?? false}');
      print('🔐 [HomeConductor] Token: ${authProvider.token != null ? 'Presente' : 'Ausente'}');
      
      if (user != null && user.isConductor) {
        // Cargar datos del conductor desde el usuario local
        final conductorProvider = Provider.of<ConductorProvider>(context, listen: false);
        
        // 🔧 DEBUG: Verificar datos del usuario antes de cargar
        print('🔍 [DEBUG] User data: linea: ${user.linea != null}');
        if (user.linea != null) {
          print('🔍 [DEBUG] Linea ID: ${user.linea!['id']}');
          print('🔍 [DEBUG] Rutas en linea: ${user.linea!['rutas']?.length ?? 0}');
          if (user.linea!['rutas'] != null && user.linea!['rutas'].isNotEmpty) {
            final primeraRuta = user.linea!['rutas'][0];
            print('🔍 [DEBUG] Primera ruta keys: ${primeraRuta.keys.toList()}');
            print('🔍 [DEBUG] Primera ruta puntos: ${primeraRuta['puntos']?.length ?? 0}');
          }
        }
        
        conductorProvider.loadFromUser(user);
        
        print('✅ [HomeConductor] Datos del conductor cargados desde usuario local (con puntos incluidos)');
        
        // 🔧 TEMPORAL: Forzar actualización desde backend para obtener los puntos
        print('🔄 [HomeConductor] Forzando actualización desde backend...');
        await authProvider.forceRefreshProfile();
        
        // Recargar datos del conductor después de la actualización forzada
        final updatedUser = authProvider.user;
        if (updatedUser != null && updatedUser.isConductor) {
          conductorProvider.loadFromUser(updatedUser);
          print('✅ [HomeConductor] Datos actualizados desde backend aplicados');
        }
      } else {
        print('⚠️ [HomeConductor] Usuario no es conductor o es null');
      }
    } catch (e) {
      print('🚨 [HomeConductor] Error al cargar datos del conductor desde usuario local: $e');
      // En caso de error, intentar refrescar desde API
      _refreshProfileData();
    }
  }

  /// Refresca los datos del perfil (hace API call)
  Future<void> _refreshProfileData() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.fetchProfile();
      
      // Después de refrescar el perfil, actualizar conductor data
      final user = authProvider.user;
      if (user != null && user.isConductor) {
        final conductorProvider = Provider.of<ConductorProvider>(context, listen: false);
        conductorProvider.loadFromUser(user);
        
        print('✅ [HomeConductor] Datos del perfil actualizados (con puntos incluidos)');
      }
    } catch (e) {
      print('🚨 Error al refrescar datos del perfil: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SmartTransit"),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.white,
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.work), label: "Turno"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "Historial"),
          BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: "Vehículo"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}
