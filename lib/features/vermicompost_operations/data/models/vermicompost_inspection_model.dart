import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/vermicompost_inspection_entity.dart';

class VermicompostInspectionUnitModel extends VermicompostInspectionUnitEntity {
  const VermicompostInspectionUnitModel({
    required super.id,
    required super.vermicompostUnitId,
    required super.vermicompostName,
    required super.displayName,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.noOfPits,
    super.startYear,
    super.status,
  });

  factory VermicompostInspectionUnitModel.fromJson(Map<String, dynamic> json) {
    return VermicompostInspectionUnitModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      vermicompostUnitId: json['vermicompost_unit_id']?.toString() ?? '',
      vermicompostName: json['vermicompost_name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ??
          '${json['vermicompost_unit_id']} - ${json['vermicompost_name']}',
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name']?.toString(),
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      noOfPits: json['no_of_pits'] is int
          ? json['no_of_pits']
          : int.tryParse(json['no_of_pits']?.toString() ?? ''),
      startYear: json['start_year'] is int
          ? json['start_year']
          : int.tryParse(json['start_year']?.toString() ?? ''),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vermicompost_unit_id': vermicompostUnitId,
      'vermicompost_name': vermicompostName,
      'display_name': displayName,
      'district_code': districtCode,
      'district_name': districtName,
      'block_code': blockCode,
      'block_name': blockName,
      'panchayat_code': panchayatCode,
      'panchayat_name': panchayatName,
      'no_of_pits': noOfPits,
      'start_year': startYear,
      'status': status,
    };
  }
}

class VermicompostInspectionOfficerModel
    extends VermicompostInspectionOfficerEntity {
  const VermicompostInspectionOfficerModel({
    required super.id,
    required super.name,
    super.username,
    super.email,
    super.mobile,
    super.role,
  });

  factory VermicompostInspectionOfficerModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return VermicompostInspectionOfficerModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString(),
      email: json['email']?.toString(),
      mobile: json['mobile']?.toString(),
      role: json['role']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'mobile': mobile,
      'role': role,
    };
  }
}

class VermicompostInspectionSummaryModel
    extends VermicompostInspectionSummaryEntity {
  const VermicompostInspectionSummaryModel({
    super.total,
    super.cleaned,
    super.needsAttention,
    super.notCleaned,
  });

  factory VermicompostInspectionSummaryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return VermicompostInspectionSummaryModel(
      total: parseInt(json['total']),
      cleaned: parseInt(json['cleaned']),
      needsAttention: parseInt(json['needs_attention']),
      notCleaned: parseInt(json['not_cleaned']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'cleaned': cleaned,
      'needs_attention': needsAttention,
      'not_cleaned': notCleaned,
    };
  }
}

class VermicompostInspectionModel extends VermicompostInspectionEntity {
  const VermicompostInspectionModel({
    required super.id,
    required super.vermicompostUnitId,
    super.operationId,
    super.userId,
    required super.inspectionDate,
    super.inspectionDateFormatted,
    required super.inspectionStatus,
    super.inspectionStatusLabel,
    super.inspectionStatusBadge,
    super.remarks,
    super.photoPath,
    super.photoUrl,
    super.vermicompostUnit,
    super.officer,
    super.createdAt,
    super.updatedAt,
  });

