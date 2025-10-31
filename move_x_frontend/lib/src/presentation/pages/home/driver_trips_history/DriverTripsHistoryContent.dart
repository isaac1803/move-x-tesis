import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/models/Trip.dart';
import 'package:move_x_frontend/src/presentation/pages/home/trip_details/TripDetailsPage.dart';
import 'package:move_x_frontend/src/presentation/widgets/MyTripCard.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/bloc/DriverTripsHistoryBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/bloc/DriverTripsHistoryEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/bloc/DriverTripsHistoryState.dart';

class DriverTripsHistoryContent extends StatefulWidget {
  const DriverTripsHistoryContent({super.key});

  @override
  State<DriverTripsHistoryContent> createState() => _DriverTripsHistoryContentState();
}

class _DriverTripsHistoryContentState extends State<DriverTripsHistoryContent> {
  final List<String> _filters = [
    'Todas',
    'Asignada',
    'En Tránsito',
    'Entregadas',
    'Canceladas'
  ];

  final Map<String, String> _filterToStatus = {
    'Todas': '',
    'Asignada': 'asignada',
    'En Tránsito': 'en_transito',
    'Entregada': 'entregada',
    'Cancelada': 'cancelada',
  };

  String _selectedFilter = 'Todas';

  @override
  void initState() {
    super.initState();
    // Cargar viajes cuando se inicializa el widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DriverTripsHistoryBloc>().add(LoadDriverTripsHistory());
        context.read<DriverTripsHistoryBloc>().add(LoadDriverTripsHistoryStatistics());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DriverTripsHistoryBloc, DriverTripsHistoryState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        return Column(
          children: [
            // Filtros
            _buildFilters(state),

            // Estadísticas (opcional)
            if (state.statistics != null) _buildStatistics(state.statistics!),

            // Contador de resultados
            _buildResultsCount(state.filteredTrips.length),

            // Lista de viajes
            Expanded(
              child: state.isLoading
                  ? _buildLoadingView()
                  : state.filteredTrips.isEmpty
                      ? _buildEmptyView()
                      : _buildTripsList(state.filteredTrips),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilters(DriverTripsHistoryState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filters.map((filter) {
            final isSelected = _selectedFilter == filter;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(filter),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = filter;
                  });

                  final status = _filterToStatus[filter];
                  context.read<DriverTripsHistoryBloc>().add(
                        FilterTripsByStatus(status: status?.isEmpty ?? true ? null : status),
                      );
                },
                backgroundColor: Colors.white,
                selectedColor: const Color(0xFF1E40AF),
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF6B7280),
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? const Color(0xFF1E40AF) : const Color(0xFFE5E7EB),
                    width: 1,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatistics(Map<String, dynamic> statistics) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'Todas',
            statistics['total']?.toString() ?? '0',
            const Color(0xFF1E40AF), // Primary blue
          ),
          _buildStatItem(
            'Asignada',
            statistics['asignada']?.toString() ?? '0',
            const Color(0xFFF59E0B), // Yellow
          ),
          _buildStatItem(
            'En Tránsito',
            statistics['enTransito']?.toString() ?? '0',
            const Color(0xFF8B5CF6), // Purple
          ),
          _buildStatItem(
            'Entregadas',
            statistics['entregada']?.toString() ?? '0',
            const Color(0xFF10B981), // Green
          ),
          _buildStatItem(
            'Canceladas',
            statistics['cancelada']?.toString() ?? '0',
            const Color(0xFFEF4444), // Red
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsCount(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Mis viajes ($_selectedFilter: $count)',
          style: const TextStyle(
            color: Color(0xFF111418),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1172D4)),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No hay viajes disponibles',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'Todas'
                ? 'Aún no has aceptado ningún viaje'
                : 'No hay viajes con estado: $_selectedFilter',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTripsList(List<Map<String, dynamic>> trips) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        final trip = trips[index];

        // Calcular volumen
        String volumenTexto = 'N/A';
        try {
          final ancho = trip['ancho'];
          final alto = trip['alto'];
          final largo = trip['largo'];

          if (ancho != null && alto != null && largo != null) {
            final anchoNum = double.parse(ancho.toString());
            final altoNum = double.parse(alto.toString());
            final largoNum = double.parse(largo.toString());
            final volumen = anchoNum * altoNum * largoNum;
            volumenTexto = '${volumen.toStringAsFixed(2)} m³';
          }
        } catch (e) {
          // Mantener valor por defecto
        }

        // Convertir peso de kilos a toneladas
        String pesoTexto = '0 ton';
        try {
          final peso = trip['peso'];
          if (peso != null) {
            final pesoKg = double.parse(peso.toString());
            final pesoTon = pesoKg / 1000;
            pesoTexto = '${pesoTon.toStringAsFixed(2)} ton';
          }
        } catch (e) {
          // Mantener valor por defecto
        }

        // Formatear precio
        String precioTexto = '\$ 0';
        try {
          final precio = trip['valorEstimado'];
          if (precio != null) {
            final precioNum = double.parse(precio.toString());
            precioTexto = '\$ ${_formatearPrecio(precioNum)}';
          }
        } catch (e) {
          // Mantener valor por defecto
        }

        // Obtener imagen
        final imageUrl = trip['logoEmpresa'];
        final hasValidImage = imageUrl != null && imageUrl.toString().trim().isNotEmpty;

        return MyTripCard(
          company: trip['nombreEmpresa'],
          companyRating: trip['calificacionEmpresa']?.toString(),
          companyReviews: trip['totalViajesEmpresa'],
          origin: trip['ciudadOrigen'] ?? 'Origen',
          destination: trip['ciudadDestino'] ?? 'Destino',
          weight: pesoTexto,
          volume: volumenTexto,
          vehicle: trip['tipoVehiculo'] ?? 'Vehículo',
          bodyType: trip['tipoCarroceria'] ?? 'Carrocería',
          price: precioTexto,
          status: trip['estado'] ?? 'asignada',
          imageUrl: hasValidImage ? imageUrl.toString() : null,
          onViewDetails: () {
            _navigateToTripDetails(trip, index);
          },
          onCancel: () {
            _cancelTrip(trip['id']);
          },
        );
      },
    );
  }

