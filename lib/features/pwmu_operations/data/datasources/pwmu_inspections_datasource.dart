import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/pwmu_inspection_form_data_model.dart';
import '../models/pwmu_inspection_model.dart';

abstract class PwmuInspectionsDataSource {
  Future<Result<PwmuInspectionListResponseModel>> getPwmuInspections({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  });

  Future<Result<PwmuInspectionFormDataModel>> getInspectionFormData();

  Future<Result<Map<String, dynamic>>> getInspectionEditData(int id);

  Future<Result<Map<String, dynamic>>> createInspection({
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> deleteInspection(int id);
}

class PwmuInspectionsDataSourceImpl implements PwmuInspectionsDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _inspectionsCacheKey = 'pwmu_unit_inspections_cache';

  PwmuInspectionsDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<PwmuInspectionListResponseModel>> getPwmuInspections({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
      };
      if (status != null && status.isNotEmpty && status != 'all') {
        queryParams['inspection_status'] = status;
        queryParams['status'] = status;
      }
      if (districtCode != null && districtCode.isNotEmpty) {
        queryParams['district_code'] = districtCode;
      }
      if (blockCode != null && blockCode.isNotEmpty) {
        queryParams['block_code'] = blockCode;
      }
      if (panchayatCode != null && panchayatCode.isNotEmpty) {
        queryParams['panchayat_code'] = panchayatCode;
      }
      if (fromDate != null && fromDate.isNotEmpty) {
        queryParams['from_date'] = fromDate;
      }
      if (toDate != null && toDate.isNotEmpty) {
        queryParams['to_date'] = toDate;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final res = await apiService.get(
        ApiEndpoints.pwmuUnitInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];

        if (data is Map<String, dynamic>) {
          final model = PwmuInspectionListResponseModel.fromJson(data);
          _saveToCache(data);
          return Success(model);
        } else if (body['items'] is List) {
          final model = PwmuInspectionListResponseModel.fromJson(body);
          return Success(model);
        }
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCachedInspections();
        if (cached != null) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }

      final cached = _getCachedInspections();
      if (cached != null) return Success(cached);

      return const FailureResult(
        ServerFailure('Failed to load PWMU unit inspections'),
      );
    } catch (e) {
      final cached = _getCachedInspections();
      if (cached != null) return Success(cached);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PwmuInspectionFormDataModel>> getInspectionFormData() async {
    try {
      final res = await apiService.get(ApiEndpoints.pwmuUnitInspectionsCreate);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return Success(PwmuInspectionFormDataModel.fromJson(data));
        }
        return Success(PwmuInspectionFormDataModel.fromJson(body));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to fetch inspection create form data'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getInspectionEditData(int id) async {
    try {
      final res =
          await apiService.get(ApiEndpoints.pwmuUnitInspectionEdit(id));
      if (res is Success<Map<String, dynamic>>) {
        return Success(res.data);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load inspection edit data'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createInspection({
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) async {
    try {
      final fields = <String, String>{
        'pwmu_unit_id': pwmuUnitId.toString(),
        'inspection_status': inspectionStatus,
        'inspection_date': inspectionDate,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      };

      final files = <String, File?>{
        if (photo != null) 'photo': photo,
      };

      final res = await apiService.postMultipart(
        ApiEndpoints.pwmuUnitInspectionsCreate,
        fields: fields,
        files: files,
      );

      return res;
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) async {
    try {
      final fields = <String, String>{
        'pwmu_unit_id': pwmuUnitId.toString(),
        'inspection_status': inspectionStatus,
        'inspection_date': inspectionDate,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      };

      if (photo != null) {
        fields['_method'] = 'PUT';
        final files = {'photo': photo};
        return await apiService.postMultipart(
          ApiEndpoints.pwmuUnitInspectionUpdate(id),
          fields: fields,
          files: files,
        );
      } else {
        // Without photo, try PUT first
        final res = await apiService.put(
          ApiEndpoints.pwmuUnitInspectionUpdate(id),
          data: fields,
        );
        if (res is Success<Map<String, dynamic>>) {
          return res;
        }
        // Fallback with POST _method PUT
        fields['_method'] = 'PUT';
        return await apiService.postMultipart(
          ApiEndpoints.pwmuUnitInspectionUpdate(id),
          fields: fields,
        );
      }
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteInspection(int id) async {
    try {
      return await apiService.delete(ApiEndpoints.pwmuUnitInspectionDelete(id));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  void _saveToCache(Map<String, dynamic> data) {
    try {
      sharedPreferences?.setString(_inspectionsCacheKey, jsonEncode(data));
    } catch (_) {}
  }

  PwmuInspectionListResponseModel? _getCachedInspections() {
    try {
      final raw = sharedPreferences?.getString(_inspectionsCacheKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return PwmuInspectionListResponseModel.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }
}
