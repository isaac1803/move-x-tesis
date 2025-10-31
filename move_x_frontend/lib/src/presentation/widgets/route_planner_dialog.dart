import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/data/services/mapbox_route_service.dart';

class RoutePlannerDialog extends StatefulWidget {
  final MapboxRouteService routeService;
  final Function(RoutePoint origin, RoutePoint destination) onRouteSelected;

  const RoutePlannerDialog({
    Key? key,
    required this.routeService,
    required this.onRouteSelected,
  }) : super(key: key);

  @override
  State<RoutePlannerDialog> createState() => _RoutePlannerDialogState();
}

class _RoutePlannerDialogState extends State<RoutePlannerDialog> {
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();

  // Coordinate input controllers
  final _originLatController = TextEditingController();
  final _originLngController = TextEditingController();
  final _destinationLatController = TextEditingController();
  final _destinationLngController = TextEditingController();

  List<GeocodingResult> _originResults = [];
  List<GeocodingResult> _destinationResults = [];

  GeocodingResult? _selectedOrigin;
  GeocodingResult? _selectedDestination;

  bool _isSearchingOrigin = false;
  bool _isSearchingDestination = false;

  // Input mode: true for search, false for coordinates
  bool _useSearchMode = true;

  @override
  void initState() {
    super.initState();
    // Add listeners to coordinate controllers to update button state
    _originLatController.addListener(_updateButtonState);
    _originLngController.addListener(_updateButtonState);
    _destinationLatController.addListener(_updateButtonState);
    _destinationLngController.addListener(_updateButtonState);
  }

  void _updateButtonState() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    // Remove listeners before disposing controllers
    _originLatController.removeListener(_updateButtonState);
    _originLngController.removeListener(_updateButtonState);
    _destinationLatController.removeListener(_updateButtonState);
    _destinationLngController.removeListener(_updateButtonState);

