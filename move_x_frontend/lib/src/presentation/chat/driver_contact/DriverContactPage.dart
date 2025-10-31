import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:move_x_frontend/src/models/Driver.dart';
import 'package:move_x_frontend/src/data/services/conductor_service.dart';
import 'package:move_x_frontend/src/config/api_config.dart';

class DriverContactPage extends StatefulWidget {
  final String conductorId;
  final String? conductorNombre;

  const DriverContactPage({
    Key? key,
    required this.conductorId,
    this.conductorNombre,
  }) : super(key: key);

  @override
  State<DriverContactPage> createState() => _DriverContactPageState();
}

class _DriverContactPageState extends State<DriverContactPage> {
  final ConductorService _conductorService = ConductorService();
  Driver? _conductorInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConductorInfo();
  }

  Future<void> _loadConductorInfo() async {
    setState(() => _isLoading = true);

    try {
      print('🔍 Cargando información del conductor: ${widget.conductorId}');

      final conductorInfo = await _conductorService.getConductorInfo(widget.conductorId);

      setState(() {
        _conductorInfo = conductorInfo;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error al obtener conductor info: $e');

      // Si hay error, crear un Driver básico con la info que tenemos
      setState(() {
        _conductorInfo = Driver(
          id: widget.conductorId,
          userId: widget.conductorId,
          nombreCompleto: widget.conductorNombre ?? 'Conductor',
          nombres: widget.conductorNombre ?? 'Conductor',
          apellidos: '',
        );
        _isLoading = false;
      });
    }
  }

  Future<void> _launchPhone(String? phone) async {
    if (phone == null || phone.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Número de teléfono no disponible')),
        );
      }
      return;
    }

    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el teléfono')),
        );
      }
    }
  }

  Future<void> _launchEmail(String? email) async {
    if (email == null || email.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Correo electrónico no disponible')),
        );
      }
      return;
    }

    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir el correo')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0d47a1),
        elevation: 0,
        title: const Text(
          'Información del Conductor',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _conductorInfo == null
              ? const Center(child: Text('No se pudo cargar la información'))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header con foto y nombre
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0d47a1),
                        ),
                        child: Column(
                          children: [
                            // Foto del conductor
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: _conductorInfo!.fotoPerfil.isNotEmpty &&
                                      !_conductorInfo!.fotoPerfil.contains('default')
                                  ? ClipOval(
                                      child: Image.network(
                                        '${ApiConfig.baseUrl}${_conductorInfo!.fotoPerfil}',
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.person,
                                            size: 50,
                                            color: Color(0xFF0d47a1),
                                          );
                                        },
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person,
                                      size: 50,
                                      color: Color(0xFF0d47a1),
                                    ),
                            ),
                            const SizedBox(height: 16),
                            // Nombre del conductor
                            Text(
                              _conductorInfo!.nombreCompleto,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            // Calificación y viajes
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  _conductorInfo!.calificacion.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  '(${_conductorInfo!.totalViajes} viajes)',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                if (_conductorInfo!.verificado) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.verified,
                                    color: Colors.lightBlueAccent,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Información de contacto
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Información de Contacto',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0d47a1),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Teléfono
                            if (_conductorInfo!.telefono != null && _conductorInfo!.telefono!.isNotEmpty)
                              _buildContactItem(
                                icon: Icons.phone,
                                title: 'Teléfono',
                                content: _conductorInfo!.telefono!,
                                onTap: () => _launchPhone(_conductorInfo!.telefono),
                              ),

                            if (_conductorInfo!.telefono != null && _conductorInfo!.telefono!.isNotEmpty)
                              const Divider(height: 24),

                            // Email
                            if (_conductorInfo!.email != null && _conductorInfo!.email!.isNotEmpty)
                              _buildContactItem(
                                icon: Icons.email,
                                title: 'Email',
                                content: _conductorInfo!.email!,
                                onTap: () => _launchEmail(_conductorInfo!.email),
                              ),

                            if (_conductorInfo!.email != null && _conductorInfo!.email!.isNotEmpty)
                              const Divider(height: 24),

                            // Si no hay contacto disponible
                            if ((_conductorInfo!.telefono == null || _conductorInfo!.telefono!.isEmpty) &&
                                (_conductorInfo!.email == null || _conductorInfo!.email!.isEmpty))
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Text(
                                  'Información de contacto no disponible',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ),

                            const SizedBox(height: 24),

                            // Información profesional
                            const Text(
                              'Información Profesional',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0d47a1),
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (_conductorInfo!.licencia != null && _conductorInfo!.licencia!.isNotEmpty)
                              _buildInfoRow('Licencia', _conductorInfo!.licencia!),

                            if (_conductorInfo!.licencia != null && _conductorInfo!.licencia!.isNotEmpty)
                              const SizedBox(height: 12),

                            if (_conductorInfo!.experiencia != null && _conductorInfo!.experiencia!.isNotEmpty)
                              _buildInfoRow('Experiencia', '${_conductorInfo!.experiencia} años'),

                            if (_conductorInfo!.experiencia != null && _conductorInfo!.experiencia!.isNotEmpty)
                              const SizedBox(height: 12),

                            if (_conductorInfo!.tipoVehiculo != null && _conductorInfo!.tipoVehiculo!.isNotEmpty)
                              _buildInfoRow('Tipo de Vehículo', _conductorInfo!.tipoVehiculo!),

                            if (_conductorInfo!.tipoVehiculo != null && _conductorInfo!.tipoVehiculo!.isNotEmpty)
                              const SizedBox(height: 12),

                            if (_conductorInfo!.placaVehiculo != null && _conductorInfo!.placaVehiculo!.isNotEmpty)
                              _buildInfoRow('Placa', _conductorInfo!.placaVehiculo!),

                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String content,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0d47a1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF0d47a1), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
