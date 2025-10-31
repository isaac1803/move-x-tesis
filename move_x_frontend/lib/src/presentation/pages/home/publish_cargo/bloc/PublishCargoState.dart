import 'package:equatable/equatable.dart';

class PublishCargoState extends Equatable {
  final String originCity;
  final String? originError;

  final String destinationCity;
  final String? destinationError;

  final String vehicleType;
  final String? vehicleTypeError;

  final String bodyType;
  final String? bodyTypeError;

  final String cargoType;
  final String? cargoTypeError;

  final String weight;
  final String? weightError;

  final String width;
  final String? widthError;

  final String height;
  final String? heightError;

  final String length;
  final String? lengthError;

  final DateTime? travelDate;
  final String? travelDateError;

  final String value;
  final String? valueError;

  final String observations;

  final bool submitting;
  final bool success;
  final bool showErrors;
  final String? errorMessage; // Mensaje de error general del backend

  const PublishCargoState({
    this.originCity = '',
    this.originError,
    this.destinationCity = '',
    this.destinationError,
    this.vehicleType = '',
    this.vehicleTypeError,
    this.bodyType = '',
    this.bodyTypeError,
    this.cargoType = '',
    this.cargoTypeError,
    this.weight = '',
    this.weightError,
    this.width = '',
    this.widthError,
    this.height = '',
    this.heightError,
    this.length = '',
    this.lengthError,
    this.travelDate,
    this.travelDateError,
    this.value = '',
    this.valueError,
    this.observations = '',
    this.submitting = false,
    this.success = false,
    this.showErrors = false,
    this.errorMessage,
  });

  PublishCargoState copyWith({
    String? originCity,
    String? originError,
    String? destinationCity,
    String? destinationError,
    String? vehicleType,
    String? vehicleTypeError,
    String? bodyType,
    String? bodyTypeError,
    String? cargoType,
    String? cargoTypeError,
    String? weight,
    String? weightError,
    String? width,
    String? widthError,
    String? height,
    String? heightError,
    String? length,
    String? lengthError,
    DateTime? travelDate,
    String? travelDateError,
    String? value,
    String? valueError,
    String? observations,
    bool? submitting,
    bool? success,
    bool? showErrors,
    String? errorMessage,
  }) {
    return PublishCargoState(
      originCity: originCity ?? this.originCity,
      originError: originError,
      destinationCity: destinationCity ?? this.destinationCity,
      destinationError: destinationError,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleTypeError: vehicleTypeError,
      bodyType: bodyType ?? this.bodyType,
      bodyTypeError: bodyTypeError,
      cargoType: cargoType ?? this.cargoType,
      cargoTypeError: cargoTypeError,
      weight: weight ?? this.weight,
      weightError: weightError,
      width: width ?? this.width,
      widthError: widthError,
      height: height ?? this.height,
      heightError: heightError,
      length: length ?? this.length,
      lengthError: lengthError,
      travelDate: travelDate ?? this.travelDate,
      travelDateError: travelDateError,
      value: value ?? this.value,
      valueError: valueError,
      observations: observations ?? this.observations,
      submitting: submitting ?? this.submitting,
      success: success ?? this.success,
      showErrors: showErrors ?? this.showErrors,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        originCity,
        originError,
        destinationCity,
        destinationError,
        vehicleType,
        vehicleTypeError,
        bodyType,
        bodyTypeError,
        cargoType,
        cargoTypeError,
        weight,
        weightError,
        width,
        widthError,
        height,
        heightError,
        length,
        lengthError,
        travelDate,
        travelDateError,
        value,
        valueError,
        observations,
        submitting,
        success,
        showErrors,
        errorMessage,
      ];
}