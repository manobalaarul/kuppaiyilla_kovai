import 'package:equatable/equatable.dart';

class SegregationShedInspectionEntity extends Equatable {
  final int id;
  final dynamic segregationShedUnitId;
  final dynamic operationId;
  final String? shedName;
  final String? shedUnitCode;
  final String inspectionStatus;
  final String? inspectionStatusLabel;
  final String inspectionDate;
  final String? inspectionDateFormatted;
  final String? photoUrl;
  final String? remarks;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final String? inspectorName;
  final String? inspectorRole;
  final DateTime? createdAt;

  const SegregationShedInspectionEntity({
    required this.id,
    this.segregationShedUnitId,
    this.operationId,
    this.shedName,
    this.shedUnitCode,
    required this.inspectionStatus,
    this.inspectionStatusLabel,
    required this.inspectionDate,
    this.inspectionDateFormatted,
    this.photoUrl,
    this.remarks,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.inspectorName,
    this.inspectorRole,
    this.createdAt,
  });

  String get displayShedName {
    if (shedUnitCode != null &&
        shedUnitCode!.isNotEmpty &&
        shedName != null &&
        shedName!.isNotEmpty) {
      return '$shedUnitCode - $shedName';
    }
    if (shedName != null && shedName!.isNotEmpty) return shedName!;
    if (shedUnitCode != null && shedUnitCode!.isNotEmpty) return shedUnitCode!;
    if (segregationShedUnitId != null) {
      return 'Segregation Shed #$segregationShedUnitId';
    }
    if (operationId != null) return 'Operation #$operationId';
    return 'Segregation Shed';
  }

  @override
  List<Object?> get props => [
        id,
        segregationShedUnitId,
        operationId,
        shedName,
        shedUnitCode,
        inspectionStatus,
        inspectionDate,
        photoUrl,
        remarks,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
        inspectorName,
        createdAt,
      ];
}
