import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:move_x_frontend/src/data/services/auth_storage_service.dart';
import 'package:move_x_frontend/src/config/api_config.dart';
import 'PublishCargoEvent.dart';
import 'PublishCargoState.dart';

class PublishCargoBloc extends Bloc<PublishCargoEvent, PublishCargoState> {
  final AuthStorageService authStorageService;

  PublishCargoBloc(this.authStorageService) : super(const PublishCargoState()) {
    on<OriginCityChanged>(_onOriginCityChanged);
    on<DestinationCityChanged>(_onDestinationCityChanged);
    on<VehicleTypeChanged>(_onVehicleTypeChanged);
    on<BodyTypeChanged>(_onBodyTypeChanged);
    on<CargoTypeChanged>(_onCargoTypeChanged);
    on<WeightChanged>(_onWeightChanged);
    on<WidthChanged>(_onWidthChanged);
    on<HeightChanged>(_onHeightChanged);
    on<LengthChanged>(_onLengthChanged);
    on<TravelDateChanged>(_onTravelDateChanged);
    on<ValueChangedBloc>(_onValueChangedBloc);
    on<ObservationsChanged>(_onObservationsChanged);
    on<SubmitPressed>(_onSubmitPressed);
  }

  void _onOriginCityChanged(OriginCityChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(originCity: event.origin, originError: null));
  }

  void _onDestinationCityChanged(DestinationCityChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(destinationCity: event.destination, destinationError: null));
  }

  void _onVehicleTypeChanged(VehicleTypeChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(vehicleType: event.vehicleType, vehicleTypeError: null));
  }

  void _onBodyTypeChanged(BodyTypeChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(bodyType: event.bodyType, bodyTypeError: null));
  }

  void _onCargoTypeChanged(CargoTypeChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(cargoType: event.cargoType, cargoTypeError: null));
  }

  void _onWeightChanged(WeightChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(weight: event.weight, weightError: null));
  }

  void _onWidthChanged(WidthChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(width: event.width, widthError: null));
  }

  void _onHeightChanged(HeightChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(height: event.height, heightError: null));
  }

  void _onLengthChanged(LengthChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(length: event.length, lengthError: null));
  }

  void _onTravelDateChanged(TravelDateChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(travelDate: event.travelDate, travelDateError: null));
  }

  void _onValueChangedBloc(ValueChangedBloc event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(value: event.value, valueError: null));
  }

  void _onObservationsChanged(ObservationsChanged event, Emitter<PublishCargoState> emit) {
    emit(state.copyWith(observations: event.observations));
  }

  Future<void> _onSubmitPressed(SubmitPressed event, Emitter<PublishCargoState> emit) async {
    final errors = <String, String?>{};

    // Helper para validar números
    bool isNumeric(String s) {
      final cleaned = s.replaceAll(',', '.');
      return double.tryParse(cleaned) != null;
    }

    // Validar ciudad de origen
    if (state.originCity.trim().isEmpty) {
      errors['originError'] = 'La ciudad de origen es requerida';
    }

    // Validar ciudad de destino
    if (state.destinationCity.trim().isEmpty) {
      errors['destinationError'] = 'La ciudad de destino es requerida';
    }

    // Validar tipo de vehículo
    if (state.vehicleType.trim().isEmpty) {
      errors['vehicleTypeError'] = 'El tipo de vehículo es requerido';
    }

    // Validar tipo de carrocería
    if (state.bodyType.trim().isEmpty) {
      errors['bodyTypeError'] = 'El tipo de carrocería es requerido';
    }

    // Validar tipo de carga
    if (state.cargoType.trim().isEmpty) {
      errors['cargoTypeError'] = 'El tipo de carga es requerido';
    }

    // Validar peso
    if (state.weight.trim().isEmpty) {
      errors['weightError'] = 'El peso es requerido';
    } else if (!isNumeric(state.weight.trim())) {
      errors['weightError'] = 'El peso debe ser un número válido';
    } else {
      final peso = double.tryParse(state.weight.trim().replaceAll(',', '.'));
      if (peso != null && peso <= 0) {
        errors['weightError'] = 'El peso debe ser mayor a 0';
      }
    }

    // Validar ancho
    if (state.width.trim().isEmpty) {
      errors['widthError'] = 'Campo requerido';
    } else if (!isNumeric(state.width.trim())) {
      errors['widthError'] = 'El ancho debe ser un número válido';
    } else {
      final ancho = double.tryParse(state.width.trim().replaceAll(',', '.'));
      if (ancho != null && ancho <= 0) {
        errors['widthError'] = 'El ancho debe ser mayor a 0';
      }
    }

    // Validar alto
    if (state.height.trim().isEmpty) {
      errors['heightError'] = 'Campo requerido';
    } else if (!isNumeric(state.height.trim())) {
      errors['heightError'] = 'El alto debe ser un número válido';
    } else {
      final alto = double.tryParse(state.height.trim().replaceAll(',', '.'));
      if (alto != null && alto <= 0) {
        errors['heightError'] = 'El alto debe ser mayor a 0';
      }
    }

    // Validar largo
    if (state.length.trim().isEmpty) {
      errors['lengthError'] = 'Campo requerido';
    } else if (!isNumeric(state.length.trim())) {
      errors['lengthError'] = 'El largo debe ser un número válido';
    } else {
      final largo = double.tryParse(state.length.trim().replaceAll(',', '.'));
      if (largo != null && largo <= 0) {
        errors['lengthError'] = 'El largo debe ser mayor a 0';
      }
    }

    // Validar valor estimado
    if (state.value.trim().isEmpty) {
      errors['valueError'] = 'El valor estimado es requerido';
    } else if (!isNumeric(state.value.trim())) {
      errors['valueError'] = 'El valor debe ser un número válido';
    } else {
      final valor = double.tryParse(state.value.trim().replaceAll(',', '.'));
      if (valor != null && valor <= 0) {
        errors['valueError'] = 'El valor debe ser mayor a 0';
      }
    }

    // Validar fecha de viaje mayor o igual a hoy
    final today = DateTime.now();
    if (state.travelDate == null) {
      errors['travelDateError'] = 'La fecha de viaje es requerida';
    } else {
      final selected = DateTime(state.travelDate!.year, state.travelDate!.month, state.travelDate!.day);
      final onlyToday = DateTime(today.year, today.month, today.day);
      if (selected.isBefore(onlyToday)) {
        errors['travelDateError'] = 'La fecha debe ser igual o mayor a hoy';
      }
    }

    // Si hay errores, mostrarlos
    if (errors.isNotEmpty) {
      emit(state.copyWith(
        originError: errors['originError'],
        destinationError: errors['destinationError'],
        vehicleTypeError: errors['vehicleTypeError'],
        bodyTypeError: errors['bodyTypeError'],
        cargoTypeError: errors['cargoTypeError'],
        weightError: errors['weightError'],
        widthError: errors['widthError'],
        heightError: errors['heightError'],
        lengthError: errors['lengthError'],
        travelDateError: errors['travelDateError'],
        valueError: errors['valueError'],
        submitting: false,
        success: false,
        showErrors: true,
      ));
      return;
    }

    // Si no hay errores, proceder con el envío al backend
    emit(state.copyWith(
      submitting: true, 
      showErrors: false,
      errorMessage: null,
    ));

    try {
      // Obtener el token usando AuthStorageService
      final token = await authStorageService.getToken();

      if (token == null || token.isEmpty) {
        emit(state.copyWith(
          submitting: false,
          success: false,
          errorMessage: 'No se encontró el token de autenticación. Por favor, inicia sesión nuevamente.',
        ));
        return;
      }

      // Preparar el cuerpo de la petición
      final requestBody = {
        'ciudadOrigen': state.originCity.trim(),
        'ciudadDestino': state.destinationCity.trim(),
        'distanciaKm': 0, // Se puede calcular en el backend o aquí si tienes una API de mapas
        'tipoVehiculo': state.vehicleType.trim(),
        'tipoCarroceria': state.bodyType.trim(),
        'tipoCarga': state.cargoType.trim().toLowerCase(), // Convertir a minúsculas para coincidir con enum
        'peso': double.parse(state.weight.trim().replaceAll(',', '.')),
        'ancho': double.parse(state.width.trim().replaceAll(',', '.')),
        'alto': double.parse(state.height.trim().replaceAll(',', '.')),
        'largo': double.parse(state.length.trim().replaceAll(',', '.')),
        'fechaViaje': _formatDate(state.travelDate!),
        'valorEstimado': double.parse(state.value.trim().replaceAll(',', '.')),
        'observaciones': state.observations.trim().isEmpty
            ? 'Sin observaciones adicionales'
            : state.observations.trim(),
      };

      // Realizar la petición al backend
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/cargas'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        emit(state.copyWith(
          submitting: false,
          success: true,
          errorMessage: null,
        ));
      } else {
        final responseBody = response.body;
        String errorMessage = 'Error al publicar la carga. Código: ${response.statusCode}';

        try {
          final errorData = jsonDecode(responseBody);
          if (errorData is Map && errorData.containsKey('message')) {
            errorMessage = errorData['message'];
          } else if (errorData is List) {
            // Si es una lista de errores de validación
            errorMessage = errorData.join(', ');
          }
        } catch (e) {
          // Si no se puede parsear como JSON, usar el body como string
          errorMessage = responseBody.isNotEmpty ? responseBody : errorMessage;
        }

        emit(state.copyWith(
          submitting: false,
          success: false,
          errorMessage: errorMessage,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        submitting: false,
        success: false,
        errorMessage: 'Error de conexión: ${e.toString()}',
      ));
    }
  }

  // Método para formatear la fecha en formato YYYY-MM-DD
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

}