import 'package:equatable/equatable.dart';

class MccInspectionUnitEntity extends Equatable {
  final int id;
  final String mccUnitId;
  final String mccName;
  final String displayName;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final int? startYear;
  final String? status;

  const MccInspectionUnitEntity({
    required this.id,
    required this.mccUnitId,
    required this.mccName,
    required this.displayName,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.startYear,
    this.status,
  });

  @override
  List<Object?> get props => [
        id,
        mccUnitId,
        mccName,
        displayName,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
        startYear,
        status,
      ];
}

class MccInspectionOfficerEntity extends Equatable {
  final int id;
  final String name;
  final String? username;
  final String? email;
  final String? mobile;
  final String? role;

  const MccInspectionOfficerEntity({
    required this.id,
    required this.name,
    this.username,
    this.email,
    this.mobile,
    this.role,
  });

  @override
  List<Object?> get props => [id, name, username, email, mobile, role];
}

class MccInspectionSummaryEntity extends Equatable {
  final int total;
  final int cleaned;
  final int needsAttention;
  final int notCleaned;

  const MccInspectionSummaryEntity({
    this.total = 0,
    this.cleaned = 0,
    this.needsAttention = 0,
    this.notCleaned = 0,
  });

  @override
  List<Object?> get props => [total, cleaned, needsAttention, notCleaned];
}

class MccInspectionEntity extends Equatable {
  final int id;
  final int mccUnitId;
  final dynamic operationId;
  final int? userId;
  final String inspectionDate;
  final String? inspectionDateFormatted;
  final String inspectionStatus;
  final String? inspectionStatusLabel;
  final String? inspectionStatusBadge;
  final String? remarks;
  final String? photoPath;
  final String? photoUrl;
  final MccInspectionUnitEntity? mccUnit;
  final MccInspectionOfficerEntity? officer;
  final String? createdAt;
  final String? updatedAt;

  const MccInspectionEntity({
    required this.id,
    required this.mccUnitId,
    this.operationId,
    this.userId,
    required this.inspectionDate,
    this.inspectionDateFormatted,
    required this.inspectionStatus,
    this.inspectionStatusLabel,
    this.inspectionStatusBadge,
    this.remarks,
    this.photoPath,
    this.photoUrl,
    this.mccUnit,
    this.officer,
    this.createdAt,
    this.updatedAt,
  });

  bool get isCleaned =>
      inspectionStatus.toLowerCase().trim() == 'cleaned';
  bool get needsAttention =>
      inspectionStatus.toLowerCase().trim() == 'needs_attention';
  bool get isNotCleaned =>
      inspectionStatus.toLowerCase().trim() == 'not_cleaned';

  String get displayStatusLabel {
    switch (inspectionStatus.toLowerCase().trim()) {
      case 'cleaned':
        return 'Cleaned / Maintained';
      case 'needs_attention':
        return 'Needs Attention';
      case 'not_cleaned':
        return 'Not Cleaned';
      default:
        return inspectionStatusLabel ?? inspectionStatus;
    }
  }

  String getLocalizedStatusLabel(bool isTamil) {
    switch (inspectionStatus.toLowerCase().trim()) {
      case 'cleaned':
        return isTamil ? 'சுத்தம் / பராமரிக்கப்பட்டது' : 'Cleaned / Maintained';
      case 'needs_attention':
        return isTamil ? 'கவனம் தேவை' : 'Needs Attention';
      case 'not_cleaned':
        return isTamil ? 'சுத்தமில்லை' : 'Not Cleaned';
      default:
        return inspectionStatusLabel ?? inspectionStatus;
    }
  }

  @override
  List<Object?> get props => [
        id,
        mccUnitId,
        operationId,
        userId,
        inspectionDate,
        inspectionDateFormatted,
        inspectionStatus,
        inspectionStatusLabel,
        inspectionStatusBadge,
        remarks,
        photoPath,
        photoUrl,
        mccUnit,
        officer,
        createdAt,
        updatedAt,
      ];
}

class MccInspectionListResponseEntity extends Equatable {
  final List<MccInspectionEntity> items;
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;
  final MccInspectionSummaryEntity summary;

  const MccInspectionListResponseEntity({
    required this.items,
    this.total = 0,
    this.perPage = 15,
    this.currentPage = 1,
    this.lastPage = 1,
    required this.summary,
  });

  @override
  List<Object?> get props => [
        items,
        total,
        perPage,
        currentPage,
        lastPage,
        summary,
      ];
}
