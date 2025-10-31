import 'package:equatable/equatable.dart';

class RegisterDriverState extends Equatable {
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final String? nombresError;
  final String? apellidosError;
  final String? numeroDocumentoError;
  final String? fechaNacimientoError;
  final String? correoError;
  final String? lugarResidenciaError;
  final String? celularError;
  final String? contrasenaError;
  final String? confirmarContrasenaError;

  const RegisterDriverState({
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.nombresError,
    this.apellidosError,
    this.numeroDocumentoError,
    this.fechaNacimientoError,
    this.correoError,
    this.lugarResidenciaError,
    this.celularError,
    this.contrasenaError,
    this.confirmarContrasenaError,
  });

  RegisterDriverState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    String? nombresError,
    String? apellidosError,
    String? numeroDocumentoError,
    String? fechaNacimientoError,
    String? correoError,
    String? lugarResidenciaError,
    String? celularError,
    String? contrasenaError,
    String? confirmarContrasenaError,
    // Banderas para limpiar errores en los campos (Registro Conductor)
    bool clearNombresError = false,
    bool clearApellidosError = false,
    bool clearNumeroDocumentoError = false,
    bool clearFechaNacimientoError = false,
    bool clearCorreoError = false,
    bool clearLugarResidenciaError = false,
    bool clearCelularError = false,
    bool clearContrasenaError = false,
    bool clearConfirmarContrasenaError = false,
  }) {
    return RegisterDriverState(
    isLoading: isLoading ?? this.isLoading,
    isSuccess: isSuccess ?? this.isSuccess,
    errorMessage: errorMessage ?? this.errorMessage,
    nombresError: clearNombresError ? null : (nombresError ?? this.nombresError),
    apellidosError: clearApellidosError ? null : (apellidosError ?? this.apellidosError),
    numeroDocumentoError: clearNumeroDocumentoError ? null : (numeroDocumentoError ?? this.numeroDocumentoError),
    fechaNacimientoError: clearFechaNacimientoError ? null : (fechaNacimientoError ?? this.fechaNacimientoError),
    correoError: clearCorreoError ? null : (correoError ?? this.correoError),
    lugarResidenciaError: clearLugarResidenciaError ? null : (lugarResidenciaError ?? this.lugarResidenciaError),
    celularError: clearCelularError ? null : (celularError ?? this.celularError),
    contrasenaError: clearContrasenaError ? null : (contrasenaError ?? this.contrasenaError),
    confirmarContrasenaError: clearConfirmarContrasenaError ? null : (confirmarContrasenaError ?? this.confirmarContrasenaError),
  );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSuccess,
    errorMessage,
    nombresError,
    apellidosError,
    numeroDocumentoError,
    fechaNacimientoError,
    correoError,
    lugarResidenciaError,
    celularError,
    contrasenaError,
    confirmarContrasenaError,
  ];
}
