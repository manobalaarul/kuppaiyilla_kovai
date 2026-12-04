import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/pwmu_form_data_model.dart';
import '../models/pwmu_operation_model.dart';

abstract class PwmuOperationsDataSource {
  Future<Result<List<PwmuOperationModel>>> getPwmuOperations({int page = 1});

  Future<Result<PwmuDropdownsModel>> getPwmuFormData();

  Future<Result<PwmuEditDataModel>> getPwmuEditData(int id);

  Future<Result<Map<String, dynamic>>> createPwmuOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String pwmuUnitId,
    required String operationDate,
    required String materialType,
    required double totalWeight,
    required double shedWeight,
    dynamic workerId,
    dynamic compostUnitId,
    required String status,
    String? remarks,
    double? balanceWeight,
    String? machineDate,
    List<File> photos = const [],
  });

  Future<Result<Map<String, dynamic>>> updatePwmuOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? pwmuUnitId,
    String? operationDate,
    String? machineDate,
    required String materialType,
    required double totalWeight,
    required double shedWeight,
    double? balanceWeight,
    dynamic workerId,
    dynamic compostUnitId,
    required String status,
    String? remarks,
    double? plasticOpeningStock,
    double? plasticCurrentStock,
    double? recycledOpeningStock,
    double? recycledCurrentStock,
    double? otherOpeningStock,
    double? otherCurrentStock,
    dynamic existingPhotos,
    List<File> photos = const [],
  });

  Future<Result<Map<String, dynamic>>> deletePwmuOperation(int id);
}

