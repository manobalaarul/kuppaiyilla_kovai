class HotspotInspectionSummaryModel {
  final int total;
  final int cleaned;
  final int needsAttention;
  final int notCleaned;

  const HotspotInspectionSummaryModel({
    this.total = 0,
    this.cleaned = 0,
    this.needsAttention = 0,
    this.notCleaned = 0,
  });

  factory HotspotInspectionSummaryModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const HotspotInspectionSummaryModel();
    int toInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    return HotspotInspectionSummaryModel(
      total: toInt(json['total']),
      cleaned: toInt(json['cleaned']),
      needsAttention: toInt(json['needs_attention']),
      notCleaned: toInt(json['not_cleaned']),
    );
  }
}

class HotspotInspectionStatusInfo {
  final String bucket;
  final String label;
  final String color;
  final String bg;

  const HotspotInspectionStatusInfo({
    this.bucket = '',
    this.label = '',
    this.color = '#15803d',
    this.bg = '#dcfce7',
  });

  factory HotspotInspectionStatusInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const HotspotInspectionStatusInfo();
    return HotspotInspectionStatusInfo(
      bucket: json['bucket']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      color: json['color']?.toString() ?? '#15803d',
      bg: json['bg']?.toString() ?? '#dcfce7',
    );
  }
}

class HotspotInspectionOfficer {
  final int? id;
  final String name;
  final String username;
  final String roleName;
  final String? email;
  final String? mobile;

  const HotspotInspectionOfficer({
    this.id,
    this.name = '',
    this.username = '',
    this.roleName = '',
    this.email,
    this.mobile,
  });

  factory HotspotInspectionOfficer.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const HotspotInspectionOfficer();
    return HotspotInspectionOfficer(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      roleName: json['role_name']?.toString() ?? '',
      email: json['email']?.toString(),
      mobile: json['mobile']?.toString(),
    );
  }
}

class HotspotInspectionHotspotData {
  final int? id;
  final String hotspotCode;
  final String streetName;
  final String habitationCode;
  final String habitationName;
  final String districtCode;
  final String districtName;
  final String blockCode;
  final String blockName;
  final String panchayatCode;
  final String panchayatName;
  final String? latitude;
  final String? longitude;
  final String? hotspotType;
  final bool isActive;
  final String displayName;

  const HotspotInspectionHotspotData({
    this.id,
    this.hotspotCode = '',
    this.streetName = '',
    this.habitationCode = '',
    this.habitationName = '',
    this.districtCode = '',
    this.districtName = '',
    this.blockCode = '',
    this.blockName = '',
    this.panchayatCode = '',
    this.panchayatName = '',
    this.latitude,
    this.longitude,
    this.hotspotType,
    this.isActive = true,
    this.displayName = '',
  });

  factory HotspotInspectionHotspotData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const HotspotInspectionHotspotData();
    int? toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    return HotspotInspectionHotspotData(
      id: toInt(json['id']),
      hotspotCode: json['hotspot_code']?.toString() ?? '',
      streetName: json['street_name']?.toString() ?? '',
      habitationCode: json['habitation_code']?.toString() ?? '',
      habitationName: json['habitation_name']?.toString() ?? '',
      districtCode: json['district_code']?.toString() ?? '',
      districtName: json['district_name']?.toString() ?? '',
      blockCode: json['block_code']?.toString() ?? '',
      blockName: json['block_name']?.toString() ?? '',
      panchayatCode: json['panchayat_code']?.toString() ?? '',
      panchayatName: json['panchayat_name']?.toString() ?? '',
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      hotspotType: json['hotspot_type']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      displayName: json['display_name']?.toString() ?? '',
    );
  }
}

class HotspotInspectionItemModel {
  final int id;
  final int? hotspotId;
  final String inspectionDate;
  final String inspectionDateDisplay;
  final String inspectionStatus;
  final HotspotInspectionStatusInfo? statusInfo;
  final String? photoUrl;
  final String? remarks;
  final HotspotInspectionOfficer? officer;
  final HotspotInspectionHotspotData? hotspot;
  final String? createdAt;

  const HotspotInspectionItemModel({
    required this.id,
    this.hotspotId,
    required this.inspectionDate,
    required this.inspectionDateDisplay,
    required this.inspectionStatus,
    this.statusInfo,
    this.photoUrl,
    this.remarks,
    this.officer,
    this.hotspot,
    this.createdAt,
  });

  factory HotspotInspectionItemModel.fromJson(Map<String, dynamic> json) {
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

    return HotspotInspectionItemModel(
      id: toInt(json['id']) ?? 0,
      hotspotId: toInt(json['hotspot_id']),
      inspectionDate: json['inspection_date']?.toString() ?? '',
      inspectionDateDisplay: json['inspection_date_display']?.toString() ??
          json['inspection_date']?.toString() ??
          '',
      inspectionStatus: json['inspection_status']?.toString() ?? '',
      statusInfo: json['status_info'] is Map<String, dynamic>
          ? HotspotInspectionStatusInfo.fromJson(
              json['status_info'] as Map<String, dynamic>)
          : null,
      photoUrl: photo,
      remarks: json['remarks']?.toString(),
      officer: json['officer'] is Map<String, dynamic>
          ? HotspotInspectionOfficer.fromJson(
              json['officer'] as Map<String, dynamic>)
          : null,
      hotspot: json['hotspot'] is Map<String, dynamic>
          ? HotspotInspectionHotspotData.fromJson(
              json['hotspot'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at']?.toString(),
    );
  }
}
