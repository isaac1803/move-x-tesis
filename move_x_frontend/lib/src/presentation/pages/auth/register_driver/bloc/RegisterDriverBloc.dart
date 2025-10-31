import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:move_x_frontend/src/config/api_config.dart';
import 'RegisterDriverEvent.dart';
import 'RegisterDriverState.dart';

class RegisterDriverBloc extends Bloc<RegisterDriverEvent, RegisterDriverState> {
  RegisterDriverBloc() : super(const RegisterDriverState()) {
    on<SubmitDriverRegistration>(_onSubmitDriverRegistration);
    
    // Limpiar errores cuando el usuario hace TAP en el campo
    on<NombresChanged>((event, emit) {
      emit(state.copyWith(clearNombresError: true));
    });

    on<ApellidosChanged>((event, emit) {
      emit(state.copyWith(clearApellidosError: true));
    });

    on<NumeroDocumentoChanged>((event, emit) {
      emit(state.copyWith(clearNumeroDocumentoError: true));
    });

    on<FechaNacimientoChanged>((event, emit) {
      emit(state.copyWith(clearFechaNacimientoError: true));
    });

    on<CorreoChanged>((event, emit) {
      emit(state.copyWith(clearCorreoError: true));
    });

    on<LugarResidenciaChanged>((event, emit) {
      emit(state.copyWith(clearLugarResidenciaError: true));
    });

    on<CelularChanged>((event, emit) {
      emit(state.copyWith(clearCelularError: true));
    });

    on<ContrasenaChanged>((event, emit) {
      emit(state.copyWith(clearContrasenaError: true));
    });

    on<ConfirmarContrasenaChanged>((event, emit) {
      emit(state.copyWith(clearConfirmarContrasenaError: true));
    });
  }

