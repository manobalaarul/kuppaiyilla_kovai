import 'dart:async';
import 'dart:io';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../../../core/storage/offline_sync_service.dart';
import '../models/csc_model.dart';

abstract class CscDataSource {
  Future<Result<List<CscModel>>> getCscList({int page = 1});

  Future<Result<Map<String, dynamic>>> createCsc({
    required dynamic masterCscId,
    required String cscCode,
    required int isActive,
    required dynamic workerId,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    File? photoBefore,
    File? photoAfter,
    File? photoComplete,
    String? inspectionStatus,
  });

  Future<Result<Map<String, dynamic>>> createCscInspection({
    required dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    required String inspectionOfficer,
    File? inspectionPhoto,
    String? remarks,
  });

  Future<Result<Map<String, dynamic>>> updateCscInspection({
    required dynamic id,
    dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    File? inspectionPhoto,
    String? remarks,
  });

  Future<Result<Map<String, dynamic>>> updateCsc({
    required dynamic id,
    dynamic masterCscId,
    dynamic workerId,
    required String inspectionDate,
    required int isActive,
    required String latitude,
    required String longitude,
  });

  Future<Result<Map<String, dynamic>>> getCscInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? status,
  });
}

class CscDataSourceImpl implements CscDataSource {
  final ApiService apiService;
  final OfflineSyncService? offlineSyncService;

  CscDataSourceImpl({
    required this.apiService,
    this.offlineSyncService,
  });

  @override
  Future<Result<List<CscModel>>> getCscList({int page = 1}) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.csc,
        queryParams: {'page': page.toString()},
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        List rawList = [];

        if (data is Map<String, dynamic> && data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data is List) {
          rawList = data;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) => CscModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load CSC records'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createCsc({
    required dynamic masterCscId,
    required String cscCode,
    required int isActive,
    required dynamic workerId,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    File? photoBefore,
    File? photoAfter,
    File? photoComplete,
    String? inspectionStatus,
  }) async {
    final fields = <String, String>{
      'master_csc_id': masterCscId.toString(),
      'csc_code': cscCode,
      'is_active': isActive.toString(),
      'worker_id': workerId.toString(),
      'inspection_date': inspectionDate,
      'latitude': latitude,
      'longitude': longitude,
      if (inspectionStatus != null && inspectionStatus.isNotEmpty) ...{
        'inspection_status': inspectionStatus,
        'status': inspectionStatus,
      },
    };

    final files = <String, File?>{
      if (photoBefore != null) 'photo_before': photoBefore,
      if (photoAfter != null) 'photo_after': photoAfter,
      if (photoComplete != null) 'photo_complete': photoComplete,
    };

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.cscCreate,
        fields: fields,
        files: files,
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

  @override
  Future<Result<Map<String, dynamic>>> createCscInspection({
    required dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    required String inspectionOfficer,
    File? inspectionPhoto,
    String? remarks,
  }) async {
    final fields = <String, String>{
      'csc_id': cscId.toString(),
      if (masterCscId != null && masterCscId.toString().isNotEmpty)
        'master_csc_id': masterCscId.toString(),
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final files = <String, File?>{
      if (inspectionPhoto != null) 'photo': inspectionPhoto,
    };

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.cscInspectionCreate,
        fields: fields,
        files: files,
      );

      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateCscInspection({
    required dynamic id,
    dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    File? inspectionPhoto,
    String? remarks,
  }) async {
    final fields = <String, String>{
      if (cscId != null && cscId.toString().isNotEmpty)
        'csc_id': cscId.toString(),
      if (masterCscId != null && masterCscId.toString().isNotEmpty)
        'master_csc_id': masterCscId.toString(),
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final files = <String, File?>{
      if (inspectionPhoto != null) 'photo': inspectionPhoto,
    };

    try {
      final url = '${ApiEndpoints.cscInspections}/$id';
      if (files.isNotEmpty) {
        fields['_method'] = 'PUT';
        return await apiService.postMultipart(url, fields: fields, files: files);
      } else {
        return await apiService.put(url, data: fields);
      }
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateCsc({
    required dynamic id,
    dynamic masterCscId,
    dynamic workerId,
    required String inspectionDate,
    required int isActive,
    required String latitude,
    required String longitude,
  }) async {
    final fields = <String, dynamic>{
      if (masterCscId != null && masterCscId.toString().isNotEmpty)
        'master_csc_id': masterCscId.toString(),
      if (workerId != null && workerId.toString().isNotEmpty)
        'worker_id': workerId.toString(),
      'inspection_date': inspectionDate,
      'is_active': isActive,
      'latitude': latitude,
      'longitude': longitude,
    };

    try {
      final url = '${ApiEndpoints.csc}/$id';
      return await apiService.put(url, data: fields);
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getCscInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? status,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        if (districtCode != null && districtCode.isNotEmpty)
          'district_code': districtCode,
        if (blockCode != null && blockCode.isNotEmpty)
          'block_code': blockCode,
        if (panchayatCode != null && panchayatCode.isNotEmpty)
          'panchayat_code': panchayatCode,
        if (status != null && status.isNotEmpty)
          'status': status,
      };

      final res = await apiService.get(
        ApiEndpoints.cscInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        return res;
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load CSC inspections'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
