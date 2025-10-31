class CompanyTripsHistoryState {
  final List<Map<String, dynamic>> trips;
  final List<Map<String, dynamic>> filteredTrips;
  final Map<String, dynamic>? statistics;
  final bool isLoading;
  final String? errorMessage;
  final String? selectedFilter;

  CompanyTripsHistoryState({
    this.trips = const [],
    this.filteredTrips = const [],
    this.statistics,
    this.isLoading = false,
    this.errorMessage,
    this.selectedFilter,
  });

  CompanyTripsHistoryState copyWith({
    List<Map<String, dynamic>>? trips,
    List<Map<String, dynamic>>? filteredTrips,
    Map<String, dynamic>? statistics,
    bool? isLoading,
    String? errorMessage,
    String? selectedFilter,
  }) {
    return CompanyTripsHistoryState(
      trips: trips ?? this.trips,
      filteredTrips: filteredTrips ?? this.filteredTrips,
      statistics: statistics ?? this.statistics,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}
