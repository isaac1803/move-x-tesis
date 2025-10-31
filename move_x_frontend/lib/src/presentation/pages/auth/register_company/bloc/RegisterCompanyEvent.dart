import 'package:equatable/equatable.dart';

abstract class RegisterCompanyEvent extends Equatable {
  const RegisterCompanyEvent();

  @override
  List<Object?> get props => [];
}

class SubmitCompanyRegistration extends RegisterCompanyEvent {
  final String nombreEmpresa;
  final String razonSocial;
  final String nit;
  final DateTime fechaMatricula;
  final String correo;
  final String direccion;
  final String celular;
  final String tipoSociedad;
  final String nombreRepresentante;
  final String cedulaRepresentante;
  final String contrasena;
  final String confirmarContrasena;

  const SubmitCompanyRegistration({
    required this.nombreEmpresa,
    required this.razonSocial,
    required this.nit,
    required this.fechaMatricula,
    required this.correo,
    required this.direccion,
    required this.celular,
    required this.tipoSociedad,
    required this.nombreRepresentante,
    required this.cedulaRepresentante,
    required this.contrasena,
    required this.confirmarContrasena,
  });

  @override
  List<Object?> get props => [
        nombreEmpresa,
        razonSocial,
        nit,
        fechaMatricula,
        correo,
        direccion,
        celular,
        tipoSociedad,
        nombreRepresentante,
        cedulaRepresentante,
        contrasena,
        confirmarContrasena,
      ];
}

class NombreEmpresaChanged extends RegisterCompanyEvent {
  final String value;
  const NombreEmpresaChanged(this.value);

  @override
  List<Object> get props => [value];
}

class RazonSocialChanged extends RegisterCompanyEvent {
  final String value;
  const RazonSocialChanged(this.value);

  @override
  List<Object> get props => [value];
}

class NitChanged extends RegisterCompanyEvent {
  final String value;
  const NitChanged(this.value);

  @override
  List<Object> get props => [value];
}

class FechaMatriculaChanged extends RegisterCompanyEvent {
  final DateTime? value;
  const FechaMatriculaChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class CorreoChanged extends RegisterCompanyEvent {
  final String value;
  const CorreoChanged(this.value);

  @override
  List<Object> get props => [value];
}

class DireccionChanged extends RegisterCompanyEvent {
  final String value;
  const DireccionChanged(this.value);

  @override
  List<Object> get props => [value];
}

class CelularChanged extends RegisterCompanyEvent {
  final String value;
  const CelularChanged(this.value);

  @override
  List<Object> get props => [value];
}

class TipoSociedadChanged extends RegisterCompanyEvent {
  final String value;
  const TipoSociedadChanged(this.value);

  @override
  List<Object> get props => [value];
}

class NombreRepresentanteChanged extends RegisterCompanyEvent {
  final String value;
  const NombreRepresentanteChanged(this.value);

  @override
  List<Object> get props => [value];
}

class CedulaRepresentanteChanged extends RegisterCompanyEvent {
  final String value;
  const CedulaRepresentanteChanged(this.value);

  @override
  List<Object> get props => [value];
}

class ContrasenaChanged extends RegisterCompanyEvent {
  final String value;
  const ContrasenaChanged(this.value);

  @override
  List<Object> get props => [value];
}

class ConfirmarContrasenaChanged extends RegisterCompanyEvent {
  final String value;
  const ConfirmarContrasenaChanged(this.value);

  @override
  List<Object> get props => [value];
}