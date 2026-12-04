import 'package:equatable/equatable.dart';

class VehicleDriverEntity extends Equatable {
  final String? id;
  final String vehicleType;
  final String vehicleNumber;
  final double capacityKg;
  final String driverName;
  final String phoneNumber;
  final DateTime registeredAt;

  const VehicleDriverEntity({
    this.id,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.capacityKg,
    required this.driverName,
    required this.phoneNumber,
    required this.registeredAt,
  });

  @override
  List<Object?> get props => [
    id,
    vehicleType,
    vehicleNumber,
    capacityKg,
    driverName,
    phoneNumber,
    registeredAt,
  ];
}
