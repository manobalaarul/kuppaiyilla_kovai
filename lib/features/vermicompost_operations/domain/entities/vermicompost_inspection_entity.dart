import 'package:equatable/equatable.dart';

class VermicompostInspectionUnitEntity extends Equatable {
  final int id;
  final String vermicompostUnitId;
  final String vermicompostName;
  final String displayName;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final int? noOfPits;
  final int? startYear;
  final String? status;

  const VermicompostInspectionUnitEntity({
    required this.id,
    required this.vermicompostUnitId,
    required this.vermicompostName,
    required this.displayName,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.noOfPits,
    this.startYear,
    this.status,
  });

  @override
  List<Object?> get props => [
        id,
        vermicompostUnitId,
        vermicompostName,
        displayName,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
        noOfPits,
        startYear,
        status,
      ];
}

class VermicompostInspectionOfficerEntity extends Equatable {
  final int id;
  final String name;
  final String? username;
  final String? email;
  final String? mobile;
  final String? role;

  const VermicompostInspectionOfficerEntity({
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

class VermicompostInspectionSummaryEntity extends Equatable {
  final int total;
  final int cleaned;
  final int needsAttention;
  final int notCleaned;

  const VermicompostInspectionSummaryEntity({
    this.total = 0,
    this.cleaned = 0,
    this.needsAttention = 0,
    this.notCleaned = 0,
  });

  @override
  List<Object?> get props => [total, cleaned, needsAttention, notCleaned];
}

class VermicompostInspectionEntity extends Equatable {
  final int id;
  final int vermicompostUnitId;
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
  final VermicompostInspectionUnitEntity? vermicompostUnit;
  final VermicompostInspectionOfficerEntity? officer;
  final String? createdAt;
  final String? updatedAt;

  const VermicompostInspectionEntity({
    required this.id,
    required this.vermicompostUnitId,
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
    this.vermicompostUnit,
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
        vermicompostUnitId,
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
        vermicompostUnit,
        officer,
        createdAt,
        updatedAt,
      ];
}

class VermicompostInspectionListResponseEntity extends Equatable {
  final List<VermicompostInspectionEntity> items;
  final VermicompostInspectionSummaryEntity summary;
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;

  const VermicompostInspectionListResponseEntity({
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
