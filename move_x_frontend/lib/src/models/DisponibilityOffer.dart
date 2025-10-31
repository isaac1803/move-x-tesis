import 'package:flutter/material.dart';

class DisponibilityOffer {
  final String? id;
  final String originCity;
  final String destinationCity;
  final String vehicleType;
  final String bodyType;
  final String timeFrom;
  final String timeTo;
  final List<String> availableDays;
  final double weight;
  final double volume;
  final Map<String, double> dimensions;
  final double value;
  final String? observations;
  final DateTime createdAt;
  final String? userId;

  DisponibilityOffer({
    this.id,
    required this.originCity,
    required this.destinationCity,
    required this.vehicleType,
    required this.bodyType,
    required this.timeFrom,
    required this.timeTo,
    required this.availableDays,
    required this.weight,
    required this.volume,
    required this.dimensions,
    required this.value,
    this.observations,
    DateTime? createdAt,
    this.userId,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Convierte TimeOfDay a String formato HH:mm
  static String timeOfDayToString(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Convierte String formato HH:mm a TimeOfDay
  static TimeOfDay stringToTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  /// Convierte el objeto a JSON para enviar al backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originCity': originCity,
      'destinationCity': destinationCity,
      'vehicleType': vehicleType,
      'bodyType': bodyType,
      'timeFrom': timeFrom,
      'timeTo': timeTo,
      'availableDays': availableDays,
      'weight': weight,
      'volume': volume,
      'dimensions': dimensions,
      'value': value,
      'observations': observations,
      'createdAt': createdAt.toIso8601String(),
      'userId': userId,
    };
  }

  /// Crea un objeto desde JSON recibido del backend
  factory DisponibilityOffer.fromJson(Map<String, dynamic> json) {
    return DisponibilityOffer(
      id: json['id'],
      originCity: json['originCity'],
      destinationCity: json['destinationCity'],
      vehicleType: json['vehicleType'],
      bodyType: json['bodyType'],
      timeFrom: json['timeFrom'],
      timeTo: json['timeTo'],
      availableDays: List<String>.from(json['availableDays']),
      weight: json['weight'].toDouble(),
      volume: json['volume'].toDouble(),
      dimensions: Map<String, double>.from(json['dimensions']),
      value: json['value'].toDouble(),
      observations: json['observations'],
      createdAt: DateTime.parse(json['createdAt']),
      userId: json['userId'],
    );
  }

  /// Crea una copia del objeto con algunos campos modificados
  DisponibilityOffer copyWith({
    String? id,
    String? originCity,
    String? destinationCity,
    String? vehicleType,
    String? bodyType,
    String? timeFrom,
    String? timeTo,
    List<String>? availableDays,
    double? weight,
    double? volume,
    Map<String, double>? dimensions,
    double? value,
    String? observations,
    DateTime? createdAt,
    String? userId,
  }) {
    return DisponibilityOffer(
      id: id ?? this.id,
      originCity: originCity ?? this.originCity,
      destinationCity: destinationCity ?? this.destinationCity,
      vehicleType: vehicleType ?? this.vehicleType,
      bodyType: bodyType ?? this.bodyType,
      timeFrom: timeFrom ?? this.timeFrom,
      timeTo: timeTo ?? this.timeTo,
      availableDays: availableDays ?? this.availableDays,
      weight: weight ?? this.weight,
      volume: volume ?? this.volume,
      dimensions: dimensions ?? this.dimensions,
      value: value ?? this.value,
      observations: observations ?? this.observations,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
    );
  }

  @override
  String toString() {
    return 'DisponibilityOffer(id: $id, origin: $originCity, destination: $destinationCity, days: $availableDays, value: \$${value.toStringAsFixed(2)})';
  }
}
