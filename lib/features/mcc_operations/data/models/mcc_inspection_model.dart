import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/mcc_inspection_entity.dart';

class MccInspectionUnitModel extends MccInspectionUnitEntity {
  const MccInspectionUnitModel({
    required super.id,
    required super.mccUnitId,
    required super.mccName,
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

  factory MccInspectionUnitModel.fromJson(Map<String, dynamic> json) {
    return MccInspectionUnitModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      mccUnitId: json['mcc_unit_id']?.toString() ?? '',
      mccName: json['mcc_name']?.toString() ?? json['name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ??
          '${json['mcc_unit_id'] ?? ''} - ${json['mcc_name'] ?? json['name'] ?? ''}',
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name']?.toString(),
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      startYear: json['start_year'] is int
          ? json['start_year'] as int
          : int.tryParse(json['start_year']?.toString() ?? ''),
      status: json['status']?.toString() ?? 'ACTIVE',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mcc_unit_id': mccUnitId,
      'mcc_name': mccName,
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

class MccInspectionOfficerModel extends MccInspectionOfficerEntity {
  const MccInspectionOfficerModel({
    required super.id,
    required super.name,
    super.username,
    super.email,
    super.mobile,
    super.role,
  });

  factory MccInspectionOfficerModel.fromJson(Map<String, dynamic> json) {
    return MccInspectionOfficerModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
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

class MccInspectionSummaryModel extends MccInspectionSummaryEntity {
  const MccInspectionSummaryModel({
    super.total = 0,
    super.cleaned = 0,
    super.needsAttention = 0,
    super.notCleaned = 0,
  });

  factory MccInspectionSummaryModel.fromJson(Map<String, dynamic> json) {
    return MccInspectionSummaryModel(
      total: json['total'] is int
          ? json['total'] as int
          : int.tryParse(json['total']?.toString() ?? '0') ?? 0,
      cleaned: json['cleaned'] is int
          ? json['cleaned'] as int
          : int.tryParse(json['cleaned']?.toString() ?? '0') ?? 0,
      needsAttention: json['needs_attention'] is int
          ? json['needs_attention'] as int
          : int.tryParse(json['needs_attention']?.toString() ?? '0') ?? 0,
      notCleaned: json['not_cleaned'] is int
          ? json['not_cleaned'] as int
          : int.tryParse(json['not_cleaned']?.toString() ?? '0') ?? 0,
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

class MccInspectionModel extends MccInspectionEntity {
  const MccInspectionModel({
    required super.id,
    required super.mccUnitId,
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
    super.mccUnit,
    super.officer,
    super.createdAt,
    super.updatedAt,
  });

  factory MccInspectionModel.fromJson(Map<String, dynamic> json) {
    String? photoUrl = json['photo_url']?.toString();
    if (photoUrl != null && photoUrl.isNotEmpty) {
      photoUrl = ImageUrlHelper.normalize(photoUrl);
    } else if (json['photo_path'] != null) {
      photoUrl = ImageUrlHelper.getStorageUrl(json['photo_path'].toString());
    }

    MccInspectionUnitModel? unit;
    if (json['mcc_unit'] is Map<String, dynamic>) {
      unit = MccInspectionUnitModel.fromJson(
        json['mcc_unit'] as Map<String, dynamic>,
      );
    } else if (json['unit'] is Map<String, dynamic>) {
      unit = MccInspectionUnitModel.fromJson(
        json['unit'] as Map<String, dynamic>,
      );
    }

    MccInspectionOfficerModel? officer;
    if (json['officer'] is Map<String, dynamic>) {
      officer = MccInspectionOfficerModel.fromJson(
        json['officer'] as Map<String, dynamic>,
      );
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

    return MccInspectionModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      mccUnitId: json['mcc_unit_id'] is int
          ? json['mcc_unit_id'] as int
          : int.tryParse(json['mcc_unit_id']?.toString() ?? '0') ?? 0,
      operationId: json['operation_id'],
      userId: json['user_id'] is int
          ? json['user_id'] as int
          : int.tryParse(json['user_id']?.toString() ?? ''),
      inspectionDate: json['inspection_date']?.toString() ?? '',
      inspectionDateFormatted: json['inspection_date_formatted']?.toString(),
      inspectionStatus: rawStatus,
      inspectionStatusLabel: statusLabel,
      inspectionStatusBadge: statusBadge,
      remarks: json['remarks']?.toString(),
      photoPath: json['photo_path']?.toString(),
      photoUrl: photoUrl,
      mccUnit: unit,
      officer: officer,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mcc_unit_id': mccUnitId,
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
      'mcc_unit': mccUnit != null
          ? (mccUnit as MccInspectionUnitModel).toJson()
          : null,
      'officer': officer != null
          ? (officer as MccInspectionOfficerModel).toJson()
          : null,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class MccInspectionListResponseModel extends MccInspectionListResponseEntity {
  const MccInspectionListResponseModel({
    required super.items,
    required super.summary,
    super.total,
    super.perPage,
    super.currentPage,
    super.lastPage,
  });

  factory MccInspectionListResponseModel.fromJson(Map<String, dynamic> json) {
    List<MccInspectionModel> items = [];
    if (json['items'] is List) {
      items = (json['items'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => MccInspectionModel.fromJson(e))
          .toList();
    } else if (json['data'] is List) {
      items = (json['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => MccInspectionModel.fromJson(e))
          .toList();
    }

    MccInspectionSummaryModel summary = const MccInspectionSummaryModel();
    if (json['summary'] is Map<String, dynamic>) {
      summary = MccInspectionSummaryModel.fromJson(
        json['summary'] as Map<String, dynamic>,
      );
    } else {
      int cleaned = items.where((i) => i.isCleaned).length;
      int needsAttention = items.where((i) => i.needsAttention).length;
      int notCleaned = items.where((i) => i.isNotCleaned).length;
      summary = MccInspectionSummaryModel(
        total: items.length,
        cleaned: cleaned,
        needsAttention: needsAttention,
        notCleaned: notCleaned,
      );
    }

    final pagination = json['pagination'] is Map<String, dynamic>
        ? json['pagination'] as Map<String, dynamic>
        : null;

    final total = pagination?['total'] ?? json['total'] ?? items.length;
    final perPage = pagination?['per_page'] ?? json['per_page'] ?? 15;
    final currentPage =
        pagination?['current_page'] ?? json['current_page'] ?? 1;
    final lastPage = pagination?['last_page'] ?? json['last_page'] ?? 1;

    return MccInspectionListResponseModel(
      items: items,
      summary: summary,
      total: total is int ? total : int.tryParse(total.toString()) ?? items.length,
      perPage:
          perPage is int ? perPage : int.tryParse(perPage.toString()) ?? 15,
      currentPage: currentPage is int
          ? currentPage
          : int.tryParse(currentPage.toString()) ?? 1,
      lastPage:
          lastPage is int ? lastPage : int.tryParse(lastPage.toString()) ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items
          .whereType<MccInspectionModel>()
          .map((i) => i.toJson())
          .toList(),
      'summary': (summary as MccInspectionSummaryModel).toJson(),
      'pagination': {
        'total': total,
        'per_page': perPage,
        'current_page': currentPage,
        'last_page': lastPage,
      },
    };
  }
}
