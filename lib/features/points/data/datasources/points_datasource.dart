import 'dart:io';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/points_model.dart';

abstract class PointsDataSource {
  Future<Result<PointsTodayModel>> getTodayPoints();
  Future<Result<PointsSummaryModel>> getPointsSummary();
  Future<Result<PointsHistoryModel>> getPointsHistory({int page = 1});
  Future<Result<PointLogModel>> getPointDetail(dynamic id);
  Future<Result<Map<String, dynamic>>> addPoints({
    String? latitude,
    String? longitude,
    String? remarks,
    String? attendanceDate,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    File? image,
  });
}

class PointsDataSourceImpl implements PointsDataSource {
  final ApiService apiService;

  PointsDataSourceImpl({required this.apiService});

  @override
  Future<Result<PointsTodayModel>> getTodayPoints() async {
    try {
      final res = await apiService.get(ApiEndpoints.pointsToday);
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(PointsTodayModel.fromJson(data));
        }
        return const FailureResult(ServerFailure('Invalid points response'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load today points'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PointsSummaryModel>> getPointsSummary() async {
    try {
      final res = await apiService.get(ApiEndpoints.pointsSummary);
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(PointsSummaryModel.fromJson(data));
        }
        return const FailureResult(ServerFailure('Invalid summary response'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load points summary'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PointsHistoryModel>> getPointsHistory({int page = 1}) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.pointsHistory,
        queryParams: {'page': page.toString()},
      );
      if (res is Success<Map<String, dynamic>>) {
        return Success(PointsHistoryModel.fromJson(res.data));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load points history'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PointLogModel>> getPointDetail(dynamic id) async {
    try {
      final res = await apiService.get(ApiEndpoints.pointDetail(id));
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(PointLogModel.fromJson(data));
        }
        return const FailureResult(ServerFailure('Invalid point detail'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load point detail'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> addPoints({
    String? latitude,
    String? longitude,
    String? remarks,
    String? attendanceDate,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    File? image,
  }) async {
    final fields = <String, String>{
      if (latitude != null && latitude.isNotEmpty) 'latitude': latitude,
      if (longitude != null && longitude.isNotEmpty) 'longitude': longitude,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      if (attendanceDate != null && attendanceDate.isNotEmpty)
        'attendance_date': attendanceDate,
      if (districtCode != null && districtCode.isNotEmpty)
        'district_code': districtCode,
      if (blockCode != null && blockCode.isNotEmpty) 'block_code': blockCode,
      if (panchayatCode != null && panchayatCode.isNotEmpty)
        'panchayat_code': panchayatCode,
    };

    final fileEntries = <MapEntry<String, File>>[
      if (image != null && image.existsSync()) MapEntry('image', image),
    ];

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.pointsAdd,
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
