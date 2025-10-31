import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/nfc_service.dart';
import '../../../theme/theme.dart';

class NFCScreen extends StatefulWidget {
  const NFCScreen({super.key});

  @override
  NFCScreenState createState() => NFCScreenState();
}

class NFCScreenState extends State<NFCScreen> {
  bool _isNFCAvailable = false;
  bool _isConfigured = false;
  bool _isProcessing = false;
  bool _isInitializing = true;
  String _statusMessage = 'Inicializando NFC...';

  @override
  void initState() {
    super.initState();
    _initializeNFC();
  }

  Future<void> _initializeNFC() async {
    setState(() {
      _isInitializing = true;
      _statusMessage = 'Verificando disponibilidad NFC...';
    });

    try {
      // Primero inicializar el servicio NFC
      final isAvailable = await NFCService.instance.initialize();
      setState(() {
        _isNFCAvailable = isAvailable;
      });

      if (isAvailable) {
        setState(() {
          _statusMessage = 'Configurando NFC...';
        });
        
        // Obtener ID de usuario del contexto (solo si está disponible)
        int userId = 0;
        if (mounted) {
          final authProvider = Provider.of<AuthProvider>(context, listen: false);
          userId = authProvider.user?.id ?? 0;
        }
        
        final isConfigured = await NFCService.instance.configurePhoneForPayments(userId);
        setState(() {
          _isConfigured = isConfigured;
          _statusMessage = isConfigured 
              ? 'Listo para pagar' 
              : 'Error en configuración NFC';
        });
      } else {
        setState(() {
          _statusMessage = 'NFC no disponible en este dispositivo';
        });
        
        // Mostrar información adicional para dispositivos sin NFC
        Future.delayed(Duration(seconds: 1), () {
          if (mounted && !_isNFCAvailable) {
            _showNoNFCDeviceInfo();
          }
        });
      }
    } catch (e) {
      print('Error inicializando NFC: $e');
      setState(() {
        _isNFCAvailable = false;
        _isConfigured = false;
        
        // Detectar específicamente el error de dispositivo sin NFC
        if (e.toString().contains('not_supported') || e.toString().contains('NFC is not supported')) {
          _statusMessage = 'NFC no disponible en este dispositivo';
          
          // Mostrar información para dispositivos sin NFC
          Future.delayed(Duration(seconds: 1), () {
            if (mounted) {
              _showNoNFCDeviceInfo();
            }
          });
        } else {
          _statusMessage = 'Error inicializando NFC: ${e.toString()}';
        }
      });
    }
    
    setState(() {
      _isInitializing = false;
    });
  }

  Future<void> _makePayment() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    
    if (user == null) {
      _showErrorDialog('Error', 'No se pudo obtener información del usuario');
      return;
    }

    // Verificar compatibilidad antes de intentar el pago
    final compatibility = await NFCService.instance.checkPhoneToPhoneCompatibility();
    
