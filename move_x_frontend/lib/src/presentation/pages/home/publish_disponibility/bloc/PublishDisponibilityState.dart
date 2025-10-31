
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class PublishDisponibilityState extends Equatable {
  final String origin;
  final String? originError;

  final String destination;
  final String? destinationError;

  final TimeOfDay? startTime;
  final String? startTimeError;

  final TimeOfDay? endTime;
  final String? endTimeError;

  final List<String> selectedDays;
  final String? daysError;

  final String value;
  final String? valueError;

  final String vehicleFeatures; // prefilled, readonly
  final String observations;

  final bool submitting;
  final bool success;
  final bool showErrors;

  const PublishDisponibilityState({
    this.origin = '',
    this.originError,
    this.destination = '',
    this.destinationError,
    this.startTime,
    this.startTimeError,
    this.endTime,
    this.endTimeError,
    this.selectedDays = const [],
    this.daysError,
    this.value = '',
    this.valueError,
    this.vehicleFeatures = 'Camión tipo A (predeterminado)',
    this.observations = '',
    this.submitting = false,
    this.success = false,
    this.showErrors = false,
  });

  PublishDisponibilityState copyWith({
    String? origin,
    String? originError,
    String? destination,
    String? destinationError,
    TimeOfDay? startTime,
    String? startTimeError,
    TimeOfDay? endTime,
    String? endTimeError,
    List<String>? selectedDays,
    String? daysError,
    String? value,
    String? valueError,
    String? vehicleFeatures,
    String? observations,
    bool? submitting,
    bool? success,
    bool? showErrors,
  }) {
    return PublishDisponibilityState(
      origin: origin ?? this.origin,
      originError: originError,
      destination: destination ?? this.destination,
      destinationError: destinationError,
      startTime: startTime ?? this.startTime,
      startTimeError: startTimeError,
      endTime: endTime ?? this.endTime,
      endTimeError: endTimeError,
      selectedDays: selectedDays ?? this.selectedDays,
      daysError: daysError,
      value: value ?? this.value,
      valueError: valueError,
      vehicleFeatures: vehicleFeatures ?? this.vehicleFeatures,
      observations: observations ?? this.observations,
      submitting: submitting ?? this.submitting,
      success: success ?? this.success,
      showErrors: showErrors ?? this.showErrors,
    );
  }

  @override
  List<Object?> get props => [
        origin,
        originError,
        destination,
        destinationError,
        startTime,
        startTimeError,
        endTime,
        endTimeError,
        selectedDays,
        daysError,
        value,
        valueError,
        vehicleFeatures,
        observations,
        submitting,
        success,
        showErrors,
      ];
}
