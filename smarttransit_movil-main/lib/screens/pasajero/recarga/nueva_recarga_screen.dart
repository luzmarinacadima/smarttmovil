// lib/screens/pasajero/recarga/nueva_recarga_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/services/api_service.dart';
import 'package:smarttransit/theme/theme.dart';

class NuevaRecargaScreen extends StatefulWidget {
  const NuevaRecargaScreen({super.key});

  @override
  State<NuevaRecargaScreen> createState() => _NuevaRecargaScreenState();
}

class _NuevaRecargaScreenState extends State<NuevaRecargaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  bool _loading = false;
  String? _mensaje;
  bool _mostrarQR = false;
  double? _montoQR;
  String? _referenciaQR;

  @override
  void dispose() {
    _montoController.dispose();
    super.dispose();
  }

  void _generarQR() {
    setState(() {
      _mostrarQR = true;
      _montoQR = double.tryParse(_montoController.text.replaceAll(',', '.'));
      _referenciaQR = "REF${DateTime.now().millisecondsSinceEpoch}";
      _mensaje = null;
    });
  }

  Future<void> _recargar() async {
    setState(() {
      _loading = true;
    });
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final nuevoSaldo = await ApiService.recargarSaldo(
        token: auth.token!,
        monto: _montoQR!,
      );
      
      // Crear objeto de la nueva recarga para actualizar datos locales
      final nuevaRecarga = {
        'id': DateTime.now().millisecondsSinceEpoch, // ID temporal
        'monto': _montoQR!,
        'fecha': DateTime.now().toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      };
      
      // Actualizar datos locales en AuthProvider
      await auth.updateAfterRecarga(nuevoSaldo, nuevaRecarga);
      
      setState(() {
        _mensaje = "¡Recarga exitosa! Nuevo saldo: Bs ${nuevoSaldo.toStringAsFixed(2)}";
        _mostrarQR = false;
        _montoController.clear();
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Recarga completada exitosamente!'),
            backgroundColor: SmartTransitColors.verdePrincipal,
          ),
        );
      }
      
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          Navigator.pop(context, true);
        }
      });
    } catch (e) {
      setState(() {
        _mensaje = "Error: ${e.toString().replaceFirst('Exception:', '').trim()}";
      });
    }
    setState(() => _loading = false);
  }
  @override
  Widget build(BuildContext context) {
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
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Nueva recarga',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48), // Para balancear el botón de atrás
                  ],
                ),
              ],
            ),
          ),
          
          // Contenido
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header informativo
                  _buildHeader(),
                  const SizedBox(height: 24),
                  
                  // Contenido principal
                  _mostrarQR ? _buildQRSection() : _buildFormSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [SmartTransitColors.verdePrincipal, SmartTransitColors.verdeLima],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: SmartTransitColors.verdePrincipal.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _mostrarQR ? Icons.qr_code_2 : Icons.account_balance_wallet,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _mostrarQR ? 'Código QR generado' : 'Recarga de saldo',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _mostrarQR ? 'Escanea para pagar' : 'Agrega saldo a tu cuenta',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.monetization_on,
                  color: SmartTransitColors.verdeLima,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Monto a recargar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: SmartTransitColors.blanco,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Ingresa el monto que deseas agregar a tu saldo',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 20),
            
            // Campo de monto
            TextFormField(
              controller: _montoController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: SmartTransitColors.blanco),
              decoration: InputDecoration(
                labelText: 'Monto en bolivianos',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                prefixIcon: const Icon(Icons.attach_money, color: SmartTransitColors.verdeLima),
                prefixText: 'Bs ',
                prefixStyle: const TextStyle(
                  color: SmartTransitColors.verdeLima,
                  fontWeight: FontWeight.bold,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: SmartTransitColors.verdePrincipal),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.red),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return "Ingrese un monto";
                }
                final value = double.tryParse(v.replaceAll(',', '.'));
                if (value == null || value < 1) {
                  return "Monto inválido (mínimo: Bs 1)";
                }
                if (value > 1000) {
                  return "Monto máximo: Bs 1000";
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            
            // Información adicional
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SmartTransitColors.verdePrincipal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SmartTransitColors.verdePrincipal.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: SmartTransitColors.verdeLima, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'El saldo se agregará inmediatamente después del pago',
                      style: TextStyle(
                        color: SmartTransitColors.blanco,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Botón generar QR
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : () {
                  if (_formKey.currentState!.validate()) {
                    _generarQR();
                  }
                },
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.qr_code, size: 18),
                label: Text(_loading ? 'Generando...' : 'Generar código QR'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SmartTransitColors.verdePrincipal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
            
            // Mensaje de estado
            if (_mensaje != null) ...[
              const SizedBox(height: 16),
              _buildMessageContainer(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQRSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.qr_code_scanner,
                color: SmartTransitColors.verdeLima,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Código QR de pago',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: SmartTransitColors.blanco,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Escanea este código con tu aplicación de pagos',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 24),
          
          // QR Code
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/qr_simulado.jpg',
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Información del pago
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SmartTransitColors.verdePrincipal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SmartTransitColors.verdePrincipal.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Monto:',
                      style: TextStyle(
                        color: SmartTransitColors.blanco,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Bs ${_montoQR!.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: SmartTransitColors.verdeLima,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Referencia:',
                      style: TextStyle(
                        color: SmartTransitColors.blanco,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      _referenciaQR!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Botones de acción
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _loading ? null : _recargar,
                  icon: _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle, size: 18),
                  label: Text(_loading ? 'Procesando...' : 'Confirmar pago'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SmartTransitColors.verdePrincipal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : () {
                    setState(() {
                      _mostrarQR = false;
                      _mensaje = null;
                    });
                  },
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Volver'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SmartTransitColors.blanco,
                    side: BorderSide(color: Colors.white.withOpacity(0.3)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // Mensaje de estado
          if (_mensaje != null) ...[
            const SizedBox(height: 16),
            _buildMessageContainer(),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageContainer() {
    final isSuccess = _mensaje!.contains("éxito");
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isSuccess ? Colors.green : Colors.red).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isSuccess ? Colors.green : Colors.red).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: isSuccess ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _mensaje!,
              style: TextStyle(
                color: isSuccess ? Colors.green : Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