class PwmuOperationsDataSourceImpl implements PwmuOperationsDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _cacheKey = 'mcc_pwmu_operations_list_cache';

  PwmuOperationsDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<List<PwmuOperationModel>>> getPwmuOperations({
    int page = 1,
  }) async {
    try {
      final res = await apiService.get(ApiEndpoints.pwmuUnitOperations);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        if (body['data'] is Map<String, dynamic> &&
            (body['data'] as Map<String, dynamic>)['items'] is List) {
          rawList = (body['data'] as Map<String, dynamic>)['items'] as List;
        } else if (body['data'] is List) {
          rawList = body['data'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) => PwmuOperationModel.fromJson(e as Map<String, dynamic>))
            .toList();

        if (sharedPreferences != null && items.isNotEmpty && page == 1) {
          final jsonList = items.map((e) => e.toJson()).toList();
          await sharedPreferences!.setString(_cacheKey, jsonEncode(jsonList));
        }

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCached();
        if (cached.isNotEmpty) return Success(cached);
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load PWMU operations'),
      );
    } catch (e) {
      final cached = _getCached();
      if (cached.isNotEmpty) return Success(cached);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PwmuDropdownsModel>> getPwmuFormData() async {
    try {
      final res = await apiService.get(ApiEndpoints.pwmuUnitOperationsCreate);
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'] is Map<String, dynamic>
            ? res.data['data'] as Map<String, dynamic>
            : res.data;
        final dropMap = data['dropdowns'] is Map<String, dynamic>
            ? data['dropdowns'] as Map<String, dynamic>
            : data;
        return Success(PwmuDropdownsModel.fromJson(dropMap));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load PWMU form dropdowns'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<PwmuEditDataModel>> getPwmuEditData(int id) async {
    try {
      final res = await apiService.get(ApiEndpoints.pwmuUnitOperationEdit(id));
      if (res is Success<Map<String, dynamic>>) {
        return Success(PwmuEditDataModel.fromJson(res.data));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load PWMU operation details for edit'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createPwmuOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String pwmuUnitId,
    required String operationDate,
    required String materialType,
    required double totalWeight,
    required double shedWeight,
    dynamic workerId,
    dynamic compostUnitId,
    required String status,
    String? remarks,
    double? balanceWeight,
    String? machineDate,
    List<File> photos = const [],
  }) async {
    final fields = <String, String>{
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'pwmu_unit_id': pwmuUnitId,
      'operation_date': operationDate,
      'material_type': materialType,
      'total_weight': totalWeight.toString(),
      'shed_weight': shedWeight.toString(),
      if (workerId != null && workerId.toString().isNotEmpty)
        'worker_id': workerId.toString(),
      if (compostUnitId != null && compostUnitId.toString().isNotEmpty)
        'compost_unit_id': compostUnitId.toString(),
      'status': status,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      if (materialType.toLowerCase() == 'recycled') ...{
        if (balanceWeight != null) 'balance_weight': balanceWeight.toString(),
        if (machineDate != null && machineDate.isNotEmpty)
          'machine_date': machineDate,
      },
    };

    final fileEntries = <MapEntry<String, File>>[];
    for (int i = 0; i < photos.length; i++) {
      if (photos[i].existsSync()) {
        fileEntries.add(MapEntry('photos[]', photos[i]));
      }
    }

    try {
      final endpoint = ApiEndpoints.pwmuUnitOperationsCreate;
      return await apiService.postMultipart(
        endpoint,
        fields: fields,
        fileEntries: fileEntries,
      );
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  List<PwmuOperationModel> _getCached() {
    if (sharedPreferences == null) return [];
    final jsonStr = sharedPreferences!.getString(_cacheKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final list = jsonDecode(jsonStr) as List;
      return list
          .map((e) => PwmuOperationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updatePwmuOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? pwmuUnitId,
    String? operationDate,
    String? machineDate,
    required String materialType,
    required double totalWeight,
    required double shedWeight,
    double? balanceWeight,
    dynamic workerId,
    dynamic compostUnitId,
    required String status,
    String? remarks,
    double? plasticOpeningStock,
    double? plasticCurrentStock,
    double? recycledOpeningStock,
    double? recycledCurrentStock,
    double? otherOpeningStock,
    double? otherCurrentStock,
    dynamic existingPhotos,
    List<File> photos = const [],
  }) async {
    final endpoint = ApiEndpoints.pwmuUnitOperationUpdate(id);

    final fields = <String, dynamic>{
      if (districtCode != null && districtCode.isNotEmpty)
        'district_code': districtCode,
      if (blockCode != null && blockCode.isNotEmpty)
        'block_code': blockCode,
      if (panchayatCode != null && panchayatCode.isNotEmpty)
        'panchayat_code': panchayatCode,
      if (pwmuUnitId != null && pwmuUnitId.isNotEmpty)
        'pwmu_unit_id': pwmuUnitId,
      if (operationDate != null && operationDate.isNotEmpty)
        'operation_date': operationDate,
      'material_type': materialType,
      'shed_weight': shedWeight.toString(),
      'total_weight': totalWeight.toString(),
      if (workerId != null && workerId.toString().isNotEmpty)
        'worker_id': workerId.toString(),
      if (compostUnitId != null && compostUnitId.toString().isNotEmpty)
        'compost_unit_id': compostUnitId.toString(),
      'status': status,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      if (materialType.toLowerCase() == 'recycled') ...{
        if (balanceWeight != null) 'balance_weight': balanceWeight.toString(),
        if (machineDate != null && machineDate.isNotEmpty)
          'machine_date': machineDate,
      },
    };

    if (photos.isNotEmpty) {
      final stringFields = <String, String>{
        '_method': 'PUT',
      };
      fields.forEach((k, v) {
        if (v != null) stringFields[k] = v.toString();
      });

      final fileEntries = <MapEntry<String, File>>[];
      for (int i = 0; i < photos.length; i++) {
        if (photos[i].existsSync()) {
          fileEntries.add(MapEntry('photos[]', photos[i]));
        }
      }

      return apiService.postMultipart(
        endpoint,
        fields: stringFields,
        fileEntries: fileEntries,
      );
    } else {
      final putRes = await apiService.put(endpoint, data: fields);
      if (putRes is Success<Map<String, dynamic>>) {
        return putRes;
      } else {
        // Fallback for servers requiring _method PUT via POST
        final postBody = Map<String, dynamic>.from(fields);
        postBody['_method'] = 'PUT';
        return apiService.post(endpoint, data: postBody);
      }
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> deletePwmuOperation(int id) async {
    try {
      final endpoint = ApiEndpoints.pwmuUnitOperationDelete(id);
      return await apiService.delete(endpoint);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
