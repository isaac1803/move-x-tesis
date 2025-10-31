import 'package:equatable/equatable.dart';

class SearchTripsState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<Map<String, dynamic>> trips;

  const SearchTripsState({
    this.isLoading = false,
    this.errorMessage,
    this.trips = const [],
  });

  SearchTripsState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Map<String, dynamic>>? trips,
  }) {
    return SearchTripsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      trips: trips ?? this.trips,
    );
  }

  

  @override
  List<Object?> get props => [isLoading, errorMessage, trips];
}