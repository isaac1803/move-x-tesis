import 'package:equatable/equatable.dart';

class RegisterCompanyState extends Equatable {
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final String? nombreEmpresaError;
  final String? razonSocialError;
  final String? nitError;
  final String? fechaMatriculaError;
  final String? correoError;
  final String? direccionError;
  final String? celularError;
  final String? tipoSociedadError;
  final String? nombreRepresentanteError;
  final String? cedulaRepresentanteError;
  final String? contrasenaError;
  final String? confirmarContrasenaError;

  const RegisterCompanyState({
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.nombreEmpresaError,
    this.razonSocialError,
    this.nitError,
    this.fechaMatriculaError,
    this.correoError,
    this.direccionError,
    this.celularError,
    this.tipoSociedadError,
    this.nombreRepresentanteError,
    this.cedulaRepresentanteError,
    this.contrasenaError,
    this.confirmarContrasenaError,
  });

  RegisterCompanyState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    String? nombreEmpresaError,
    String? razonSocialError,
    String? nitError,
    String? fechaMatriculaError,
    String? correoError,
    String? direccionError,
    String? celularError,
    String? tipoSociedadError,
    String? nombreRepresentanteError,
    String? cedulaRepresentanteError,
    String? contrasenaError,
    String? confirmarContrasenaError,
    // Banderas para limpiar errores
    bool clearNombreEmpresaError = false,
    bool clearRazonSocialError = false,
    bool clearNitError = false,
    bool clearFechaMatriculaError = false,
    bool clearCorreoError = false,
    bool clearDireccionError = false,
    bool clearCelularError = false,
    bool clearTipoSociedadError = false,
    bool clearNombreRepresentanteError = false,
    bool clearCedulaRepresentanteError = false,
    bool clearContrasenaError = false,
    bool clearConfirmarContrasenaError = false,
  }) {
    return RegisterCompanyState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage ?? this.errorMessage,
      nombreEmpresaError: clearNombreEmpresaError ? null : (nombreEmpresaError ?? this.nombreEmpresaError),
      razonSocialError: clearRazonSocialError ? null : (razonSocialError ?? this.razonSocialError),
      nitError: clearNitError ? null : (nitError ?? this.nitError),
      fechaMatriculaError: clearFechaMatriculaError ? null : (fechaMatriculaError ?? this.fechaMatriculaError),
      correoError: clearCorreoError ? null : (correoError ?? this.correoError),
      direccionError: clearDireccionError ? null : (direccionError ?? this.direccionError),
      celularError: clearCelularError ? null : (celularError ?? this.celularError),
      tipoSociedadError: clearTipoSociedadError ? null : (tipoSociedadError ?? this.tipoSociedadError),
      nombreRepresentanteError: clearNombreRepresentanteError ? null : (nombreRepresentanteError ?? this.nombreRepresentanteError),
      cedulaRepresentanteError: clearCedulaRepresentanteError ? null : (cedulaRepresentanteError ?? this.cedulaRepresentanteError),
      contrasenaError: clearContrasenaError ? null : (contrasenaError ?? this.contrasenaError),
      confirmarContrasenaError: clearConfirmarContrasenaError ? null : (confirmarContrasenaError ?? this.confirmarContrasenaError),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSuccess,
    errorMessage,
    nombreEmpresaError,
    razonSocialError,
    nitError,
    fechaMatriculaError,
    correoError,
    direccionError,
    celularError,
    tipoSociedadError,
    nombreRepresentanteError,
    cedulaRepresentanteError,
    contrasenaError,
    confirmarContrasenaError,
  ];
}