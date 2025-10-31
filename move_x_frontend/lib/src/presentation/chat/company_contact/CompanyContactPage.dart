import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
// Update the path below to the correct location of Trip.dart, for example:
import 'package:move_x_frontend/src/models/Trip.dart';
import 'package:move_x_frontend/src/models/EmpresaInfo.dart';
// Update the path below to the correct location of empresa_service.dart, for example:
import 'package:move_x_frontend/src/data/services/empresa_service.dart';

class CompanyContactPage extends StatefulWidget {
  final Trip trip;
  final EmpresaInfo? empresaInfo;

  const CompanyContactPage({Key? key, required this.trip, this.empresaInfo}) : super(key: key);

  @override
  State<CompanyContactPage> createState() => _CompanyContactPageState();
}

class _CompanyContactPageState extends State<CompanyContactPage> {
  final EmpresaService _empresaService = EmpresaService();
  EmpresaInfo? _empresaInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEmpresaInfo();
  }

  Future<void> _loadEmpresaInfo() async {
    setState(() => _isLoading = true);

    try {
      // print('🏢 CompanyContactPage - empresaInfo recibido: ${widget.empresaInfo?.userId}');
      // print('🏢 CompanyContactPage - empresaInfo nombre: ${widget.empresaInfo?.nombreEmpresa}');

      // Verificar si el userId parece correcto (36 caracteres UUID)
      if (widget.empresaInfo != null && widget.empresaInfo!.userId.length == 36) {
        final empresaInfo = await _empresaService.getEmpresaInfo(widget.empresaInfo!.userId);

        setState(() {
          _empresaInfo = empresaInfo;
          _isLoading = false;
        });
      } else {
        // print('⚠️  CompanyContactPage - userId parece incorrecto, usando empresaInfo proporcionado');
        // Usar el empresaInfo proporcionado directamente si el userId parece incorrecto
        setState(() {
          _empresaInfo = widget.empresaInfo;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ CompanyContactPage - Error al obtener empresa info: $e');
      // En caso de error, usar el empresaInfo proporcionado
      setState(() {
        _empresaInfo = widget.empresaInfo;
        _isLoading = false;
      });
    }
  }

  Future<void> _launchPhone(String phone) async {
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

  Future<void> _launchEmail(String email) async {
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

  void _openChat() {

    Navigator.pushNamed(
      context,
      'chat',
      arguments: {
        'trip': widget.trip,
        'empresaInfo': _empresaInfo,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0d47a1),
        elevation: 0,
        title: const Text(
          'Información de Contacto',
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
          : _empresaInfo == null
              ? const Center(child: Text('No se pudo cargar la información'))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header con logo y nombre
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0d47a1),
                        ),
                        child: Column(
                          children: [
                            // Logo de la empresa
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
                              child: _empresaInfo!.logoUrl.isNotEmpty
                                  ? ClipOval(
                                      child: Image.network(
                                        _empresaInfo!.logoUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.business,
                                            size: 50,
                                            color: Color(0xFF0d47a1),
                                          );
                                        },
                                      ),
                                    )
                                  : const Icon(
                                      Icons.business,
                                      size: 50,
                                      color: Color(0xFF0d47a1),
                                    ),
                            ),
                            const SizedBox(height: 16),
                            // Nombre de la empresa
                            Text(
                              _empresaInfo!.nombreEmpresa,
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
                                  _empresaInfo!.calificacion.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  '(${_empresaInfo!.totalViajes} viajes)',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                if (_empresaInfo!.verificado) ...[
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
                            _buildContactItem(
                              icon: Icons.phone,
                              title: 'Teléfono',
                              content: _empresaInfo!.contacto.celular,
                              onTap: () => _launchPhone(_empresaInfo!.contacto.celular),
                            ),
                            const Divider(height: 24),

                            // Email
                            _buildContactItem(
                              icon: Icons.email,
                              title: 'Email',
                              content: _empresaInfo!.contacto.email,
                              onTap: () => _launchEmail(_empresaInfo!.contacto.email),
                            ),
                            const Divider(height: 24),

                            // Dirección
                            _buildContactItem(
                              icon: Icons.location_on,
                              title: 'Dirección',
                              content: _empresaInfo!.contacto.direccion,
                            ),
                            const Divider(height: 24),

                            // Representante Legal
                            _buildContactItem(
                              icon: Icons.person,
                              title: 'Representante Legal',
                              content: _empresaInfo!.contacto.nombreRepresentanteLegal,
                            ),
                            const SizedBox(height: 24),

                            // Información adicional
                            const Text(
                              'Información de la Empresa',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0d47a1),
                              ),
                            ),
                            const SizedBox(height: 16),

                            _buildInfoRow('Razón Social', _empresaInfo!.razonSocial),
                            const SizedBox(height: 12),
                            _buildInfoRow('NIT', _empresaInfo!.nit),
                            const SizedBox(height: 12),
                            _buildInfoRow('Tipo de Sociedad', _empresaInfo!.tipoSociedad),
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
    String? subtitle,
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
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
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
