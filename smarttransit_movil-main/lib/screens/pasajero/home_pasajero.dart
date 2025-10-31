// File: lib/screens/pasajero/home_pasajero.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/screens/pasajero/lineas/lineas_screen.dart';
import 'package:smarttransit/screens/pasajero/pagos/pagos_screen.dart';
import 'package:smarttransit/screens/pasajero/recarga/recarga_screen.dart';
import 'package:smarttransit/screens/pasajero/perfil/perfil_pasajero_screen.dart';
import 'package:smarttransit/screens/pasajero/nfc/nfc_screen.dart';
import 'package:smarttransit/utils/push_notifications.dart';

class HomePasajero extends StatefulWidget {
  const HomePasajero({super.key});

  @override
  State<HomePasajero> createState() => _HomePasajeroState();
}

class _HomePasajeroState extends State<HomePasajero> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  static final List<Widget> _screens = [
    LineasScreen(),
    PagosScreen(),
    RecargaScreen(),
    NFCScreen(),
    PerfilPasajeroScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Inicializa listeners para recibir push cuando ya está en la app
    setupPushNotifications(context);
    
    // Agregar observer para detectar cuando la app vuelve del background
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    // Cuando la app vuelve a estar activa después de estar en background
    if (state == AppLifecycleState.resumed) {
      // Actualizar datos del perfil si han pasado más de 30 segundos
      _updateProfileIfNeeded();
    }
  }

  void _updateProfileIfNeeded() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.isLoggedIn && auth.userRole == 'pasajero') {
        // Actualizar perfil silenciosamente para obtener datos más recientes
        await auth.fetchProfile();
      }
    } catch (e) {
      // Error silencioso, no interrumpir la experiencia del usuario
      print('Error actualizando perfil: $e');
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
          BottomNavigationBarItem(icon: Icon(Icons.directions_bus), label: "Líneas"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Pagos"),
          BottomNavigationBarItem(icon: Icon(Icons.qr_code), label: "Recarga"),
          BottomNavigationBarItem(icon: Icon(Icons.nfc), label: "NFC"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}