  String _formatearPrecio(double precio) {
    final partes = precio.toStringAsFixed(2).split('.');
    final parteEntera = partes[0];
    final parteDecimal = partes[1];

    String resultado = '';
    int contador = 0;

    for (int i = parteEntera.length - 1; i >= 0; i--) {
      if (contador > 0 && contador % 3 == 0) {
        resultado = '.$resultado';
      }
      resultado = parteEntera[i] + resultado;
      contador++;
    }

    return '$resultado,$parteDecimal';
  }

  void _navigateToTripDetails(Map<String, dynamic> trip, int index) {
    String dimensiones = 'N/A';
    if (trip['ancho'] != null && trip['alto'] != null && trip['largo'] != null) {
      dimensiones = '${trip['ancho']} x ${trip['alto']} x ${trip['largo']} m';
    }

    final Map<String, String> cargoTypeMap = {
      'general': 'General',
      'a_granel': 'A Granel',
      'alimentos': 'Alimentos',
      'construccion': 'Construcción',
      'electronica': 'Electrónica',
      'farmaceutica': 'Farmacéutica',
      'fragil': 'Frágil',
      'maquinaria': 'Maquinaria',
      'textiles': 'Textiles',
      'quimicos': 'Químicos',
      'peligrosa': 'Peligrosa',
      'perecederos': 'Perecederos',
      'refrigerada': 'Refrigerada',
      'lichigo': 'Líquido',
      'otro': 'Otro',
    };

    String pesoToneladas = '0';
    try {
      final peso = trip['peso'];
      if (peso != null) {
        final pesoKg = double.parse(peso.toString());
        final pesoTon = pesoKg / 1000;
        pesoToneladas = pesoTon.toStringAsFixed(2);
      }
    } catch (e) {
      // Mantener valor por defecto
    }

    final tripDetails = Trip(
      //! Información de la empresa
      userId: trip['publicadoPor']?['id'] ?? trip['publicadoPorId'] ?? '',
      publicadoPorId: trip['publicadoPorId'] ?? trip['publicadoPor']?['id'],
      nombreEmpresa: trip['nombreEmpresa'] ?? 'Empresa',
      calificacion: trip['calificacionEmpresa']?.toString() ?? '0.0',
      totalViajes: trip['totalViajesEmpresa'] ?? 0,
      logo: trip['logoEmpresa'],
      celular: trip['celularEmpresa'] ?? 'N/A',

      //! Información del viaje
      tripId: trip['id'] ?? 'trip_${index + 1}',
      origin: trip['ciudadOrigen'] ?? 'Origen',
      destination: trip['ciudadDestino'] ?? 'Destino',
      weight: pesoToneladas,
      dimensions: dimensiones,
      cargoType: cargoTypeMap[trip['tipoCarga']] ?? 'General',
      vehicleModel: trip['tipoVehiculo'] ?? 'Vehículo',
      truckBodyType: trip['tipoCarroceria'] ?? 'Carrocería',
      estimatedPayment: trip['valorEstimado']?.toString() ?? '0',
      dateTime: trip['fechaViaje']?.toString() ?? DateTime.now().toString(),
      departureTime: '08:00 AM',
      duration: trip['distanciaKm'] != null
          ? '${(double.parse(trip['distanciaKm'].toString()) / 60).toStringAsFixed(1)} horas'
          : 'N/A',
      status: trip['estado'] ?? 'publicada',
      observations: trip['observaciones'] ?? '',
      available: trip['estado'] == 'publicada',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TripDetailsPage(trip: tripDetails),
      ),
    );
  }

  void _cancelTrip(String tripId) {
    context.read<DriverTripsHistoryBloc>().add(CancelTrip(tripId));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Viaje cancelado exitosamente'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
