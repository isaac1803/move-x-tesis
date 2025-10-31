import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:permission_handler/permission_handler.dart';
import '../../../../config/mapbox_config.dart';
import 'package:move_x_frontend/src/data/services/mapbox_route_service.dart';
import 'package:move_x_frontend/src/presentation/widgets/route_planner_dialog.dart';

enum MapStyle { streets, satellite, outdoors, light, dark }

class MapPage extends StatefulWidget {
  const MapPage({Key? key}) : super(key: key);

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  MapboxMap? _mapboxMap;
  geo.Position? _currentPosition;
  geo.Position? _mapCenterPosition;
  bool _isLoading = false;
  String? _statusMessage;
  PointAnnotationManager? _pointAnnotationManager;
  PointAnnotation? _currentLocationMarker;
  MapStyle _currentMapStyle = MapStyle.streets;
  bool _showInfoPanel = true;
  bool _showControls = true;
  bool _isFollowingLocation = false;

  // Route planning
  late MapboxRouteService _routeService;
  RouteResponse? _currentRoute;
  RoutePoint? _routeOrigin;
  RoutePoint? _routeDestination;
  PolylineAnnotationManager? _polylineAnnotationManager;
  PolylineAnnotation? _routeLine;
  PointAnnotation? _originMarker;
  PointAnnotation? _destinationMarker;

  bool get _isPlatformSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  void initState() {
    super.initState();
    _routeService = MapboxRouteService(MapboxConfig.ACCESS_TOKEN);
    if (_isPlatformSupported) {
      _initialize();
    }
  }

