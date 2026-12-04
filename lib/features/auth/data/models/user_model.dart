import '../../domain/entities/menu_permission_entity.dart';
import '../../domain/entities/role_entity.dart';
import '../../domain/entities/user_entity.dart';
import 'menu_permission_model.dart';
import 'role_model.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.username,
    required super.fullName,
    required super.role,
    required super.ward,
    required super.phone,
    super.email = '',
    super.districtCode,
    super.blockCode,
    super.panchayatCode,
    super.token,
    super.roleModel,
    super.districtName,
    super.blockName,
    super.panchayatName,
    super.mccUnitId,
    super.status,
    super.lastLoginAt,
    super.isMotivator = false,
    super.canInspect = false,
    super.inspectionModules = const {},
    super.monthlyBonusPoints = 0,
    super.totalBonusPoints = 0,
    super.bonusPoints = 0,
    super.roleMappings = const [],
    super.permissions = const [],
    super.permissionsMap = const {},
    super.permissionKeys = const [],
  });

  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    String? explicitToken,
    RoleEntity? explicitRole,
    List<MenuPermissionEntity>? explicitPermissions,
    Map<String, PermissionActionEntity>? explicitPermissionsMap,
    List<String>? explicitPermissionKeys,
  }) {
    // If wrapped in 'data'
    final dataMap = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    // If user is inside 'user'
    final userMap = dataMap['user'] is Map<String, dynamic>
        ? dataMap['user'] as Map<String, dynamic>
        : dataMap;

    final token = explicitToken ??
        dataMap['token'] as String? ??
        json['token'] as String? ??
        userMap['token'] as String?;

    // Parse role model if available
    RoleModel? parsedRole;
    if (explicitRole != null) {
      parsedRole = explicitRole is RoleModel
          ? explicitRole
          : RoleModel.fromEntity(explicitRole);
    } else {
      final rawRole = userMap['role'] ?? dataMap['role'];
      if (rawRole is Map<String, dynamic>) {
        parsedRole = RoleModel.fromJson(rawRole);
      }
    }

    // Determine readable role string
    String role = 'Sanitation Officer';
    if (parsedRole?.roleName != null &&
        parsedRole!.roleName!.trim().isNotEmpty) {
      role = parsedRole.roleName!;
    } else if (parsedRole?.roleKey != null &&
        parsedRole!.roleKey!.trim().isNotEmpty) {
      role = parsedRole.roleKey!.replaceAll('_', ' ');
    } else if (userMap['role'] is String &&
        (userMap['role'] as String).trim().isNotEmpty) {
      role = userMap['role'] as String;
    }

    String? districtCode = parsedRole?.districtCode ??
        userMap['district_code']?.toString();
    String? districtName = parsedRole?.districtName ??
        userMap['district_name']?.toString();
    String? blockCode = parsedRole?.blockCode ??
        userMap['block_code']?.toString();
    String? blockName = parsedRole?.blockName ??
        userMap['block_name']?.toString();
    String? panchayatCode = parsedRole?.panchayatCode ??
        userMap['panchayat_code']?.toString();
    String? panchayatName = parsedRole?.panchayatName ??
        userMap['panchayat_name']?.toString();
    String? mccUnitId = parsedRole?.mccUnitId ??
        userMap['mcc_unit_id']?.toString();

    // Check role_mappings fallback if present
    final roleMappings = (userMap['role_mappings'] as List?)?.toList() ??
        (dataMap['role_mappings'] as List?)?.toList() ??
        [];
    if (roleMappings.isNotEmpty) {
      final firstRole = roleMappings.first;
      if (firstRole is Map<String, dynamic>) {
        if (role == 'Sanitation Officer') {
          role = (firstRole['role_name'] ?? firstRole['role_key'] ?? role)
              .toString()
              .replaceAll('_', ' ');
        }
        districtCode ??= firstRole['district_code']?.toString();
        districtName ??= firstRole['district_name']?.toString();
        blockCode ??= firstRole['block_code']?.toString();
        blockName ??= firstRole['block_name']?.toString();
        panchayatCode ??= firstRole['panchayat_code']?.toString();
        panchayatName ??= firstRole['panchayat_name']?.toString();
        mccUnitId ??= firstRole['mcc_unit_id']?.toString();
      }
    }

    // Permissions list
    final List<MenuPermissionModel> permissions = explicitPermissions != null
        ? explicitPermissions
            .map(
              (p) => p is MenuPermissionModel
                  ? p
                  : MenuPermissionModel.fromEntity(p),
            )
            .toList()
        : [];
    if (permissions.isEmpty) {
      final rawPerms = userMap['permissions'] ?? dataMap['permissions'];
      if (rawPerms is List) {
        for (final p in rawPerms) {
          if (p is Map<String, dynamic>) {
            permissions.add(MenuPermissionModel.fromJson(p));
          }
        }
      }
    }

    // Permissions map
    final Map<String, PermissionActionModel> permissionsMap =
        explicitPermissionsMap != null
            ? explicitPermissionsMap.map(
                (k, v) => MapEntry(
                  k,
                  v is PermissionActionModel
                      ? v
                      : PermissionActionModel.fromEntity(v),
                ),
              )
            : {};
    if (permissionsMap.isEmpty) {
      final rawPermMap =
          userMap['permissions_map'] ?? dataMap['permissions_map'];
      if (rawPermMap is Map) {
        rawPermMap.forEach((k, v) {
          if (v is Map<String, dynamic>) {
            permissionsMap[k.toString()] = PermissionActionModel.fromJson(v);
          }
        });
      }
    }

    // Permission keys
    final List<String> permissionKeys = explicitPermissionKeys != null
        ? List<String>.from(explicitPermissionKeys)
        : [];
    if (permissionKeys.isEmpty) {
      final rawPermKeys =
          userMap['permission_keys'] ?? dataMap['permission_keys'];
      if (rawPermKeys is List) {
        for (final k in rawPermKeys) {
          if (k != null) {
            permissionKeys.add(k.toString());
          }
        }
      }
    }

    final fullName = userMap['name'] as String? ??
        userMap['full_name'] as String? ??
        (userMap['username'] as String? ?? '');

    final ward = blockCode != null && blockCode.isNotEmpty
        ? 'Block: $blockCode'
        : (userMap['ward'] as String? ?? '');

    final status = (userMap['status'] ?? dataMap['status'])?.toString();
    final lastLoginAt =
        (userMap['last_login_at'] ?? dataMap['last_login_at'])?.toString();
    final rawRoleMap = userMap['role'] ?? dataMap['role'];
    final bool isMotivator = userMap['is_motivator'] == true ||
        dataMap['is_motivator'] == true ||
        (rawRoleMap is Map && rawRoleMap['is_motivator'] == true);
    final bool canInspect = userMap['can_inspect'] == true ||
        userMap['can_inspect'] == 1 ||
        dataMap['can_inspect'] == true ||
        dataMap['can_inspect'] == 1 ||
        (rawRoleMap is Map &&
            (rawRoleMap['can_inspect'] == true ||
                rawRoleMap['can_inspect'] == 1));
    final Map<String, bool> inspectionModules = {};
    final rawInspectionModules =
        userMap['inspection_modules'] ?? dataMap['inspection_modules'];
    if (rawInspectionModules is Map) {
      rawInspectionModules.forEach((k, v) {
        inspectionModules[k.toString()] =
            v == true || v == 1 || v?.toString() == '1';
      });
    }
    int parseInt(dynamic v) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? 0);
    final monthlyBonusPoints = parseInt(
        userMap['monthly_bonus_points'] ?? dataMap['monthly_bonus_points']);
    final totalBonusPoints = parseInt(
        userMap['total_bonus_points'] ?? dataMap['total_bonus_points']);
    final bonusPoints =
        parseInt(userMap['bonus_points'] ?? dataMap['bonus_points']);

    return UserModel(
      id: (userMap['id'] ?? '1').toString(),
      username: (userMap['username'] ?? '').toString(),
      fullName: fullName,
      role: role,
      ward: ward,
      phone: (userMap['mobile'] ?? userMap['phone'] ?? '').toString(),
      email: (userMap['email'] ?? '').toString(),
      districtCode: districtCode,
      districtName: districtName,
      blockCode: blockCode,
      blockName: blockName,
      panchayatCode: panchayatCode,
      panchayatName: panchayatName,
      mccUnitId: mccUnitId,
      status: status,
      lastLoginAt: lastLoginAt,
      isMotivator: isMotivator,
      canInspect: canInspect,
      inspectionModules: inspectionModules,
      monthlyBonusPoints: monthlyBonusPoints,
      totalBonusPoints: totalBonusPoints,
      bonusPoints: bonusPoints,
      token: token,
      roleModel: parsedRole,
      roleMappings: roleMappings,
      permissions: permissions,
      permissionsMap: permissionsMap,
      permissionKeys: permissionKeys,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'name': fullName,
      'role': role,
      'ward': ward,
      'phone': phone,
      'mobile': phone,
      'email': email,
      'district_code': districtCode,
      'district_name': districtName,
      'block_code': blockCode,
      'block_name': blockName,
      'panchayat_code': panchayatCode,
      'panchayat_name': panchayatName,
      'mcc_unit_id': mccUnitId,
      'status': status,
      'last_login_at': lastLoginAt,
      'is_motivator': isMotivator,
      'can_inspect': canInspect,
      'inspection_modules': inspectionModules,
      'token': token,
      if (roleModel != null)
        'role': roleModel is RoleModel
            ? (roleModel as RoleModel).toJson()
            : RoleModel.fromEntity(roleModel!).toJson(),
      'role_mappings': roleMappings,
      'permissions': permissions
          .map(
            (p) => p is MenuPermissionModel
                ? p.toJson()
                : MenuPermissionModel.fromEntity(p).toJson(),
          )
          .toList(),
      'permissions_map': permissionsMap.map(
        (k, v) => MapEntry(
          k,
          v is PermissionActionModel
              ? v.toJson()
              : PermissionActionModel.fromEntity(v).toJson(),
        ),
      ),
      'permission_keys': permissionKeys,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      username: entity.username,
      fullName: entity.fullName,
      role: entity.role,
      ward: entity.ward,
      phone: entity.phone,
      email: entity.email,
      districtCode: entity.districtCode,
      districtName: entity.districtName,
      blockCode: entity.blockCode,
      blockName: entity.blockName,
      panchayatCode: entity.panchayatCode,
      panchayatName: entity.panchayatName,
      mccUnitId: entity.mccUnitId,
      status: entity.status,
      lastLoginAt: entity.lastLoginAt,
      isMotivator: entity.isMotivator,
      canInspect: entity.canInspect,
      inspectionModules: entity.inspectionModules,
      monthlyBonusPoints: entity.monthlyBonusPoints,
      totalBonusPoints: entity.totalBonusPoints,
      bonusPoints: entity.bonusPoints,
      token: entity.token,
      roleModel: entity.roleModel,
      roleMappings: entity.roleMappings,
      permissions: entity.permissions,
      permissionsMap: entity.permissionsMap,
      permissionKeys: entity.permissionKeys,
    );
  }
}
