class Driver {
  final String id;
  final String userId;
  final String tipo;
  final String nombreCompleto;
  final String nombres;
  final String apellidos;
  final String fotoPerfil;
  final double calificacion;
  final int totalViajes;
  final bool verificado;
  final String? telefono;
  final String? email;
  final String? licencia;
  final String? experiencia; // años de experiencia
  final List<String>? especialidades; // tipos de carga que maneja
  final String? tipoVehiculo;
  final String? placaVehiculo;
  final bool disponible;

  Driver({
    required this.id,
    required this.userId,
    this.tipo = 'conductor',
    required this.nombreCompleto,
    required this.nombres,
    required this.apellidos,
    this.fotoPerfil = '',
    this.calificacion = 0.0,
    this.totalViajes = 0,
    this.verificado = false,
    this.telefono,
    this.email,
    this.licencia,
    this.experiencia,
    this.especialidades,
    this.tipoVehiculo,
    this.placaVehiculo,
    this.disponible = true,
  });

  // Getters de compatibilidad con código antiguo
  String get nombre => nombres;
  String get apellido => apellidos;
  String? get foto => fotoPerfil.isNotEmpty ? fotoPerfil : null;

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      tipo: json['tipo'] ?? 'conductor',
      nombreCompleto: json['nombreCompleto'] ?? '',
      nombres: json['nombres'] ?? json['nombre'] ?? '',
      apellidos: json['apellidos'] ?? json['apellido'] ?? '',
      fotoPerfil: json['fotoPerfil'] ?? json['foto'] ?? '',
      calificacion: json['calificacion'] != null
        ? double.tryParse(json['calificacion'].toString()) ?? 0.0
        : 0.0,
      totalViajes: json['totalViajes'] != null
        ? int.tryParse(json['totalViajes'].toString()) ?? 0
        : 0,
      verificado: json['verificado'] ?? false,
      telefono: json['telefono'],
      email: json['email'],
      licencia: json['licencia'],
      experiencia: json['experiencia'],
      especialidades: json['especialidades'] != null
        ? List<String>.from(json['especialidades'])
        : null,
      tipoVehiculo: json['tipoVehiculo'],
      placaVehiculo: json['placaVehiculo'],
      disponible: json['disponible'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'tipo': tipo,
      'nombreCompleto': nombreCompleto,
      'nombres': nombres,
      'apellidos': apellidos,
      'fotoPerfil': fotoPerfil,
      'calificacion': calificacion,
      'totalViajes': totalViajes,
      'verificado': verificado,
      'telefono': telefono,
      'email': email,
      'licencia': licencia,
      'experiencia': experiencia,
      'especialidades': especialidades,
      'tipoVehiculo': tipoVehiculo,
      'placaVehiculo': placaVehiculo,
      'disponible': disponible,
    };
  }
}