  factory VermicompostInspectionModel.fromJson(Map<String, dynamic> json) {
    final photoPath = json['photo_path']?.toString();
    String? photoUrl = json['photo_url']?.toString();
    if ((photoUrl == null || photoUrl.isEmpty) &&
        photoPath != null &&
        photoPath.isNotEmpty) {
      photoUrl = ImageUrlHelper.getStorageUrl(photoPath);
    }

    VermicompostInspectionUnitModel? unit;
    if (json['vermicompost_unit'] is Map) {
      unit = VermicompostInspectionUnitModel.fromJson(
        Map<String, dynamic>.from(json['vermicompost_unit'] as Map),
      );
    }

    VermicompostInspectionOfficerModel? officer;
    if (json['officer'] is Map) {
      officer = VermicompostInspectionOfficerModel.fromJson(
        Map<String, dynamic>.from(json['officer'] as Map),
      );
    }

    int parseId(dynamic val) {
      if (val is int) return val;
      return int.tryParse(val?.toString() ?? '') ?? 0;
    }

    final rawStatus = json['inspection_status']?.toString() ?? 'cleaned';
    final normalizedStatus = rawStatus.toLowerCase().trim();

    String statusLabel;
    String statusBadge;

    switch (normalizedStatus) {
      case 'cleaned':
        statusLabel = 'Cleaned / Maintained';
        statusBadge = 'success';
        break;
      case 'needs_attention':
        statusLabel = 'Needs Attention';
        statusBadge = 'warning';
        break;
      case 'not_cleaned':
        statusLabel = 'Not Cleaned';
        statusBadge = 'danger';
        break;
      default:
        statusLabel = json['inspection_status_label']?.toString() ?? rawStatus;
        statusBadge = json['inspection_status_badge']?.toString() ?? 'info';
    }

    return VermicompostInspectionModel(
      id: parseId(json['id']),
      vermicompostUnitId: parseId(json['vermicompost_unit_id']),
      operationId: json['operation_id'],
      userId: json['user_id'] != null ? parseId(json['user_id']) : null,
      inspectionDate: json['inspection_date']?.toString() ?? '',
      inspectionDateFormatted: json['inspection_date_formatted']?.toString(),
      inspectionStatus: rawStatus,
      inspectionStatusLabel: statusLabel,
      inspectionStatusBadge: statusBadge,
      remarks: json['remarks']?.toString(),
      photoPath: photoPath,
      photoUrl: photoUrl,
      vermicompostUnit: unit,
      officer: officer,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vermicompost_unit_id': vermicompostUnitId,
      'operation_id': operationId,
      'user_id': userId,
      'inspection_date': inspectionDate,
      'inspection_date_formatted': inspectionDateFormatted,
      'inspection_status': inspectionStatus,
      'inspection_status_label': inspectionStatusLabel,
      'inspection_status_badge': inspectionStatusBadge,
      'remarks': remarks,
      'photo_path': photoPath,
      'photo_url': photoUrl,
      'vermicompost_unit': vermicompostUnit != null
          ? (vermicompostUnit as VermicompostInspectionUnitModel).toJson()
          : null,
      'officer': officer != null
          ? (officer as VermicompostInspectionOfficerModel).toJson()
          : null,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class VermicompostInspectionListResponseModel
    extends VermicompostInspectionListResponseEntity {
  const VermicompostInspectionListResponseModel({
    required super.items,
    required super.summary,
    super.total,
    super.perPage,
    super.currentPage,
    super.lastPage,
  });

  factory VermicompostInspectionListResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    List<VermicompostInspectionModel> items = [];
    if (json['items'] is List) {
      items = (json['items'] as List)
          .where((e) => e is Map)
          .map((e) => VermicompostInspectionModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ))
          .toList();
    }

    VermicompostInspectionSummaryModel summary =
        const VermicompostInspectionSummaryModel();
    if (json['summary'] is Map) {
      summary = VermicompostInspectionSummaryModel.fromJson(
        Map<String, dynamic>.from(json['summary'] as Map),
      );
    }

    int parseInt(dynamic val, [int fallback = 0]) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    final pagination = json['pagination'] is Map
        ? json['pagination'] as Map
        : <String, dynamic>{};

    return VermicompostInspectionListResponseModel(
      items: items,
      summary: summary,
      total: parseInt(pagination['total'], items.length),
      perPage: parseInt(pagination['per_page'], 15),
      currentPage: parseInt(pagination['current_page'], 1),
      lastPage: parseInt(pagination['last_page'], 1),
    );
  }
}
