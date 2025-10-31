// import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'PublishDisponibilityEvent.dart';
import 'PublishDisponibilityState.dart';

class PublishDisponibilityBloc extends Bloc<PublishDisponibilityEvent, PublishDisponibilityState> {
  PublishDisponibilityBloc() : super(const PublishDisponibilityState()) {
    on<OriginChanged>(_onOriginChanged);
    on<DestinationChanged>(_onDestinationChanged);
    on<StartTimeChanged>(_onStartTimeChanged);
    on<EndTimeChanged>(_onEndTimeChanged);
    on<ToggleDay>(_onToggleDay);
    on<ValueChangedDisp>(_onValueChanged);
    on<ObservationsChangedDisp>(_onObservationsChanged);
    on<LoadVehicleFeatures>(_onLoadVehicleFeatures);
    on<SubmitDisponibilityPressed>(_onSubmit);
  }

  void _onOriginChanged(OriginChanged event, Emitter<PublishDisponibilityState> emit) {
    emit(state.copyWith(origin: event.origin, originError: null));
  }

  void _onDestinationChanged(DestinationChanged event, Emitter<PublishDisponibilityState> emit) {
    emit(state.copyWith(destination: event.destination, destinationError: null));
  }

  void _onStartTimeChanged(StartTimeChanged event, Emitter<PublishDisponibilityState> emit) {
    emit(state.copyWith(startTime: event.startTime, startTimeError: null));
  }

  void _onEndTimeChanged(EndTimeChanged event, Emitter<PublishDisponibilityState> emit) {
    emit(state.copyWith(endTime: event.endTime, endTimeError: null));
  }

  void _onToggleDay(ToggleDay event, Emitter<PublishDisponibilityState> emit) {
    final days = List<String>.from(state.selectedDays);
    if (days.contains(event.day)) {
      days.remove(event.day);
    } else {
      days.add(event.day);
    }
    emit(state.copyWith(selectedDays: days, daysError: null));
  }

  void _onValueChanged(ValueChangedDisp event, Emitter<PublishDisponibilityState> emit) {
    emit(state.copyWith(value: event.value, valueError: null));
  }

  void _onObservationsChanged(ObservationsChangedDisp event, Emitter<PublishDisponibilityState> emit) {
    emit(state.copyWith(observations: event.observations));
  }

  void _onLoadVehicleFeatures(LoadVehicleFeatures event, Emitter<PublishDisponibilityState> emit) {
    emit(state.copyWith(vehicleFeatures: event.features));
  }

  Future<void> _onSubmit(SubmitDisponibilityPressed event, Emitter<PublishDisponibilityState> emit) async {
    final errors = <String, String?>{};
    bool isNumeric(String s) => double.tryParse(s.replaceAll(',', '.')) != null;

    if (state.origin.trim().isEmpty) {
      errors['originError'] = 'Campo obligatorio';
    }
    if (state.destination.trim().isEmpty) {
      errors['destinationError'] = 'Campo obligatorio';
    }
    if (state.startTime == null) {
      errors['startTimeError'] = 'Campo obligatorio';
    }
    if (state.endTime == null) {
      errors['endTimeError'] = 'Campo obligatorio';
    }
    if (state.selectedDays.isEmpty) {
      errors['daysError'] = 'Seleccione al menos un día';
    }
    if (state.value.trim().isEmpty) {
      errors['valueError'] = 'Campo obligatorio';
    } else if (!isNumeric(state.value.trim())) {
      errors['valueError'] = 'Solo números permitidos';
    }

    // Optional: ensure origin != destination
    if (state.origin.trim().isNotEmpty && state.destination.trim().isNotEmpty && state.origin.trim() == state.destination.trim()) {
      errors['destinationError'] = 'El destino no puede ser igual al origen';
    }

    if (errors.isNotEmpty) {
      emit(state.copyWith(
        originError: errors['originError'],
        destinationError: errors['destinationError'],
        startTimeError: errors['startTimeError'],
        endTimeError: errors['endTimeError'],
        daysError: errors['daysError'],
        valueError: errors['valueError'],
        submitting: false,
        success: false,
        showErrors: true,
      ));
      return;
    }

    // Passed validation
    emit(state.copyWith(submitting: true, showErrors: true));

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 600));
    if (emit.isDone) return;
    emit(state.copyWith(submitting: false, success: true));
  }
}