    _originController.dispose();
    _destinationController.dispose();
    _originLatController.dispose();
    _originLngController.dispose();
    _destinationLatController.dispose();
    _destinationLngController.dispose();
    super.dispose();
  }

  Future<void> _searchOrigin(String query) async {
    if (query.isEmpty) {
      setState(() {
        _originResults = [];
      });
      return;
    }

    setState(() {
      _isSearchingOrigin = true;
    });

    final results = await widget.routeService.searchPlace(query);
    
    setState(() {
      _originResults = results;
      _isSearchingOrigin = false;
    });
  }

  Future<void> _searchDestination(String query) async {
    if (query.isEmpty) {
      setState(() {
        _destinationResults = [];
      });
      return;
    }

    setState(() {
      _isSearchingDestination = true;
    });

    final results = await widget.routeService.searchPlace(query);
    
    setState(() {
      _destinationResults = results;
      _isSearchingDestination = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 59, 130, 246),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.route, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Planificar Ruta',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Toggle between search and coordinate modes
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Modo de entrada:',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const Spacer(),
                          ToggleButtons(
                            isSelected: [_useSearchMode, !_useSearchMode],
                            onPressed: (index) {
                              setState(() {
                                _useSearchMode = index == 0;
                                // Clear selections when switching modes
                                _selectedOrigin = null;
                                _selectedDestination = null;
                                _originController.clear();
                                _destinationController.clear();
                                _originLatController.clear();
                                _originLngController.clear();
                                _destinationLatController.clear();
                                _destinationLngController.clear();
                                _originResults = [];
                                _destinationResults = [];
                              });
                            },
                            borderRadius: BorderRadius.circular(8),
                            selectedColor: Colors.white,
                            fillColor: const Color.fromARGB(255, 59, 130, 246),
                            children: const [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('Buscar'),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Text('Coordenadas'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (_useSearchMode) ...[
                      // Campo de origen - Search mode
                      _buildSearchField(
                        controller: _originController,
                        label: 'Origen',
                        icon: Icons.my_location,
                        color: Colors.green,
                        onChanged: _searchOrigin,
                        isLoading: _isSearchingOrigin,
                        results: _originResults,
                        selectedResult: _selectedOrigin,
                        onSelectResult: (result) {
                          setState(() {
                            _selectedOrigin = result;
                            _originController.text = result.placeName;
                            _originResults = [];
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      // Icono de intercambio
                      Center(
                        child: Icon(
                          Icons.swap_vert,
                          color: Colors.grey.shade400,
                          size: 32,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Campo de destino - Search mode
                      _buildSearchField(
                        controller: _destinationController,
                        label: 'Destino',
                        icon: Icons.place,
                        color: Colors.red,
                        onChanged: _searchDestination,
                        isLoading: _isSearchingDestination,
                        results: _destinationResults,
                        selectedResult: _selectedDestination,
                        onSelectResult: (result) {
                          setState(() {
                            _selectedDestination = result;
                            _destinationController.text = result.placeName;
                            _destinationResults = [];
                          });
                        },
                      ),
                    ] else ...[
                      // Campo de origen - Coordinate mode
                      _buildCoordinateField(
                        latController: _originLatController,
                        lngController: _originLngController,
                        label: 'Origen',
                        icon: Icons.my_location,
                        color: Colors.green,
                      ),

                      const SizedBox(height: 20),

                      // Icono de intercambio
                      Center(
                        child: Icon(
                          Icons.swap_vert,
                          color: Colors.grey.shade400,
                          size: 32,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Campo de destino - Coordinate mode
                      _buildCoordinateField(
                        latController: _destinationLatController,
                        lngController: _destinationLngController,
                        label: 'Destino',
                        icon: Icons.place,
                        color: Colors.red,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Footer con botón
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _canCalculateRoute()
                      ? () {
                          final origin = _getOriginPoint();
                          final destination = _getDestinationPoint();
                          if (origin != null && destination != null) {
                            widget.onRouteSelected(origin, destination);
                            Navigator.pop(context);
                          }
                        }
                      : null,
                  icon: const Icon(Icons.directions),
                  label: const Text('Calcular Ruta'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 59, 130, 246),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
    required Function(String) onChanged,
    required bool isLoading,
    required List<GeocodingResult> results,
    required GeocodingResult? selectedResult,
    required Function(GeocodingResult) onSelectResult,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: color),
            suffixIcon: isLoading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: color, width: 2),
            ),
          ),
          onChanged: (value) {
            onChanged(value);
          },
        ),

        // Resultados de búsqueda
        if (results.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: results.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey.shade200,
              ),
              itemBuilder: (context, index) {
                final result = results[index];
                return ListTile(
                  leading: Icon(
                    _getIconForPlaceType(result.placeType),
                    color: color,
                  ),
                  title: Text(
                    result.placeName,
                    style: const TextStyle(fontSize: 14),
                  ),
                  onTap: () => onSelectResult(result),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildCoordinateField({
    required TextEditingController latController,
    required TextEditingController lngController,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: latController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: InputDecoration(
                  labelText: 'Latitud',
                  hintText: 'Ej: 4.570868',
                  prefixIcon: Icon(Icons.explore, color: color),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: color, width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: lngController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                decoration: InputDecoration(
                  labelText: 'Longitud',
                  hintText: 'Ej: -74.297333',
                  prefixIcon: Icon(Icons.explore_outlined, color: color),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: color, width: 2),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Lat: -90 a 90, Lng: -180 a 180',
                  style: TextStyle(
                    fontSize: 11,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getIconForPlaceType(String placeType) {
    switch (placeType) {
      case 'address':
        return Icons.home;
      case 'poi':
        return Icons.place;
      case 'locality':
        return Icons.location_city;
      default:
        return Icons.location_on;
    }
  }

  bool _canCalculateRoute() {
    if (_useSearchMode) {
      return _selectedOrigin != null && _selectedDestination != null;
    } else {
      final originLat = double.tryParse(_originLatController.text.trim());
      final originLng = double.tryParse(_originLngController.text.trim());
      final destLat = double.tryParse(_destinationLatController.text.trim());
      final destLng = double.tryParse(_destinationLngController.text.trim());

      if (originLat == null || originLng == null || destLat == null || destLng == null) {
        return false;
      }

      // Validate coordinate ranges
      return (originLat >= -90 && originLat <= 90) &&
             (originLng >= -180 && originLng <= 180) &&
             (destLat >= -90 && destLat <= 90) &&
             (destLng >= -180 && destLng <= 180);
    }
  }

  RoutePoint? _getOriginPoint() {
    if (_useSearchMode) {
      if (_selectedOrigin == null) return null;
      return RoutePoint(
        latitude: _selectedOrigin!.latitude,
        longitude: _selectedOrigin!.longitude,
        name: _selectedOrigin!.placeName,
      );
    } else {
      final lat = double.tryParse(_originLatController.text);
      final lng = double.tryParse(_originLngController.text);
      if (lat == null || lng == null) return null;
      return RoutePoint(
        latitude: lat,
        longitude: lng,
        name: 'Coordenadas: ${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}',
      );
    }
  }

  RoutePoint? _getDestinationPoint() {
    if (_useSearchMode) {
      if (_selectedDestination == null) return null;
      return RoutePoint(
        latitude: _selectedDestination!.latitude,
        longitude: _selectedDestination!.longitude,
        name: _selectedDestination!.placeName,
      );
    } else {
      final lat = double.tryParse(_destinationLatController.text);
      final lng = double.tryParse(_destinationLngController.text);
      if (lat == null || lng == null) return null;
      return RoutePoint(
        latitude: lat,
        longitude: lng,
        name: 'Coordenadas: ${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}',
      );
    }
  }
}