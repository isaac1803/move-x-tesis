import 'package:equatable/equatable.dart';

class SearchDriversState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<Map<String, dynamic>> drivers;

  const SearchDriversState({
    this.isLoading = false,
    this.errorMessage,
    this.drivers = const [],
  });

  SearchDriversState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<Map<String, dynamic>>? drivers,
  }) {
    return SearchDriversState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      drivers: drivers ?? this.drivers,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, drivers];
}