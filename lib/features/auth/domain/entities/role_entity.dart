import 'package:equatable/equatable.dart';

class RoleEntity extends Equatable {
  final String? roleKey;
  final String? roleName;
  final String? accessTier;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final String? mccUnitId;

  const RoleEntity({
    this.roleKey,
    this.roleName,
    this.accessTier,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.mccUnitId,
  });

  @override
  List<Object?> get props => [
    roleKey,
    roleName,
    accessTier,
    districtCode,
    districtName,
    blockCode,
    blockName,
    panchayatCode,
    panchayatName,
    mccUnitId,
  ];
}
