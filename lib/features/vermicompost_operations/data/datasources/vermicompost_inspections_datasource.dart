import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/vermicompost_inspection_form_data_model.dart';
import '../models/vermicompost_inspection_model.dart';

abstract class VermicompostInspectionsDataSource {
  Future<Result<VermicompostInspectionListResponseModel>>
      getVermicompostInspections({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  });

  Future<Result<VermicompostInspectionFormDataModel>> getInspectionFormData();

  Future<Result<VermicompostInspectionFormDataModel>> getInspectionEditData(
    int id,
  );

  Future<Result<Map<String, dynamic>>> createInspection({
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> deleteInspection(int id);
}

class VermicompostInspectionsDataSourceImpl
    implements VermicompostInspectionsDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _inspectionsCacheKey =
      'vermicompost_unit_inspections_cache';

  VermicompostInspectionsDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<VermicompostInspectionListResponseModel>>
      getVermicompostInspections({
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
        ApiEndpoints.vermicompostUnitInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];

        if (data is Map<String, dynamic>) {
          final model =
              VermicompostInspectionListResponseModel.fromJson(data);
          _saveToCache(data);
          return Success(model);
        } else if (body['items'] is List) {
          final model =
              VermicompostInspectionListResponseModel.fromJson(body);
          return Success(model);
        }
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCachedInspections();
        if (cached != null) return Success(cached);
        return FailureResult(res.failure);
      }

      final cached = _getCachedInspections();
      if (cached != null) return Success(cached);

      return const FailureResult(
        ServerFailure('Failed to load Vermicompost unit inspections'),
      );
    } catch (e) {
      final cached = _getCachedInspections();
      if (cached != null) return Success(cached);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<VermicompostInspectionFormDataModel>>
      getInspectionFormData() async {
    try {
      final res =
          await apiService.get(ApiEndpoints.vermicompostUnitInspectionsCreate);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return Success(VermicompostInspectionFormDataModel.fromJson(data));
        }
        return Success(VermicompostInspectionFormDataModel.fromJson(body));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to fetch vermicompost inspection form data'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<VermicompostInspectionFormDataModel>> getInspectionEditData(
    int id,
  ) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.vermicompostUnitInspectionEdit(id),
      );
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return Success(VermicompostInspectionFormDataModel.fromJson(data));
        }
        return Success(VermicompostInspectionFormDataModel.fromJson(body));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load vermicompost inspection edit data'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createInspection({
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) async {
    try {
      final fields = <String, String>{
        'vermicompost_unit_id': vermicompostUnitId.toString(),
        'inspection_status': inspectionStatus,
        'inspection_date': inspectionDate,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      };

      final files = <String, File?>{
        if (photo != null) 'photo': photo,
      };

      final res = await apiService.postMultipart(
        ApiEndpoints.vermicompostUnitInspectionsCreate,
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
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) async {
    try {
      final fields = <String, String>{
        'vermicompost_unit_id': vermicompostUnitId.toString(),
        'inspection_status': inspectionStatus,
        'inspection_date': inspectionDate,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      };

      if (photo != null) {
        fields['_method'] = 'PUT';
        final files = {'photo': photo};
        return await apiService.postMultipart(
          ApiEndpoints.vermicompostUnitInspectionUpdate(id),
          fields: fields,
          files: files,
        );
      } else {
        // Without photo, try PUT first
        final res = await apiService.put(
          ApiEndpoints.vermicompostUnitInspectionUpdate(id),
          data: fields,
        );
        if (res is Success<Map<String, dynamic>>) {
          return res;
        }
        // Fallback with POST _method PUT
        fields['_method'] = 'PUT';
        return await apiService.postMultipart(
          ApiEndpoints.vermicompostUnitInspectionUpdate(id),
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
      return await apiService.delete(
        ApiEndpoints.vermicompostUnitInspectionDelete(id),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  void _saveToCache(Map<String, dynamic> data) {
    try {
      sharedPreferences?.setString(_inspectionsCacheKey, jsonEncode(data));
    } catch (_) {}
  }

  VermicompostInspectionListResponseModel? _getCachedInspections() {
    try {
      final raw = sharedPreferences?.getString(_inspectionsCacheKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return VermicompostInspectionListResponseModel.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }
}
