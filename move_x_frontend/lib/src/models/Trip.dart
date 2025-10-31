// ignore: file_names
import 'EmpresaInfo.dart';

class Trip {
  //Informacion de empresa desde empresaInfo
  final String userId;
  final String nombreEmpresa;
  final String calificacion;
  final int totalViajes;
  final String? logo;
  final String celular;
  

  final String origin;
  final String destination;

  final String truckBodyType;
  final String vehicleModel;

  // Additional details
  final String cargoType;
  final String estimatedPayment;
  final String weight;
  final String dimensions;
  final String dateTime;

  // New fields for trip details
  final String departureTime;
  final String duration;
  // final String contactPhone;
  final String tripId;
  final String observations;
  final String status;

  // Información de la empresa
  final EmpresaInfo? empresaInfo;

  // Publisher information
  final String? publicadoPorId;

  // Availability status
  final bool available;

  // Acceptance status (nuevo campo)
  final bool? isAccepted;
  final String? acceptedBy; // ID del conductor que aceptó
  final DateTime? acceptedAt; // Fecha de aceptación

  Trip({
    //! Información de la empresa
    required this.userId,
    required this.nombreEmpresa,
    required this.calificacion,
    required this.totalViajes,
    required this.logo,
    required this.celular,

    //! Información del viaje
    required this.origin,
    required this.destination,

    required this.truckBodyType,
    required this.vehicleModel,

    required this.cargoType,
    required this.weight,
    required this.dimensions,
    required this.estimatedPayment,
    required this.dateTime,

    required this.departureTime,
    required this.duration,
    // required this.contactPhone,
    required this.tripId,
    required this.observations,
    required this.status,

    this.empresaInfo,
    this.publicadoPorId,
    this.available = true,
    this.isAccepted,
    this.acceptedBy,
    this.acceptedAt,
  });


  factory Trip.fromMap(Map<String, dynamic> map) {
    EmpresaInfo? empresaInfo;
    if (map['empresaInfo'] is EmpresaInfo) {
      empresaInfo = map['empresaInfo'];
    } else if (map['empresaInfo'] != null) {
      empresaInfo = EmpresaInfo.fromJson(map['empresaInfo']);
    }

    return Trip(
      //! Información de la empresa
      userId: empresaInfo?.userId ?? '',
      nombreEmpresa: empresaInfo?.nombreEmpresa ?? '',
      calificacion: empresaInfo?.calificacion.toString() ?? '0.0',
      totalViajes: empresaInfo?.totalViajes ?? 0,
      logo: empresaInfo?.logoUrl,
      celular: empresaInfo?.contacto.celular ?? '',

      //! Información del viaje
      origin: map['origin'] ?? '',
      destination: map['destination'] ?? '',
      truckBodyType: map['truckBodyType'] ?? '',
      vehicleModel: map['vehicleModel'] ?? '',
      cargoType: map['cargoType'] ?? '',
      weight: map['weight'] ?? '',
      dimensions: map['dimensions'] ?? '',
      estimatedPayment: map['estimatedPayment'] ?? '',
      dateTime: map['dateTime'] ?? '',
      departureTime: map['departureTime'] ?? '',
      duration: map['duration'] ?? '',
      // contactPhone: map['contactPhone'] ?? '',
      tripId: map['tripId'] ?? '',
      observations: map['observations'] ?? '',
      status: map['status'] ?? '',
      empresaInfo: empresaInfo,
      publicadoPorId: map['publicadoPorId'],
      available: map['available'] ?? true,
      isAccepted: map['isAccepted'],
      acceptedBy: map['acceptedBy'],
      acceptedAt: map['acceptedAt'],
    );
  }

  /// Helper method para verificar si el viaje puede ser cancelado
  bool canBeCancelled() {
    final statusLower = status.toLowerCase();
    return statusLower == 'publicada' ||
           statusLower == 'asignada' ||
           statusLower == 'en_transito' ||
           statusLower == 'entregada' ||
           statusLower == 'cancelada';
  }

  /// Helper method para verificar si el viaje está en progreso
  bool isInProgress() {
    final statusLower = status.toLowerCase();
    return statusLower == 'en_transito' ||
           statusLower == 'asignada' ||
           statusLower == 'entregada' ||
           statusLower == 'cancelada';
  }

  /// Helper method para verificar si el viaje está completado
  bool isCompleted() {
    final statusLower = status.toLowerCase();
    return statusLower == 'entregada' || statusLower == 'completado';
  }

  /// Helper method para verificar si el viaje fue cancelado
  bool isCancelled() {
    final statusLower = status.toLowerCase();
    return statusLower == 'cancelada' || statusLower == 'cancelado';
  }
}