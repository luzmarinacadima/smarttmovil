// File: lib/widgets/nfc_payment_compact_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/turno_provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/services/nfc_service.dart';
import 'package:smarttransit/theme/theme.dart';

class NFCPaymentCompactWidget extends StatefulWidget {
  const NFCPaymentCompactWidget({super.key});

  @override
  State<NFCPaymentCompactWidget> createState() => _NFCPaymentCompactWidgetState();
}

class _NFCPaymentCompactWidgetState extends State<NFCPaymentCompactWidget> {
  bool _isNFCInitialized = false;
  bool _isNFCListening = false;

  @override
  void initState() {
    super.initState();
    _initializeNFC();
  }

  @override
  void dispose() {
    NFCService.instance.stopReading();
    super.dispose();
  }

  Future<void> _initializeNFC() async {
    try {
      final isAvailable = await NFCService.instance.initialize();
      
      if (mounted) {
        setState(() {
          _isNFCInitialized = true;
          if (isAvailable) {
            // Auto-activar NFC al inicializar
            _startNFCListening();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isNFCInitialized = true;
        });
      }
    }
  }

  Future<void> _startNFCListening() async {
    if (_isNFCListening) return;
    
    await NFCService.instance.startPaymentReading(
      onCardRead: _handleCardRead,
      onError: _handleNFCError,
    );

    if (mounted) {
      setState(() {
        _isNFCListening = true;
      });
    }
  }

  Future<void> _handleCardRead(String uid) async {
    try {
      print('📱 Tarjeta NFC leída: $uid');

      // Obtener datos del turno y token
      final turnoProvider = Provider.of<TurnoProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final turno = turnoProvider.turnoActivo;
      final user = authProvider.user;

      if (turno == null) {
        print('❌ No hay turno activo');
        return;
      }

      // OPTIMIZACIÓN: Preparar datos del conductor para enviar al backend
      Map<String, dynamic>? conductorData;
      if (user != null) {
        conductorData = {
          'conductor_id': user.id,
          'conductor_nombre': user.name,
          'asociacion_id': user.asociacionId,
          'asociacion_nombre': user.asociacionNombre,
        };
        
        // Agregar datos del vehículo si están disponibles
        if (user.vehiculo != null) {
          conductorData.addAll({
            'vehiculo_id': user.vehiculo!['id'],
            'vehiculo_placa': user.vehiculo!['placa'],
          });
        }
        
        // Agregar datos de la línea si están disponibles
        if (user.linea != null) {
          conductorData.addAll({
            'linea_numero': user.linea!['numero'],
          });
          
          // Si hay rutas y tenemos una ruta activa en el turno
          if (user.linea!['rutas'] != null) {
            final rutas = List<Map<String, dynamic>>.from(user.linea!['rutas']);
            final rutaActiva = rutas.firstWhere(
              (ruta) => ruta['id'] == turno.rutaId,
              orElse: () => <String, dynamic>{},
            );
            if (rutaActiva.isNotEmpty) {
              conductorData.addAll({
                'ruta_id': rutaActiva['id'],
                'ruta_descripcion': rutaActiva['descripcion'],
              });
            }
          }
        }
      }

      // Procesar pago automáticamente con datos optimizados
      final token = authProvider.token;
      
      if (token == null) {
        print('❌ No hay token de autenticación disponible');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(child: Text('Error: Sesión expirada. Por favor, inicia sesión nuevamente.')),
              ],
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
        return;
      }
      
      final response = await NFCService.instance.processPayment(
        uid: uid,
        turnoId: turno.id,
        token: token,
        conductorData: conductorData, // OPTIMIZACIÓN: Enviar datos del conductor
      );

      // Mostrar notificación según el resultado
      if (response != null && mounted) {
        if (response.success) {
          // Pago exitoso - snackbar verde
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Expanded(child: Text('Pago NFC procesado exitosamente')),
                ],
              ),
              backgroundColor: Colors.green[600],
              duration: Duration(seconds: 2),
            ),
          );
          
          // Incrementar contador de pagos en el provider
          turnoProvider.incrementarContadorPagos();
        } else {
          // Error en pago - snackbar rojo
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Expanded(child: Text('Error en pago NFC: ${response.message}')),
                ],
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error procesando pago NFC: $e');
    }
  }

  void _handleNFCError(String error) {
    print('❌ Error NFC: $error');
  }

  @override
  Widget build(BuildContext context) {
    if (!_isNFCInitialized || !_isNFCListening) {
      return SizedBox.shrink(); // No mostrar nada si NFC no está activo
    }

    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: SmartTransitColors.verdePrincipal.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.nfc,
        color: Colors.white,
        size: 24,
      ),
    );
  }
}
