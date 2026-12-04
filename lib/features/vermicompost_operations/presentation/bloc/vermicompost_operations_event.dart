import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../domain/entities/vermicompost_operation_entity.dart';

abstract class VermicompostOperationsEvent extends Equatable {
  const VermicompostOperationsEvent();

  @override
  List<Object?> get props => [];
}

class LoadVermicompostOperationsRequested extends VermicompostOperationsEvent {
  final bool refresh;
  final VermicompostOperationFilter? filter;

  const LoadVermicompostOperationsRequested({
    this.refresh = false,
    this.filter,
  });

  @override
  List<Object?> get props => [refresh, filter];
}

class VermicompostTabChanged extends VermicompostOperationsEvent {
  final int tabIndex;

  const VermicompostTabChanged(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}

class ConfirmTransferRequested extends VermicompostOperationsEvent {
  final int transferId;
  final bool isConfirmed;
  final String sourceType;

  const ConfirmTransferRequested({
    required this.transferId,
    required this.isConfirmed,
    this.sourceType = 'shed',
  });

  @override
  List<Object?> get props => [transferId, isConfirmed, sourceType];
}

class LoadVermicompostFormDataRequested extends VermicompostOperationsEvent {
  final dynamic vermicompostUnitId;

  const LoadVermicompostFormDataRequested(this.vermicompostUnitId);

  @override
  List<Object?> get props => [vermicompostUnitId];
}

class CreateVermicompostOperationRequested extends VermicompostOperationsEvent {
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic vermicompostUnitId;
  final dynamic compostUnitId;
  final String machineDate;
  final double totalWeight;
  final double shedWeight;
  final double balanceWeight;
  final int? pitNumber;
  final double? pitWeightEntry;
  final String? remarks;
  final List<File> photos;
  final List<File> pitPhotos;

  const CreateVermicompostOperationRequested({
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.vermicompostUnitId,
    this.compostUnitId,
    required this.machineDate,
    required this.totalWeight,
    required this.shedWeight,
    required this.balanceWeight,
    this.pitNumber,
    this.pitWeightEntry,
    this.remarks,
    this.photos = const [],
    this.pitPhotos = const [],
  });

  @override
  List<Object?> get props => [
        districtCode,
        blockCode,
        panchayatCode,
        vermicompostUnitId,
        machineDate,
        totalWeight,
        shedWeight,
        balanceWeight,
        pitNumber,
        pitWeightEntry,
      ];
}

class UpdateVermicompostOperationRequested extends VermicompostOperationsEvent {
  final int id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic vermicompostUnitId;
  final dynamic compostUnitId;
  final String machineDate;
  final double totalWeight;
  final double shedWeight;
  final double balanceWeight;
  final int? pitNumber;
  final double? pitWeightEntry;
  final String? remarks;
  final List<File> photos;
  final List<File> pitPhotos;

  const UpdateVermicompostOperationRequested({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.vermicompostUnitId,
    this.compostUnitId,
    required this.machineDate,
    required this.totalWeight,
    required this.shedWeight,
    required this.balanceWeight,
    this.pitNumber,
    this.pitWeightEntry,
    this.remarks,
    this.photos = const [],
    this.pitPhotos = const [],
  });

  @override
  List<Object?> get props => [
        id,
        districtCode,
        blockCode,
        panchayatCode,
        vermicompostUnitId,
        machineDate,
        totalWeight,
        shedWeight,
        balanceWeight,
        pitNumber,
        pitWeightEntry,
      ];
}
