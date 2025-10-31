import 'package:equatable/equatable.dart';

abstract class RegisterDriverEvent extends Equatable {
  const RegisterDriverEvent();

  @override
  List<Object?> get props => [];
}

class SubmitDriverRegistration extends RegisterDriverEvent {
  final String nombres;
  final String apellidos;
  final String numeroDocumento;
  final DateTime fechaNacimiento;
  final String correo;
  final String lugarResidencia;
  final String celular;
  final String contrasena;
  final String confirmarContrasena;

  const SubmitDriverRegistration({
    required this.nombres,
    required this.apellidos,
    required this.numeroDocumento,
    required this.fechaNacimiento,
    required this.correo,
    required this.lugarResidencia,
    required this.celular,
    required this.contrasena,
    required this.confirmarContrasena,
  });

  @override
  List<Object?> get props => [
        nombres,
        apellidos,
        numeroDocumento,
        fechaNacimiento,
        correo,
        lugarResidencia,
        celular,
        contrasena,
        confirmarContrasena,
      ];
}

class NombresChanged extends RegisterDriverEvent {
  final String value;
  const NombresChanged(this.value);
  
  @override
  List<Object> get props => [value];
}

class ApellidosChanged extends RegisterDriverEvent {
  final String value;
  const ApellidosChanged(this.value);
  
  @override
  List<Object> get props => [value];
}

class FechaNacimientoChanged extends RegisterDriverEvent {
  final DateTime? value;
  const FechaNacimientoChanged(this.value);
  
  @override
  List<Object?> get props => [value];
}

class CorreoChanged extends RegisterDriverEvent {
  final String value;
  const CorreoChanged(this.value);
  
  @override
  List<Object> get props => [value];
}

class LugarResidenciaChanged extends RegisterDriverEvent {
  final String value;
  const LugarResidenciaChanged(this.value);
  
  @override
  List<Object> get props => [value];
}

class CelularChanged extends RegisterDriverEvent {
  final String value;
  const CelularChanged(this.value);
  
  @override
  List<Object> get props => [value];
}

class ContrasenaChanged extends RegisterDriverEvent {
  final String value;
  const ContrasenaChanged(this.value);
  
  @override
  List<Object> get props => [value];
}

class ConfirmarContrasenaChanged extends RegisterDriverEvent {
  final String value;
  const ConfirmarContrasenaChanged(this.value);

  @override
  List<Object> get props => [value];
}

class NumeroDocumentoChanged extends RegisterDriverEvent {
  final String value;
  const NumeroDocumentoChanged(this.value);

  @override
  List<Object> get props => [value];
}