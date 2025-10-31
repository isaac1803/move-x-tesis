import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/models/Trip.dart';
import 'package:move_x_frontend/src/models/EmpresaInfo.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultButton.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';


class TripDetailsContent extends StatelessWidget {
  final Trip trip;
  final EmpresaInfo? empresaInfo;

  const TripDetailsContent({super.key, required this.trip, this.empresaInfo});

    String _formatearPrecio(String precio) {
      try {
        String precioSinDecimales = precio.split('.')[0]; 

        // Convertir a número
        if (precioSinDecimales.isEmpty) return 'COP 0';

        int valorNumerico = int.parse(precioSinDecimales);

        // Formatear con separador de miles (punto)
        String formatted = valorNumerico.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );

        return 'COP $formatted,00';
      } catch (e) {
        return 'COP $precio'; // Devolver el valor original si hay error
      }
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Contenido con scroll
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Empresa
                  _buildCompanySection(),
                  
                  // Descripción
                  _buildDescriptionSection(),
                  
                  // Requisitos del vehículo
                  _buildVehicleRequirementsSection(),
                  
                  // Información adicional
                  _buildAdditionalInfoSection(),
                  
                  SizedBox(height: 80), // Espacio para el botón
                ],
              ),
            ),
          ),
          
          // Botón de contactar
          _buildContactButton(context),
        ],
      ),
    );
  }


  Widget _buildCompanySection() {
    // Determinar si hay logo válido
    final hasValidLogo = trip.logo != null && 
                         trip.logo!.trim().isNotEmpty &&
                         trip.logo != 'null';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Empresa',
            style: TextStyle(
              color: Color(0xFF111418),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.015,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Avatar de la empresa con logo real o icono placeholder
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.fromARGB(255, 12, 62, 93),
                ),
                child: hasValidLogo
                    ? ClipOval(
                        child: Image.network(
                          trip.logo!,
                          fit: BoxFit.cover,
                          width: 56,
                          height: 56,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.business, color: Colors.white, size: 28),
                        ),
                      )
                    : const Icon(
                        Icons.business,
                        color: Colors.white,
                        size: 28,
                      ),
              ),
              SizedBox(width: 16),
              
              // Información de la empresa
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.nombreEmpresa,
                      style: TextStyle(
                        color: Color(0xFF111418),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        SizedBox(width: 4),
                        Text(
                          trip.calificacion,
                          style: TextStyle(
                            color: Color(0xFF617589),
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          ' (${trip.totalViajes} viajes)',
                          style: TextStyle(
                            color: Color(0xFF617589),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Botones de acción
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.favorite_border, color: Color(0xFF617589)),
                    onPressed: () {
                      // TODO: Marcar como favorito
                    },
                    padding: EdgeInsets.all(8),
                    constraints: BoxConstraints(),
                  ),
                  SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.share, color: Color(0xFF617589)),
                    onPressed: () {
                      // TODO: Compartir
                    },
                    padding: EdgeInsets.all(8),
                    constraints: BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Descripción',
            style: TextStyle(
              color: Color(0xFF111418),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.015,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _buildInfoRow('Origen', trip.origin),
              _buildInfoRow('Destino', trip.destination),
              _buildInfoRow('Peso', '${trip.weight}  Toneladas'),
              _buildInfoRow('Volumen', trip.dimensions),
              _buildInfoRow('Tipo de mercancía', trip.cargoType, isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleRequirementsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Requisitos del vehículo',
            style: TextStyle(
              color: Color(0xFF111418),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.015,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _buildInfoRow('Tipo de vehículo', trip.vehicleModel),
              _buildInfoRow('Carrocería', trip.truckBodyType, isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Información adicional',
            style: TextStyle(
              color: Color(0xFF111418),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.015,
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              //Valor de carga formateado a moneda colombiana 1.000.100 COP
              _buildInfoRow('Valor de la carga', _formatearPrecio(trip.estimatedPayment)),
                  // formatException: Invalid radix-10 number (at character 1)
              _buildInfoRow('Fecha de salida', trip.dateTime.split(',')[0]),
              _buildInfoRow('Hora de salida', trip.departureTime),
              // _buildInfoRow('Duración estimada', trip.duration + ' horas'),
              _buildInfoRow('Teléfono de contacto', trip.celular),
              _buildInfoRow('Estado del viaje', trip.status),
              _buildInfoRow('Observaciones', trip.observations, isLast: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFDBE0E6), width: 1),
          bottom: isLast ? BorderSide(color: Color(0xFFDBE0E6), width: 1) : BorderSide.none,
        ),
      ),
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Color(0xFF617589),
                fontSize: 14,
              ),
            ),
          ),
          SizedBox(width: 24),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Color(0xFF111418),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactButton(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: AuthStorageService().getUserData(),
      builder: (context, snapshot) {
        final userData = snapshot.data;
        final userRole = userData?['role'] ?? '';
        return Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: DefaultButton(
            text: userRole == 'empresa' ? 'Ver Conductores Interesados' : 'Contactar Empresa',
            colorText: Colors.white,
            onPressed: () async {
              if (userRole == 'empresa') {
                // Redirigir a la pantalla de conductores interesados
                print('🚀 Navegando a InterestedDriversPage');
                print('📦 Trip ID: ${trip.tripId}');
                print('📦 Trip Data: ${trip.toString()}');
                Navigator.pushNamed(
                  context,
                  'interested_drivers',
                  arguments: {
                    'trip': trip,
                  },
                );
              } else {
                // Mantener comportamiento actual para conductor
                final empresaInfoEnviar = empresaInfo ?? EmpresaInfo(
                  id: '',
                  userId: trip.publicadoPorId ?? '',
                  tipo: 'empresa',
                  nombreCompleto: trip.nombreEmpresa,
                  nombreEmpresa: trip.nombreEmpresa,
                  razonSocial: trip.nombreEmpresa,
                  nit: '',
                  calificacion: double.tryParse(trip.calificacion) ?? 0.0,
                  totalViajes: trip.totalViajes,
                  verificado: false,
                  contacto: ContactoEmpresa(
                    celular: trip.celular,
                    email: '',
                    direccion: '',
                    nombreRepresentanteLegal: '',
                    cedulaRepresentanteLegal: '',
                  ),
                  tipoSociedad: '',
                  fechaMatricula: '',
                );
                Navigator.pushNamed(
                  context,
                  'chat',
                  arguments: {
                    'trip': trip,
                    'empresaInfo': empresaInfoEnviar,
                  },
                );
              }
            },
          ),
        );
      },
    );
  }
}
