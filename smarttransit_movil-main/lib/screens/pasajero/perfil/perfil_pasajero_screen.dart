// lib/screens/pasajero/perfil/perfil_pasajero_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarttransit/providers/auth_provider.dart';
import 'package:smarttransit/theme/theme.dart';
import 'package:smarttransit/config/app_config.dart';
import 'package:smarttransit/screens/pasajero/perfil/editar_perfil_screen.dart';

class PerfilPasajeroScreen extends StatefulWidget {
  const PerfilPasajeroScreen({super.key});

  @override
  State<PerfilPasajeroScreen> createState() => _PerfilPasajeroScreenState();
}

class _PerfilPasajeroScreenState extends State<PerfilPasajeroScreen> {
  bool _isRefreshing = false;

  Future<void> _refreshProfile() async {
    setState(() => _isRefreshing = true);
    try {
      await Provider.of<AuthProvider>(context, listen: false).fetchProfile();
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
              child: CircularProgressIndicator(
                color: SmartTransitColors.verdePrincipal,
              ),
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
                          child: Icon(
                            _getAvatarIcon(user.sexo),
                            size: 36,
                            color: Colors.white,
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: SmartTransitColors.verdePrincipal,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'PASAJERO',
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

                  // Información de saldo
                  _buildSaldoSection(user.saldo ?? 0),

                  const SizedBox(height: 20),

                  // Información personal
                  _buildSection('Información Personal', [
                    _buildInfoTile('Email', user.email),
                    _buildInfoTile('Sexo', _getSexoString(user.sexo)),
                  ]),

                  const SizedBox(height: 20),

                  // Información de estudiante
                  _buildEstudianteSection(user),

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

  IconData _getAvatarIcon(String? sexo) {
    if (sexo == "M") return Icons.male;
    if (sexo == "F") return Icons.female;
    return Icons.person;
  }

  String _getSexoString(String? sexo) {
    if (sexo == "M") return "Masculino";
    if (sexo == "F") return "Femenino";
    return "No especificado";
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

  Widget _buildSaldoSection(double saldo) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SmartTransitColors.verdePrincipal.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SmartTransitColors.verdePrincipal, width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SmartTransitColors.verdePrincipal,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.monetization_on,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mi Saldo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: SmartTransitColors.blanco,
                  ),
                ),
                Text(
                  '${saldo.toStringAsFixed(2)} Bs',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: SmartTransitColors.verdePrincipal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Disponible para viajes',
                  style: TextStyle(
                    fontSize: 12,
                    color: SmartTransitColors.blanco.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstudianteSection(dynamic user) {
    final isEstudiante = user.isEstudiante ?? false;
    final verificacion = user.verificacionEstudiante;

    String statusText = "No solicitada";
    Color statusColor = Colors.grey;

    if (verificacion != null) {
      // Compatibilidad con int (1/0) desde MySQL desplegado y bool (true/false) desde local
      final isPending =
          (verificacion['isPending'] == 1 || verificacion['isPending'] == true);
      final isApproved =
          (verificacion['isApproved'] == 1 ||
          verificacion['isApproved'] == true);

      print('🎓 [PERFIL] Debug verificación:');
      print(
        '🎓 [PERFIL] isPending raw: ${verificacion['isPending']} (${verificacion['isPending'].runtimeType})',
      );
      print(
        '🎓 [PERFIL] isApproved raw: ${verificacion['isApproved']} (${verificacion['isApproved'].runtimeType})',
      );
      print('🎓 [PERFIL] isPending convertido: $isPending');
      print('🎓 [PERFIL] isApproved convertido: $isApproved');

      if (isPending && !isApproved) {
        statusText = "Pendiente";
        statusColor = Colors.orange;
        print('🎓 [PERFIL] Estado determinado: PENDIENTE');
      } else if (!isPending && isApproved) {
        statusText = "Aprobada";
        statusColor = SmartTransitColors.verdePrincipal;
        print('🎓 [PERFIL] Estado determinado: APROBADA');
      } else if (!isPending && !isApproved) {
        statusText = "Rechazada";
        statusColor = Colors.red;
        print('🎓 [PERFIL] Estado determinado: RECHAZADA');
      }
    }

    return _buildSection('Información de Estudiante', [
      Row(
        children: [
          Icon(Icons.school, color: SmartTransitColors.verdeLima, size: 20),
          const SizedBox(width: 8),
          const Text(
            'Estudiante:',
            style: TextStyle(
              color: SmartTransitColors.verdeLima,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isEstudiante ? 'Sí' : 'No',
            style: const TextStyle(
              color: SmartTransitColors.blanco,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          if (!isEstudiante)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/verificacion');
              },
              icon: const Icon(Icons.check_circle_outline, size: 16),
              label: const Text('Solicitar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SmartTransitColors.verdeLima,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
        ],
      ),

      if (verificacion != null) ...[
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.info_outline, color: statusColor, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Estado:',
              style: TextStyle(
                color: SmartTransitColors.verdeLima,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        // Mostrar foto de verificación si existe
        if (verificacion['fotoComprobante'] != null ||
            user.fotoCarnet != null) ...[
          const SizedBox(height: 16),
          _buildVerificationPhoto(verificacion, user),
        ],
      ],
    ]);
  }

  Widget _buildVerificationPhoto(
    Map<String, dynamic>? verificacion,
    dynamic user,
  ) {
    String? fotoUrl;
    if (verificacion?['fotoComprobante'] != null) {
      fotoUrl =
          "${AppConfig.apiBaseUrl.replaceFirst('/api', '')}/storage/${verificacion?['fotoComprobante']}";
    } else if (user?.fotoCarnet != null) {
      fotoUrl =
          "${AppConfig.apiBaseUrl.replaceFirst('/api', '')}/storage/${user?.fotoCarnet}";
    }

    if (fotoUrl == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comprobante de Estudiante:',
          style: TextStyle(
            color: SmartTransitColors.verdeLima,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            color: SmartTransitColors.verdeSecundario.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: SmartTransitColors.verdeSecundario.withOpacity(0.3),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.network(
              fotoUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(
                    color: SmartTransitColors.verdePrincipal,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 32, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        'Error al cargar imagen',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isRefreshing
                ? null
                : () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EditarPerfilScreen()),
                    );
                    if (result == true) {
                      await _refreshProfile();
                    }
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
            onPressed: _isRefreshing
                ? null
                : () async {
                    final authProvider = Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    );
                    await authProvider.logout();
                    if (mounted) {
                      Navigator.of(
                        context,
                      ).pushNamedAndRemoveUntil('/', (route) => false);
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
