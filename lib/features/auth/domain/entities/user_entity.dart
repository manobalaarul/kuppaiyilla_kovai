import 'package:equatable/equatable.dart';

import 'menu_permission_entity.dart';
import 'role_entity.dart';

class UserEntity extends Equatable {
  final String id;
  final String username;
  final String fullName;
  final String role;
  final String ward;
  final String phone;
  final String email;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? token;

  // Detailed role and permission objects
  final RoleEntity? roleModel;
  final String? districtName;
  final String? blockName;
  final String? panchayatName;
  final String? mccUnitId;
  final String? status;
  final String? lastLoginAt;
  final bool isMotivator;
  final bool canInspect;
  final Map<String, bool> inspectionModules;
  final int monthlyBonusPoints;
  final int totalBonusPoints;
  final int bonusPoints;
  final List<dynamic> roleMappings;
  final List<MenuPermissionEntity> permissions;
  final Map<String, PermissionActionEntity> permissionsMap;
  final List<String> permissionKeys;

  const UserEntity({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.ward,
    required this.phone,
    this.email = '',
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.token,
    this.roleModel,
    this.districtName,
    this.blockName,
    this.panchayatName,
    this.mccUnitId,
    this.status,
    this.lastLoginAt,
    this.isMotivator = false,
    this.canInspect = false,
    this.inspectionModules = const {},
    this.monthlyBonusPoints = 0,
    this.totalBonusPoints = 0,
    this.bonusPoints = 0,
    this.roleMappings = const [],
    this.permissions = const [],
    this.permissionsMap = const {},
    this.permissionKeys = const [],
  });

  /// Check whether the user has a specific permission key (e.g. 'door_to_door.view')
  bool hasPermission(String key) => permissionKeys.contains(key);

  /// Check whether the user can view a menu item by its key
  bool canView(String menuKey) => permissionsMap[menuKey]?.canView ?? false;

  /// Check whether the user can create under a menu item by its key
  bool canCreate(String menuKey) => permissionsMap[menuKey]?.canCreate ?? false;

  /// Check whether the user can edit under a menu item by its key
  bool canEdit(String menuKey) => permissionsMap[menuKey]?.canEdit ?? false;

  /// Check whether the user can delete under a menu item by its key
  bool canDelete(String menuKey) => permissionsMap[menuKey]?.canDelete ?? false;

  /// Check whether the user can inspect a specific module (e.g. 'csc', 'hotspot')
  bool canInspectModule(String moduleKey) {
    if (!canInspect) return false;
    if (inspectionModules.isEmpty) return true;
    return inspectionModules[moduleKey] == true;
  }

  @override
  List<Object?> get props => [
    id,
    username,
    fullName,
    role,
    ward,
    phone,
    email,
    districtCode,
    blockCode,
    panchayatCode,
    token,
    roleModel,
    districtName,
    blockName,
    panchayatName,
    mccUnitId,
    status,
    lastLoginAt,
    isMotivator,
    canInspect,
    inspectionModules,
    monthlyBonusPoints,
    totalBonusPoints,
    bonusPoints,
    roleMappings,
    permissions,
    permissionsMap,
    permissionKeys,
  ];
}
