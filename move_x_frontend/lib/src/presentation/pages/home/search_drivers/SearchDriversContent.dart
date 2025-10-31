import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/widgets/NavigationNavBar.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_drivers/bloc/SearchDriversBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_drivers/bloc/SearchDriversEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/search_drivers/bloc/SearchDriversState.dart';

class SearchDriversContent extends StatefulWidget {
  const SearchDriversContent({super.key});

  @override
  State<SearchDriversContent> createState() => _SearchDriversContentState();
}

class _SearchDriversContentState extends State<SearchDriversContent> {
  int _selectedIndex = 2; // Índice para la pestaña de conductores
  final TextEditingController _searchController = TextEditingController();
  // final List<String> _filters = [
  //   'Disponibilidad',
  //   'Calificación',
  //   'Experiencia',
  //   'Tipo de vehículo',
  //   'Especialidades',
  //   'Ubicación',
  // ];
  // final Set<String> _selectedFilters = {};


  @override
  void initState() {
    super.initState();
    // Load available drivers when the widget is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SearchDriversBloc>().add(LoadAvailableDrivers());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchDriversBloc, SearchDriversState>(
      builder: (context, state) {
        // Mostrar datos del backend, sin datos dummy
        return _buildDriversView(state.drivers, state);
      },
    );
  }

  Widget _buildDriversView(List<Map<String, dynamic>> drivers, SearchDriversState state) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            children: [
              _buildSearchBar(),
              if (state.isLoading)
                _buildLoadingIndicator()
              else if (state.errorMessage != null)
                _buildErrorMessage(state.errorMessage!)
              else
                _buildResultsCount(drivers.length),
              _buildDriversList(drivers),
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
                  hintText: 'Buscar conductores',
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

  // Widget _buildFilters() {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //     child: Wrap(
  //       spacing: 8,
  //       runSpacing: 8,
  //       children: _filters.map((filter) {
  //         final isSelected = _selectedFilters.contains(filter);
  //         return FilterChip(
  //           label: Text(filter),
  //           selected: isSelected,
  //           onSelected: (selected) {
  //             setState(() {
  //               if (selected) {
  //                 _selectedFilters.add(filter);
  //               } else {
  //                 _selectedFilters.remove(filter);
  //               }
  //             });
  //           },
  //           backgroundColor: const Color(0xFFf0f2f4),
  //           selectedColor: const Color(0xFF617589),
  //           checkmarkColor: Colors.white,
  //           labelStyle: TextStyle(
  //             color: isSelected ? Colors.white : const Color(0xFF111418),
  //             fontSize: 14,
  //             fontWeight: FontWeight.w500,
  //           ),
  //         );
  //       }).toList(),
  //     ),
  //   );
  // }

  Widget _buildResultsCount(int driversCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Text(
        'Conductores encontrados ($driversCount)',
        style: const TextStyle(
          color: Color(0xFF111418),
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.015,
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Cargando conductores disponibles...',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String error) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
          const SizedBox(height: 16),
          Text(
            'Error al cargar conductores',
            style: TextStyle(
              color: Colors.red[600],
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<SearchDriversBloc>().add(LoadAvailableDrivers());
            },
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDriversList(List<Map<String, dynamic>> drivers) {
    return Expanded(
      child: drivers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_search, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No se encontraron conductores disponibles',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.only(
                bottom: 100 + MediaQuery.of(context).padding.bottom,
              ),
              itemCount: drivers.length,
              itemBuilder: (context, index) {
                final driver = drivers[index];
                return _buildDriverCard(driver);
              },
            ),
    );
  }


  Widget _buildDriverCard(Map<String, dynamic> driverData) {
    // Usar campos enriquecidos del perfil, similar a search_trips
    final nombreCompleto = '${driverData['nombreConductor'] ?? 'Conductor'} ${driverData['apellidoConductor'] ?? ''}'.trim();
    final calificacion = driverData['calificacionConductor'] ?? 0.0;
    final totalViajes = driverData['totalViajesConductor'] ?? 0;
    final fotoPerfil = driverData['fotoPerfilConductor'];
    final hasValidPhoto = fotoPerfil != null && fotoPerfil.toString().trim().isNotEmpty;
    final disponible = driverData['estado'] == 'disponible';
    final tipoVehiculo = driverData['tipoVehiculo'] ?? driverData['tipoVehiculoConductor'] ?? 'N/A';
    final tipoCarroceria = driverData['caracteristicasVehiculo']?.toString().isNotEmpty == true
        ? driverData['caracteristicasVehiculo']
        : (driverData['tipoCarroceriaConductor']?.toString().isNotEmpty == true
            ? driverData['tipoCarroceriaConductor']
            : 'N/A');
    final celular = driverData['celularConductor'] ?? '';
    final puntoInicio = driverData['puntoInicio'] ?? '';
    final puntoFinal = driverData['puntoFinal'] ?? '';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // TODO: Navegar a detalles del conductor
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ver detalles de $nombreCompleto'),
              duration: Duration(seconds: 1),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Foto, nombre, calificación
              Row(
                children: [
                  // Foto del conductor
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.fromARGB(255, 12, 62, 93),
                      image: hasValidPhoto
                          ? DecorationImage(
                              image: NetworkImage(fotoPerfil),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: !hasValidPhoto
                        ? Icon(Icons.person, color: Colors.white, size: 32)
                        : null,
                  ),
                  SizedBox(width: 16),

                  // Nombre y calificación
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombreCompleto,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111418),
                          ),
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 18),
                            SizedBox(width: 4),
                            Text(
                              calificacion.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF617589),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              '($totalViajes viajes)',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF617589),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Indicador de disponibilidad
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: disponible ? Colors.green[50] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: disponible ? Colors.green : Colors.grey,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: disponible ? Colors.green : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 6),
                        Text(
                          disponible ? 'Disponible' : 'Ocupado',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: disponible ? Colors.green[700] : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),
              Divider(height: 1, color: Color(0xFFDBE0E6)),
              SizedBox(height: 16),

              // Ruta disponible
              if (puntoInicio.isNotEmpty && puntoFinal.isNotEmpty) ...[
                _buildInfoChip(
                  icon: Icons.route,
                  label: '$puntoInicio → $puntoFinal',
                  color: Color.fromARGB(255, 59, 130, 246),
                ),
                SizedBox(height: 8),
              ],

              // Información del vehículo
              Row(
                children: [
                  Expanded(
                    child: _buildInfoChip(
                      icon: Icons.local_shipping,
                      label: tipoVehiculo,
                      color: Color.fromARGB(255, 59, 130, 246),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _buildInfoChip(
                      icon: Icons.inventory,
                      label: tipoCarroceria,
                      color: Color.fromARGB(255, 12, 62, 93),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              // Botón de contacto
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: disponible && celular.isNotEmpty
                      ? () {
                          // TODO: Implementar contacto con conductor
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Contactar a $nombreCompleto'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        }
                      : null,
                  icon: Icon(Icons.message, size: 18),
                  label: Text(
                    disponible ? 'Contactar conductor' : 'No disponible',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: disponible
                        ? Color.fromARGB(255, 59, 130, 246)
                        : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: color,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}