// import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/data/repositories/auth_repository.dart';  //! !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/auth/login/bloc/LoginState.dart';
import 'package:move_x_frontend/src/presentation/utils/BlocFormItem.dart';

/*
Con bloc se deben definir los estados "LoginState.dart", son los datos que van a cambiar.

los eventos que son las acciones/eventos "LoginEvent" que se van a realizar

finalmente el bloc (este archivo) que es el encargado de manejar los estados y eventos 
y emitir los cambios en los estados
*/
//- EN RESUMEN LOS ON LEEN LOS CAMBIOS DE ESTADO Y LOS EMITEN

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository authRepository;
  final AuthStorageService authStorageService;
  final formKey = GlobalKey<FormState>();

  LoginBloc(this.authRepository, this.authStorageService) : super(LoginState()) {
    //! Inicializar el formulario
    on<LoginInitEvent>((event, emit) { //(LoginEvent, LoginState)
      emit(state.copyWith(formKey: formKey));
    });

    //! Actualizar el email en el estado
    on<EmailChanged>((event, emit) { //(LoginEvent, LoginState)
      emit(state.copyWith(
        email: BlocformItem(
          value: event.email.value,
          error: null, // No validar en tiempo real, solo al enviar
        ),
        formKey: formKey,
        clearErrorMessage: true, // Limpiar mensaje de error del backend
        clearSuccess: true, // Limpiar estado de éxito al cambiar email
      ));
    });

    //! Actualizar la contraseña en el estado
    on<PasswordChanged>((event, emit) {//(LoginEvent, LoginState)
      emit(state.copyWith(
        password: BlocformItem(
          value: event.password.value,
          error: null, // No validar en tiempo real, solo al enviar
        ),
        formKey: formKey,
        clearErrorMessage: true, // Limpiar mensaje de error del backend
        clearSuccess: true, // Limpiar estado de éxito al cambiar email
      ));
    });

    //! Manejar el envío del formulario
    on<LoginSubmitted>((event, emit) async {//(LoginEvent, LoginState)
      String? emailError;
      String? passwordError;

      // Validar email
      if (state.email.value.isEmpty) {
        emailError = 'El email es requerido';
      } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(state.email.value)) {
        emailError = 'Formato de email inválido';
      }

      // Validar contraseña
      if (state.password.value.isEmpty) {
        passwordError = 'La contraseña es requerida';
      } else if (state.password.value.length < 8 ||
          state.password.value.length > 16 ||
          !state.password.value.contains(RegExp(r'[0-9]')) ||
          !state.password.value.contains(RegExp(r'[a-z]')) ||
          !state.password.value.contains(RegExp(r'[A-Z]')) ||
          !state.password.value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
        passwordError =
            'La contraseña debe tener entre 8 y 16 caracteres, al menos una letra mayúscula, una letra minúscula, un número y un caracter especial';
      }

      // Si hay errores de validación, emitir estado con errores
      if (emailError != null || passwordError != null) {
        emit(state.copyWith(
          email: BlocformItem(value: state.email.value, error: emailError),
          password: BlocformItem(value: state.password.value, error: passwordError),
          clearErrorMessage: true, // Limpiar mensaje de error del backend
          clearSuccess: true, // Limpiar estado de éxito al cambiar email
        ));
        return;
      }

      emit(state.copyWith(isLoading: true, errorMessage: null, clearSuccess: true )); // Limpiar mensaje de error del backend

      try {
        final result = await authRepository.login(state.email.value, state.password.value);

        // Guardar el token y datos del usuario usando AuthStorageService
        await authStorageService.saveToken(result['access_token']);
        await authStorageService.saveUserData(
          userId: result['user']['id'],
          email: result['user']['email'],
          role: result['user']['role'],
        );

        emit(state.copyWith(isLoading: false, isSuccess: true));
      } catch (e) {
        // Solo mostrar errores del backend, no de validación del cliente
        emit(state.copyWith(isLoading: false, errorMessage: e.toString(), clearSuccess: true ));
      }
    });

    //! Limpiar el mensaje de error
    on<ClearErrorMessage>((event, emit){
      emit(state.copyWith(clearErrorMessage: true, clearSuccess: true)); // Limpiar mensaje de error del backend
    });

    //! Manejar el logout
    on<ResetLoginState>((event, emit) {
      emit(LoginState()); // Resetear a estado inicial
    });
  }
}
