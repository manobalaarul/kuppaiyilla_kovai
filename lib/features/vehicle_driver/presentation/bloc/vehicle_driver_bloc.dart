import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/vehicle_driver_entity.dart';
import '../../domain/usecases/vehicle_driver_usecases.dart';

// Events
abstract class VehicleDriverEvent extends Equatable {
  const VehicleDriverEvent();
  @override
  List<Object?> get props => [];
}

class LoadRegisteredVehiclesRequested extends VehicleDriverEvent {}

class SubmitVehicleDraftStep1 extends VehicleDriverEvent {
  final String vehicleType;
  final String vehicleNumber;
  final double capacityKg;

  const SubmitVehicleDraftStep1({
    required this.vehicleType,
    required this.vehicleNumber,
    required this.capacityKg,
  });

  @override
  List<Object?> get props => [vehicleType, vehicleNumber, capacityKg];
}

class RegisterVehicleDriverRequested extends VehicleDriverEvent {
  final String driverName;
  final String phoneNumber;

  const RegisterVehicleDriverRequested({
    required this.driverName,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [driverName, phoneNumber];
}

class ResetVehicleDraft extends VehicleDriverEvent {}

// States
class VehicleDriverState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final List<VehicleDriverEntity> vehicles;
  // Step 1 Draft data
  final String? draftVehicleType;
  final String? draftVehicleNumber;
  final double? draftCapacityKg;

  const VehicleDriverState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.vehicles = const [],
    this.draftVehicleType,
    this.draftVehicleNumber,
    this.draftCapacityKg,
  });

  VehicleDriverState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    List<VehicleDriverEntity>? vehicles,
    String? draftVehicleType,
    String? draftVehicleNumber,
    double? draftCapacityKg,
    bool clearDraft = false,
    bool clearMessages = false,
  }) {
    return VehicleDriverState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearMessages
          ? null
          : (successMessage ?? this.successMessage),
      vehicles: vehicles ?? this.vehicles,
      draftVehicleType: clearDraft
          ? null
          : (draftVehicleType ?? this.draftVehicleType),
      draftVehicleNumber: clearDraft
          ? null
          : (draftVehicleNumber ?? this.draftVehicleNumber),
      draftCapacityKg: clearDraft
          ? null
          : (draftCapacityKg ?? this.draftCapacityKg),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    errorMessage,
    successMessage,
    vehicles,
    draftVehicleType,
    draftVehicleNumber,
    draftCapacityKg,
  ];
}

// Bloc
class VehicleDriverBloc extends Bloc<VehicleDriverEvent, VehicleDriverState> {
  final RegisterVehicleDriverUseCase registerVehicleDriverUseCase;
  final GetRegisteredVehiclesUseCase getRegisteredVehiclesUseCase;

  VehicleDriverBloc({
    required this.registerVehicleDriverUseCase,
    required this.getRegisteredVehiclesUseCase,
  }) : super(const VehicleDriverState()) {
    on<LoadRegisteredVehiclesRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, clearMessages: true));
      final result = await getRegisteredVehiclesUseCase();
      result.when(
        success: (vehicles) =>
            emit(state.copyWith(isLoading: false, vehicles: vehicles)),
        failure: (f) =>
            emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      );
    });

    on<SubmitVehicleDraftStep1>((event, emit) {
      emit(
        state.copyWith(
          draftVehicleType: event.vehicleType,
          draftVehicleNumber: event.vehicleNumber,
          draftCapacityKg: event.capacityKg,
          clearMessages: true,
        ),
      );
    });

    on<RegisterVehicleDriverRequested>((event, emit) async {
      if (state.draftVehicleNumber == null ||
          state.draftVehicleNumber!.isEmpty) {
        emit(state.copyWith(errorMessage: 'Please complete Step 1 first'));
        return;
      }

      emit(state.copyWith(isLoading: true, clearMessages: true));

      final entity = VehicleDriverEntity(
        vehicleType: state.draftVehicleType ?? 'Compactor',
        vehicleNumber: state.draftVehicleNumber!,
        capacityKg: state.draftCapacityKg ?? 0.0,
        driverName: event.driverName,
        phoneNumber: event.phoneNumber,
        registeredAt: DateTime.now(),
      );

      final result = await registerVehicleDriverUseCase(entity);
      result.when(
        success: (registered) {
          emit(
            state.copyWith(
              isLoading: false,
              successMessage: 'Vehicle & Driver registered successfully',
              vehicles: [registered, ...state.vehicles],
              clearDraft: true,
            ),
          );
        },
        failure: (f) =>
            emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      );
    });

    on<ResetVehicleDraft>((event, emit) {
      emit(state.copyWith(clearDraft: true, clearMessages: true));
    });
  }
}
