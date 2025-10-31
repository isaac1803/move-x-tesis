class ArchivoAdjunto {
  final String url;
  final String tipo;
  final String nombre;
  final int tamano;

  ArchivoAdjunto({
    required this.url,
    required this.tipo,
    required this.nombre,
    required this.tamano,
  });

  factory ArchivoAdjunto.fromJson(Map<String, dynamic> json) {
    return ArchivoAdjunto(
      url: json['url'] ?? '',
      tipo: json['tipo'] ?? '',
      nombre: json['nombre'] ?? '',
      tamano: json['tamano'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'tipo': tipo,
      'nombre': nombre,
      'tamano': tamano,
    };
  }
}

class ChatMessage {
  final String id;
  final String viajeId;
  final String remitenteId;
  final String remitenteNombre;
  final String remitenteTipo;
  final String destinatarioId;
  final String destinatarioNombre;
  final String destinatarioTipo;
  final String tipo;
  final String contenido;
  final List<ArchivoAdjunto> archivos;
  final bool leido;
  final DateTime? leidoEn;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatMessage({
    required this.id,
    required this.viajeId,
    required this.remitenteId,
    required this.remitenteNombre,
    required this.remitenteTipo,
    required this.destinatarioId,
    required this.destinatarioNombre,
    required this.destinatarioTipo,
    required this.tipo,
    required this.contenido,
    required this.archivos,
    required this.leido,
    this.leidoEn,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    List<ArchivoAdjunto> archivosList = [];
    if (json['archivos'] != null) {
      archivosList = (json['archivos'] as List)
          .map((archivo) => ArchivoAdjunto.fromJson(archivo))
          .toList();
    }

    return ChatMessage(
      id: json['_id'] ?? '',
      viajeId: json['viajeId'] ?? '',
      remitenteId: json['remitenteId'] ?? '',
      remitenteNombre: json['remitenteNombre'] ?? '',
      remitenteTipo: json['remitenteTipo'] ?? '',
      destinatarioId: json['destinatarioId'] ?? '',
      destinatarioNombre: json['destinatarioNombre'] ?? '',
      destinatarioTipo: json['destinatarioTipo'] ?? '',
      tipo: json['tipo'] ?? 'texto',
      contenido: json['contenido'] ?? '',
      archivos: archivosList,
      leido: json['leido'] ?? false,
      leidoEn: json['leidoEn'] != null ? DateTime.parse(json['leidoEn']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'viajeId': viajeId,
      'remitenteId': remitenteId,
      'remitenteNombre': remitenteNombre,
      'remitenteTipo': remitenteTipo,
      'destinatarioId': destinatarioId,
      'destinatarioNombre': destinatarioNombre,
      'destinatarioTipo': destinatarioTipo,
      'tipo': tipo,
      'contenido': contenido,
      'archivos': archivos.map((a) => a.toJson()).toList(),
      'leido': leido,
      'leidoEn': leidoEn?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get esImagen => tipo == 'imagen';
  bool get esTexto => tipo == 'texto';
  bool get tieneArchivos => archivos.isNotEmpty;
}

class Conversacion {
  final String id;
  final String viajeId;
  final String empresaId;
  final String empresaNombre;
  final String? conductorId;
  final String? conductorNombre;
  final int mensajesNoLeidosEmpresa;
  final int mensajesNoLeidosConductor;
  final String? ultimoMensaje;
  final DateTime? ultimoMensajeFecha;
  final bool activa;
  final bool bloqueada;
  final DateTime createdAt;
  final DateTime updatedAt;

  Conversacion({
    required this.id,
    required this.viajeId,
    required this.empresaId,
    required this.empresaNombre,
    this.conductorId,
    this.conductorNombre,
    required this.mensajesNoLeidosEmpresa,
    required this.mensajesNoLeidosConductor,
    this.ultimoMensaje,
    this.ultimoMensajeFecha,
    required this.activa,
    required this.bloqueada,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversacion.fromJson(Map<String, dynamic> json) {
    return Conversacion(
      id: json['_id'] ?? '',
      viajeId: json['viajeId'] ?? '',
      empresaId: json['empresaId'] ?? '',
      empresaNombre: json['empresaNombre'] ?? '',
      conductorId: json['conductorId'],
      conductorNombre: json['conductorNombre'],
      mensajesNoLeidosEmpresa: json['mensajesNoLeidosEmpresa'] ?? 0,
      mensajesNoLeidosConductor: json['mensajesNoLeidosConductor'] ?? 0,
      ultimoMensaje: json['ultimoMensaje'],
      ultimoMensajeFecha: json['ultimoMensajeFecha'] != null
          ? DateTime.parse(json['ultimoMensajeFecha'])
          : null,
      activa: json['activa'] ?? true,
      bloqueada: json['bloqueada'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
