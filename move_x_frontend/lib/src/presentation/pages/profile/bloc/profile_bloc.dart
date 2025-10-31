import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/user_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserRepository userRepository;
  final AuthStorageService authStorageService;

  ProfileBloc(this.userRepository, this.authStorageService) : super(const ProfileState()) {
    on<LoadProfile>(_onLoadProfile);
    on<Logout>(_onLogout);
  }

  Future<void> _onLoadProfile(LoadProfile event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final userData = await userRepository.getUserProfile();
      emit(state.copyWith(isLoading: false, userData: userData, hasData: true));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        hasData: false,
      ));
    }
  }

  Future<void> _onLogout(Logout event, Emitter<ProfileState> emit) async {
    try {
      await userRepository.logout();
      // Reset the state to initial state after logout
      emit(const ProfileState());
    } catch (e) {
      // Even if logout fails, we still clear local data and reset state
      print('Error during logout: $e');
      emit(const ProfileState());
    }
  }
}
