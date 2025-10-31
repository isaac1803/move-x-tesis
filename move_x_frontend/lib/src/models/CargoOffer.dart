class CargoOffer {
  final String? id;
  final String originCity;
  final String destinationCity;
  final String vehicleType;
  final String bodyType;
  final String cargoType;
  final double weight;
  final double volume;
  final Map<String, double> dimensions;
  final DateTime travelDate;
  final double value;
  final String? observations;
  final DateTime createdAt;
  final String? userId;

  CargoOffer({
    this.id,
    required this.originCity,
    required this.destinationCity,
    required this.vehicleType,
    required this.bodyType,
    required this.cargoType,
    required this.weight,
    required this.volume,
    required this.dimensions,
    required this.travelDate,
    required this.value,
    this.observations,
    DateTime? createdAt,
    this.userId,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Convierte el objeto a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originCity': originCity,
      'destinationCity': destinationCity,
      'vehicleType': vehicleType,
      'bodyType': bodyType,
      'cargoType': cargoType,
      'weight': weight,
      'volume': volume,
      'dimensions': dimensions,
      'travelDate': travelDate.toIso8601String(),
      'value': value,
      'observations': observations,
      'createdAt': createdAt.toIso8601String(),
      'userId': userId,
    };
  }

  /// Crea un objeto desde JSON recibido del backend
  factory CargoOffer.fromJson(Map<String, dynamic> json) {
    return CargoOffer(
      id: json['id'],
      originCity: json['originCity'],
      destinationCity: json['destinationCity'],
      vehicleType: json['vehicleType'],
      bodyType: json['bodyType'],
      cargoType: json['cargoType'],
      weight: json['weight'].toDouble(),
      volume: json['volume'].toDouble(),
      dimensions: Map<String, double>.from(json['dimensions']),
      travelDate: DateTime.parse(json['travelDate']),
      value: json['value'].toDouble(),
      observations: json['observations'],
      createdAt: DateTime.parse(json['createdAt']),
      userId: json['userId'],
    );
  }

  /// Crea una copia del objeto con algunos campos modificados
  CargoOffer copyWith({
    String? id,
    String? originCity,
    String? destinationCity,
    String? vehicleType,
    String? bodyType,
    String? cargoType,
    double? weight,
    double? volume,
    Map<String, double>? dimensions,
    DateTime? travelDate,
    double? value,
    String? observations,
    DateTime? createdAt,
    String? userId,
  }) {
    return CargoOffer(
      id: id ?? this.id,
      originCity: originCity ?? this.originCity,
      destinationCity: destinationCity ?? this.destinationCity,
      vehicleType: vehicleType ?? this.vehicleType,
      bodyType: bodyType ?? this.bodyType,
      cargoType: cargoType ?? this.cargoType,
      weight: weight ?? this.weight,
      volume: volume ?? this.volume,
      dimensions: dimensions ?? this.dimensions,
      travelDate: travelDate ?? this.travelDate,
      value: value ?? this.value,
      observations: observations ?? this.observations,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
    );
  }

  @override
  String toString() {
    return 'CargoOffer(id: $id, origin: $originCity, destination: $destinationCity, weight: $weight kg, value: \$${value.toStringAsFixed(2)})';
  }
}
