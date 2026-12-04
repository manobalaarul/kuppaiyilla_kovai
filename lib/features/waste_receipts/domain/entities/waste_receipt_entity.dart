import 'package:equatable/equatable.dart';

enum WasteType {
  wet('Wet', 'ஈர கழிவு'),
  dry('Dry', 'உலர் கழிவு');

  final String labelEn;
  final String labelTa;
  const WasteType(this.labelEn, this.labelTa);
}

class WasteReceiptEntity extends Equatable {
  final String id;
  final WasteType wasteType;
  final String? districtCode;
  final String districtName;
  final String? blockCode;
  final String blockName;
  final String? panchayatCode;
  final String panchayatName;
  final String unitId; // MCC Unit ID or SCSH Unit
  final dynamic processingUnitId;
  final String? processingUnitName;
  final double quantityKg;
  final String qualityStatus;
  final String vehicleNumber;
  final String remarks;
  final String? mccUnitId;
  final String? compostUnitId;
  final String? shedUnitId;
  final String? pwmuUnitId;
  final DateTime createdAt;

  const WasteReceiptEntity({
    required this.id,
    required this.wasteType,
    this.districtCode,
    required this.districtName,
    this.blockCode,
    required this.blockName,
    this.panchayatCode,
    required this.panchayatName,
    required this.unitId,
    this.processingUnitId,
    this.processingUnitName,
    required this.quantityKg,
    required this.qualityStatus,
    required this.vehicleNumber,
    required this.remarks,
    this.mccUnitId,
    this.compostUnitId,
    this.shedUnitId,
    this.pwmuUnitId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    wasteType,
    districtCode,
    districtName,
    blockCode,
    blockName,
    panchayatCode,
    panchayatName,
    unitId,
    processingUnitId,
    processingUnitName,
    quantityKg,
    qualityStatus,
    vehicleNumber,
    remarks,
    mccUnitId,
    compostUnitId,
    shedUnitId,
    pwmuUnitId,
    createdAt,
  ];
}
