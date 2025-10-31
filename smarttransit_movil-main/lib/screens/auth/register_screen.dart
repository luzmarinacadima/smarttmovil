// lib/screens/auth/register_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/screens/pasajero/home_pasajero.dart';
import 'package:smarttransit/theme/theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();
  bool showPassword = false;
  bool showConfirmPassword = false;
  String? sexo;
  bool isEstudiante = false;
  File? carnetFile;
  bool loading = false;
  String? error;

  Future<void> pickCarnet() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() {
        carnetFile = File(picked.path);
      });
    }
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { loading = true; error = null; });
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.registerPasajero(
        name: nameController.text,
        email: emailController.text,
        password: passController.text,
        sexo: sexo,
        isEstudiante: isEstudiante,
        carnetFile: carnetFile,
      );
      if (auth.userRole == 'pasajero') {
        Navigator.pushAndRemoveUntil(
            context, MaterialPageRoute(builder: (_) => HomePasajero()), (_) => false);
      } else {
        Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      setState(() { error = e.toString(); });
    }
    setState(() { loading = false; });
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
                  Icons.person_add_alt_1,
                  size: 60, 
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Registro de Pasajero",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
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
                  width: size.width > 440 ? 440 : size.width * 0.93,
                  padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 24),
                  decoration: BoxDecoration(
                    color: SmartTransitColors.verdeSecundario.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                        color: SmartTransitColors.verdeSecundario.withOpacity(0.27),
                        width: 1.1),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: nameController,
                          style: const TextStyle(color: SmartTransitColors.blanco),
                          decoration: const InputDecoration(
                            labelText: "Nombre completo",
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (v) => v == null || v.isEmpty ? "Campo obligatorio" : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: emailController,
                          style: const TextStyle(color: SmartTransitColors.blanco),
                          decoration: const InputDecoration(
                            labelText: "Correo electrónico",
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) =>
                              v == null || !v.contains('@') ? "Correo inválido" : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: passController,
                          style: const TextStyle(color: SmartTransitColors.blanco),
                          decoration: InputDecoration(
                            labelText: "Contraseña",
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                showPassword ? Icons.visibility : Icons.visibility_off,
                                color: SmartTransitColors.blanco,
                              ),
                              onPressed: () => setState(() => showPassword = !showPassword),
                            ),
                          ),
                          obscureText: !showPassword,
                          validator: (v) =>
                              v == null || v.length < 6 ? "Mínimo 6 caracteres" : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: confirmPassController,
                          style: const TextStyle(color: SmartTransitColors.blanco),
                          decoration: InputDecoration(
                            labelText: "Confirmar contraseña",
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                showConfirmPassword ? Icons.visibility : Icons.visibility_off,
                                color: SmartTransitColors.blanco,
                              ),
                              onPressed: () => setState(() => showConfirmPassword = !showConfirmPassword),
                            ),
                          ),
                          obscureText: !showConfirmPassword,
                          validator: (v) =>
                              v != passController.text ? "Las contraseñas no coinciden" : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: sexo,
                          items: const [
                            DropdownMenuItem(value: "M", child: Text("Masculino")),
                            DropdownMenuItem(value: "F", child: Text("Femenino")),
                          ],
                          dropdownColor: SmartTransitColors.verdeSecundario.withOpacity(0.95),
                          decoration: const InputDecoration(
                            labelText: "Sexo (opcional)",
                            prefixIcon: Icon(Icons.transgender),
                          ),
                          iconEnabledColor: SmartTransitColors.verdeLima,
                          style: const TextStyle(color: SmartTransitColors.blanco),
                          onChanged: (val) => setState(() => sexo = val),
                        ),
                        const SizedBox(height: 20),
                        SwitchListTile(
                          title: const Text(
                            "¿Eres estudiante?",
                            style: TextStyle(
                              color: SmartTransitColors.blanco,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          value: isEstudiante,
                          onChanged: (val) => setState(() => isEstudiante = val),
                          activeColor: SmartTransitColors.verdeLima,
                        ),
                        if (isEstudiante) ...[
                          carnetFile != null
                              ? Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(carnetFile!, height: 80),
                                    ),
                                    TextButton(
                                      onPressed: pickCarnet,
                                      child: Text("Cambiar foto"),
                                    ),
                                  ],
                                )
                              : ElevatedButton.icon(
                                  icon: const Icon(Icons.image),
                                  label: const Text("Subir foto de carnet"),
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: SmartTransitColors.verdePrincipal),
                                  onPressed: pickCarnet,
                                ),
                          const SizedBox(height: 6),
                        ],
                        if (error != null) ...[
                          const SizedBox(height: 8),
                          Text(error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                        ],
                        const SizedBox(height: 24),
                        loading
                            ? const Center(child: CircularProgressIndicator())
                            : ElevatedButton(
                                onPressed: _register,
                                child: Text("Registrarme"),
                              ),
                        const SizedBox(height: 15),
                        TextButton(
                          child: const Text("¿Ya tienes cuenta? Inicia sesión"),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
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
