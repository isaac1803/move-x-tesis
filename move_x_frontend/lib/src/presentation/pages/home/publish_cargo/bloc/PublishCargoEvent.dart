
import 'package:equatable/equatable.dart';

abstract class PublishCargoEvent extends Equatable {
  const PublishCargoEvent();

  @override
  List<Object?> get props => [];
}

class OriginCityChanged extends PublishCargoEvent {
  final String origin;
  const OriginCityChanged(this.origin);

  @override
  List<Object?> get props => [origin];
}

class DestinationCityChanged extends PublishCargoEvent {
  final String destination;
  const DestinationCityChanged(this.destination);

  @override
  List<Object?> get props => [destination];
}

class VehicleTypeChanged extends PublishCargoEvent {
  final String vehicleType;
  const VehicleTypeChanged(this.vehicleType);

  @override
  List<Object?> get props => [vehicleType];
}

class BodyTypeChanged extends PublishCargoEvent {
  final String bodyType;
  const BodyTypeChanged(this.bodyType);

  @override
  List<Object?> get props => [bodyType];
}

class CargoTypeChanged extends PublishCargoEvent {
  final String cargoType;
  const CargoTypeChanged(this.cargoType);

  @override
  List<Object?> get props => [cargoType];
}

class WeightChanged extends PublishCargoEvent {
  final String weight;
  const WeightChanged(this.weight);

  @override
  List<Object?> get props => [weight];
}

class WidthChanged extends PublishCargoEvent {
  final String width;
  const WidthChanged(this.width);

  @override
  List<Object?> get props => [width];
}

class HeightChanged extends PublishCargoEvent {
  final String height;
  const HeightChanged(this.height);

  @override
  List<Object?> get props => [height];
}

class LengthChanged extends PublishCargoEvent {
  final String length;
  const LengthChanged(this.length);

  @override
  List<Object?> get props => [length];
}

class TravelDateChanged extends PublishCargoEvent {
  final DateTime? travelDate;
  const TravelDateChanged(this.travelDate);

  @override
  List<Object?> get props => [travelDate];
}

class ValueChangedBloc extends PublishCargoEvent {
  final String value;
  const ValueChangedBloc(this.value);

  @override
  List<Object?> get props => [value];
}

class ObservationsChanged extends PublishCargoEvent {
  final String observations;
  const ObservationsChanged(this.observations);

  @override
  List<Object?> get props => [observations];
}

class SubmitPressed extends PublishCargoEvent {
  const SubmitPressed();
}
