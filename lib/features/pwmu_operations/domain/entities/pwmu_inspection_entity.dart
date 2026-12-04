import 'package:equatable/equatable.dart';

class PwmuInspectionUnitEntity extends Equatable {
  final int id;
  final String pwmuUnitId;
  final String pwmuName;
  final String displayName;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final int? startYear;
  final String? status;

  const PwmuInspectionUnitEntity({
    required this.id,
    required this.pwmuUnitId,
    required this.pwmuName,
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
        pwmuUnitId,
        pwmuName,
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

class InspectionOfficerEntity extends Equatable {
  final int id;
  final String name;
  final String? username;
  final String? email;
  final String? mobile;
  final String? role;

  const InspectionOfficerEntity({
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

class PwmuInspectionSummaryEntity extends Equatable {
  final int total;
  final int cleaned;
  final int needsAttention;
  final int notCleaned;

  const PwmuInspectionSummaryEntity({
    this.total = 0,
    this.cleaned = 0,
    this.needsAttention = 0,
    this.notCleaned = 0,
  });

  @override
  List<Object?> get props => [total, cleaned, needsAttention, notCleaned];
}

class PwmuInspectionEntity extends Equatable {
  final int id;
  final int pwmuUnitId;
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
  final PwmuInspectionUnitEntity? pwmuUnit;
  final InspectionOfficerEntity? officer;
  final String? createdAt;
  final String? updatedAt;

  const PwmuInspectionEntity({
    required this.id,
    required this.pwmuUnitId,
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
    this.pwmuUnit,
    this.officer,
    this.createdAt,
    this.updatedAt,
  });

  bool get isCleaned => inspectionStatus.toLowerCase() == 'cleaned';
  bool get isNeedsAttention =>
      inspectionStatus.toLowerCase() == 'needs_attention';
  bool get isNotCleaned => inspectionStatus.toLowerCase() == 'not_cleaned';

  @override
  List<Object?> get props => [
        id,
        pwmuUnitId,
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
        pwmuUnit,
        officer,
        createdAt,
        updatedAt,
      ];
}

class PwmuInspectionListResponseEntity extends Equatable {
  final List<PwmuInspectionEntity> items;
  final PwmuInspectionSummaryEntity summary;
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;

  const PwmuInspectionListResponseEntity({
    required this.items,
    required this.summary,
    this.total = 0,
    this.perPage = 15,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  @override
  List<Object?> get props => [
        items,
        summary,
        total,
        perPage,
        currentPage,
        lastPage,
      ];
}
