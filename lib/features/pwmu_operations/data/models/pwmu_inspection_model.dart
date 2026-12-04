import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/pwmu_inspection_entity.dart';

class PwmuInspectionUnitModel extends PwmuInspectionUnitEntity {
  const PwmuInspectionUnitModel({
    required super.id,
    required super.pwmuUnitId,
    required super.pwmuName,
    required super.displayName,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.startYear,
    super.status,
  });

  factory PwmuInspectionUnitModel.fromJson(Map<String, dynamic> json) {
    return PwmuInspectionUnitModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      pwmuUnitId: json['pwmu_unit_id']?.toString() ?? '',
      pwmuName: json['pwmu_name']?.toString() ?? '',
      displayName:
          json['display_name']?.toString() ??
          '${json['pwmu_unit_id']} - ${json['pwmu_name']}',
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name']?.toString(),
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      startYear: json['start_year'] is int
          ? json['start_year']
          : int.tryParse(json['start_year']?.toString() ?? ''),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pwmu_unit_id': pwmuUnitId,
      'pwmu_name': pwmuName,
      'display_name': displayName,
      'district_code': districtCode,
      'district_name': districtName,
      'block_code': blockCode,
      'block_name': blockName,
      'panchayat_code': panchayatCode,
      'panchayat_name': panchayatName,
      'start_year': startYear,
      'status': status,
    };
  }
}

class InspectionOfficerModel extends InspectionOfficerEntity {
  const InspectionOfficerModel({
    required super.id,
    required super.name,
    super.username,
    super.email,
    super.mobile,
    super.role,
  });

  factory InspectionOfficerModel.fromJson(Map<String, dynamic> json) {
    return InspectionOfficerModel(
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

class PwmuInspectionSummaryModel extends PwmuInspectionSummaryEntity {
  const PwmuInspectionSummaryModel({
    super.total,
    super.cleaned,
    super.needsAttention,
    super.notCleaned,
  });

  factory PwmuInspectionSummaryModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    return PwmuInspectionSummaryModel(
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

class PwmuInspectionModel extends PwmuInspectionEntity {
  const PwmuInspectionModel({
    required super.id,
    required super.pwmuUnitId,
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
    super.pwmuUnit,
    super.officer,
    super.createdAt,
    super.updatedAt,
  });

  factory PwmuInspectionModel.fromJson(Map<String, dynamic> json) {
    final photoPath = json['photo_path']?.toString();
    String? photoUrl = json['photo_url']?.toString();
    if ((photoUrl == null || photoUrl.isEmpty) &&
        photoPath != null &&
        photoPath.isNotEmpty) {
      photoUrl = ImageUrlHelper.getStorageUrl(photoPath);
    }

    PwmuInspectionUnitModel? pwmuUnit;
    if (json['pwmu_unit'] is Map<String, dynamic>) {
      pwmuUnit = PwmuInspectionUnitModel.fromJson(
        json['pwmu_unit'] as Map<String, dynamic>,
      );
    }

    InspectionOfficerModel? officer;
    if (json['officer'] is Map<String, dynamic>) {
      officer = InspectionOfficerModel.fromJson(
        json['officer'] as Map<String, dynamic>,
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

    return PwmuInspectionModel(
      id: parseId(json['id']),
      pwmuUnitId: parseId(json['pwmu_unit_id']),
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
      pwmuUnit: pwmuUnit,
      officer: officer,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pwmu_unit_id': pwmuUnitId,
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
      'pwmu_unit': pwmuUnit != null
          ? (pwmuUnit as PwmuInspectionUnitModel).toJson()
          : null,
      'officer': officer != null
          ? (officer as InspectionOfficerModel).toJson()
          : null,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class PwmuInspectionListResponseModel extends PwmuInspectionListResponseEntity {
  const PwmuInspectionListResponseModel({
    required super.items,
    required super.summary,
    super.total,
    super.perPage,
    super.currentPage,
    super.lastPage,
  });

  factory PwmuInspectionListResponseModel.fromJson(Map<String, dynamic> json) {
    List<PwmuInspectionModel> items = [];
    if (json['items'] is List) {
      items = (json['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => PwmuInspectionModel.fromJson(e))
          .toList();
    }

    PwmuInspectionSummaryModel summary = const PwmuInspectionSummaryModel();
    if (json['summary'] is Map<String, dynamic>) {
      summary = PwmuInspectionSummaryModel.fromJson(
        json['summary'] as Map<String, dynamic>,
      );
    }

    int parseInt(dynamic val, [int fallback = 0]) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    final pagination = json['pagination'] is Map<String, dynamic>
        ? json['pagination'] as Map<String, dynamic>
        : <String, dynamic>{};

    return PwmuInspectionListResponseModel(
      items: items,
      summary: summary,
      total: parseInt(pagination['total'], items.length),
      perPage: parseInt(pagination['per_page'], 15),
      currentPage: parseInt(pagination['current_page'], 1),
      lastPage: parseInt(pagination['last_page'], 1),
    );
  }
}
