import 'menu_permission_model.dart';
import 'role_model.dart';
import 'user_model.dart';

class LoginResponseModel {
  final bool success;
  final String message;
  final String? token;
  final UserModel user;
  final RoleModel? role;
  final List<MenuPermissionModel> permissions;
  final Map<String, PermissionActionModel> permissionsMap;
  final List<String> permissionKeys;

  const LoginResponseModel({
    required this.success,
    required this.message,
    required this.token,
    required this.user,
    this.role,
    this.permissions = const [],
    this.permissionsMap = const {},
    this.permissionKeys = const [],
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final bool success = json['success'] == true;
    final String message = json['message'] as String? ?? '';

    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final String? token = data['token'] as String? ?? json['token'] as String?;

    // Parse role from data.role or user.role
    RoleModel? roleModel;
    final rawRole = data['role'] ??
        (data['user'] is Map<String, dynamic>
            ? (data['user'] as Map<String, dynamic>)['role']
            : null);
    if (rawRole is Map<String, dynamic>) {
      roleModel = RoleModel.fromJson(rawRole);
    }

    // Parse permissions from data or user
    final rawPermissions = data['permissions'] ??
        (data['user'] is Map<String, dynamic>
            ? (data['user'] as Map<String, dynamic>)['permissions']
            : null);
    final List<MenuPermissionModel> permissions = [];
    if (rawPermissions is List) {
      for (final p in rawPermissions) {
        if (p is Map<String, dynamic>) {
          permissions.add(MenuPermissionModel.fromJson(p));
        }
      }
    }

    // Parse permissions_map
    final rawPermMap = data['permissions_map'] ??
        (data['user'] is Map<String, dynamic>
            ? (data['user'] as Map<String, dynamic>)['permissions_map']
            : null);
    final Map<String, PermissionActionModel> permissionsMap = {};
    if (rawPermMap is Map) {
      rawPermMap.forEach((k, v) {
        if (v is Map<String, dynamic>) {
          permissionsMap[k.toString()] = PermissionActionModel.fromJson(v);
        }
      });
    }

    // Parse permission_keys
    final rawPermKeys = data['permission_keys'] ??
        (data['user'] is Map<String, dynamic>
            ? (data['user'] as Map<String, dynamic>)['permission_keys']
            : null);
    final List<String> permissionKeys = [];
    if (rawPermKeys is List) {
      for (final k in rawPermKeys) {
        if (k != null) {
          permissionKeys.add(k.toString());
        }
      }
    }

    // Build UserModel
    final user = UserModel.fromJson(
      json,
      explicitToken: token,
      explicitRole: roleModel,
      explicitPermissions: permissions,
      explicitPermissionsMap: permissionsMap,
      explicitPermissionKeys: permissionKeys,
    );

    return LoginResponseModel(
      success: success,
      message: message,
      token: token,
      user: user,
      role: roleModel,
      permissions: permissions,
      permissionsMap: permissionsMap,
      permissionKeys: permissionKeys,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'token': token,
        'user': user.toJson(),
        if (role != null) 'role': role!.toJson(),
        'permissions': permissions.map((p) => p.toJson()).toList(),
        'permissions_map': permissionsMap.map(
          (k, v) => MapEntry(k, v.toJson()),
        ),
        'permission_keys': permissionKeys,
      },
    };
  }
}
