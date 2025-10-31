import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultDateFieldLater.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultDropdownField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DefaultNumberField.dart';
import 'package:move_x_frontend/src/presentation/widgets/DimensionsField.dart';
import 'package:move_x_frontend/src/presentation/widgets/ObservationsField.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_cargo/bloc/PublishCargoBloc.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_cargo/bloc/PublishCargoEvent.dart';
import 'package:move_x_frontend/src/presentation/pages/home/publish_cargo/bloc/PublishCargoState.dart';

class PublishCargoContent extends StatefulWidget {
  const PublishCargoContent({Key? key}) : super(key: key);

  @override
  State<PublishCargoContent> createState() => _PublishCargoContentState();
}

class _PublishCargoContentState extends State<PublishCargoContent> {
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _weightController = TextEditingController();
  final _widthController = TextEditingController();
  final _heightController = TextEditingController();
  final _lengthController = TextEditingController();
  final _valueController = TextEditingController();
  final _observationsController = TextEditingController();

  // Opciones para los dropdowns
  final List<String> _vehicleTypes = [
    'Camión sencillo',
    'Tractocamión',
    'Camión dobletroque',
    'Camión rígido',
    'Camión liviano',
    'Camión Mediano',
    'Camión pesado',
    'Minimula',
    'Mula',
    'Remolque',
    'Semiremolque',
    'Trailer',
    'Turbo',
    'Camioneta',
  ];

  final List<String> _bodyTypes = [
    'Estacas',
    'Planchón',
    'Volqueta',
    'Camión Baranda',
    'Plataforma',
    'Chasis largo',
    'Góndola',
    'Tolva',
    'Furgón',
    'Furgón Métalico',
    'Furgón Seco',
    'Furgón Térmico',
    'Furgón Refrigerado',
    'Caja Seca',
    'Caja Isotérmica',
    'Paquetero',
    'Tanque',
    'Cisterna',
    'Cama Baja',
    'Porta Contenedor',
    'Volvo',
    'Tolva',
    'Camabaja',
    'Contenedor',
  ];

  // Mapa de tipos de carga: valor técnico -> texto amigable
  final Map<String, String> _cargoTypesMap = {
    'general': 'General',
    'a_granel': 'A Granel',
    'alimentos': 'Alimentos',
    'construccion': 'Construcción',
    'electronica': 'Electrónica',
    'farmaceutica': 'Farmacéutica',
    'fragil': 'Frágil',
    'maquinaria': 'Maquinaria',
    'textiles': 'Textiles',
    'quimicos': 'Químicos',
    'peligrosa': 'Peligrosa',
    'perecederos': 'Perecederos',
    'refrigerada': 'Refrigerada',
    'lichigo': 'Líquidos',
    'otros': 'Otros',
  };

