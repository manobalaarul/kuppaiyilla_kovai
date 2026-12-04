import '../../domain/entities/vehicle_driver_entity.dart';

class VehicleDriverModel extends VehicleDriverEntity {
  const VehicleDriverModel({
    super.id,
    required super.vehicleType,
    required super.vehicleNumber,
    required super.capacityKg,
    required super.driverName,
    required super.phoneNumber,
    required super.registeredAt,
  });

  factory VehicleDriverModel.fromJson(Map<String, dynamic> json) {
    return VehicleDriverModel(
      id: json['id'] as String?,
      vehicleType: json['vehicle_type'] as String? ?? 'Compactor',
      vehicleNumber: json['vehicle_number'] as String? ?? '',
      capacityKg: (json['capacity_kg'] as num?)?.toDouble() ?? 0.0,
      driverName: json['driver_name'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      registeredAt: json['registered_at'] != null
          ? DateTime.parse(json['registered_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicle_type': vehicleType,
      'vehicle_number': vehicleNumber,
      'capacity_kg': capacityKg,
      'driver_name': driverName,
      'phone_number': phoneNumber,
      'registered_at': registeredAt.toIso8601String(),
    };
  }

  factory VehicleDriverModel.fromEntity(VehicleDriverEntity entity) {
    return VehicleDriverModel(
      id: entity.id,
      vehicleType: entity.vehicleType,
      vehicleNumber: entity.vehicleNumber,
      capacityKg: entity.capacityKg,
      driverName: entity.driverName,
      phoneNumber: entity.phoneNumber,
      registeredAt: entity.registeredAt,
    );
  }
}
