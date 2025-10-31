import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/search_trips_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'search_trips_event.dart';
import 'search_trips_state.dart';

class SearchTripsBloc extends Bloc<SearchTripsEvent, SearchTripsState> {
  final SearchTripsRepository searchTripsRepository;
  final AuthStorageService authStorageService;

  SearchTripsBloc(this.searchTripsRepository, this.authStorageService) : super(const SearchTripsState()) {
    on<LoadAvailableTrips>(_onLoadAvailableTrips);
  }

  Future<void> _onLoadAvailableTrips(LoadAvailableTrips event, Emitter<SearchTripsState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final trips = await searchTripsRepository.getAvailableTrips();
      emit(state.copyWith(isLoading: false, trips: trips));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        trips: [],
      ));
    }
  }
}