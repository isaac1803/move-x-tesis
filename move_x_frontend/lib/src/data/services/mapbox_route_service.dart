import 'dart:convert';
import 'package:http/http.dart' as http;

class MapboxRouteService {
  final String accessToken;

  MapboxRouteService(this.accessToken);

  /// Calcula una ruta entre origen y destino
  Future<RouteResponse?> getRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
    String profile = 'driving', // driving, walking, cycling, driving-traffic
  }) async {
    try {
      final url = 'https://api.mapbox.com/directions/v5/mapbox/$profile/'
          '$startLng,$startLat;$endLng,$endLat'
          '?geometries=geojson'
          '&overview=full'
          '&steps=true'
          '&banner_instructions=true'
          '&voice_instructions=true'
          '&access_token=$accessToken';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
          final route = data['routes'][0];
          
          return RouteResponse(
            distance: (route['distance'] as num).toDouble(), // metros
            duration: (route['duration'] as num).toDouble(), // segundos
            geometry: route['geometry'],
            steps: _parseSteps(route['legs'][0]['steps']),
          );
        }
      }
      
      return null;
    } catch (e) {
      print('Error al obtener ruta: $e');
      return null;
    }
  }

  /// Calcula ruta con múltiples paradas
  Future<RouteResponse?> getRouteWithWaypoints({
    required List<RoutePoint> waypoints,
    String profile = 'driving',
  }) async {
    try {
      if (waypoints.length < 2) {
        throw Exception('Se requieren al menos 2 puntos');
      }

      // Construir coordenadas: lng,lat;lng,lat;...
      final coordinates = waypoints
          .map((point) => '${point.longitude},${point.latitude}')
          .join(';');

      final url = 'https://api.mapbox.com/directions/v5/mapbox/$profile/$coordinates'
          '?geometries=geojson'
          '&overview=full'
          '&steps=true'
          '&access_token=$accessToken';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
          final route = data['routes'][0];
          
          return RouteResponse(
            distance: (route['distance'] as num).toDouble(),
            duration: (route['duration'] as num).toDouble(),
            geometry: route['geometry'],
            steps: _parseSteps(route['legs'][0]['steps']),
          );
        }
      }
      
      return null;
    } catch (e) {
      print('Error al obtener ruta con waypoints: $e');
      return null;
    }
  }

  /// Geocodificación: convierte dirección en coordenadas
  Future<List<GeocodingResult>> searchPlace(String query) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final url = 'https://api.mapbox.com/geocoding/v5/mapbox.places/$encodedQuery.json'
          '?access_token=$accessToken'
          '&limit=5'
          '&language=es';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final features = data['features'] as List;
        
        return features.map((feature) {
          final coordinates = feature['geometry']['coordinates'] as List;
          return GeocodingResult(
            placeName: feature['place_name'] as String,
            latitude: coordinates[1] as double,
            longitude: coordinates[0] as double,
            placeType: (feature['place_type'] as List).first as String,
          );
        }).toList();
      }
      
      return [];
    } catch (e) {
      print('Error en búsqueda de lugar: $e');
      return [];
    }
  }

  /// Geocodificación inversa: coordenadas a dirección
  Future<String?> reverseGeocode(double lat, double lng) async {
    try {
      final url = 'https://api.mapbox.com/geocoding/v5/mapbox.places/$lng,$lat.json'
          '?access_token=$accessToken'
          '&language=es';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final features = data['features'] as List;
        
        if (features.isNotEmpty) {
          return features[0]['place_name'] as String;
        }
      }
      
      return null;
    } catch (e) {
      print('Error en geocodificación inversa: $e');
      return null;
    }
  }

  List<RouteStep> _parseSteps(List<dynamic> stepsData) {
    return stepsData.map((step) {
      return RouteStep(
        distance: (step['distance'] as num).toDouble(),
        duration: (step['duration'] as num).toDouble(),
        instruction: step['maneuver']['instruction'] as String,
        name: step['name'] as String? ?? '',
      );
    }).toList();
  }
}

// Modelos de datos
class RouteResponse {
  final double distance; // metros
  final double duration; // segundos
  final Map<String, dynamic> geometry; // GeoJSON
  final List<RouteStep> steps;

  RouteResponse({
    required this.distance,
    required this.duration,
    required this.geometry,
    required this.steps,
  });

  String get distanceText {
    if (distance < 1000) {
      return '${distance.toStringAsFixed(0)} m';
    }
    return '${(distance / 1000).toStringAsFixed(1)} km';
  }

  String get durationText {
    final minutes = (duration / 60).round();
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = (minutes / 60).floor();
    final mins = minutes % 60;
    return '$hours h $mins min';
  }
}

class RouteStep {
  final double distance;
  final double duration;
  final String instruction;
  final String name;

  RouteStep({
    required this.distance,
    required this.duration,
    required this.instruction,
    required this.name,
  });
}

class RoutePoint {
  final double latitude;
  final double longitude;
  final String? name;

  RoutePoint({
    required this.latitude,
    required this.longitude,
    this.name,
  });
}

class GeocodingResult {
  final String placeName;
  final double latitude;
  final double longitude;
  final String placeType;

  GeocodingResult({
    required this.placeName,
    required this.latitude,
    required this.longitude,
    required this.placeType,
  });
}