  Future<void> _onSubmitDriverRegistration(
    SubmitDriverRegistration event,
    Emitter<RegisterDriverState> emit,
  ) async {
    // Validaciones del lado del cliente
    String? nombresError;
    String? apellidosError;
    String? numeroDocumentoError;
    String? fechaNacimientoError;
    String? correoError;
    String? lugarResidenciaError;
    String? celularError;
    String? contrasenaError;
    String? confirmarContrasenaError;

    // Validar nombres
    if (event.nombres.trim().isEmpty) {
      nombresError = 'Los nombres son requeridos';
    } else if (event.nombres.trim().length < 2) {
      nombresError = 'Los nombres deben tener al menos 2 caracteres';
    }

    // Validar apellidos
    if (event.apellidos.trim().isEmpty) {
      apellidosError = 'Los apellidos son requeridos';
    } else if (event.apellidos.trim().length < 2) {
      apellidosError = 'Los apellidos deben tener al menos 2 caracteres';
    }

    // Validar número de documento
    if (event.numeroDocumento.trim().isEmpty) {
      numeroDocumentoError = 'El número de documento es requerido';
    } else if (event.numeroDocumento.trim().length < 5) {
      numeroDocumentoError = 'El número de documento debe tener al menos 5 caracteres';
    }

    // Validar fecha de nacimiento
    if (event.fechaNacimiento == DateTime(1900, 1, 1) || 
        event.fechaNacimiento.year == 1900) {
      fechaNacimientoError = 'La fecha de nacimiento es requerida';
    } else {
      // Validar que sea mayor de edad (18 años)
      final now = DateTime.now();
      final age = now.year - event.fechaNacimiento.year;
      final monthDiff = now.month - event.fechaNacimiento.month;
      final dayDiff = now.day - event.fechaNacimiento.day;
      
      final isOldEnough = age > 18 || (age == 18 && (monthDiff > 0 || (monthDiff == 0 && dayDiff >= 0)));
      
      if (!isOldEnough) {
        fechaNacimientoError = 'Debes ser mayor de 18 años';
      }
    }

    // Validar correo
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (event.correo.trim().isEmpty) {
      correoError = 'El correo es requerido';
    } else if (!emailRegex.hasMatch(event.correo)) {
      correoError = 'Formato de correo inválido';
    }

    // Validar lugar de residencia
    if (event.lugarResidencia.trim().isEmpty) {
      lugarResidenciaError = 'El lugar de residencia es requerido';
    }

    // Validar celular
    final phoneRegex = RegExp(r'^\d{10}$');
    if (event.celular.trim().isEmpty) {
      celularError = 'El celular es requerido';
    } else if (!phoneRegex.hasMatch(event.celular.replaceAll(RegExp(r'\s+'), ''))) {
      celularError = 'El celular debe tener 10 dígitos';
    }

    // Validar contraseña
    if (event.contrasena.trim().isEmpty) {
      contrasenaError = 'La contraseña es requerida';
    } else if (event.contrasena.length < 8 || event.contrasena.length > 16) {
      contrasenaError = 'La contraseña debe tener entre 8 y 16 caracteres';
    } else {
      final hasUppercase = RegExp(r'[A-Z]').hasMatch(event.contrasena);
      final hasLowercase = RegExp(r'[a-z]').hasMatch(event.contrasena);
      final hasDigit = RegExp(r'\d').hasMatch(event.contrasena);
      final hasSpecialChar = RegExp(r'[@$!%*?&.]').hasMatch(event.contrasena);
      
      if (!hasUppercase || !hasLowercase || !hasDigit || !hasSpecialChar) {
        contrasenaError = 'La contraseña debe contener al menos una mayúscula, una minúscula, un número y un carácter especial';
      }
    }

    // Validar confirmación de contraseña
    if (event.confirmarContrasena.isEmpty) {
      confirmarContrasenaError = 'La confirmación de contraseña es requerida';
    } else if (event.contrasena != event.confirmarContrasena) {
      confirmarContrasenaError = 'Las contraseñas no coinciden';
    }

    // Si hay errores de validación, emitir estado con errores
    if (nombresError != null ||
        apellidosError != null ||
        numeroDocumentoError != null ||
        fechaNacimientoError != null ||
        correoError != null ||
        lugarResidenciaError != null ||
        celularError != null ||
        contrasenaError != null ||
        confirmarContrasenaError != null) {
      emit(state.copyWith(
        nombresError: nombresError,
        apellidosError: apellidosError,
        numeroDocumentoError: numeroDocumentoError,
        fechaNacimientoError: fechaNacimientoError,
        correoError: correoError,
        lugarResidenciaError: lugarResidenciaError,
        celularError: celularError,
        contrasenaError: contrasenaError,
        confirmarContrasenaError: confirmarContrasenaError,
      ));
      return;
    }

    // Si no hay errores, proceder con el registro
    emit(state.copyWith(
      isLoading: true,
      isSuccess: false,
      errorMessage: null,
      clearNombresError: true,
      clearApellidosError: true,
      clearNumeroDocumentoError: true,
      clearFechaNacimientoError: true,
      clearCorreoError: true,
      clearLugarResidenciaError: true,
      clearCelularError: true,
      clearContrasenaError: true,
      clearConfirmarContrasenaError: true,
    ));

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/auth/register/conductor'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombres': event.nombres.trim(),
          'apellidos': event.apellidos.trim(),
          'numeroDocumento': event.numeroDocumento.trim(),
          'fechaNacimiento': event.fechaNacimiento.toIso8601String(),
          'email': event.correo.trim().toLowerCase(),
          'lugarResidencia': event.lugarResidencia.trim(),
          'celular': event.celular.trim(),
          'password': event.contrasena,
          'confirmarPassword': event.confirmarContrasena,
        }),
      );

      if (response.statusCode == 201) {
        emit(state.copyWith(isLoading: false, isSuccess: true));
      } else {
        final errorData = jsonDecode(response.body);
        emit(state.copyWith(
          isLoading: false,
          errorMessage: errorData['message'] ?? 'Error al registrar. Código: ${response.statusCode}',
        ));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'Error de conexión: ${e.toString()}'));
    }
  }
}