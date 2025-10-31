import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/my_driver_trips_repository.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/bloc/DriverTripsHistoryEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/driver_trips_history/bloc/DriverTripsHistoryState.dart';

class DriverTripsHistoryBloc extends Bloc<DriverTripsHistoryEvent, DriverTripsHistoryState> {
  final DriverTripsHistoryRepository driverTripsHistoryRepository;

  DriverTripsHistoryBloc(this.driverTripsHistoryRepository) : super(DriverTripsHistoryState()) {
    on<LoadDriverTripsHistory>(_onLoadDriverTripsHistory);
    on<CancelTrip>(_onCancelTrip);
    on<LoadDriverTripsHistoryStatistics>(_onLoadDriverTripsHistoryStatistics);
    on<FilterTripsByStatus>(_onFilterTripsByStatus);
  }

  Future<void> _onLoadDriverTripsHistory(
    LoadDriverTripsHistory event,
    Emitter<DriverTripsHistoryState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final trips = await driverTripsHistoryRepository.getDriverTripsHistory();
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
    Emitter<DriverTripsHistoryState> emit,
  ) async {
    try {
      await driverTripsHistoryRepository.cancelTrip(event.tripId);

      // Recargar la lista de viajes después de cancelar
      add(LoadDriverTripsHistory());
    } catch (e) {
      emit(state.copyWith(
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadDriverTripsHistoryStatistics(
    LoadDriverTripsHistoryStatistics event,
    Emitter<DriverTripsHistoryState> emit,
  ) async {
    try {
      final statistics = await driverTripsHistoryRepository.getDriverTripsHistoryStatistics();
      emit(state.copyWith(statistics: statistics));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onFilterTripsByStatus(
    FilterTripsByStatus event,
    Emitter<DriverTripsHistoryState> emit,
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
