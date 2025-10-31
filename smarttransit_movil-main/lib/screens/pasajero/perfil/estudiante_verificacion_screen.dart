//  File 'package:smarttransit/screens/pasajero/perfil/estudiante_verificacion_screen.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/services/api_service.dart';
import 'package:smarttransit/theme/theme.dart';

class EstudianteVerificacionScreen extends StatefulWidget {
  const EstudianteVerificacionScreen({super.key});

  @override
  State<EstudianteVerificacionScreen> createState() =>
      _EstudianteVerificacionScreenState();
}

class _EstudianteVerificacionScreenState
    extends State<EstudianteVerificacionScreen> {
  File? _comprobanteFile;
  bool _loading = false;
  String? _error;
  String? _successMsg;

  Future<void> pickImage({required ImageSource source}) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _comprobanteFile = File(picked.path);
        _error = null;
      });
    }
  }

  void showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: SmartTransitColors.verdeFondo,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Seleccionar imagen',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: SmartTransitColors.blanco,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildImageSourceButton(
                    icon: Icons.camera_alt,
                    label: 'Cámara',
                    onTap: () {
                      Navigator.pop(context);
                      pickImage(source: ImageSource.camera);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageSourceButton(
                    icon: Icons.photo_library,
                    label: 'Galería',
                    onTap: () {
                      Navigator.pop(context);
                      pickImage(source: ImageSource.gallery);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSourceButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: SmartTransitColors.verdeLima,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: SmartTransitColors.blanco,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> enviarSolicitud() async {
    if (_comprobanteFile == null) {
      setState(() => _error = "Debes seleccionar una foto del comprobante");
      return;
    }
    
    setState(() {
      _loading = true;
      _error = null;
      _successMsg = null;
    });
    
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final token = auth.token!;
      
      print('🎓 Iniciando solicitud de verificación estudiantil...');
      print('🎓 Token disponible: ${token.substring(0, 20)}...');
      print('🎓 Archivo seleccionado: ${_comprobanteFile!.path}');
      
      await ApiService.solicitarVerificacionEstudiante(
          token: token, fotoFile: _comprobanteFile!);
      
      setState(() {
        _successMsg = "¡Solicitud enviada! Pronto recibirás una respuesta.";
        _comprobanteFile = null;
      });
      
      print('🎓 Solicitud enviada exitosamente, actualizando perfil...');
      // Actualiza estado en perfil
      await auth.fetchProfile();
      print('🎓 Perfil actualizado exitosamente');
      
    } catch (e) {
      print('🚨 Error en solicitud estudiante: $e');
      setState(() => _error = e.toString().replaceFirst("Exception:", "").trim());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final verif = user?.verificacionEstudiante;
    
    // DEBUG: Agregar prints para ver qué datos llegan
    print('🐛 DEBUG - Usuario ID: ${user?.id}');
    print('🐛 DEBUG - Verificación raw: $verif');
    if (verif != null) {
      print('🐛 DEBUG - isPending: ${verif['isPending']} (tipo: ${verif['isPending'].runtimeType})');
      print('🐛 DEBUG - isApproved: ${verif['isApproved']} (tipo: ${verif['isApproved'].runtimeType})');
    }
    
    // Lógica corregida para determinar el estado
    // Los valores vienen como int desde MySQL: 1 = true, 0 = false
    String status;
    if (verif == null) {
      status = "No solicitada";
      print('🐛 DEBUG - Status: $status (verif es null)');
    } else {
      // Convertir valores int/bool a bool para comparación
      final isPending = (verif['isPending'] == 1 || verif['isPending'] == true);
      final isApproved = (verif['isApproved'] == 1 || verif['isApproved'] == true);
      
      print('🐛 DEBUG - isPending convertido: $isPending, isApproved convertido: $isApproved');
      
      if (isPending && !isApproved) {
        status = "Pendiente";
        print('🐛 DEBUG - Status: $status (pendiente de revisión)');
      } else if (!isPending && isApproved) {
        status = "Aprobada";
        print('🐛 DEBUG - Status: $status (verificación aprobada)');
      } else if (!isPending && !isApproved) {
        status = "Rechazada";
        print('🐛 DEBUG - Status: $status (verificación rechazada)');
      } else {
        // Caso fallback
        status = "Estado desconocido";
        print('🐛 DEBUG - Status: $status - isPending: ${verif['isPending']}, isApproved: ${verif['isApproved']}');
      }
    }
    final observacion = verif?['observacion'];

    return Scaffold(
      backgroundColor: SmartTransitColors.verdeFondo,
      body: Column(
        children: [
          // Header moderno
          Container(
            //padding: const EdgeInsets.all(20),
            padding: const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  SmartTransitColors.verdePrincipal,
                  SmartTransitColors.verdeSecundario,
                ],
              ),
              borderRadius: const BorderRadius.only(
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
                        'Verificación de estudiante',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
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
                  // Header
                  _buildHeader(),
                  const SizedBox(height: 24),
                  
                  // Estado actual
                  _buildStatusSection(status, verif, observacion),
          const SizedBox(height: 24),
          
          // Imagen actual si existe
          if (verif?['fotoComprobante'] != null) ...[
            _buildCurrentImageSection(verif!['fotoComprobante']),
            const SizedBox(height: 24),
          ],
          
          // Formulario para nueva solicitud o rechazo
          if (status == "No solicitada" || status == "Rechazada") ...[
            _buildUploadSection(),
            const SizedBox(height: 24),
          ],
          
          // Mensajes de éxito o error
          if (_error != null || _successMsg != null) ...[
            _buildMessageSection(),
            const SizedBox(height: 24),
          ],
          
          // Botones de acción
          _buildActionButtons(status),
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
            child: const Icon(
              Icons.school,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verificación de estudiante',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Obtén descuentos especiales',
                  style: TextStyle(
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

  Widget _buildStatusSection(String status, Map<String, dynamic>? verif, String? observacion) {
    Color statusColor = _getStatusColor(status);
    IconData statusIcon = _getStatusIcon(status);
    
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
              Icon(
                statusIcon,
                color: statusColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Estado de verificación',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: SmartTransitColors.blanco,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          if (observacion != null && observacion.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Observaciones:',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          observacion,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCurrentImageSection(String fotoComprobante) {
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
                Icons.image,
                color: SmartTransitColors.verdeLima,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Comprobante enviado',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: SmartTransitColors.blanco,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              "${ApiService.baseUrl.replaceFirst('/api', '')}/storage/$fotoComprobante",
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.white54, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'Error al cargar imagen',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadSection() {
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
                Icons.upload_file,
                color: SmartTransitColors.verdeLima,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Subir comprobante',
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
            'Selecciona una foto legible de tu carnet estudiantil o comprobante de matrícula',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _loading ? null : showImageSourceDialog,
            child: Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: _comprobanteFile == null
                    ? Colors.white.withOpacity(0.05)
                    : SmartTransitColors.verdePrincipal.withOpacity(0.1),
                border: Border.all(
                  color: _comprobanteFile == null
                      ? Colors.white.withOpacity(0.3)
                      : SmartTransitColors.verdeLima,
                  width: 2,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _comprobanteFile == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 48,
                          color: Colors.white.withOpacity(0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Toca para seleccionar imagen',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cámara o galería',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        _comprobanteFile!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (_error != null ? Colors.red : Colors.green).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (_error != null ? Colors.red : Colors.green).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _error != null ? Icons.error_outline : Icons.check_circle_outline,
            color: _error != null ? Colors.red : Colors.green,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error ?? _successMsg ?? '',
              style: TextStyle(
                color: _error != null ? Colors.red : Colors.green,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(String status) {
    return Column(
      children: [
        if (status == "No solicitada" || status == "Rechazada") ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : enviarSolicitud,
              icon: _loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send, size: 18),
              label: Text(_loading ? 'Enviando...' : 'Enviar solicitud'),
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
          const SizedBox(height: 16),
        ],
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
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
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Aprobada":
        return Colors.green;
      case "Pendiente":
        return Colors.amber[700]!;
      case "Rechazada":
        return Colors.red[700]!;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case "Aprobada":
        return Icons.check_circle;
      case "Pendiente":
        return Icons.access_time;
      case "Rechazada":
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }
}