  Future<void> _initialize() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Inicializando mapa...';
    });

    final hasPermission = await _checkLocationPermissions();
    if (hasPermission) {
      await _getCurrentLocation();
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<bool> _checkLocationPermissions() async {
    final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _statusMessage = 'El servicio de ubicación está deshabilitado';
      });
      return false;
    }

    var status = await Permission.location.status;
    if (status.isDenied) {
      status = await Permission.location.request();
    }
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    return status.isGranted;
  }

  Future<void> _getCurrentLocation() async {
    try {
      setState(() {
        _statusMessage = 'Obteniendo ubicación...';
        _isLoading = true;
      });
      final position = await geo.Geolocator.getCurrentPosition(
        desiredAccuracy: geo.LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
        _mapCenterPosition = position;
        _isFollowingLocation = true;
        _statusMessage = null;
        _isLoading = false;
      });

      if (_mapboxMap != null) {
        await _updateCamera();
        await _addLocationMarker();
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error al obtener ubicación';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateMapCenterCoordinates() async {
    if (_mapboxMap == null) return;
    try {
      final cameraState = await _mapboxMap!.getCameraState();
      final center = cameraState.center;
      final coordinates = center['coordinates'] as List?;
      if (coordinates != null && coordinates.length >= 2) {
        final lng = coordinates[0] as double;
        final lat = coordinates[1] as double;
        setState(() {
          _mapCenterPosition = geo.Position(
            latitude: lat,
            longitude: lng,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          );
          _isFollowingLocation = false;
        });
      }
    } catch (e) {
      debugPrint('Error al actualizar coordenadas del mapa: $e');
    }
  }

  Future<void> _updateCamera() async {
    if (_mapboxMap == null || _currentPosition == null) return;
    await _mapboxMap!.flyTo(
      CameraOptions(
        center: {
          'type': 'Point',
          'coordinates': [
            _currentPosition!.longitude,
            _currentPosition!.latitude,
          ],
        },
        zoom: 15.0,
      ),
      MapAnimationOptions(duration: 1500),
    );
  }

  Future<void> _addLocationMarker() async {
    if (_mapboxMap == null || _currentPosition == null) return;
    try {
      _pointAnnotationManager ??= await _mapboxMap!.annotations.createPointAnnotationManager();
      if (_currentLocationMarker != null) {
        await _pointAnnotationManager!.delete(_currentLocationMarker!);
      }
      final pointAnnotationOptions = PointAnnotationOptions(
        geometry: {
          'type': 'Point',
          'coordinates': [
            _currentPosition!.longitude,
            _currentPosition!.latitude,
          ],
        },
        iconSize: 1.5,
      );
      _currentLocationMarker = await _pointAnnotationManager!.create(pointAnnotationOptions);
    } catch (e) {
      debugPrint('Error al agregar marcador: $e');
    }
  }

  void _onMapCreated(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
    // Camera change listener is not available in this version of mapbox_maps_flutter
    // _mapboxMap!.setOnCameraChangeListener((_) {
    //   _updateMapCenterCoordinates();
    // });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (_currentPosition != null) {
        _updateCamera();
        _addLocationMarker();
      }
    });
  }

  // --- Route planner integration ---
  Future<void> _showRoutePlanner() async {
    await showDialog(
      context: context,
      builder: (context) => RoutePlannerDialog(
        routeService: _routeService,
        onRouteSelected: (RoutePoint origin, RoutePoint destination) {
          _calculateAndDisplayRoute(origin, destination);
        },
      ),
    );
  }

  Future<void> _calculateAndDisplayRoute(
    RoutePoint origin,
    RoutePoint destination,
  ) async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Calculando ruta...';
      _routeOrigin = origin;
      _routeDestination = destination;
    });

    try {
      final route = await _routeService.getRoute(
        startLat: origin.latitude,
        startLng: origin.longitude,
        endLat: destination.latitude,
        endLng: destination.longitude,
      );

      if (route != null) {
        setState(() {
          _currentRoute = route;
          _isLoading = false;
          _statusMessage = null;
        });

        await _drawRoute(route);
        await _addRouteMarkers(origin, destination);
        await _fitRouteBounds(route);
      } else {
        setState(() {
          _isLoading = false;
          _statusMessage = 'No se pudo calcular la ruta';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error al calcular ruta';
      });
      debugPrint('Error al calcular ruta: $e');
    }
  }

  Future<void> _drawRoute(RouteResponse route) async {
    if (_mapboxMap == null) return;
    try {
      _polylineAnnotationManager ??= await _mapboxMap!.annotations.createPolylineAnnotationManager();
      if (_routeLine != null) {
        await _polylineAnnotationManager!.delete(_routeLine!);
      }
      final geometry = route.geometry;
      final coordinates = geometry['coordinates'] as List;
      final polylineOptions = PolylineAnnotationOptions(
        geometry: {
          'type': 'LineString',
          'coordinates': coordinates,
        },
        lineColor: Colors.blue.value,
        lineWidth: 5.0,
        lineOpacity: 0.8,
      );
      _routeLine = await _polylineAnnotationManager!.create(polylineOptions);
    } catch (e) {
      debugPrint('Error al dibujar ruta: $e');
    }
  }

  Future<void> _addRouteMarkers(RoutePoint origin, RoutePoint destination) async {
    if (_mapboxMap == null) return;
    try {
      _pointAnnotationManager ??= await _mapboxMap!.annotations.createPointAnnotationManager();
      if (_originMarker != null) {
        await _pointAnnotationManager!.delete(_originMarker!);
      }
      if (_destinationMarker != null) {
        await _pointAnnotationManager!.delete(_destinationMarker!);
      }
      final originOptions = PointAnnotationOptions(
        geometry: {
          'type': 'Point',
          'coordinates': [origin.longitude, origin.latitude],
        },
        iconSize: 1.5,
        iconColor: Colors.green.value,
      );
      _originMarker = await _pointAnnotationManager!.create(originOptions);

      final destinationOptions = PointAnnotationOptions(
        geometry: {
          'type': 'Point',
          'coordinates': [destination.longitude, destination.latitude],
        },
        iconSize: 1.5,
        iconColor: Colors.red.value,
      );
      _destinationMarker = await _pointAnnotationManager!.create(destinationOptions);
    } catch (e) {
      debugPrint('Error al agregar marcadores: $e');
    }
  }

  Future<void> _fitRouteBounds(RouteResponse route) async {
    if (_mapboxMap == null) return;
    try {
      final geometry = route.geometry;
      final coordinates = geometry['coordinates'] as List;
      if (coordinates.isEmpty) return;
      double minLat = double.infinity;
      double maxLat = -double.infinity;
      double minLng = double.infinity;
      double maxLng = -double.infinity;
      for (var coord in coordinates) {
        final lng = coord[0] as double;
        final lat = coord[1] as double;
        if (lat < minLat) minLat = lat;
        if (lat > maxLat) maxLat = lat;
        if (lng < minLng) minLng = lng;
        if (lng > maxLng) maxLng = lng;
      }
      final centerLat = (minLat + maxLat) / 2;
      final centerLng = (minLng + maxLng) / 2;
      await _mapboxMap!.flyTo(
        CameraOptions(
          center: {
            'type': 'Point',
            'coordinates': [centerLng, centerLat],
          },
          zoom: 12.0,
        ),
        MapAnimationOptions(duration: 2000),
      );
    } catch (e) {
      debugPrint('Error al ajustar bounds: $e');
    }
  }

  Future<void> _clearRoute() async {
    try {
      if (_routeLine != null && _polylineAnnotationManager != null) {
        await _polylineAnnotationManager!.delete(_routeLine!);
        _routeLine = null;
      }
      if (_originMarker != null && _pointAnnotationManager != null) {
        await _pointAnnotationManager!.delete(_originMarker!);
        _originMarker = null;
      }
      if (_destinationMarker != null && _pointAnnotationManager != null) {
        await _pointAnnotationManager!.delete(_destinationMarker!);
        _destinationMarker = null;
      }
      setState(() {
        _currentRoute = null;
        _routeOrigin = null;
        _routeDestination = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ruta eliminada'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint('Error al limpiar ruta: $e');
    }
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mapa de Rutas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 07, 44, 66),
        leading: IconButton(
          color: Colors.white,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isPlatformSupported)
            IconButton(
              color: Colors.white,
              icon: const Icon(Icons.directions),
              onPressed: _showRoutePlanner,
              tooltip: 'Planificar ruta',
            ),
          if (_isPlatformSupported)
            IconButton(
              color: Colors.white,
              icon: const Icon(Icons.edit_location_alt),
              onPressed: () => _showCoordinatesDialog(context),
              tooltip: 'Ir a coordenadas',
            ),
          if (_isPlatformSupported && _currentRoute != null)
            IconButton(
              color: Colors.white,
              icon: const Icon(Icons.clear),
              onPressed: _clearRoute,
              tooltip: 'Limpiar ruta',
            ),
          if (_isPlatformSupported)
            IconButton(
              color: Colors.white,
              icon: Icon(_showInfoPanel ? Icons.info : Icons.info_outline),
              onPressed: () {
                setState(() {
                  _showInfoPanel = !_showInfoPanel;
                });
              },
              tooltip: 'Info del mapa',
            ),
        ],
      ),
      body: !_isPlatformSupported
          ? _buildPlatformNotSupported()
          : Stack(
              children: [
                // Mapa
                MapWidget(
                  key: const ValueKey("mapWidget"),
                  cameraOptions: CameraOptions(
                    center: _currentPosition != null
                        ? {
                            'type': 'Point',
                            'coordinates': [
                              _currentPosition!.longitude,
                              _currentPosition!.latitude,
                            ],
                          }
                        : {
                            'type': 'Point',
                            'coordinates': [
                              MapboxConfig.DEFAULT_LONGITUDE,
                              MapboxConfig.DEFAULT_LATITUDE,
                            ],
                          },
                    zoom: _currentPosition != null ? 15.0 : MapboxConfig.DEFAULT_ZOOM,
                  ),
                  styleUri: _getStyleUri(_currentMapStyle),
                  textureView: true,
                  onMapCreated: _onMapCreated,
                ),
                // Status message
                if (_isLoading || _statusMessage != null)
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          if (_isLoading)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          if (_isLoading) const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _statusMessage ?? '',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Controles flotantes
                if (_showControls)
                  Positioned(
                    top: 100,
                    right: 16,
                    child: Column(
                      children: [
                        if (_currentPosition != null)
                          _buildFloatingButton(
                            icon: Icons.my_location,
                            onPressed: _getCurrentLocation,
                            tooltip: 'Mi ubicación',
                          ),
                        const SizedBox(height: 12),
                        _buildFloatingButton(
                          icon: Icons.route,
                          onPressed: _showRoutePlanner,
                          tooltip: 'Planificar ruta',
                        ),
                        if (_currentRoute != null) ...[
                          const SizedBox(height: 12),
                          _buildFloatingButton(
                            icon: Icons.clear,
                            onPressed: _clearRoute,
                            tooltip: 'Limpiar ruta',
                            color: Colors.red,
                          ),
                        ],
                        const SizedBox(height: 12),
                        _buildFloatingButton(
                          icon: Icons.edit_location_alt,
                          onPressed: () => _showCoordinatesDialog(context),
                          tooltip: 'Ir a coordenadas',
                        ),
                        const SizedBox(height: 12),
                        _buildFloatingButton(
                          icon: Icons.layers,
                          onPressed: () => _showStyleSelector(context),
                          tooltip: 'Cambiar estilo',
                        ),
                        const SizedBox(height: 12),
                        _buildFloatingButton(
                          icon: Icons.zoom_in,
                          onPressed: _zoomIn,
                          tooltip: 'Acercar',
                        ),
                        const SizedBox(height: 12),
                        _buildFloatingButton(
                          icon: Icons.zoom_out,
                          onPressed: _zoomOut,
                          tooltip: 'Alejar',
                        ),
                      ],
                    ),
                  ),
                // Panel de información
                if (_showInfoPanel && (_currentPosition != null || _mapCenterPosition != null || _currentRoute != null))
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 12),
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: _currentRoute != null
                                ? _buildRouteInfo()
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _buildLocationTypeButton(
                                              isSelected: _isFollowingLocation,
                                              icon: Icons.gps_fixed,
                                              label: 'Mi Ubicación',
                                              onTap: () {
                                                if (_currentPosition != null) {
                                                  setState(() {
                                                    _isFollowingLocation = true;
                                                  });
                                                }
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: _buildLocationTypeButton(
                                              isSelected: !_isFollowingLocation,
                                              icon: Icons.place,
                                              label: 'Centro del Mapa',
                                              onTap: () {
                                                setState(() {
                                                  _isFollowingLocation = false;
                                                });
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      _buildCoordinatesDisplay(),
                                      const SizedBox(height: 20),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: () {
                                                final pos = _isFollowingLocation
                                                    ? _currentPosition
                                                    : _mapCenterPosition;
                                                if (pos != null) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Coordenadas: ${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}'
                                                      ),
                                                      behavior: SnackBarBehavior.floating,
                                                    ),
                                                  );
                                                }
                                              },
                                              icon: const Icon(Icons.copy, size: 18),
                                              label: const Text('Copiar'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color.fromARGB(255, 59, 130, 246),
                                                foregroundColor: Colors.white,
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: () {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text('Ubicación guardada'),
                                                    behavior: SnackBarBehavior.floating,
                                                  ),
                                                );
                                              },
                                              icon: const Icon(Icons.bookmark_border, size: 18),
                                              label: const Text('Guardar'),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: const Color.fromARGB(255, 59, 130, 246),
                                                side: const BorderSide(
                                                  color: Color.fromARGB(255, 59, 130, 246),
                                                ),
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildFloatingButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    Color? color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon),
        tooltip: tooltip,
        color: color ?? const Color.fromARGB(255, 59, 130, 246),
      ),
    );
  }

  Widget _buildRouteInfo() {
    if (_currentRoute == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.route,
                color: Colors.blue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Información de la Ruta',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D141C),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildRoutePoint(
          icon: Icons.trip_origin,
          label: 'Origen',
          name: _routeOrigin?.name ?? 'Punto de inicio',
          color: Colors.green,
        ),
        const SizedBox(height: 12),
        _buildRoutePoint(
          icon: Icons.place,
          label: 'Destino',
          name: _routeDestination?.name ?? 'Punto final',
          color: Colors.red,
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                icon: Icons.straighten,
                label: 'Distancia',
                value: _currentRoute!.distanceText,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                icon: Icons.access_time,
                label: 'Duración',
                value: _currentRoute!.durationText,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Navegación próximamente'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.navigation, size: 18),
                label: const Text('Iniciar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _clearRoute,
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Limpiar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRoutePoint({
    required IconData icon,
    required String label,
    required String name,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationTypeButton({
    required bool isSelected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color.fromARGB(255, 59, 130, 246).withOpacity(0.1)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color.fromARGB(255, 59, 130, 246)
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? const Color.fromARGB(255, 59, 130, 246)
                  : Colors.grey.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? const Color.fromARGB(255, 59, 130, 246)
                    : Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoordinatesDisplay() {
    final position = _isFollowingLocation ? _currentPosition : _mapCenterPosition;
    if (position == null) {
      return const Center(
        child: Text('No hay coordenadas disponibles'),
      );
    }
    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isFollowingLocation
                    ? Colors.green.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _isFollowingLocation ? Icons.gps_fixed : Icons.place,
                color: _isFollowingLocation ? Colors.green : Colors.blue,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              _isFollowingLocation ? 'Tu Ubicación GPS' : 'Centro del Mapa',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D141C),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildInfoCard(
                icon: Icons.explore,
                label: 'Latitud',
                value: position.latitude.toStringAsFixed(6),
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildInfoCard(
                icon: Icons.explore_outlined,
                label: 'Longitud',
                value: position.longitude.toStringAsFixed(6),
                color: Colors.green,
              ),
            ),
          ],
        ),
        if (_isFollowingLocation) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.gps_fixed,
                  label: 'Precisión',
                  value: '±${position.accuracy.toStringAsFixed(0)}m',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.terrain,
                  label: 'Altitud',
                  value: '${position.altitude.toStringAsFixed(0)}m',
                  color: Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _showStyleSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estilo del Mapa',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildStyleOption(MapStyle.streets, 'Calles', Icons.map),
            _buildStyleOption(MapStyle.satellite, 'Satélite', Icons.satellite),
            _buildStyleOption(MapStyle.outdoors, 'Exterior', Icons.terrain),
            _buildStyleOption(MapStyle.light, 'Claro', Icons.wb_sunny),
            _buildStyleOption(MapStyle.dark, 'Oscuro', Icons.nightlight_round),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showCoordinatesDialog(BuildContext context) {
    final latController = TextEditingController(
      text: _currentPosition?.latitude.toStringAsFixed(6) ?? '',
    );
    final lngController = TextEditingController(
      text: _currentPosition?.longitude.toStringAsFixed(6) ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: const [
            Icon(
              Icons.place,
              color: Color.fromARGB(255, 59, 130, 246),
            ),
            SizedBox(width: 12),
            Text(
              'Ir a Coordenadas',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: latController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(
                labelText: 'Latitud',
                hintText: 'Ej: 4.570868',
                prefixIcon: const Icon(Icons.explore),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 59, 130, 246),
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: lngController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: InputDecoration(
                labelText: 'Longitud',
                hintText: 'Ej: -74.297333',
                prefixIcon: const Icon(Icons.explore_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color.fromARGB(255, 59, 130, 246),
                    width: 2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.blue.shade700,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ingresa coordenadas válidas (Lat: -90 a 90, Lng: -180 a 180)',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              final lat = double.tryParse(latController.text);
              final lng = double.tryParse(lngController.text);

              if (lat == null || lng == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Por favor ingresa coordenadas válidas'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }

              if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Coordenadas fuera de rango válido'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }

              Navigator.pop(context);
              _goToCoordinates(lat, lng);
            },
            icon: const Icon(Icons.navigation),
            label: const Text('Ir'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 59, 130, 246),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _goToCoordinates(double lat, double lng) async {
    if (_mapboxMap == null) return;
    setState(() {
      _mapCenterPosition = geo.Position(
        latitude: lat,
        longitude: lng,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
      _isFollowingLocation = false;
    });
    await _mapboxMap!.flyTo(
      CameraOptions(
        center: {
          'type': 'Point',
          'coordinates': [lng, lat],
        },
        zoom: 15.0,
      ),
      MapAnimationOptions(duration: 2000),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Navegando a coordenadas'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Widget _buildStyleOption(MapStyle style, String label, IconData icon) {
    final isSelected = _currentMapStyle == style;
    return InkWell(
      onTap: () {
        _changeMapStyle(style);
        Navigator.pop(context);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color.fromARGB(255, 59, 130, 246).withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color.fromARGB(255, 59, 130, 246)
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color.fromARGB(255, 59, 130, 246)
                  : Colors.grey.shade600,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? const Color.fromARGB(255, 59, 130, 246)
                    : Colors.grey.shade800,
              ),
            ),
            if (isSelected) ...[
              const Spacer(),
              const Icon(
                Icons.check_circle,
                color: Color.fromARGB(255, 59, 130, 246),
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _changeMapStyle(MapStyle style) async {
    if (_mapboxMap == null) return;
    final styleUri = _getStyleUri(style);
    await _mapboxMap!.loadStyleURI(styleUri);
    setState(() {
      _currentMapStyle = style;
    });
  }

  Future<void> _zoomIn() async {
    if (_mapboxMap == null) return;
    final currentZoom = await _mapboxMap!.getCameraState();
    await _mapboxMap!.setCamera(CameraOptions(
      zoom: (currentZoom.zoom + 1).clamp(0, 22),
    ));
  }

  Future<void> _zoomOut() async {
    if (_mapboxMap == null) return;
    final currentZoom = await _mapboxMap!.getCameraState();
    await _mapboxMap!.setCamera(CameraOptions(
      zoom: (currentZoom.zoom - 1).clamp(0, 22),
    ));
  }

  String _getStyleUri(MapStyle style) {
    switch (style) {
      case MapStyle.streets:
        return 'mapbox://styles/mapbox/streets-v12';
      case MapStyle.satellite:
        return 'mapbox://styles/mapbox/satellite-v9';
      case MapStyle.outdoors:
        return 'mapbox://styles/mapbox/outdoors-v12';
      case MapStyle.light:
        return 'mapbox://styles/mapbox/light-v11';
      case MapStyle.dark:
        return 'mapbox://styles/mapbox/dark-v11';
    }
  }

  Widget _buildPlatformNotSupported() {
    String platformName = 'esta plataforma';
    IconData platformIcon = Icons.desktop_windows;

    if (!kIsWeb) {
      if (Platform.isWindows) {
        platformName = 'Windows';
        platformIcon = Icons.desktop_windows;
      } else if (Platform.isLinux) {
        platformName = 'Linux';
        platformIcon = Icons.laptop;
      } else if (Platform.isMacOS) {
        platformName = 'macOS';
        platformIcon = Icons.laptop_mac;
      }
    } else {
      platformName = 'Web';
      platformIcon = Icons.web;
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF8FAFF),
            Color(0xFFE8F4FD),
          ],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    platformIcon,
                    size: 64,
                    color: Colors.blue.shade600,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Plataforma No Soportada',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D141C),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'El mapa no está disponible para $platformName',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Volver'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 59, 130, 246),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapboxMap = null;
    super.dispose();
  }
}