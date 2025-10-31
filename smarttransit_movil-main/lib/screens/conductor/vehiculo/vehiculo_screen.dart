import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/conductor_provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:smarttransit/config/app_config.dart';

class VehiculoScreen extends StatefulWidget {
  const VehiculoScreen({super.key});

  @override
  State<VehiculoScreen> createState() => _VehiculoScreenState();
}

class _VehiculoScreenState extends State<VehiculoScreen> {
  bool _isRefreshing = false;

  Future<void> _refreshData() async {
    setState(() => _isRefreshing = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.fetchProfile();
      
      // Actualizar datos del conductor después del refresh
      final user = authProvider.user;
      if (user != null && user.isConductor) {
        Provider.of<ConductorProvider>(context, listen: false).loadFromUser(user);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar datos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isRefreshing = false);
    }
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
            //padding: const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 20),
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
            child: const Column(
              children: [
                Text(
                  'Mi Vehículo',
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
            child: Consumer<ConductorProvider>(
              builder: (context, conductorProvider, _) {
                final vehiculo = conductorProvider.vehiculo;
          
                print('🚗 [VehiculoScreen] Vehículo: ${vehiculo?.placa ?? 'null'}');
                print('📊 [VehiculoScreen] Provider tiene vehículo: ${conductorProvider.hasVehiculo}');
          
                return RefreshIndicator(
                  onRefresh: _refreshData,
                  color: SmartTransitColors.verdePrincipal,
                  backgroundColor: SmartTransitColors.verdeInput,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Información del vehículo
                        if (vehiculo == null)
                          _buildNoVehicleState()
                        else
                          _buildVehicleCard(vehiculo),
                        
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoVehicleState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeInput.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: SmartTransitColors.verdeInput.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.directions_bus_outlined,
              size: 64,
              color: SmartTransitColors.verdeInput.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sin vehículo asignado',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: SmartTransitColors.blanco,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Contacta con tu gerente para que te asigne un vehículo.',
              style: TextStyle(
                fontSize: 14,
                color: SmartTransitColors.verdeLima.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isRefreshing ? null : _refreshData,
              icon: _isRefreshing 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh),
              label: Text(_isRefreshing ? 'Actualizando...' : 'Actualizar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SmartTransitColors.verdePrincipal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleCard(vehiculo) {
    final placa = vehiculo.placa ?? 'Sin placa';
    final modelo = vehiculo.modelo ?? 'Sin modelo';
    final anio = vehiculo.anio?.toString() ?? 'Sin año';
    final estado = vehiculo.estado ?? 'Desconocido';
    final color = vehiculo.color ?? 'Sin color';
    final isActive = vehiculo.canUse;
    final lineaNumero = vehiculo.lineaNumero ?? 'Sin línea';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header principal del vehículo
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: SmartTransitColors.verdeInput.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? SmartTransitColors.verdePrincipal : Colors.orange,
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header del vehículo
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isActive ? SmartTransitColors.verdePrincipal : Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.directions_bus,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          placa,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: SmartTransitColors.blanco,
                          ),
                        ),
                        Text(
                          modelo,
                          style: TextStyle(
                            fontSize: 18,
                            color: SmartTransitColors.verdeLima.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive ? SmartTransitColors.verdePrincipal : Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      estado.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Información básica
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem('Año', anio, Icons.calendar_today),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDetailItem('Color', color, Icons.palette),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Línea asignada
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem('Línea', lineaNumero, Icons.timeline),
                  ),
                ],
              ),
              
              if (!isActive) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Este vehículo no está disponible para uso. Contacta con tu gerente.',
                          style: TextStyle(
                            color: Colors.orange.withOpacity(0.9),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Fotos del vehículo
        _buildVehiclePhotos(vehiculo),
      ],
    );
  }

  Widget _buildVehiclePhotos(vehiculo) {
    final fotoPlaca = vehiculo.fotoPlaca;
    final fotoFrontalLateral = vehiculo.fotoFrontalLateral;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeInput.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: SmartTransitColors.verdeInput.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fotos del Vehículo',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: SmartTransitColors.blanco,
            ),
          ),
          const SizedBox(height: 16),
          
          // Foto de la placa
          _buildPhotoSection('Foto de la Placa', fotoPlaca, Icons.document_scanner),
          
          const SizedBox(height: 16),
          
          // Foto frontal lateral
          _buildPhotoSection('Foto Frontal Lateral', fotoFrontalLateral, Icons.photo_camera),
        ],
      ),
    );
  }

  Widget _buildPhotoSection(String title, String? photoUrl, IconData icon) {
    // Construir URL completa si photoUrl no es null
    String? fullPhotoUrl;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      // Si ya es una URL completa, la usamos tal como está
      if (photoUrl.startsWith('http')) {
        fullPhotoUrl = photoUrl;
      } else {
        // Si no, construimos la URL completa como en perfil_pasajero_screen.dart
        fullPhotoUrl = "${AppConfig.apiBaseUrl.replaceFirst('/api', '')}/storage/$photoUrl";
      }
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: SmartTransitColors.verdeLima, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: SmartTransitColors.verdeLima,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: SmartTransitColors.verdeSecundario.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
            ),
          ),
          child: fullPhotoUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.network(
                  fullPhotoUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                          : null,
                        color: SmartTransitColors.verdePrincipal,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print('🚨 Error cargando imagen: $error');
                    print('📷 URL intentada: $fullPhotoUrl');
                    return _buildPhotoPlaceholder(icon, 'Error al cargar la imagen');
                  },
                ),
              )
            : _buildPhotoPlaceholder(icon, 'No disponible'),
        ),
      ],
    );
  }

  Widget _buildPhotoPlaceholder(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 48,
            color: SmartTransitColors.verdeSecundario.withOpacity(0.5),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              color: SmartTransitColors.verdeSecundario.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeSecundario.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: SmartTransitColors.verdeLima, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: SmartTransitColors.blanco,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: SmartTransitColors.verdeLima.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