    // Mostrar advertencia si no hay soporte HCE
    if (!compatibility['hce_supported']) {
      final proceed = await _showCompatibilityWarning();
      if (!proceed) return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Acerca tu celular al conductor y mantén la conexión...';
    });

    try {
      final success = await NFCService.instance.transmitPassengerID(user.id);
      
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusMessage = success 
              ? 'Pago enviado exitosamente' 
              : 'Error en el pago';
        });
        
        if (success) {
          _showSuccessDialog(
            '¡Pago Enviado!', 
            'Tu pago ha sido transmitido exitosamente al conductor. Espera la confirmación.'
          );
          
          // Volver al estado listo después de 3 segundos
          Future.delayed(Duration(seconds: 3), () {
            if (mounted) {
              setState(() {
                _statusMessage = 'Listo para pagar';
              });
            }
          });
        } else {
          _showTimeoutErrorDialog();
        }
      }
    } catch (e) {
      print('Error en pago NFC: $e');
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusMessage = 'Error en el pago';
        });
        _showTechnicalErrorDialog(e.toString());
      }
    }
  }

  void _cancelPayment() {
    setState(() {
      _isProcessing = false;
      _statusMessage = 'Pago cancelado';
    });
    
    // Volver al estado inicial después de 2 segundos
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _statusMessage = 'Listo para pagar';
        });
      }
    });
  }

  Future<bool> _showCompatibilityWarning() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text('Limitación Técnica NFC'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '⚠️ Tu dispositivo no soporta emulación completa de tarjetas NFC (HCE).',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[800]),
              ),
              SizedBox(height: 16),
              
              // Explicación técnica expandible
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  '🔧 ¿Por qué no funciona?',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('📱 **Razones Técnicas:**', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        SizedBox(height: 8),
                        Text('• El chip NFC de tu teléfono solo puede LEER tarjetas', style: TextStyle(fontSize: 11)),
                        Text('• La emulación (HCE) requiere hardware específico', style: TextStyle(fontSize: 11)),
                        Text('• Muchos dispositivos no incluyen HCE completo', style: TextStyle(fontSize: 11)),
                        Text('• Los protocolos de comunicación entre teléfonos son complejos', style: TextStyle(fontSize: 11)),
                        SizedBox(height: 8),
                        Text('📋 **Error específico:**', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text('Plugin HCE no implementado en este dispositivo', 
                             style: TextStyle(fontSize: 10, fontFamily: 'monospace', color: Colors.red[600])),
                      ],
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              Text('🚫 **Esto significa que:**', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• La transmisión celular-a-celular fallará'),
              Text('• El conductor no detectará tu teléfono como tarjeta'),
              Text('• El pago probablemente no se completará'),
              
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '💡 **Alternativas funcionales:**',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[800]),
                    ),
                    SizedBox(height: 8),
                    Text('• **Tarjeta NFC física** - 100% garantizado'),
                    Text('• **Efectivo** - Método tradicional confiable'),
                  ],
                ),
              ),
              
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.amber[700], size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '**Recomendación:** Adquiere una tarjeta NFC física del sistema de transporte para pagos instantáneos y confiables.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 16),
              Text(
                '¿Deseas intentar la transmisión de todas formas?',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.orange[800]),
              ),
              Text(
                '(Es probable que falle debido a las limitaciones técnicas)',
                style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Usar Alternativas'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.orange,
              side: BorderSide(color: Colors.orange),
            ),
            child: Text('Intentar de todas formas'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showTimeoutErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.timer_off, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text('Tiempo Agotado'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'No se detectó al conductor después de 30 segundos.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('Posibles causas:'),
              SizedBox(height: 8),
              Text('• El conductor no tiene la app abierta en modo lectura'),
              Text('• Los dispositivos no son compatibles para transmisión'),
              Text('• Interferencia o distancia demasiado grande'),
              Text('• Tu dispositivo no soporta emulación HCE'),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SmartTransitColors.verdePrincipal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '💡 Sugerencias:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text('• Confirma que el conductor esté listo para recibir'),
                    Text('• Acerca más los dispositivos y mantén la conexión'),
                    Text('• Usa una tarjeta NFC física si tienes una'),
                    Text('• Prueba con el pago QR desde el menú principal'),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Entendido'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _makePayment(); // Reintentar
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartTransitColors.verdePrincipal,
              foregroundColor: Colors.white,
            ),
            child: Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  void _showTechnicalErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8),
            Expanded(
              child: Text('Error Técnico'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Se produjo un error técnico durante el proceso de pago.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Detalles técnicos:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    SizedBox(height: 4),
                    Text(
                      error,
                      style: TextStyle(fontSize: 11, fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Text('Posibles soluciones:'),
              SizedBox(height: 8),
              Text('• Reinicia la configuración NFC'),
              Text('• Verifica que NFC esté habilitado en ajustes'),
              Text('• Prueba con una tarjeta NFC física'),
              Text('• Usa el pago QR como alternativa'),
              Text('• Contacta soporte técnico si persiste'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initializeNFC(); // Reinicializar
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartTransitColors.verdePrincipal,
              foregroundColor: Colors.white,
            ),
            child: Text('Reinicializar NFC'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showInstructions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info, color: SmartTransitColors.verdePrincipal),
            SizedBox(width: 8),
            Text('Cómo usar'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pasos para pagar:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 12),
              _buildInstructionStep('1', 'Asegúrate de tener saldo suficiente'),
              _buildInstructionStep('2', 'Presiona el botón "PAGAR"'),
              _buildInstructionStep('3', 'Acerca tu celular al del conductor y mantén la conexión'),
              _buildInstructionStep('4', 'Espera hasta que aparezca la confirmación del pago'),
              _buildInstructionStep('5', 'Si no detecta al conductor, puedes cancelar y reintentar'),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning, color: Colors.orange, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Limitaciones Actuales',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[800]),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'La transmisión entre celulares tiene limitaciones técnicas. Para pagos garantizados, recomendamos usar tarjetas NFC físicas.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SmartTransitColors.verdePrincipal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '💡 El teléfono se mantiene esperando al conductor hasta 30 segundos. Puedes cancelar en cualquier momento.',
                  style: TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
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

  Widget _buildInstructionStep(String number, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: SmartTransitColors.verdePrincipal,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() {
    IconData icon;
    Color color;
    
    if (_isInitializing) {
      icon = Icons.hourglass_empty;
      color = Colors.orange;
    } else if (!_isNFCAvailable) {
      icon = Icons.error;
      color = Colors.red;
    } else if (_isProcessing) {
      icon = Icons.nfc;
      color = Colors.blue;
    } else if (_isConfigured) {
      icon = Icons.check_circle;
      color = Colors.green;
    } else {
      icon = Icons.warning;
      color = Colors.orange;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 64, color: color),
          SizedBox(height: 12),
          Text(
            _statusMessage,
            style: TextStyle(
              color: SmartTransitColors.blanco,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          if (_isProcessing) ...[
            SizedBox(height: 12),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ],
        ],
      ),
    );
  }

  void _showNoNFCDeviceInfo() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue),
            SizedBox(width: 8),
            Expanded(
              child: Text('Dispositivo sin NFC'),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '📱 Tu dispositivo no tiene NFC',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[800]),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Este teléfono no incluye chip NFC en su hardware, por lo que no puede realizar pagos NFC ni leer tarjetas NFC.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 16),
              Text(
                '💳 **Métodos de pago disponibles:**',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              
              _buildPaymentMethodOption(
                icon: Icons.money,
                title: 'Efectivo',
                description: 'Paga directamente al conductor',
                color: Colors.green,
                isRecommended: true,
              ),
              
              _buildPaymentMethodOption(
                icon: Icons.credit_card,
                title: 'Tarjeta NFC física',
                description: 'Adquiere una tarjeta del sistema',
                color: Colors.purple,
              ),
              
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.amber[700], size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '**Tip:** Puedes seguir usando la app para ver líneas, horarios y recargar saldo. Usa las pestañas de abajo para navegar.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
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

  Widget _buildPaymentMethodOption({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    bool isRecommended = false,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: isRecommended 
            ? Border.all(color: color, width: 2)
            : Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    if (isRecommended) ...[
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Recomendado',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Column(
        children: [
          // Header moderno
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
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
                Text(
                  'Pago NFC',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Contenido
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Información del usuario
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: SmartTransitColors.fondoTarjeta.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Usuario: ${user?.name ?? 'N/A'}',
                          style: TextStyle(
                            color: SmartTransitColors.blanco,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Saldo disponible: Bs ${user?.saldo?.toStringAsFixed(2) ?? '0.00'}',
                          style: TextStyle(
                            color: SmartTransitColors.verdeLima,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // Indicador de estado principal
                  _buildStatusIndicator(),

                  SizedBox(height: 30),

                  // Botón principal de pago O botón de cancelar
                  if (_isProcessing) ...[
                    // Botón de cancelar cuando está esperando al conductor
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: OutlinedButton(
                        onPressed: _cancelPayment,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: BorderSide(color: Colors.red, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.cancel, size: 24),
                            SizedBox(width: 12),
                            Text(
                              'CANCELAR PAGO',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    // Botón principal de pago
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: (_isNFCAvailable && _isConfigured && !_isProcessing && !_isInitializing) 
                            ? _makePayment 
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SmartTransitColors.verdePrincipal,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.payment, size: 24),
                            SizedBox(width: 12),
                            Text(
                              'PAGAR',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 16),

                  // Botón de reintentar (solo si hay error)
                  if (!_isInitializing && (!_isNFCAvailable || !_isConfigured)) ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _initializeNFC,
                        icon: Icon(Icons.refresh),
                        label: Text('Reintentar configuración'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SmartTransitColors.verdePrincipal,
                          side: BorderSide(color: SmartTransitColors.verdePrincipal),
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                  ],
                  
                  // Botón de instrucciones
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _showInstructions,
                      icon: Icon(Icons.help_outline),
                      label: Text('Ver instrucciones'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SmartTransitColors.verdePrincipal,
                        side: BorderSide(color: SmartTransitColors.verdePrincipal),
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 12),
                  
                  // Botón de información técnica NFC
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await NFCService.instance.showNFCInfo(context);
                      },
                      icon: Icon(Icons.info_outline),
                      label: Text('Información técnica NFC'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey[600],
                        side: BorderSide(color: Colors.grey[400]!),
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
