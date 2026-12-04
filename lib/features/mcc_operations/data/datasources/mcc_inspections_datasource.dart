import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/mcc_inspection_form_data_model.dart';
import '../models/mcc_inspection_model.dart';

abstract class MccInspectionsDataSource {
  Future<Result<MccInspectionListResponseModel>> getMccInspections({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  });

  Future<Result<MccInspectionFormDataModel>> getInspectionFormData();

  Future<Result<MccInspectionFormDataModel>> getInspectionEditData(int id);

  Future<Result<Map<String, dynamic>>> createInspection({
    required int mccUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int mccUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> deleteInspection(int id);
}

class MccInspectionsDataSourceImpl implements MccInspectionsDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _inspectionsCacheKey = 'mcc_unit_inspections_cache';

  MccInspectionsDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<MccInspectionListResponseModel>> getMccInspections({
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
        ApiEndpoints.mccUnitInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];

        if (data is Map<String, dynamic>) {
          final model = MccInspectionListResponseModel.fromJson(data);
          _saveToCache(data);
          return Success(model);
        } else if (body['items'] is List) {
          final model = MccInspectionListResponseModel.fromJson(body);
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
        ServerFailure('Failed to load MCC unit inspections'),
      );
    } catch (e) {
      final cached = _getCachedInspections();
      if (cached != null) return Success(cached);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<MccInspectionFormDataModel>> getInspectionFormData() async {
    try {
      final res = await apiService.get(ApiEndpoints.mccUnitInspectionsCreate);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return Success(MccInspectionFormDataModel.fromJson(data));
        }
        return Success(MccInspectionFormDataModel.fromJson(body));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to fetch MCC inspection form data'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<MccInspectionFormDataModel>> getInspectionEditData(int id) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.mccUnitInspectionEdit(id),
      );
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        if (data is Map<String, dynamic>) {
          return Success(MccInspectionFormDataModel.fromJson(data));
        }
        return Success(MccInspectionFormDataModel.fromJson(body));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load MCC inspection edit data'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createInspection({
    required int mccUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) async {
    try {
      final fields = <String, String>{
        'mcc_unit_id': mccUnitId.toString(),
        'inspection_status': inspectionStatus,
        'inspection_date': inspectionDate,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      };

      final fileEntries = <MapEntry<String, File>>[];
      if (photo != null && photo.existsSync()) {
        fileEntries.add(MapEntry('photo', photo));
      }

      final res = await apiService.postMultipart(
        ApiEndpoints.mccUnitInspectionsCreate,
        fields: fields,
        fileEntries: fileEntries,
      );

      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int mccUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) async {
    try {
      final endpoint = ApiEndpoints.mccUnitInspectionUpdate(id);

      final fields = <String, dynamic>{
        'mcc_unit_id': mccUnitId.toString(),
        'inspection_status': inspectionStatus,
        'inspection_date': inspectionDate,
        if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      };

      if (photo != null && photo.existsSync()) {
        final stringFields = <String, String>{
          '_method': 'PUT',
        };
        fields.forEach((k, v) {
          if (v != null) stringFields[k] = v.toString();
        });

        final fileEntries = [MapEntry('photo', photo)];

        return await apiService.postMultipart(
          endpoint,
          fields: stringFields,
          fileEntries: fileEntries,
        );
      } else {
        final putRes = await apiService.put(endpoint, data: fields);
        if (putRes is Success<Map<String, dynamic>>) {
          return putRes;
        }

        final postFields = Map<String, dynamic>.from(fields);
        postFields['_method'] = 'PUT';
        return await apiService.post(endpoint, data: postFields);
      }
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteInspection(int id) async {
    try {
      final res = await apiService.delete(
        ApiEndpoints.mccUnitInspectionDelete(id),
      );
      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  void _saveToCache(Map<String, dynamic> data) {
    if (sharedPreferences == null) return;
    try {
      sharedPreferences!.setString(_inspectionsCacheKey, jsonEncode(data));
    } catch (_) {}
  }

  MccInspectionListResponseModel? _getCachedInspections() {
    if (sharedPreferences == null) return null;
    try {
      final str = sharedPreferences!.getString(_inspectionsCacheKey);
      if (str == null || str.isEmpty) return null;
      final map = jsonDecode(str) as Map<String, dynamic>;
      return MccInspectionListResponseModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }
}
