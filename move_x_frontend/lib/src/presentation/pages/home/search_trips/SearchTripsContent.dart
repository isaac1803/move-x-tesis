import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/models/EmpresaInfo.dart';
import 'package:move_x_frontend/src/models/Trip.dart';
import 'package:move_x_frontend/src/presentation/pages/home/trip_details/TripDetailsPage.dart';
import 'package:move_x_frontend/src/presentation/widgets/NavigationNavBar.dart';
import 'package:move_x_frontend/src/presentation/widgets/MyTripCard.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_trips/bloc/search_trips_bloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_trips/bloc/search_trips_event.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_trips/bloc/search_trips_state.dart';

class SearchTripsContent extends StatefulWidget {
  const SearchTripsContent({super.key});

  @override
  State<SearchTripsContent> createState() => _SearchTripsContentState();
}

class _SearchTripsContentState extends State<SearchTripsContent> {
  int _selectedIndex = 1;
  final TextEditingController _searchController = TextEditingController();
  final List<String> _filters = [
    'Origen',
    'Destino',
    'Peso',
    'Volumen',
    'Tipo de vehículo',
    'Tipo de carrocería',
    'Calificaciones',
    'Tipo de mercancía'
  ];
  final Set<String> _selectedFilters = {};

  @override
  void initState() {
    super.initState();
    // Load available trips when the widget is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SearchTripsBloc>().add(LoadAvailableTrips());
      }
    });

    // Listen to search input changes to trigger UI updates
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchTripsBloc, SearchTripsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return _buildLoadingView();
        }

        if (state.errorMessage != null) {
          return _buildErrorView(state.errorMessage!);
        }

        return _buildTripsView(state.trips);
      },
    );
  }

  Widget _buildLoadingView() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            children: [
              _buildSearchBar(),
              // _buildFilters(),
              Expanded(
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color.fromARGB(255, 59, 130, 246)),
                  ),
                ),
              ),
            ],
          ),
          _buildNavigationBar(),
        ],
      ),
    );
  }

  Widget _buildErrorView(String errorMessage) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            children: [
              _buildSearchBar(),
              // _buildFilters(),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, color: Colors.red, size: 64),
                      SizedBox(height: 16),
                      Text(
                        'Error al cargar viajes',
                        style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text(
                        errorMessage,
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => context.read<SearchTripsBloc>().add(LoadAvailableTrips()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 59, 130, 246),
                          padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        ),
                        child: Text('Reintentar', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildNavigationBar(),
        ],
      ),
    );
  }

  Widget _buildTripsView(List<Map<String, dynamic>> trips) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            children: [
              _buildSearchBar(),
              // _buildFilters(),
              _buildResultsCount(trips.length),
              _buildTripsList(trips),
            ],
          ),
          _buildNavigationBar(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDBE0E6)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              child: const Icon(
                Icons.search,
                color: Color(0xFF617589),
                size: 24,
              ),
            ),
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Buscar viajes',
                  hintStyle: TextStyle(color: Color(0xFF617589)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
                style: const TextStyle(color: Color(0xFF111418)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        children: _filters.map((filter) {
          final isSelected = _selectedFilters.contains(filter);
          return FilterChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedFilters.add(filter);
                } else {
                  _selectedFilters.remove(filter);
                }
              });
            },
            backgroundColor: const Color(0xFFf0f2f4),
            selectedColor: const Color(0xFF617589),
            checkmarkColor: Colors.white,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF111418),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildResultsCount(int tripsCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Text(
        'Viajes encontrados ($tripsCount)',
        style: const TextStyle(
          color: Color(0xFF111418),
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.015,
        ),
      ),
    );
  }

  Widget _buildTripsList(List<Map<String, dynamic>> trips) {

    // Keyword-based filtering
    String keyword = _searchController.text.trim().toLowerCase();
    List<Map<String, dynamic>> displayTrips = trips.where((trip) {
      if (keyword.isEmpty) return true;
      // Check relevant fields for keyword match
      final fields = [
        trip['ciudadOrigen'],
        trip['ciudadDestino'],
        trip['nombreEmpresa'],
        trip['tipoVehiculo'],
        trip['tipoCarroceria'],
        trip['tipoCarga'],
        trip['observaciones'],
        trip['calificacionEmpresa']?.toString(),
        trip['peso']?.toString(),
        trip['valorEstimado']?.toString(),
      ];
      return fields.any((field) =>
        field != null && field.toString().toLowerCase().contains(keyword)
      );
    }).toList();
    // Optionally, sort or further process displayTrips here

    return Expanded(
      child: displayTrips.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No se encontraron viajes disponibles',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.only(
                bottom: 100 + MediaQuery.of(context).padding.bottom,
              ),
              itemCount: displayTrips.length,
              itemBuilder: (context, index) {
                final trip = displayTrips[index];
                                
                // Calcular el volumen si hay dimensiones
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
                    // print('  ✅ Volumen calculado: $volumenTexto');
                  } else {
                    print('  ⚠️ Dimensiones faltantes - ancho: $ancho, alto: $alto, largo: $largo');
                  }
                } catch (e) {
                  print('  ❌ Error calculando volumen: $e');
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
                  print('Error convirtiendo peso: $e');
                }
                
                // Formatear precio con separador de miles
                String precioTexto = '\$ 0';
                try {
                  final precio = trip['valorEstimado'];
                  if (precio != null) {
                    final precioNum = double.parse(precio.toString());
                    precioTexto = '\$ ${_formatearPrecio(precioNum)}';
                  }
                } catch (e) {
                  print('Error formateando precio: $e');
                }
                
                // // Si no hay logo, imageUrl será string vacío y TripCard debe mostrar un icono por defecto
                // String imageUrl = '';
                // if (trip['empresaInfo'] != null) {
                //   final logo = (trip['empresaInfo'] as EmpresaInfo).logo;
                //   imageUrl = (logo != null && logo.trim().isNotEmpty && logo != 'null')
                //       ? logo
                //       : '';
                // }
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
                  imageUrl: hasValidImage ? imageUrl : '',
                  onViewDetails: () {
                    print('Llendo a detalles del viaje desde SearchTrips: ${trip['id']}');
                    print('Llendo a detalles del viaje desde SearchTrips: ${trip['nombreEmpresa']}');
                    _navigateToTripDetails(trip, index);
                  },
                );
              },
            ),
    );
  }

  Widget _buildNavigationBar() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: NavigationNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  // Método para formatear precio con separador de miles (1.000.000,00)
  String _formatearPrecio(double precio) {
    // Separar parte entera y decimal
    final partes = precio.toStringAsFixed(2).split('.');
    final parteEntera = partes[0];
    final parteDecimal = partes[1];
    
    // Agregar puntos como separador de miles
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

    // Mapear el tipo de carga a un formato legible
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

    // Convertir peso de kilos a toneladas para el detalle
    String pesoToneladas = '0';
    try {
      final peso = trip['peso'];
      if (peso != null) {
        final pesoKg = double.parse(peso.toString());
        final pesoTon = pesoKg / 1000;
        pesoToneladas = pesoTon.toStringAsFixed(2);
      }
    } catch (e) {
      print('Error convirtiendo peso en detalles: $e');
    }

    // Obtener la info de empresa enriquecida
    final empresaInfo = trip['empresaInfo'] as EmpresaInfo?;

    final tripDetails = Trip(
      //! Información del usuario empresa traída desde empresaInfo
      userId: empresaInfo?.userId ?? '',
      nombreEmpresa: empresaInfo?.nombreEmpresa ?? 'Empresa',
      calificacion: empresaInfo?.calificacion.toString() ?? '0.0',
      totalViajes: empresaInfo?.totalViajes ?? 0,
      logo: empresaInfo?.logo,
      celular: empresaInfo?.contacto.celular ?? 'N/A',

      //! Información del viaje traída desde trip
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
      departureTime: '08:00 AM', // Este campo no está en la BD
      duration: trip['distanciaKm'] != null ? '${(double.parse(trip['distanciaKm'].toString()) / 60).toStringAsFixed(1)} horas' : 'N/A',
      status: trip['estado'] ?? 'publicada',
      observations: trip['observaciones'] ?? '',
      empresaInfo: empresaInfo,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TripDetailsPage(trip: tripDetails),
      ),
    );
  }
}