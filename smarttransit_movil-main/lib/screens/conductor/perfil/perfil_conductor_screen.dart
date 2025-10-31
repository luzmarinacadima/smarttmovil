import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/theme/theme.dart';

class PerfilConductorScreen extends StatefulWidget {
  const PerfilConductorScreen({super.key});

  @override
  State<PerfilConductorScreen> createState() => _PerfilConductorScreenState();
}

class _PerfilConductorScreenState extends State<PerfilConductorScreen> {
  bool _isRefreshing = false;

  Future<void> _refreshProfile() async {
    setState(() => _isRefreshing = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.fetchProfile();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al actualizar perfil: $e'),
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
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.user;
          
          if (user == null) {
            return const Center(
              child: CircularProgressIndicator(color: SmartTransitColors.verdePrincipal),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshProfile,
            color: SmartTransitColors.verdePrincipal,
            backgroundColor: SmartTransitColors.verdeInput,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header con foto de perfil
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: SmartTransitColors.verdePrincipal,
                          child: Text(
                            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'C',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: SmartTransitColors.blanco,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: SmartTransitColors.verdePrincipal,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'CONDUCTOR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Información personal
                  _buildSection(
                    'Información Personal',
                    [
                      _buildInfoTile('Email', user.email),
                      _buildInfoTile('Cédula', user.ci ?? 'No registrada'),
                      _buildInfoTile('Licencia', user.nroLicencia ?? 'No registrada'),
                      if (user.asociacionNombre != null)
                        _buildInfoTile('Asociación', user.asociacionNombre!),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Información de vehículos
                  _buildVehicleSection(user.vehiculo),
                  
                  const SizedBox(height: 20),
                  
                  // Información de línea y rutas
                  _buildLineaAndRoutesSection(user.linea),
                  
                  const SizedBox(height: 30),
                  
                  // Botones de acción
                  _buildActionButtons(),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeInput.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: SmartTransitColors.blanco,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: SmartTransitColors.verdeLima,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: SmartTransitColors.blanco,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleSection(Map<String, dynamic>? vehiculo) {
    return _buildSection(
      'Vehículo Asignado',
      vehiculo == null 
        ? [
            const Text(
              'No tienes vehículo asignado',
              style: TextStyle(
                color: SmartTransitColors.verdeLima,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ]
        : [_buildVehicleTile(vehiculo)],
    );
  }

  Widget _buildVehicleTile(Map<String, dynamic> vehiculo) {
    final placa = vehiculo['placa']?.toString() ?? 'Sin placa';
    final modelo = vehiculo['modelo']?.toString() ?? 'Sin modelo';
    final anio = vehiculo['anio']?.toString() ?? '';
    final color = vehiculo['color']?.toString() ?? '';
    final lineaNumero = vehiculo['linea_numero']?.toString() ?? '';
    final puedeUsarse = vehiculo['puedeUsarse'] ?? false;
    final estado = vehiculo['estado']?.toString() ?? 'Desconocido';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: puedeUsarse ? SmartTransitColors.verdePrincipal : Colors.orange,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.directions_bus,
            color: puedeUsarse ? SmartTransitColors.verdePrincipal : Colors.orange,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  placa,
                  style: const TextStyle(
                    color: SmartTransitColors.blanco,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (modelo.isNotEmpty)
                  Text(
                    '$modelo${anio.isNotEmpty ? ' ($anio)' : ''}',
                    style: const TextStyle(
                      color: SmartTransitColors.verdeLima,
                      fontSize: 14,
                    ),
                  ),
                if (color.isNotEmpty)
                  Text(
                    'Color: $color',
                    style: const TextStyle(
                      color: SmartTransitColors.verdeLima,
                      fontSize: 12,
                    ),
                  ),
                if (lineaNumero.isNotEmpty)
                  Text(
                    'Línea: $lineaNumero',
                    style: const TextStyle(
                      color: SmartTransitColors.verdeLima,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: puedeUsarse ? SmartTransitColors.verdePrincipal : Colors.orange,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              estado.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineaAndRoutesSection(Map<String, dynamic>? linea) {
    if (linea == null) {
      return _buildSection(
        'Línea y Rutas',
        [
          const Text(
            'No hay línea asignada',
            style: TextStyle(
              color: SmartTransitColors.verdeLima,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    final numeroLinea = linea['numero']?.toString() ?? 'Sin número';
    final horaInicio = linea['horaInicio']?.toString() ?? '';
    final horaFin = linea['horaFin']?.toString() ?? '';
    final rutas = linea['rutas'] as List<dynamic>? ?? [];

    return _buildSection(
      'Línea y Rutas Asignadas',
      [
        // Información de la línea
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SmartTransitColors.verdePrincipal.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: SmartTransitColors.verdePrincipal,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.timeline,
                color: SmartTransitColors.verdePrincipal,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      numeroLinea,
                      style: const TextStyle(
                        color: SmartTransitColors.blanco,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (horaInicio.isNotEmpty && horaFin.isNotEmpty)
                      Text(
                        'Horario: $horaInicio - $horaFin',
                        style: const TextStyle(
                          color: SmartTransitColors.verdeLima,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // Rutas de la línea
        if (rutas.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Esta línea no tiene rutas asignadas',
              style: TextStyle(
                color: SmartTransitColors.verdeLima,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          ...rutas.map((ruta) => _buildRouteTile(ruta, numeroLinea)),
      ],
    );
  }

  Widget _buildRouteTile(Map<String, dynamic> ruta, String numeroLinea) {
    final descripcion = ruta['descripcion']?.toString() ?? 'Sin descripción';
    final sentido = ruta['sentido']?.toString() ?? '';
    final frecuencia = ruta['frecuencia']?.toString() ?? '';
    final duracionRecorrido = ruta['duracionRecorrido']?.toString() ?? '';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: SmartTransitColors.verdePrincipal,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.route,
            color: SmartTransitColors.verdePrincipal,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$numeroLinea - $descripcion',
                  style: const TextStyle(
                    color: SmartTransitColors.blanco,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (sentido.isNotEmpty)
                  Text(
                    'Sentido: $sentido',
                    style: const TextStyle(
                      color: SmartTransitColors.verdeLima,
                      fontSize: 14,
                    ),
                  ),
                if (frecuencia.isNotEmpty)
                  Text(
                    'Frecuencia: $frecuencia min',
                    style: const TextStyle(
                      color: SmartTransitColors.verdeLima,
                      fontSize: 12,
                    ),
                  ),
                if (duracionRecorrido.isNotEmpty)
                  Text(
                    'Duración: $duracionRecorrido min',
                    style: const TextStyle(
                      color: SmartTransitColors.verdeLima,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: SmartTransitColors.verdePrincipal,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'ACTIVA',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isRefreshing ? null : () {
              // TODO: Implementar edición de perfil
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Función en desarrollo')),
              );
            },
            icon: const Icon(Icons.edit),
            label: const Text('Editar Perfil'),
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartTransitColors.verdePrincipal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isRefreshing ? null : () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar Sesión'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
