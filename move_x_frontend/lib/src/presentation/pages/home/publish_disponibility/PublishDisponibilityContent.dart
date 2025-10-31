import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_disponibility/bloc/PublishDisponibilityBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_disponibility/bloc/PublishDisponibilityEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_disponibility/bloc/PublishDisponibilityState.dart';

class PublishDisponibilityContent extends StatefulWidget {
  const PublishDisponibilityContent({Key? key}) : super(key: key);

  @override
  _PublishDisponibilityContentState createState() => _PublishDisponibilityContentState();
}

class _PublishDisponibilityContentState extends State<PublishDisponibilityContent> {
  final AuthStorageService _authStorageService = AuthStorageService();
  // Función para construir el JSON y hacer el POST
  Future<void> _sendDisponibilityToBackend(PublishDisponibilityState state) async {
    final url = Uri.parse('http://10.0.2.2:3000/api/disponibilidad');
    // Mapear días
    final dias = {
      'lunes': state.selectedDays.contains('Lun'),
      'martes': state.selectedDays.contains('Mar'),
      'miercoles': state.selectedDays.contains('Mié'),
      'jueves': state.selectedDays.contains('Jue'),
      'viernes': state.selectedDays.contains('Vie'),
      'sabado': state.selectedDays.contains('Sáb'),
      'domingo': state.selectedDays.contains('Dom'),
      'todos': state.selectedDays.length == 7,
    };
    final data = {
      'puntoInicio': _originController.text.trim(),
      'puntoFinal': _destinationController.text.trim(),
      // Si tienes un campo para la distancia, reemplaza el 0 por el valor real
      'distanciaKm': 0,
      'horarioDesde': state.startTime != null ? _formatTime(state.startTime!) : '',
      'horarioHasta': state.endTime != null ? _formatTime(state.endTime!) : '',
      ...dias,
      'valorEstimadoFlete': double.tryParse(_valueController.text.replaceAll('.', '').replaceAll(',', '.')) ?? 0,
      // Usar vehicleFeatures como tipoVehiculo si no hay otro campo
      'tipoVehiculo': state.vehicleFeatures.isNotEmpty ? state.vehicleFeatures : 'Sin especificar',
      'caracteristicasVehiculo': state.vehicleFeatures,
      'observaciones': _observationsController.text.trim(),
    };
    try {
      final token = await _authStorageService.getToken();
      if (token == null || token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.'), backgroundColor: Colors.red),
        );
        return;
      }
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );
                  if (response.statusCode == 201 || response.statusCode == 200) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('¡Disponibilidad publicada!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Future.delayed(const Duration(seconds: 2), () {
                      if (mounted) {
                        Navigator.pushReplacementNamed(context, 'home');
                      }
                    });
                  } else {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error al publicar: \n${response.body}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    Future.delayed(const Duration(seconds: 2), () {
                      if (mounted) {
                        Navigator.pushReplacementNamed(context, 'home');
                      }
                    });
                  }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de conexión: $e'), backgroundColor: Colors.red),
      );
    }
  }

  String _formatTime(TimeOfDay t) => t.hour.toString().padLeft(2, '0') + ':' + t.minute.toString().padLeft(2, '0');
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _valueController = TextEditingController();
  final _observationsController = TextEditingController();

  final List<String> _weekDays = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _valueController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(BuildContext context, TimeOfDay? initial, bool isStartTime) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial ?? TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Color.fromARGB(255, 59, 130, 246),
              surface: Color.fromARGB(255, 30, 80, 110),
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      if (isStartTime) {
        context.read<PublishDisponibilityBloc>().add(StartTimeChanged(picked));
      } else {
        context.read<PublishDisponibilityBloc>().add(EndTimeChanged(picked));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PublishDisponibilityBloc, PublishDisponibilityState>(
      listener: (context, state) {
        if (state.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('¡Disponibilidad publicada exitosamente!'),
                ],
              ),
              backgroundColor: Colors.green[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              _originController.clear();
              _destinationController.clear();
              _valueController.clear();
              _observationsController.clear();
              Navigator.pop(context);
            }
          });
        } else if (state.showErrors) {
          final hasErrors = [
            state.originError,
            state.destinationError,
            state.startTimeError,
            state.endTimeError,
            state.daysError,
            state.valueError
          ].any((e) => e != null);
          
          if (hasErrors) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Por favor completa todos los campos requeridos'),
                backgroundColor: Colors.red[700],
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        }
      },
      child: Stack(
        children: [
          // Fondo con gradiente
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromARGB(255, 12, 62, 93),
                  Color.fromARGB(255, 11, 85, 131),
                ],
              ),
            ),
          ),

          // Contenido principal
          BlocBuilder<PublishDisponibilityBloc, PublishDisponibilityState>(
            builder: (context, state) {
              return Column(
                children: [
                  // Contenido con scroll
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          
                          // Mapa interactivo
                          _buildMapSection(context, state),
                          
                          // Formulario de detalles
                          _buildDetailsForm(context, state),
                          
                          const SizedBox(height: 100), // Espacio para el botón flotante
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Botón flotante de publicar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildPublishButton(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(BuildContext context, PublishDisponibilityState state) {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Imagen del mapa (placeholder)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=800',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color.fromARGB(255, 30, 80, 110),
                  child: const Icon(Icons.map, size: 80, color: Colors.white54),
                );
              },
            ),
          ),
          
          // Gradiente oscuro en la parte inferior
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
              child: Column(
                children: [
                  // Campo de origen
                  _buildMapTextField(
                    controller: _originController,
                    icon: Icons.my_location,
                    hint: 'Punto de inicio',
                    errorText: state.showErrors ? state.originError : null,
                    onChanged: (v) => context.read<PublishDisponibilityBloc>().add(OriginChanged(v)),
                  ),
                  const SizedBox(height: 8),
                  
                  // Campo de destino
                  _buildMapTextField(
                    controller: _destinationController,
                    icon: Icons.flag,
                    hint: 'Punto final',
                    errorText: state.showErrors ? state.destinationError : null,
                    onChanged: (v) => context.read<PublishDisponibilityBloc>().add(DestinationChanged(v)),
                  ),
                  const SizedBox(height: 12),
                  
                  // Botón de ver rutas
                  ElevatedButton.icon(
                    onPressed: () {
                      // Ver rutas disponibles
                    },
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Ver Rutas Disponibles'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 30, 64, 175),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    String? errorText,
    required Function(String) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 14),
        onChanged: onChanged,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 30, 64, 175), size: 20),
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 13),
          errorText: errorText,
          errorStyle: const TextStyle(fontSize: 11),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildDetailsForm(BuildContext context, PublishDisponibilityState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 7, 44, 66).withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detalles Adicionales',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 60,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 59, 130, 246), Colors.transparent],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Horarios
          Row(
            children: [
              Expanded(
                child: _buildTimeField(
                  context,
                  'Horario Desde',
                  state.startTime,
                  state.showErrors ? state.startTimeError : null,
                  true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTimeField(
                  context,
                  'Horario Hasta',
                  state.endTime,
                  state.showErrors ? state.endTimeError : null,
                  false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Días de disponibilidad
          _buildDaysSelector(context, state),
          const SizedBox(height: 20),
          
          // Valor estimado
          _buildValueField(context, state),
          const SizedBox(height: 20),
          
          // Características del vehículo
          _buildVehicleCard(state),
          const SizedBox(height: 20),
          
          // Observaciones
          _buildObservationsField(context, state),
        ],
      ),
    );
  }

  Widget _buildTimeField(
    BuildContext context,
    String label,
    TimeOfDay? selectedTime,
    String? errorText,
    bool isStartTime,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _pickTime(context, selectedTime, isStartTime),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: errorText != null 
                  ? Colors.red.withOpacity(0.5)
                  : Colors.white.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedTime != null
                      ? '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}'
                      : '--:--',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const Icon(Icons.access_time, color: Colors.white70, size: 20),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 12),
            child: Text(
              errorText,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDaysSelector(BuildContext context, PublishDisponibilityState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Días de Disponibilidad',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ..._weekDays.map((day) => _buildDayButton(context, day, state)),
            _buildDayButton(context, 'Todos', state, isSpecial: true),
          ],
        ),
        if (state.showErrors && state.daysError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 12),
            child: Text(
              state.daysError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDayButton(BuildContext context, String day, PublishDisponibilityState state, {bool isSpecial = false}) {
    final isSelected = state.selectedDays.contains(day);
    
    return InkWell(
      onTap: () {
        if (isSpecial) {
          // Toggle all weekdays: if all are selected, unselect them; otherwise select missing ones.
          final allSelected = _weekDays.every((d) => state.selectedDays.contains(d));
          if (allSelected) {
            for (final d in _weekDays) {
              context.read<PublishDisponibilityBloc>().add(ToggleDay(d));
            }
          } else {
            for (final d in _weekDays) {
              if (!state.selectedDays.contains(d)) {
                context.read<PublishDisponibilityBloc>().add(ToggleDay(d));
              }
            }
          }
        } else {
          context.read<PublishDisponibilityBloc>().add(ToggleDay(day));
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color.fromARGB(255, 59, 130, 246).withOpacity(0.3)
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color.fromARGB(255, 59, 130, 246)
                : Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Text(
          day,
          style: TextStyle(
            color: isSelected ? const Color.fromARGB(255, 147, 197, 253) : Colors.white,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildValueField(BuildContext context, PublishDisponibilityState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Valor Estimado de Flete',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: state.showErrors && state.valueError != null
                  ? Colors.red.withOpacity(0.5)
                  : Colors.white.withOpacity(0.3),
            ),
          ),
          child: TextField(
            controller: _valueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            style: const TextStyle(color: Colors.white, fontSize: 14),
            onChanged: (v) => context.read<PublishDisponibilityBloc>().add(ValueChangedDisp(v)),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.payments, color: Colors.white70, size: 20),
              hintText: 'COP \$',
              hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            ),
          ),
        ),
        if (state.showErrors && state.valueError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 12),
            child: Text(
              state.valueError!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVehicleCard(PublishDisponibilityState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Características del Vehículo',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  state.vehicleFeatures.isNotEmpty 
                    ? state.vehicleFeatures 
                    : 'Sin características definidas',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  // Editar vehículo
                },
                icon: const Icon(Icons.edit, color: Color.fromARGB(255, 59, 130, 246), size: 18),
                label: const Text(
                  'Editar',
                  style: TextStyle(
                    color: Color.fromARGB(255, 59, 130, 246),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildObservationsField(BuildContext context, PublishDisponibilityState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Observaciones Adicionales',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          child: TextField(
            controller: _observationsController,
            maxLines: 4,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            onChanged: (v) => context.read<PublishDisponibilityBloc>().add(ObservationsChangedDisp(v)),
            decoration: const InputDecoration(
              hintText: 'Ej: Disponible para carga refrigerada, llamar antes de las 8 PM, etc.',
              hintStyle: TextStyle(color: Colors.white54, fontSize: 13),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPublishButton(BuildContext context) {
    return BlocBuilder<PublishDisponibilityBloc, PublishDisponibilityState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 7, 44, 66),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: state.submitting
                  ? null
                  : () async {
                      // Primero dispara el flujo Bloc (validación, etc.)
                      context.read<PublishDisponibilityBloc>().add(const SubmitDisponibilityPressed());
                      // Luego intenta enviar al backend (puedes mover esto al Bloc si prefieres)
                      await _sendDisponibilityToBackend(state);
                    },
              icon: state.submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.publish, size: 22),
              label: Text(
                state.submitting ? 'Publicando...' : 'Publicar Disponibilidad',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 30, 64, 175),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
              ),
            ),
          ),
        );
      },
    );
  }
}