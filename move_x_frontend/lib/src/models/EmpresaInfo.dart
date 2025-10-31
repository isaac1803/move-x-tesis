class ContactoEmpresa {
  final String celular;
  final String email;
  final String direccion;
  final String nombreRepresentanteLegal;
  final String cedulaRepresentanteLegal;

  ContactoEmpresa({
    required this.celular,
    required this.email,
    required this.direccion,
    required this.nombreRepresentanteLegal,
    required this.cedulaRepresentanteLegal,
  });

  factory ContactoEmpresa.fromJson(Map<String, dynamic> json) {
    return ContactoEmpresa(
      celular: json['celular'] ?? '',
      email: json['email'] ?? '',
      direccion: json['direccion'] ?? '',
      nombreRepresentanteLegal: json['nombreRepresentanteLegal'] ?? '',
      cedulaRepresentanteLegal: json['cedulaRepresentanteLegal'] ?? '',
    );
  }
}

class EmpresaInfo {
  final String id;
  final String userId;
  final String tipo;
  final String nombreCompleto;
  final String nombreEmpresa;
  final String razonSocial;
  final String nit;
  final String? logo;
  final double calificacion;
  final int totalViajes;
  final bool verificado;
  final ContactoEmpresa contacto;
  final String tipoSociedad;
  final String fechaMatricula;

  EmpresaInfo({
    required this.id,
    required this.userId,
    required this.tipo,
    required this.nombreCompleto,
    required this.nombreEmpresa,
    required this.razonSocial,
    required this.nit,
    this.logo,
    required this.calificacion,
    required this.totalViajes,
    required this.verificado,
    required this.contacto,
    required this.tipoSociedad,
    required this.fechaMatricula,
  });

  factory EmpresaInfo.fromJson(Map<String, dynamic> json) {
    
    print(' EmpresaInfo.dart - Contacto object: ${json['contacto']}');

    if (json['contacto'] != null) {
      print(' EmpresaInfo.dart - Contacto fields:');
      print('  - celular: ${json['contacto']['celular']}');
      print('  - email: ${json['contacto']['email']}');
      print('  - direccion: ${json['contacto']['direccion']}');
      print('  - nombreRepresentanteLegal: ${json['contacto']['nombreRepresentanteLegal']}');
      print('  - cedulaRepresentanteLegal: ${json['contacto']['cedulaRepresentanteLegal']}');
    }

    // El backend devuelve los datos en el objeto 'contacto'
    final contactoData = json['contacto'] as Map<String, dynamic>?;

    return EmpresaInfo(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      tipo: json['tipo'] ?? 'empresa',
      nombreCompleto: json['nombreCompleto'] ?? json['nombreEmpresa'] ?? '',
      nombreEmpresa: json['nombreEmpresa'] ?? '',
      razonSocial: json['razonSocial'] ?? '',
      nit: json['nit'] ?? '',
      logo: json['logo'],
      calificacion: (json['calificacion'] is num)
          ? (json['calificacion'] as num).toDouble()
          : double.tryParse(json['calificacion']?.toString() ?? '0.0') ?? 0.0,
      totalViajes: json['totalViajes'] ?? 0,
      verificado: (json['verificado'] is bool)
          ? json['verificado']
          : (json['verificado'] == 1 || json['verificado'] == '1'),
      contacto: contactoData != null
          ? ContactoEmpresa.fromJson(contactoData)
          : ContactoEmpresa(
              celular: json['celular'] ?? '',
              email: json['email'] ?? '',
              direccion: json['direccion'] ?? '',
              nombreRepresentanteLegal: json['nombreRepresentanteLegal'] ?? '',
              cedulaRepresentanteLegal: json['cedulaRepresentanteLegal'] ?? '',
            ),
      tipoSociedad: json['tipoSociedad'] ?? '',
      fechaMatricula: json['fechaMatricula'] ?? '',
    );
  }

  // Método para debug - mostrar todos los valores del objeto
  void printDebugInfo() {
    print('🏢 EmpresaInfo Debug:');
    print('  - id: $id');
    print('  - userId: $userId');
    print('  - nombreEmpresa: $nombreEmpresa');
    print('  - celular: ${contacto.celular}');
    print('  - email: ${contacto.email}');
    print('  - direccion: ${contacto.direccion}');
    print('  - nombreRepresentanteLegal: ${contacto.nombreRepresentanteLegal}');
    print('  - cedulaRepresentanteLegal: ${contacto.cedulaRepresentanteLegal}');
    print('  - tipoSociedad: $tipoSociedad');
    print('  - fechaMatricula: $fechaMatricula');
    print('  - calificacion: $calificacion');
    print('  - totalViajes: $totalViajes');
    print('  - verificado: $verificado');
    print('  - logo: $logo');
  }

  String get logoUrl {
    if (logo != null && logo!.isNotEmpty) {
      return logo!;
    }
    return '';
  }
}
