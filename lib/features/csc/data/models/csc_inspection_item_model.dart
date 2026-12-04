class CscInspectionSummaryModel {
  final int total;
  final int cleaned;
  final int needsAttention;
  final int notCleaned;

  const CscInspectionSummaryModel({
    this.total = 0,
    this.cleaned = 0,
    this.needsAttention = 0,
    this.notCleaned = 0,
  });

  factory CscInspectionSummaryModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CscInspectionSummaryModel();
    int toInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    return CscInspectionSummaryModel(
      total: toInt(json['total']),
      cleaned: toInt(json['cleaned']),
      needsAttention: toInt(json['needs_attention']),
      notCleaned: toInt(json['not_cleaned']),
    );
  }
}

class CscInspectionStatusInfo {
  final String bucket;
  final String label;
  final String color;
  final String bg;

  const CscInspectionStatusInfo({
    this.bucket = '',
    this.label = '',
    this.color = '#15803d',
    this.bg = '#dcfce7',
  });

  factory CscInspectionStatusInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CscInspectionStatusInfo();
    return CscInspectionStatusInfo(
      bucket: json['bucket']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      color: json['color']?.toString() ?? '#15803d',
      bg: json['bg']?.toString() ?? '#dcfce7',
    );
  }
}

class CscInspectionOfficer {
  final int? id;
  final String name;
  final String roleName;
  final String? email;
  final String? mobile;

  const CscInspectionOfficer({
    this.id,
    this.name = '',
    this.roleName = '',
    this.email,
    this.mobile,
  });

  factory CscInspectionOfficer.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CscInspectionOfficer();
    return CscInspectionOfficer(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString() ?? '',
      roleName: json['role_name']?.toString() ?? '',
      email: json['email']?.toString(),
      mobile: json['mobile']?.toString(),
    );
  }
}

class CscInspectionFacility {
  final int? id;
  final int? masterCscId;
  final int? cscId;
  final String cscCode;
  final String cscName;
  final String displayName;
  final String address;
  final String inchargeName;
  final String inchargePhone;
  final String districtCode;
  final String districtName;
  final String blockCode;
  final String blockName;
  final String panchayatCode;
  final String panchayatName;
  final bool isMaster;

  const CscInspectionFacility({
    this.id,
    this.masterCscId,
    this.cscId,
    this.cscCode = '',
    this.cscName = '',
    this.displayName = '',
    this.address = '',
    this.inchargeName = '',
    this.inchargePhone = '',
    this.districtCode = '',
    this.districtName = '',
    this.blockCode = '',
    this.blockName = '',
    this.panchayatCode = '',
    this.panchayatName = '',
    this.isMaster = false,
  });

  factory CscInspectionFacility.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CscInspectionFacility();
    int? toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    return CscInspectionFacility(
      id: toInt(json['id']),
      masterCscId: toInt(json['master_csc_id']),
      cscId: toInt(json['csc_id']),
      cscCode: json['csc_code']?.toString() ?? '',
      cscName: json['csc_name']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      inchargeName: json['incharge_name']?.toString() ?? '',
      inchargePhone: json['incharge_phone']?.toString() ?? '',
      districtCode: json['district_code']?.toString() ?? '',
      districtName: json['district_name']?.toString() ?? '',
      blockCode: json['block_code']?.toString() ?? '',
      blockName: json['block_name']?.toString() ?? '',
      panchayatCode: json['panchayat_code']?.toString() ?? '',
      panchayatName: json['panchayat_name']?.toString() ?? '',
      isMaster: json['is_master'] == true || json['is_master'] == 1,
    );
  }
}

class CscInspectionItemModel {
  final int id;
  final int? masterCscId;
  final int? cscId;
  final String inspectionDate;
  final String inspectionDateDisplay;
  final String inspectionStatus;
  final CscInspectionStatusInfo? statusInfo;
  final String? photoUrl;
  final String? remarks;
  final CscInspectionOfficer? officer;
  final CscInspectionFacility? facility;
  final String? createdAt;

  const CscInspectionItemModel({
    required this.id,
    this.masterCscId,
    this.cscId,
    required this.inspectionDate,
    required this.inspectionDateDisplay,
    required this.inspectionStatus,
    this.statusInfo,
    this.photoUrl,
    this.remarks,
    this.officer,
    this.facility,
    this.createdAt,
  });

  factory CscInspectionItemModel.fromJson(Map<String, dynamic> json) {
    int? toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    String? photo;
    if (json['photo_url'] != null) {
      photo = json['photo_url']?.toString();
    } else if (json['photo'] is Map && json['photo']['url'] != null) {
      photo = json['photo']['url']?.toString();
    } else if (json['photo_path'] != null) {
      final p = json['photo_path'].toString();
      photo = p.startsWith('http') ? p : 'https://kuppaiyillakovai.com/storage/$p';
    }

    final facJson = (json['facility'] is Map<String, dynamic>)
        ? json['facility'] as Map<String, dynamic>
        : (json['csc'] is Map<String, dynamic> ? json['csc'] as Map<String, dynamic> : null);

    return CscInspectionItemModel(
      id: toInt(json['id']) ?? 0,
      masterCscId: toInt(json['master_csc_id']),
      cscId: toInt(json['csc_id']),
      inspectionDate: json['inspection_date']?.toString() ?? '',
      inspectionDateDisplay: json['inspection_date_display']?.toString() ??
          json['inspection_date']?.toString() ??
          '',
      inspectionStatus: json['inspection_status']?.toString() ?? '',
      statusInfo: json['status_info'] is Map<String, dynamic>
          ? CscInspectionStatusInfo.fromJson(json['status_info'] as Map<String, dynamic>)
          : null,
      photoUrl: photo,
      remarks: json['remarks']?.toString(),
      officer: json['officer'] is Map<String, dynamic>
          ? CscInspectionOfficer.fromJson(json['officer'] as Map<String, dynamic>)
          : null,
      facility: facJson != null ? CscInspectionFacility.fromJson(facJson) : null,
      createdAt: json['created_at']?.toString(),
    );
  }
}
