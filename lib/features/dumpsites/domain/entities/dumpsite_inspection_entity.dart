import 'package:equatable/equatable.dart';

import 'dumpsite_entity.dart';

class DumpsiteInspectionCleaningSummary extends Equatable {
  final dynamic id;
  final String? cleaningDate;
  final String? cleanedBy;
  final String? dimensions;
  final double? totalAreaVolume;
  final double? volumeTons;
  final String? totalWeightKg;
  final String? status;
  final List<String> beforePhotos;
  final List<String> duringPhotos;
  final List<String> afterPhotos;

  const DumpsiteInspectionCleaningSummary({
    this.id,
    this.cleaningDate,
    this.cleanedBy,
    this.dimensions,
    this.totalAreaVolume,
    this.volumeTons,
    this.totalWeightKg,
    this.status,
    this.beforePhotos = const [],
    this.duringPhotos = const [],
    this.afterPhotos = const [],
  });

  @override
  List<Object?> get props => [
        id,
        cleaningDate,
        cleanedBy,
        dimensions,
        totalAreaVolume,
        volumeTons,
        totalWeightKg,
        status,
        beforePhotos,
        duringPhotos,
        afterPhotos,
      ];
}

class DumpsiteInspectionEntity extends Equatable {
  final dynamic id;
  final dynamic dumpsiteId;
  final dynamic dumpsiteCleaningId;
  final String? inspectionDate;
  final String? inspectionDateDisplay;
  final String inspectionStatus;
  final String? statusLabel;
  final String? statusColorHex;
  final String? photoUrl;
  final String? latitude;
  final String? longitude;
  final String? remarks;
  final String? officerName;
  final String? officerRole;
  final String? dumpsiteCode;
  final String? dumpsiteName;
  final String? dumpsiteDisplayName;
  final String? streetName;
  final String? landmark;
  final String? habitationName;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final DumpsiteInspectionCleaningSummary? cleaningDetails;
  final DateTime? createdAt;

  const DumpsiteInspectionEntity({
    required this.id,
    required this.dumpsiteId,
    this.dumpsiteCleaningId,
    this.inspectionDate,
    this.inspectionDateDisplay,
    this.inspectionStatus = 'cleaned',
    this.statusLabel,
    this.statusColorHex,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.remarks,
    this.officerName,
    this.officerRole,
    this.dumpsiteCode,
    this.dumpsiteName,
    this.dumpsiteDisplayName,
    this.streetName,
    this.landmark,
    this.habitationName,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.cleaningDetails,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        dumpsiteId,
        dumpsiteCleaningId,
        inspectionDate,
        inspectionDateDisplay,
        inspectionStatus,
        statusLabel,
        statusColorHex,
        photoUrl,
        latitude,
        longitude,
        remarks,
        officerName,
        officerRole,
        dumpsiteCode,
        dumpsiteName,
        dumpsiteDisplayName,
        streetName,
        landmark,
        habitationName,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
        cleaningDetails,
        createdAt,
      ];
}

class DumpsiteInspectionFormMetadata {
  final String? todayDate;
  final DumpsiteInspectionEntity? inspection;
  final DumpsiteEntity? selectedDumpsite;
  final String? selectedBlockName;
  final String? selectedPanchayatName;
  final String? selectedDistrictName;
  final bool hasCleaning;
  final DumpsiteInspectionCleaningSummary? cleaning;
  final List<DumpsiteEntity> dumpsites;

  const DumpsiteInspectionFormMetadata({
    this.todayDate,
    this.inspection,
    this.selectedDumpsite,
    this.selectedBlockName,
    this.selectedPanchayatName,
    this.selectedDistrictName,
    this.hasCleaning = false,
    this.cleaning,
    this.dumpsites = const [],
  });
}
