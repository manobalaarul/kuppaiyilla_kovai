import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String username, required String password});
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiService apiService;
  final SharedPreferences sharedPreferences;

  static const String _userKey = 'cached_user_session';

  AuthRemoteDataSourceImpl({
    required this.apiService,
    required this.sharedPreferences,
  });

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final trimmedUsername = username.trim();
    final trimmedPassword = password.trim();

    if (trimmedUsername.isEmpty || trimmedPassword.isEmpty) {
      throw const ValidationFailure('Username and password are required');
    }

    final result = await apiService.post(
      ApiEndpoints.login,
      data: {'username': trimmedUsername, 'password': trimmedPassword},
    );

    if (result is Success<Map<String, dynamic>>) {
      final resData = result.data;
      final payload = resData['data'] is Map<String, dynamic>
          ? resData['data'] as Map<String, dynamic>
          : resData;

      final token = payload['token'] as String?;
      if (token != null && token.isNotEmpty) {
        await sharedPreferences.setString(HttpApiService.tokenKey, token);
      }

      final user = UserModel.fromJson(resData, explicitToken: token);
      await sharedPreferences.setString(_userKey, jsonEncode(user.toJson()));

      // Optionally fetch full profile to ensure all role mappings are populated
      try {
        final profileResult = await apiService.get(ApiEndpoints.profile);
        if (profileResult is Success<Map<String, dynamic>>) {
          final fullProfile = UserModel.fromJson(
            profileResult.data,
            explicitToken: token,
            explicitRole: user.roleModel,
            explicitPermissions:
                user.permissions.isNotEmpty ? user.permissions : null,
            explicitPermissionsMap:
                user.permissionsMap.isNotEmpty ? user.permissionsMap : null,
            explicitPermissionKeys:
                user.permissionKeys.isNotEmpty ? user.permissionKeys : null,
          );
          await sharedPreferences.setString(
            _userKey,
            jsonEncode(fullProfile.toJson()),
          );
          return fullProfile;
        }
      } catch (_) {}

      return user;
    } else if (result is FailureResult<Map<String, dynamic>>) {
      throw result.failure;
    }

    throw const ServerFailure('Unable to log in. Please try again.');
  }

  @override
  Future<void> logout() async {
    try {
      await apiService.post(ApiEndpoints.logout);
    } catch (_) {
      // Ignore network errors on logout to allow local sign out
    } finally {
      await sharedPreferences.remove(HttpApiService.tokenKey);
      await sharedPreferences.remove(_userKey);
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final token = sharedPreferences.getString(HttpApiService.tokenKey);
    if (token == null || token.isEmpty) {
      return null;
    }

    UserModel? cachedUser;
    final cached = sharedPreferences.getString(_userKey);
    if (cached != null) {
      try {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        cachedUser = UserModel.fromJson(map, explicitToken: token);
      } catch (_) {}
    }

    // Try fetching fresh profile from API
    try {
      final profileResult = await apiService.get(ApiEndpoints.profile);
      if (profileResult is Success<Map<String, dynamic>>) {
        final user = UserModel.fromJson(
          profileResult.data,
          explicitToken: token,
          explicitRole: cachedUser?.roleModel,
          explicitPermissions: cachedUser?.permissions.isNotEmpty == true
              ? cachedUser!.permissions
              : null,
          explicitPermissionsMap: cachedUser?.permissionsMap.isNotEmpty == true
              ? cachedUser!.permissionsMap
              : null,
          explicitPermissionKeys: cachedUser?.permissionKeys.isNotEmpty == true
              ? cachedUser!.permissionKeys
              : null,
        );
        await sharedPreferences.setString(_userKey, jsonEncode(user.toJson()));
        return user;
      }
    } catch (_) {}

    return cachedUser;
  }
}
