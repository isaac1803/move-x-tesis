import 'package:equatable/equatable.dart';

abstract class SearchDriversEvent extends Equatable {
  const SearchDriversEvent();

  @override
  List<Object?> get props => [];
}

class LoadAvailableDrivers extends SearchDriversEvent {}