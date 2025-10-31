import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/user_repository.dart';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'ProfileCompanyEvent.dart';
import 'ProfileCompanyState.dart';

class ProfileCompanyBloc extends Bloc<ProfileCompanyEvent, ProfileCompanyState> {
  final UserRepository userRepository;
  final AuthStorageService authStorageService;

  ProfileCompanyBloc(this.userRepository, this.authStorageService) : super(const ProfileCompanyState()) {
    on<LoadProfileCompany>(_onLoadProfileCompany);
    on<Logout>(_onLogout);
  }

  Future<void> _onLoadProfileCompany(LoadProfileCompany event, Emitter<ProfileCompanyState> emit) async {
    
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final userData = await userRepository.getUserProfileCompany();
      emit(state.copyWith(isLoading: false, userData: userData, hasData: true));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        hasData: false,
      ));
    }
  }

  Future<void> _onLogout(Logout event, Emitter<ProfileCompanyState> emit) async {
    try {
      await userRepository.logout();
      // Reset the state to initial state after logout
      emit(const ProfileCompanyState());
    } catch (e) {
      // Even if logout fails, we still clear local data and reset state
      print('Error during logout: $e');
      emit(const ProfileCompanyState());
    }
  }
}
