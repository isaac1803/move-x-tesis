import 'package:equatable/equatable.dart';

abstract class SearchTripsEvent extends Equatable {
  const SearchTripsEvent();

  @override
  List<Object?> get props => [];
}

class LoadAvailableTrips extends SearchTripsEvent {}