import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:move_x_frontend/src/config/api_config.dart';
import 'RegisterCompanyEvent.dart';
import 'RegisterCompanyState.dart';

class RegisterCompanyBloc extends Bloc<RegisterCompanyEvent, RegisterCompanyState> {
  RegisterCompanyBloc() : super(const RegisterCompanyState()) {
    on<SubmitCompanyRegistration>(_onSubmitCompanyRegistration);

    // Limpiar errores cuando el usuario hace TAP en el campo
    on<NombreEmpresaChanged>((event, emit) {
      emit(state.copyWith(clearNombreEmpresaError: true));
    });

    on<RazonSocialChanged>((event, emit) {
      emit(state.copyWith(clearRazonSocialError: true));
    });

    on<NitChanged>((event, emit) {
      emit(state.copyWith(clearNitError: true));
    });

    on<FechaMatriculaChanged>((event, emit) {
      emit(state.copyWith(clearFechaMatriculaError: true));
    });

    on<CorreoChanged>((event, emit) {
      emit(state.copyWith(clearCorreoError: true));
    });

    on<DireccionChanged>((event, emit) {
      emit(state.copyWith(clearDireccionError: true));
    });

    on<CelularChanged>((event, emit) {
      emit(state.copyWith(clearCelularError: true));
    });

    on<TipoSociedadChanged>((event, emit) {
      emit(state.copyWith(clearTipoSociedadError: true));
    });

    on<NombreRepresentanteChanged>((event, emit) {
      emit(state.copyWith(clearNombreRepresentanteError: true));
    });

    on<CedulaRepresentanteChanged>((event, emit) {
      emit(state.copyWith(clearCedulaRepresentanteError: true));
    });

    on<ContrasenaChanged>((event, emit) {
      emit(state.copyWith(clearContrasenaError: true));
    });

    on<ConfirmarContrasenaChanged>((event, emit) {
      emit(state.copyWith(clearConfirmarContrasenaError: true));
    });
  }

  Future<void> _onSubmitCompanyRegistration(
    SubmitCompanyRegistration event,
    Emitter<RegisterCompanyState> emit,
  ) async {
    // Validaciones del lado del cliente
    String? nombreEmpresaError;
    String? razonSocialError;
    String? nitError;
    String? fechaMatriculaError;
    String? correoError;
    String? direccionError;
    String? celularError;
    String? tipoSociedadError;
    String? nombreRepresentanteError;
    String? cedulaRepresentanteError;
    String? contrasenaError;
    String? confirmarContrasenaError;

    // Validar nombre empresa
    if (event.nombreEmpresa.trim().isEmpty) {
      nombreEmpresaError = 'El nombre de la empresa es requerido';
    } else if (event.nombreEmpresa.trim().length < 2) {
      nombreEmpresaError = 'El nombre de la empresa debe tener al menos 2 caracteres';
    }

    // Validar razón social
    if (event.razonSocial.trim().isEmpty) {
      razonSocialError = 'La razón social es requerida';
    } else if (event.razonSocial.trim().length < 2) {
      razonSocialError = 'La razón social debe tener al menos 2 caracteres';
    }

    // Validar NIT
    if (event.nit.trim().isEmpty) {
      nitError = 'El NIT es requerido';
    } else if (event.nit.trim().length < 9) {
      nitError = 'El NIT debe tener al menos 9 caracteres';
    }

    // Validar fecha de matrícula
    if (event.fechaMatricula.year == 1900) {
      fechaMatriculaError = 'La fecha de matrícula es requerida';
    }

    // Validar correo
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (event.correo.trim().isEmpty) {
      correoError = 'El correo es requerido';
    } else if (!emailRegex.hasMatch(event.correo)) {
      correoError = 'Formato de correo inválido';
    }

    // Validar dirección
    if (event.direccion.trim().isEmpty) {
      direccionError = 'La dirección es requerida';
    }

    // Validar celular
    final phoneRegex = RegExp(r'^\d{10}$');
    if (event.celular.trim().isEmpty) {
      celularError = 'El celular es requerido';
    } else if (!phoneRegex.hasMatch(event.celular.replaceAll(RegExp(r'\s+'), ''))) {
      celularError = 'El celular debe tener 10 dígitos';
    }

    // Validar tipo de sociedad
    if (event.tipoSociedad.trim().isEmpty) {
      tipoSociedadError = 'El tipo de sociedad es requerido';
    }

    // Validar nombre representante
    if (event.nombreRepresentante.trim().isEmpty) {
      nombreRepresentanteError = 'El nombre del representante es requerido';
    } else if (event.nombreRepresentante.trim().length < 2) {
      nombreRepresentanteError = 'El nombre del representante debe tener al menos 2 caracteres';
    }

    // Validar cédula representante
    if (event.cedulaRepresentante.trim().isEmpty) {
      cedulaRepresentanteError = 'La cédula del representante es requerida';
    } else if (event.cedulaRepresentante.trim().length < 5) {
      cedulaRepresentanteError = 'La cédula del representante debe tener al menos 5 caracteres';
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
    if (nombreEmpresaError != null ||
        razonSocialError != null ||
        nitError != null ||
        fechaMatriculaError != null ||
        correoError != null ||
        direccionError != null ||
        celularError != null ||
        tipoSociedadError != null ||
        nombreRepresentanteError != null ||
        cedulaRepresentanteError != null ||
        contrasenaError != null ||
        confirmarContrasenaError != null) {
      emit(state.copyWith(
        nombreEmpresaError: nombreEmpresaError,
        razonSocialError: razonSocialError,
        nitError: nitError,
        fechaMatriculaError: fechaMatriculaError,
        correoError: correoError,
        direccionError: direccionError,
        celularError: celularError,
        tipoSociedadError: tipoSociedadError,
        nombreRepresentanteError: nombreRepresentanteError,
        cedulaRepresentanteError: cedulaRepresentanteError,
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
      clearNombreEmpresaError: true,
      clearRazonSocialError: true,
      clearNitError: true,
      clearFechaMatriculaError: true,
      clearCorreoError: true,
      clearDireccionError: true,
      clearCelularError: true,
      clearTipoSociedadError: true,
      clearNombreRepresentanteError: true,
      clearCedulaRepresentanteError: true,
      clearContrasenaError: true,
      clearConfirmarContrasenaError: true,
    ));

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/auth/register/empresa'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nombreEmpresa': event.nombreEmpresa.trim(),
          'razonSocial': event.razonSocial.trim(),
          'nit': event.nit.trim(),
          'fechaMatricula': event.fechaMatricula.toIso8601String(),
          'email': event.correo.trim().toLowerCase(),
          'direccion': event.direccion.trim(),
          'celular': event.celular.trim(),
          'tipoSociedad': event.tipoSociedad.trim(),
          'nombreRepresentanteLegal': event.nombreRepresentante.trim(),
          'cedulaRepresentanteLegal': event.cedulaRepresentante.trim(),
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