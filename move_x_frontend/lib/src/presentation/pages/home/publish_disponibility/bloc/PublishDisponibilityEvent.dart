
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class PublishDisponibilityEvent extends Equatable {
  const PublishDisponibilityEvent();

  @override
  List<Object?> get props => [];
}

class OriginChanged extends PublishDisponibilityEvent {
  final String origin;
  const OriginChanged(this.origin);

  @override
  List<Object?> get props => [origin];
}

class DestinationChanged extends PublishDisponibilityEvent {
  final String destination;
  const DestinationChanged(this.destination);

  @override
  List<Object?> get props => [destination];
}

class StartTimeChanged extends PublishDisponibilityEvent {
  final TimeOfDay? startTime;
  const StartTimeChanged(this.startTime);

  @override
  List<Object?> get props => [startTime];
}

class EndTimeChanged extends PublishDisponibilityEvent {
  final TimeOfDay? endTime;
  const EndTimeChanged(this.endTime);

  @override
  List<Object?> get props => [endTime];
}

class ToggleDay extends PublishDisponibilityEvent {
  final String day;
  const ToggleDay(this.day);

  @override
  List<Object?> get props => [day];
}

class ValueChangedDisp extends PublishDisponibilityEvent {
  final String value;
  const ValueChangedDisp(this.value);

  @override
  List<Object?> get props => [value];
}

class ObservationsChangedDisp extends PublishDisponibilityEvent {
  final String observations;
  const ObservationsChangedDisp(this.observations);

  @override
  List<Object?> get props => [observations];
}

class LoadVehicleFeatures extends PublishDisponibilityEvent {
  final String features;
  const LoadVehicleFeatures(this.features);

  @override
  List<Object?> get props => [features];
}

class SubmitDisponibilityPressed extends PublishDisponibilityEvent {
  const SubmitDisponibilityPressed();
}
