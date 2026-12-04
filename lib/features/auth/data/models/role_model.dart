import '../../domain/entities/role_entity.dart';

class RoleModel extends RoleEntity {
  const RoleModel({
    super.roleKey,
    super.roleName,
    super.accessTier,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.mccUnitId,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      roleKey: json['role_key'] as String?,
      roleName: json['role_name'] as String?,
      accessTier: json['access_tier'] as String?,
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name'] as String?,
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name'] as String?,
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name'] as String?,
      mccUnitId: json['mcc_unit_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role_key': roleKey,
      'role_name': roleName,
      'access_tier': accessTier,
      'district_code': districtCode,
      'district_name': districtName,
      'block_code': blockCode,
      'block_name': blockName,
      'panchayat_code': panchayatCode,
      'panchayat_name': panchayatName,
      'mcc_unit_id': mccUnitId,
    };
  }

  factory RoleModel.fromEntity(RoleEntity entity) {
    return RoleModel(
      roleKey: entity.roleKey,
      roleName: entity.roleName,
      accessTier: entity.accessTier,
      districtCode: entity.districtCode,
      districtName: entity.districtName,
      blockCode: entity.blockCode,
      blockName: entity.blockName,
      panchayatCode: entity.panchayatCode,
      panchayatName: entity.panchayatName,
      mccUnitId: entity.mccUnitId,
    );
  }
}
