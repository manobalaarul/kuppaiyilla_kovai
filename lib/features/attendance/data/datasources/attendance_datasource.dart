import 'dart:convert';
import 'dart:io';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/attendance_model.dart';

abstract class AttendanceDataSource {
  Future<Result<AttendanceTodayModel>> getTodayAttendance({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<AttendanceUsersModel>> getAttendanceUsers({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<Map<String, dynamic>>> createAttendance({
    required List<dynamic> userIds,
    required File image,
    String? latitude,
    String? longitude,
    String? remarks,
  });
}

class AttendanceDataSourceImpl implements AttendanceDataSource {
  final ApiService apiService;

  AttendanceDataSourceImpl({required this.apiService});

  @override
  Future<Result<AttendanceTodayModel>> getTodayAttendance({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.attendanceToday,
        queryParams: {
          'district_code': districtCode ?? '',
          'block_code': blockCode ?? '',
          'panchayat_code': panchayatCode ?? '',
        },
      );
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(AttendanceTodayModel.fromJson(data));
        }
        return const FailureResult(ServerFailure('Invalid attendance response'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
          ServerFailure('Failed to load today attendance'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<AttendanceUsersModel>> getAttendanceUsers({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    try {
      final queryParams = <String, String>{
        if (districtCode != null && districtCode.isNotEmpty)
          'district_code': districtCode,
        if (blockCode != null && blockCode.isNotEmpty)
          'block_code': blockCode,
        if (panchayatCode != null && panchayatCode.isNotEmpty)
          'panchayat_code': panchayatCode,
      };
      final res = await apiService.get(
        ApiEndpoints.attendanceUsers,
        queryParams: queryParams.isEmpty ? null : queryParams,
      );
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(AttendanceUsersModel.fromJson(data));
        }
        return const FailureResult(
            ServerFailure('Invalid attendance users response'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
          ServerFailure('Failed to load attendance users'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createAttendance({
    required List<dynamic> userIds,
    required File image,
    String? latitude,
    String? longitude,
    String? remarks,
  }) async {
    final fields = <String, String>{
      'user_ids': jsonEncode(userIds),
      if (latitude != null && latitude.isNotEmpty) 'latitude': latitude,
      if (longitude != null && longitude.isNotEmpty) 'longitude': longitude,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final fileEntries = <MapEntry<String, File>>[
      if (image.existsSync()) MapEntry('image', image),
    ];

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.attendanceCreate,
        fields: fields,
        fileEntries: fileEntries,
      );

      if (res is Success<Map<String, dynamic>>) {
        if (res.data['success'] == false ||
            res.data['status'] == false ||
            res.data['status'] == 'error' ||
            res.data['status'] == 'failed') {
          final msg = res.data['message']?.toString() ??
              res.data['error']?.toString() ??
              'Validation error';
          return FailureResult(ValidationFailure(msg));
        }
        return res;
      }
      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
