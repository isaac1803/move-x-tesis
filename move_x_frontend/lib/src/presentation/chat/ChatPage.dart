import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/ChatMessage.dart';
import '../../models/EmpresaInfo.dart';
import '../../models/Trip.dart';
import '../../data/services/chat_service.dart';
import '../../data/services/auth_storage_service.dart';

class ChatPage extends StatefulWidget {
  final Trip trip;
  final EmpresaInfo? empresaInfo;

  const ChatPage({
    Key? key,
    required this.trip,
    this.empresaInfo,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ChatService _chatService = ChatService();
  final AuthStorageService _authStorage = AuthStorageService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();

  List<ChatMessage> _messages = [];
  List<File> _selectedImages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _currentUserId;
  String? _currentUserRole;
  String? _conversationConductorId; // ID del conductor con quien se está conversando (cuando es empresa)
  String? _conversationConductorNombre; // Nombre del conductor (cuando es empresa)
  EmpresaInfo? _empresaInfo;
  Map<String, dynamic>? _cargaInfo;
  bool _isLoadingCarga = false;

  @override
  void initState() {
    super.initState();
    _initChat();
  }

  Future<void> _initChat() async {
    try {
      // Obtener userId y role actual
      _currentUserId = await _authStorage.getUserId();
      _currentUserRole = await _authStorage.getUserRole();
      print('🆔 Current User ID: $_currentUserId');
      print('👤 Current User Role: $_currentUserRole');

      // Validar que tenemos el userId
      if (_currentUserId == null || _currentUserId!.isEmpty) {
        print('❌ No se pudo obtener el userId del usuario actual');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: No se pudo identificar al usuario. Por favor, inicia sesión nuevamente.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Obtener información de la carga si es un viaje existente
      await _loadCargaInfo();

      // Debug logs para identificar el problema
      print('📋 Trip ID: ${widget.trip.tripId}');
      print('👤 Current User Role: $_currentUserRole');
      print('🆔 Current User ID: $_currentUserId');

      // Determinar si el usuario actual es empresa o conductor
      String empresaId;
      String empresaNombre;
      String? conductorId;
      String conductorNombre;

      if (_currentUserRole == 'empresa') {
        // Caso: Empresa contactando a conductor
        print('🏢 Flujo: Empresa contactando a conductor');
        empresaId = _currentUserId!;
        empresaNombre = widget.trip.nombreEmpresa;
        // El conductorId viene en empresaInfo.userId (ver main.dart)
        conductorId = widget.empresaInfo?.userId;
        conductorNombre = widget.empresaInfo?.nombreEmpresa ?? 'Conductor';

        // Guardar el conductorId y nombre para filtrar mensajes y mostrar en header
        _conversationConductorId = conductorId;
        _conversationConductorNombre = conductorNombre;

        print('🎯 EmpresaId (usuario actual): $empresaId');
        print('🏢 Empresa nombre: $empresaNombre');
        print('👷 ConductorId (de empresaInfo): $conductorId');
        print('👷 Conductor nombre: $conductorNombre');

        if (conductorId == null || conductorId.isEmpty) {
          print('❌ No se pudo obtener el conductorId');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error: No se pudo identificar al conductor.'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      } else {
        // Caso: Conductor contactando a empresa
        print('👷 Flujo: Conductor contactando a empresa');
        await _getEmpresaInfoCorrecta();

        empresaId = _empresaInfo?.userId ?? widget.empresaInfo?.userId ?? '';
        empresaNombre = _empresaInfo?.nombreEmpresa ?? widget.empresaInfo?.nombreEmpresa ?? widget.trip.nombreEmpresa;
        conductorId = _currentUserId;
        conductorNombre = 'Conductor';

        print('🎯 EmpresaId: $empresaId');
        print('👷 ConductorId (usuario actual): $conductorId');

        if (empresaId.isEmpty) {
          print('❌ No se pudo obtener el empresaId');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error: No se pudo identificar a la empresa.'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }

      // Iniciar conversación
      print('🚀 Iniciando conversación...');
      final conversacion = await _chatService.iniciarConversacion(
        viajeId: widget.trip.tripId,
        empresaId: empresaId,
        empresaNombre: empresaNombre,
        conductorId: conductorId ?? '',
        conductorNombre: conductorNombre,
      );

      if (conversacion == null) {
        print('❌ No se pudo iniciar la conversación');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al iniciar la conversación. Por favor, intenta nuevamente.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      print('✅ Conversación iniciada exitosamente');

      // Cargar mensajes
      await _loadMessages();
    } catch (e) {
      print('❌ Error en _initChat: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _getEmpresaInfoCorrecta() async {
    try {
      print('🔍 ChatPage - Verificando empresaInfo recibido...');
      print('📋 empresaInfo.userId: ${widget.empresaInfo?.userId}');
      print('📋 empresaInfo.userId.length: ${widget.empresaInfo?.userId.length}');
      print('📋 empresaInfo.nombreEmpresa: ${widget.empresaInfo?.nombreEmpresa}');

      // Si el empresaInfo proporcionado parece correcto, usarlo
      if (widget.empresaInfo != null && widget.empresaInfo!.userId.isNotEmpty) {
        // Verificar si el userId tiene el formato correcto (36 caracteres UUID)
        if (widget.empresaInfo!.userId.length == 36) {
          print('✅ ChatPage - userId parece correcto (${widget.empresaInfo!.userId.length} caracteres)');
          _empresaInfo = widget.empresaInfo;
          return;
        } else {
          print('❌ ChatPage - userId parece incorrecto (${widget.empresaInfo!.userId.length} caracteres, esperado 36)');
        }
      }

      // Si no, intentar obtener la información correcta usando el nombre de empresa
      if (widget.empresaInfo?.nombreEmpresa != null && widget.empresaInfo!.nombreEmpresa.isNotEmpty) {
        print('🔍 Buscando empresa por nombre: ${widget.empresaInfo!.nombreEmpresa}');
        // TODO: Implementar búsqueda por nombre si el servicio lo soporta
        // Por ahora, mantener el empresaInfo original pero con logs de advertencia
        print('⚠️  No se pudo obtener información correcta de empresa, usando la proporcionada');
        _empresaInfo = widget.empresaInfo;
      } else {
        print('⚠️  empresaInfo o nombreEmpresa es null/empty');
        _empresaInfo = widget.empresaInfo;
      }
    } catch (e) {
      print('❌ Error al obtener información de empresa: $e');
      _empresaInfo = widget.empresaInfo;
    }
  }

  Future<void> _loadCargaInfo() async {
    setState(() => _isLoadingCarga = true);

    try {
      // Intentar obtener información de la carga usando el tripId
      // Asumimos que el tripId podría ser el ID de la carga o del viaje
      final cargaInfo = await _chatService.getCargaInfo(widget.trip.tripId);

      if (cargaInfo != null) {
        setState(() {
          _cargaInfo = cargaInfo;
        });
        print('📦 Información de carga cargada: ${cargaInfo['estado']}');
      } else {
        print('⚠️  No se pudo obtener información de la carga');
      }
    } catch (e) {
      print('❌ Error al cargar información de carga: $e');
    } finally {
      setState(() => _isLoadingCarga = false);
    }
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);

    final allMessages = await _chatService.getMensajes(widget.trip.tripId);

    // Si es empresa, filtrar solo los mensajes de la conversación con el conductor actual
    List<ChatMessage> messages;
    if (_currentUserRole == 'empresa' && _conversationConductorId != null) {
      print('🔍 Filtrando mensajes para empresa - Conductor ID: $_conversationConductorId');
      messages = allMessages.where((m) {
        // Incluir mensajes donde:
        // 1. El remitente es el conductor Y el destinatario es la empresa actual (mensajes del conductor)
        // 2. El remitente es la empresa actual Y el destinatario es el conductor (mensajes de la empresa)
        final isFromConductor = m.remitenteId == _conversationConductorId && m.destinatarioId == _currentUserId;
        final isToConductor = m.remitenteId == _currentUserId && m.destinatarioId == _conversationConductorId;
        return isFromConductor || isToConductor;
      }).toList();
      print('📊 Total mensajes del viaje: ${allMessages.length}');
      print('📊 Mensajes filtrados para este conductor: ${messages.length}');
    } else {
      // Si es conductor, mostrar todos los mensajes (comportamiento normal)
      messages = allMessages;
      print('📊 Total mensajes: ${messages.length}');
    }

    // Marcar como leídos los mensajes que recibí
    final mensajesNoLeidos = messages
        .where((m) => !m.leido && m.destinatarioId == _currentUserId)
        .map((m) => m.id)
        .toList();

    if (mensajesNoLeidos.isNotEmpty) {
      await _chatService.marcarComoLeidos(mensajesNoLeidos);
    }

    setState(() {
      _messages = messages;
      _isLoading = false;
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _sendMessage() async {
    final contenido = _messageController.text.trim();
    if (contenido.isEmpty && _selectedImages.isEmpty) return;

    setState(() => _isSending = true);

    ChatMessage? nuevoMensaje;

    try {
      String destinatarioId;
      if (_currentUserRole == 'empresa') {
        destinatarioId = _conversationConductorId ?? '';
      } else {
        destinatarioId = _empresaInfo?.userId ?? widget.empresaInfo?.userId ?? '';
      }

      if (_selectedImages.isNotEmpty) {
        // Enviar con imágenes
        nuevoMensaje = await _chatService.enviarMensajeConImagenes(
          viajeId: widget.trip.tripId,
          destinatarioId: destinatarioId,
          contenido: contenido.isEmpty ? 'Imagen' : contenido,
          imagenes: _selectedImages,
        );
      } else {
        // Enviar solo texto
        nuevoMensaje = await _chatService.enviarMensajeTexto(
          viajeId: widget.trip.tripId,
          destinatarioId: destinatarioId,
          contenido: contenido,
        );
      }

      if (nuevoMensaje != null) {
        setState(() {
          _messages.add(nuevoMensaje!);
          _messageController.clear();
          _selectedImages.clear();
        });
        _scrollToBottom();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al enviar el mensaje')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _imagePicker.pickMultiImage();

    if (images.isNotEmpty) {
      setState(() {
        _selectedImages = images.take(5).map((xFile) => File(xFile.path)).toList();
      });
    }
  }

  Future<void> _pickImageFromCamera() async {
    final XFile? image = await _imagePicker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _selectedImages.add(File(image.path));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  bool _shouldShowAssignmentButtons() {
    // Solo mostrar botones si tenemos información de la carga
    if (_cargaInfo == null) return false;

    final estado = _cargaInfo!['estado'];
    final esEmpresa = _currentUserRole == 'empresa';
    final esConductor = _currentUserRole == 'conductor';

    // Empresas pueden asignar si la carga está PUBLICADA o EN_PROCESO
    if (esEmpresa && (estado == 'publicada' || estado == 'en_proceso')) {
      return true;
    }

    // Conductores pueden aceptar si están asignados y el estado es ASIGNADA
    if (esConductor && estado == 'asignada') {
      final conductorAsignadoId = _cargaInfo!['conductorAsignado']?['id'];
      return conductorAsignadoId == _currentUserId;
    }

    return false;
  }

  Widget _buildAssignmentButtons() {
    final esEmpresa = _currentUserRole == 'empresa';

    if (esEmpresa) {
      // Botón para empresas: Asignar conductor
      return IconButton(
        icon: const Icon(Icons.assignment_ind, color: Colors.white),
        tooltip: 'Asignar Conductor',
        onPressed: _showDriverSelectionDialog,
      );
    } else {
      // Botón para conductores: Aceptar viaje
      return IconButton(
        icon: const Icon(Icons.check_circle, color: Colors.white),
        tooltip: 'Aceptar Viaje',
        onPressed: _aceptarViaje,
      );
    }
  }

  void _showDriverSelectionDialog() async {
    if (_cargaInfo == null) return;

    // Si estamos en el chat con un conductor específico (empresa hablando con conductor)
    if (_currentUserRole == 'empresa' && _conversationConductorId != null) {
      // Mostrar modal de confirmación para asignar al conductor actual
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Asignar Conductor'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('¿Deseas asignar este viaje a:'),
              const SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: const Icon(Icons.person, color: Colors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _conversationConductorNombre ?? 'Conductor',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${_conversationConductorId?.substring(0, 8)}...',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Esta acción asignará el viaje al conductor y bloqueará las conversaciones con otros conductores.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _asignarConductor(_conversationConductorId!);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0d47a1),
              ),
              child: const Text('Asignar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      return;
    }

    // Si no estamos en chat con conductor, mostrar lista de conductores disponibles
    setState(() => _isSending = true);

    try {
      final conductores = await _chatService.getConductoresDisponibles();

      if (!mounted) return;

      setState(() => _isSending = false);

      if (conductores.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay conductores disponibles en este momento'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Seleccionar Conductor'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: conductores.length,
              itemBuilder: (context, index) {
                final conductor = conductores[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: const Icon(Icons.person, color: Colors.blue),
                  ),
                  title: Text(conductor['nombres'] ?? 'Sin nombre'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(conductor['apellidos'] ?? ''),
                      Text('Calificación: ${conductor['calificacion'] ?? '0.0'} ⭐'),
                      Text('Viajes: ${conductor['totalViajes'] ?? 0}'),
                    ],
                  ),
                  onTap: () => _asignarConductor(conductor['userId']),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() => _isSending = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar conductores: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _asignarConductor(String conductorId) async {
    if (_cargaInfo == null) {
      print('❌ No hay información de carga disponible');
      return;
    }

    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🚀 Asignando conductor al viaje');
    print('📦 Carga ID: ${_cargaInfo!['id']}');
    print('👷 Conductor ID: $conductorId');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    setState(() => _isSending = true);

    try {
      final success = await _chatService.asignarConductor(
        cargaId: _cargaInfo!['id'],
        conductorId: conductorId,
      );

      if (success) {
        print('✅ Conductor asignado exitosamente');

        // Actualizar el estado local
        setState(() {
          _cargaInfo!['estado'] = 'asignada';
          _cargaInfo!['conductorAsignado'] = {
            'id': conductorId,
            'nombre': _conversationConductorNombre ?? 'Conductor',
          };
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Conductor asignado exitosamente'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }

        // Recargar información de la carga
        print('🔄 Recargando información de la carga...');
        await _loadCargaInfo();

        print('✅ Asignación completada');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      } else {
        print('❌ Error al asignar conductor (success = false)');
        print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Error al asignar conductor. Por favor, intenta nuevamente.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Excepción al asignar conductor: $e');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _aceptarViaje() async {
    if (_cargaInfo == null) return;

    setState(() => _isSending = true);

    try {
      final success = await _chatService.aceptarViaje(
        cargaId: _cargaInfo!['id'],
      );

      if (success) {
        // Actualizar el estado local
        setState(() {
          _cargaInfo!['estado'] = 'en_proceso';
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Viaje aceptado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }

        // Recargar información de la carga
        await _loadCargaInfo();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al aceptar el viaje'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () {
                Navigator.pop(context);
                _pickImages();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Cámara'),
              onTap: () {
                Navigator.pop(context);
                _pickImageFromCamera();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0d47a1),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: InkWell(
          onTap: () {
            if (_currentUserRole == 'empresa') {
              // Navegar al perfil del conductor
              Navigator.pushNamed(
                context,
                'driver_contact',
                arguments: {
                  'conductorId': _conversationConductorId,
                  'conductorNombre': _conversationConductorNombre,
                  // Puedes agregar más datos si tienes (foto, calificación, etc.)
                },
              );
            } else {
              // Navegar al perfil de la empresa
              Navigator.pushNamed(
                context,
                'company_contact',
                arguments: {
                  'trip': widget.trip,
                  'empresaInfo': _empresaInfo ?? widget.empresaInfo,
                },
              );
            }
          },
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                child: _currentUserRole == 'empresa'
                    ? (_conversationConductorId != null
                        ? ClipOval(
                            child: Icon(Icons.person, color: Color(0xFF0d47a1)),
                          )
                        : const Icon(Icons.person, color: Color(0xFF0d47a1)))
                    : (_empresaInfo?.logoUrl != null && _empresaInfo!.logoUrl.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              _empresaInfo!.logoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.business, color: Color(0xFF0d47a1));
                              },
                            ),
                          )
                        : const Icon(Icons.business, color: Color(0xFF0d47a1))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentUserRole == 'empresa'
                          ? (_conversationConductorNombre ?? 'Conductor')
                          : (_empresaInfo?.nombreEmpresa ?? widget.trip.nombreEmpresa),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_currentUserRole != 'empresa' && (_empresaInfo?.verificado ?? false))
                      const Row(
                        children: [
                          Icon(Icons.verified, color: Colors.lightBlueAccent, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Verificado',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Botones de asignación/aceptación según el rol del usuario
          if (_shouldShowAssignmentButtons())
            _buildAssignmentButtons(),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadMessages,
          ),
        ],
      ),
      body: Column(
        children: [
          // Lista de mensajes
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay mensajes aún.\nEnvía el primer mensaje para empezar la conversación.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final mensaje = _messages[index];
                          final esMio = mensaje.remitenteId == _currentUserId;

                          return _buildMessageBubble(mensaje, esMio);
                        },
                      ),
          ),

          // Preview de imágenes seleccionadas
          if (_selectedImages.isNotEmpty)
            Container(
              height: 100,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedImages.length,
                itemBuilder: (context, index) {
                  return Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.all(4),
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: FileImage(_selectedImages[index]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          onPressed: () => _removeImage(index),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          // Input de mensaje
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.photo_camera, color: Color(0xFF0d47a1)),
                  onPressed: _isSending ? null : _showImageOptions,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Escribe un mensaje...',
                      border: InputBorder.none,
                    ),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                IconButton(
                  icon: _isSending
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send, color: Color(0xFF0d47a1)),
                  onPressed: _isSending ? null : _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage mensaje, bool esMio) {
    return Align(
      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment: esMio ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: esMio ? const Color(0xFF0d47a1) : Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(esMio ? 16 : 4),
                  bottomRight: Radius.circular(esMio ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Imágenes
                  if (mensaje.tieneArchivos)
                    ...mensaje.archivos.map((archivo) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            archivo.url,
                            width: 200,
                            height: 200,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 200,
                                height: 200,
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image),
                              );
                            },
                          ),
                        ),
                      );
                    }),

                  // Texto
                  if (mensaje.contenido.isNotEmpty)
                    Text(
                      mensaje.contenido,
                      style: TextStyle(
                        color: esMio ? Colors.white : Colors.black87,
                        fontSize: 15,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                _formatTime(mensaje.createdAt),
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
