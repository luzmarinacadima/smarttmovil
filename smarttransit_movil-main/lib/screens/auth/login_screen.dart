// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/screens/conductor/home_conductor.dart';
import 'package:smarttransit/screens/pasajero/home_pasajero.dart';
import 'package:smarttransit/screens/auth/register_screen.dart';
import 'package:smarttransit/theme/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  String? error;
  bool showPassword = false;

  void _login() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      print('🔐 [LoginScreen] Iniciando proceso de login...');
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.login(emailController.text, passwordController.text);
      
      print('✅ [LoginScreen] Login exitoso, navegando a: ${auth.userRole}');
      if (auth.userRole == 'conductor') {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => HomeConductor()));
      } else if (auth.userRole == 'pasajero') {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => HomePasajero()));
      }
    } catch (e) {
      print('❌ [LoginScreen] Error en login: $e');
      setState(() {
        // Mostrar error más específico
        if (e.toString().contains('type \'int\' is not a subtype')) {
          error = 'Error de datos del servidor. Contacta al administrador.';
        } else if (e.toString().contains('SocketException')) {
          error = 'Error de conexión. Verifica tu internet.';
        } else if (e.toString().contains('TimeoutException')) {
          error = 'Tiempo de espera agotado. Intenta nuevamente.';
        } else {
          error = e.toString().replaceAll('Exception: ', '');
        }
      });
    }
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Column(
        children: [
          // Header moderno
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  SmartTransitColors.verdePrincipal,
                  SmartTransitColors.verdeSecundario,
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.directions_bus_rounded,
                  size: 74, 
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                const Text(
                  'SmartTransit',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Santa Cruz de la Sierra',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Contenido
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: size.width > 400 ? 400 : size.width * 0.93,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
                  decoration: BoxDecoration(
                    color: SmartTransitColors.verdeSecundario.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                        color: SmartTransitColors.verdeSecundario.withOpacity(0.27),
                        width: 1.1),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Iniciar Sesión',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: SmartTransitColors.verdePrincipal,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: emailController,
                        style: const TextStyle(color: SmartTransitColors.blanco),
                        decoration: const InputDecoration(
                          labelText: "Correo",
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: passwordController,
                        style: const TextStyle(color: SmartTransitColors.blanco),
                        decoration: InputDecoration(
                          labelText: "Contraseña",
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              color: SmartTransitColors.blanco,
                              showPassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () =>
                                setState(() => showPassword = !showPassword),
                          ),
                        ),
                        obscureText: !showPassword,
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 10),
                        Text(error!,
                            style: const TextStyle(
                                color: SmartTransitColors.rojo,
                                fontWeight: FontWeight.w600)),
                      ],
                      const SizedBox(height: 24),
                      loading
                          ? const Center(child: CircularProgressIndicator())
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _login,
                                child: Text("Iniciar sesión"),
                              ),
                            ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (_) => RegisterScreen()));
                        },
                        child: const Text(
                          "¿No tienes cuenta? Regístrate",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