  final List<String> _cargoTypes = [
    'general',
    'a_granel',
    'alimentos',
    'construccion',
    'electronica',
    'farmaceutica',
    'fragil',
    'maquinaria',
    'textiles',
    'quimicos',
    'peligrosa',
    'perecederos',
    'refrigerada',
    'lichigo',
    'otros',
  ];

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _weightController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _lengthController.dispose();
    _valueController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  void _clearForm(BuildContext context) {
    context.read<PublishCargoBloc>().add(OriginCityChanged(''));
    context.read<PublishCargoBloc>().add(DestinationCityChanged(''));
    context.read<PublishCargoBloc>().add(VehicleTypeChanged(''));
    context.read<PublishCargoBloc>().add(BodyTypeChanged(''));
    context.read<PublishCargoBloc>().add(CargoTypeChanged(''));
    context.read<PublishCargoBloc>().add(WeightChanged(''));
    context.read<PublishCargoBloc>().add(WidthChanged(''));
    context.read<PublishCargoBloc>().add(HeightChanged(''));
    context.read<PublishCargoBloc>().add(LengthChanged(''));
    context.read<PublishCargoBloc>().add(TravelDateChanged(null));
    context.read<PublishCargoBloc>().add(ValueChangedBloc(''));
    context.read<PublishCargoBloc>().add(ObservationsChanged(''));
    
    _originController.clear();
    _destinationController.clear();
    _weightController.clear();
    _widthController.clear();
    _heightController.clear();
    _lengthController.clear();
    _valueController.clear();
    _observationsController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PublishCargoBloc, PublishCargoState>(
      listener: (context, state) {
        if (state.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 8),
                  Text('¡Oferta publicada exitosamente!'),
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
              _clearForm(context);
              Navigator.pop(context);
            }
          });
        } else if (state.errorMessage != null) {
          // Mostrar error del backend
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.errorMessage!)),
                ],
              ),
              backgroundColor: Colors.red[700],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              duration: const Duration(seconds: 5),
            ),
          );
        } else if (state.showErrors) {
          final hasErrors = [
            state.originError,
            state.destinationError,
            state.vehicleTypeError,
            state.bodyTypeError,
            state.cargoTypeError,
            state.weightError,
            state.widthError,
            state.heightError,
            state.lengthError,
            state.travelDateError,
            state.valueError,
          ].any((e) => e != null);
          
          if (hasErrors) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Por favor completa todos los campos requeridos correctamente'),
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
          BlocBuilder<PublishCargoBloc, PublishCargoState>(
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

  Widget _buildMapSection(BuildContext context, PublishCargoState state) {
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
                    hint: 'Ciudad de Origen',
                    errorText: state.showErrors ? state.originError : null,
                    onChanged: (v) => context.read<PublishCargoBloc>().add(OriginCityChanged(v)),
                  ),
                  const SizedBox(height: 8),
                  
                  // Campo de destino
                  _buildMapTextField(
                    controller: _destinationController,
                    icon: Icons.flag,
                    hint: 'Ciudad de Destino',
                    errorText: state.showErrors ? state.destinationError : null,
                    onChanged: (v) => context.read<PublishCargoBloc>().add(DestinationCityChanged(v)),
                  ),
                  const SizedBox(height: 12),
                  
                  // Botón de ver rutas
                  ElevatedButton.icon(
                    onPressed: () {
                      // Ver rutas disponibles
                    },
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Calcular Ruta'),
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

  Widget _buildDetailsForm(BuildContext context, PublishCargoState state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 20, right: 20),
            child: Row(
              children: const [
                Icon(
                  Icons.description,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Detalles de la Carga',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
              ],
            ),
          ),
          
          // Tipo de vehículo
          DefaultDropdownField<String>(
            text: 'Tipo de Vehículo',
            icon: Icons.local_shipping,
            items: _vehicleTypes.map((type) => DropdownMenuItem(
              value: type,
              child: Text(type),
            )).toList(),
            value: state.vehicleType.isEmpty ? null : state.vehicleType,
            error: state.showErrors ? state.vehicleTypeError : null,
            onChanged: (value) {
              if (value != null) {
                context.read<PublishCargoBloc>().add(VehicleTypeChanged(value));
              }
            },
            onTap: () {
              context.read<PublishCargoBloc>().add(VehicleTypeChanged(state.vehicleType));
            },
          ),
          
          // Tipo de carrocería
          DefaultDropdownField<String>(
            text: 'Tipo de Carrocería',
            icon: Icons.airport_shuttle,
            items: _bodyTypes.map((type) => DropdownMenuItem(
              value: type,
              child: Text(type),
            )).toList(),
            value: state.bodyType.isEmpty ? null : state.bodyType,
            error: state.showErrors ? state.bodyTypeError : null,
            onChanged: (value) {
              if (value != null) {
                context.read<PublishCargoBloc>().add(BodyTypeChanged(value));
              }
            },
            onTap: () {
              context.read<PublishCargoBloc>().add(BodyTypeChanged(state.bodyType));
            },
          ),
          
          // Tipo de carga
          DefaultDropdownField<String>(
            text: 'Tipo de Carga',
            icon: Icons.inventory_2,
            items: _cargoTypes.map((type) => DropdownMenuItem(
              value: type,
              child: Text(_cargoTypesMap[type] ?? type),
            )).toList(),
            value: state.cargoType.isEmpty ? null : state.cargoType,
            error: state.showErrors ? state.cargoTypeError : null,
            onChanged: (value) {
              if (value != null) {
                context.read<PublishCargoBloc>().add(CargoTypeChanged(value));
              }
            },
            onTap: () {
              context.read<PublishCargoBloc>().add(CargoTypeChanged(state.cargoType));
            },
          ),
          
          // Peso
          DefaultNumberField(
            text: 'Peso (kg)',
            icon: Icons.scale,
            controller: _weightController,
            error: state.showErrors ? state.weightError : null,
            onChange: (value) {
              context.read<PublishCargoBloc>().add(WeightChanged(value));
            },
            onTap: () {
              context.read<PublishCargoBloc>().add(WeightChanged(state.weight));
            },
            allowDecimal: true,
          ),
          
          const SizedBox(height: 10),
          
          // Dimensiones
          DimensionsField(
            widthController: _widthController,
            heightController: _heightController,
            lengthController: _lengthController,
            widthError: state.showErrors ? state.widthError : null,
            heightError: state.showErrors ? state.heightError : null,
            lengthError: state.showErrors ? state.lengthError : null,
            onWidthChanged: (v) => context.read<PublishCargoBloc>().add(WidthChanged(v)),
            onHeightChanged: (v) => context.read<PublishCargoBloc>().add(HeightChanged(v)),
            onLengthChanged: (v) => context.read<PublishCargoBloc>().add(LengthChanged(v)),
            onWidthTap: () => context.read<PublishCargoBloc>().add(WidthChanged(state.width)),
            onHeightTap: () => context.read<PublishCargoBloc>().add(HeightChanged(state.height)),
            onLengthTap: () => context.read<PublishCargoBloc>().add(LengthChanged(state.length)),
            volumeText: state.width.isNotEmpty && state.height.isNotEmpty && state.length.isNotEmpty
                ? 'Volumen total: ${_calculateVolume(state.width, state.height, state.length)} m³'
                : null,
          ),
          
          // Fecha
          DefaultDateFieldLater(
            text: 'Fecha del Viaje',
            icon: Icons.calendar_today_outlined,
            selectedDate: state.travelDate,
            error: state.showErrors ? state.travelDateError : null,
            onDateSelected: (date) {
              context.read<PublishCargoBloc>().add(TravelDateChanged(date));
            },
            onTap: () {
              context.read<PublishCargoBloc>().add(TravelDateChanged(state.travelDate));
            },
          ),
          
          // Valor
          DefaultNumberField(
            text: 'Valor Estimado (COP)',
            icon: Icons.payments,
            controller: _valueController,
            error: state.showErrors ? state.valueError : null,
            onChange: (value) {
              context.read<PublishCargoBloc>().add(ValueChangedBloc(value));
            },
            onTap: () {
              context.read<PublishCargoBloc>().add(ValueChangedBloc(state.value));
            },
            allowDecimal: false,
          ),
          
          const SizedBox(height: 10),
          
          // Observaciones
          ObservationsField(
            controller: _observationsController,
            onChanged: (v) => context.read<PublishCargoBloc>().add(ObservationsChanged(v)),
            onTap: () {},
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  String _calculateVolume(String width, String height, String length) {
    try {
      final w = double.parse(width.replaceAll(',', '.'));
      final h = double.parse(height.replaceAll(',', '.'));
      final l = double.parse(length.replaceAll(',', '.'));
      return (w * h * l).toStringAsFixed(2);
    } catch (e) {
      return '0.00';
    }
  }

  Widget _buildPublishButton(BuildContext context) {
    return BlocBuilder<PublishCargoBloc, PublishCargoState>(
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
                  : () {
                      context.read<PublishCargoBloc>().add(const SubmitPressed());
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
                state.submitting ? 'Publicando...' : 'Publicar Oferta de Carga',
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