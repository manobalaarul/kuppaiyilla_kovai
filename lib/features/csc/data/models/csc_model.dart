import '../../domain/entities/csc_entity.dart';

class CscModel extends CscEntity {
  const CscModel({
    required super.id,
    super.masterCscId,
    super.cscId,
    required super.cscCode,
    required super.cscName,
    super.districtCode,
    super.blockCode,
    super.panchayatCode,
    super.blockName,
    super.panchayatName,
    super.displayName,
    super.cscTypeId,
    super.cscType,
    super.address,
    super.inchargeName,
    super.inchargePhone,
    required super.isActive,
    super.workerId,
    super.inspectionDate,
    super.photoBefore,
    super.photoAfter,
    super.photoComplete,
    super.latitude,
    super.longitude,
    super.createdAt,
    super.updatedAt,
  });

  factory CscModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    final rawActive = json['is_active'];
    final bool active = rawActive == true ||
        rawActive == 1 ||
        rawActive == '1' ||
        rawActive == 'true';

    return CscModel(
      id: json['id'],
      masterCscId: json['master_csc_id'],
      cscId: json['csc_id'],
      cscCode: (json['csc_code'] ?? '').toString(),
      cscName: (json['csc_name'] ?? json['name'] ?? '').toString(),
      districtCode: json['district_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      displayName: json['display_name']?.toString(),
      cscTypeId: json['csc_type_id'] is int
          ? json['csc_type_id'] as int
          : int.tryParse(json['csc_type_id']?.toString() ?? ''),
      cscType: json['csc_type']?.toString(),
      address: json['address']?.toString(),
      inchargeName: json['incharge_name']?.toString(),
      inchargePhone: json['incharge_phone']?.toString(),
      isActive: active,
      workerId: json['worker_id'],
      inspectionDate: parseDate(json['inspection_date']),
      photoBefore: json['photo_before']?.toString(),
      photoAfter: json['photo_after']?.toString(),
      photoComplete: json['photo_complete']?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'master_csc_id': masterCscId,
      'csc_id': cscId,
      'csc_code': cscCode,
      'csc_name': cscName,
      'district_code': districtCode,
      'block_code': blockCode,
      if (panchayatCode != null) 'panchayat_code': panchayatCode,
      if (blockName != null) 'block_name': blockName,
      if (panchayatName != null) 'panchayat_name': panchayatName,
      if (displayName != null) 'display_name': displayName,
      if (cscTypeId != null) 'csc_type_id': cscTypeId,
      if (cscType != null) 'csc_type': cscType,
      'address': address,
      'incharge_name': inchargeName,
      'incharge_phone': inchargePhone,
      'is_active': isActive,
      'worker_id': workerId,
      'inspection_date': inspectionDate?.toIso8601String(),
      'photo_before': photoBefore,
      'photo_after': photoAfter,
      'photo_complete': photoComplete,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
