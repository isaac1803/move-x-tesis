import 'package:flutter/material.dart';
import 'package:move_x_frontend/src/models/Trip.dart';
import 'package:move_x_frontend/src/data/services/chat_service.dart';

class InterestedDriversPage extends StatefulWidget {
  final Trip trip;
  const InterestedDriversPage({Key? key, required this.trip}) : super(key: key);

  @override
  State<InterestedDriversPage> createState() => _InterestedDriversPageState();
}

class _InterestedDriversPageState extends State<InterestedDriversPage> {
  final ChatService _chatService = ChatService();
  late Future<List<Map<String, dynamic>>> _driversFuture;

  @override
  void initState() {
    super.initState();
    print('🏁 InterestedDriversPage - initState');
    print('📦 Trip recibido: ${widget.trip.tripId}');
    print('📦 Trip nombre: ${widget.trip.nombreEmpresa}');
    _driversFuture = fetchInterestedDrivers(widget.trip.tripId);
  }

  Future<List<Map<String, dynamic>>> fetchInterestedDrivers(String tripId) async {
    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🔍 INICIO - fetchInterestedDrivers');
    print('📌 Trip ID recibido: $tripId');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      print('⏳ Llamando a ChatService.getConversacionesDelViaje...');

      // Obtener todas las conversaciones del viaje
      final conversaciones = await _chatService.getConversacionesDelViaje(tripId);

      print('📊 Respuesta recibida de ChatService');
      print('📊 Número de conversaciones: ${conversaciones.length}');

      if (conversaciones.isEmpty) {
        print('⚠️ Lista de conversaciones VACÍA');
        print('ℹ️ No hay conductores interesados aún');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        return [];
      }

      print('✅ Se encontraron ${conversaciones.length} conversaciones');
      print('');
      print('📋 Detalles de cada conversación:');
      for (var i = 0; i < conversaciones.length; i++) {
        final conv = conversaciones[i];
        print('  [$i] Conversacion ID: ${conv.id}');
        print('      Conductor: ${conv.conductorNombre} (ID: ${conv.conductorId})');
        print('      Último mensaje: ${conv.ultimoMensaje}');
        print('      Bloqueada: ${conv.bloqueada}');
        print('      Activa: ${conv.activa}');
      }

      // Filtrar conversaciones que tienen conductorId válido
      print('');
      print('🔍 Filtrando conversaciones con conductorId válido...');
      final conversacionesValidas = conversaciones.where((conv) {
        final esValida = conv.conductorId != null && conv.conductorId!.isNotEmpty;
        if (!esValida) {
          print('⚠️ Conversación sin conductorId válido - ConversacionID: ${conv.id}');
        }
        return esValida;
      }).toList();

      print('📊 Conversaciones válidas: ${conversacionesValidas.length} de ${conversaciones.length}');

      if (conversacionesValidas.isEmpty) {
        print('⚠️ No hay conversaciones con conductorId válido');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        return [];
      }

      // Convertir conversaciones a formato de conductores
      final drivers = conversacionesValidas.map((conv) {
        return {
          'id': conv.conductorId!,
          'nombre': conv.conductorNombre ?? 'Conductor',
          'foto': '', // TODO: Agregar foto si está disponible en el modelo
          'calificacion': 0.0, // TODO: Obtener calificación real si está disponible
          'totalViajes': 0,
          'celular': '', // TODO: Agregar celular si está disponible
          'conversacionId': conv.id,
          'mensajesNoLeidos': conv.mensajesNoLeidosEmpresa,
          'ultimoMensaje': conv.ultimoMensaje ?? '',
          'ultimoMensajeFecha': conv.ultimoMensajeFecha,
          'bloqueada': conv.bloqueada,
        };
      }).toList();

      print('');
      print('✅ Conductores procesados exitosamente: ${drivers.length}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('');

      return drivers;
    } catch (e, stackTrace) {
      print('');
      print('❌ ERROR al obtener conductores interesados');
      print('❌ Error: $e');
      print('❌ StackTrace: $stackTrace');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Conductores Interesados',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.015,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          color: Colors.white,
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Color.fromARGB(255, 07, 44, 66),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _driversFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Error al cargar conductores'),
                  SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          final drivers = snapshot.data ?? [];
          if (drivers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay conductores interesados aún',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Los conductores que escriban sobre este viaje aparecerán aquí',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: drivers.length,
            itemBuilder: (context, index) {
              final driver = drivers[index];
              final bool tieneNoLeidos = (driver['mensajesNoLeidos'] ?? 0) > 0;
              final bool estaBloqueada = driver['bloqueada'] ?? false;

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: estaBloqueada ? 0 : 2,
                color: estaBloqueada ? Colors.grey[200] : Colors.white,
                child: ListTile(
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        backgroundImage: driver['foto'] != null && driver['foto'].isNotEmpty
                            ? NetworkImage(driver['foto'])
                            : null,
                        backgroundColor: Color.fromARGB(255, 12, 62, 93),
                        child: driver['foto'] == null || driver['foto'].isEmpty
                            ? Icon(Icons.person, color: Colors.white)
                            : null,
                      ),
                      if (tieneNoLeidos && !estaBloqueada)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${driver['mensajesNoLeidos']}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          driver['nombre'],
                          style: TextStyle(
                            fontWeight: tieneNoLeidos ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (estaBloqueada)
                        Icon(Icons.lock, size: 16, color: Colors.grey),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (driver['ultimoMensaje'] != null && driver['ultimoMensaje'].isNotEmpty)
                        Text(
                          driver['ultimoMensaje'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: tieneNoLeidos ? FontWeight.bold : FontWeight.normal,
                            color: tieneNoLeidos ? Colors.black87 : Colors.grey,
                          ),
                        ),
                      if (estaBloqueada)
                        Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'Conversación bloqueada',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: estaBloqueada
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Esta conversación está bloqueada porque ya asignaste otro conductor'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      : () {
                          // Abrir chat con el conductor
                          Navigator.pushNamed(
                            context,
                            'chat',
                            arguments: {
                              'trip': widget.trip,
                              'conductorId': driver['id'],
                              'conductorNombre': driver['nombre'],
                            },
                          );
                        },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
