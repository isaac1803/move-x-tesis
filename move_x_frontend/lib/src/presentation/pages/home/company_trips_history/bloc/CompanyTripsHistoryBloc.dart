import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/my_company_trips_repository.dart';
import 'package:move_x_frontend/src/presentation/pages/home/company_trips_history/bloc/CompanyTripsHistoryEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/company_trips_history/bloc/CompanyTripsHistoryState.dart';

class CompanyTripsHistoryBloc extends Bloc<CompanyTripsHistoryEvent, CompanyTripsHistoryState> {
  final CompanyTripsHistoryRepository companyTripsHistoryRepository;

  CompanyTripsHistoryBloc(this.companyTripsHistoryRepository) : super(CompanyTripsHistoryState()) {
    on<LoadCompanyTripsHistory>(_onLoadCompanyTripsHistory);
    on<CancelTrip>(_onCancelTrip);
    on<LoadCompanyTripsHistoryStatistics>(_onLoadCompanyTripsHistoryStatistics);
    on<FilterTripsByStatus>(_onFilterTripsByStatus);
  }

  Future<void> _onLoadCompanyTripsHistory(
    LoadCompanyTripsHistory event,
    Emitter<CompanyTripsHistoryState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final trips = await companyTripsHistoryRepository.getCompanyTripsHistory();
      emit(state.copyWith(
        trips: trips,
        filteredTrips: trips,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCancelTrip(
    CancelTrip event,
    Emitter<CompanyTripsHistoryState> emit,
  ) async {
    try {
      await companyTripsHistoryRepository.cancelTrip(event.tripId);

      // Recargar la lista de viajes después de cancelar
      add(LoadCompanyTripsHistory());
    } catch (e) {
      emit(state.copyWith(
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadCompanyTripsHistoryStatistics(
    LoadCompanyTripsHistoryStatistics event,
    Emitter<CompanyTripsHistoryState> emit,
  ) async {
    try {
      final statistics = await companyTripsHistoryRepository.getCompanyTripsHistoryStatistics();
      emit(state.copyWith(statistics: statistics));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onFilterTripsByStatus(
    FilterTripsByStatus event,
    Emitter<CompanyTripsHistoryState> emit,
  ) async {
    if (event.status == null || event.status!.isEmpty) {
      // Sin filtro, mostrar todos
      emit(state.copyWith(
        filteredTrips: state.trips,
        selectedFilter: null,
      ));
    } else {
      // Filtrar por estado
      final filtered = state.trips.where((trip) {
        final estado = trip['estado']?.toString().toLowerCase() ?? '';
        return estado == event.status!.toLowerCase();
      }).toList();

      emit(state.copyWith(
        filteredTrips: filtered,
        selectedFilter: event.status,
      ));
    }
  }
}
