import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/compost_create_form_data_model.dart';
import '../models/compost_operation_model.dart';
import '../models/compost_unit_inspection_model.dart';

abstract class CompostOperationsDataSource {
  Future<Result<List<CompostOperationModel>>> getCompostOperations({
    int page = 1,
  });

  Future<Result<List<CompostUnitInspectionModel>>> getCompostUnitInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic operationId,
  });

  Future<Result<Map<String, dynamic>>> submitCompostUnitInspection({
    required dynamic operationId,
    dynamic inspectionId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  });

  Future<Result<CompostCreateFormDataModel>> getCompostCreateFormData();

  Future<Result<List<ProcessingUnitOptionModel>>> getMccUnits(
    String districtCode,
  );

  Future<Result<List<ProcessingUnitOptionModel>>> getPwmuUnits(
    String districtCode,
  );

  Future<Result<List<ProcessingUnitOptionModel>>> getSegregationUnits(
    String districtCode,
  );

  Future<Result<List<ProcessingUnitOptionModel>>> getVermicompostUnits(
    String districtCode,
  );

  Future<Result<List<ProcessingUnitOptionModel>>> getOtherUnits(
    String districtCode,
  );

  Future<Result<Map<String, dynamic>>> updateCompostOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic compostUnitId,
    required double wetWaste,
    required double dryWaste,
    required double plasticWaste,
    required double sanitaryWaste,
    required double electronicWaste,
    double? totalWeightKg,
    dynamic existingPhotos,
    dynamic mccUnitId,
    dynamic segregationUnitId,
    dynamic vermicompostUnitId,
    dynamic plasticUnitId,
    dynamic otherUnitId,
    double? mccWeight,
    double? segregationWeight,
    double? vermicompostWeight,
    double? plasticWeight,
    double? otherWeight,
    double? balanceWeight,
    String processingMode = 'direct',
    int? pitNumber,
    String? compostStartDate,
    int operationalStatusId = 1,
    dynamic dumpsiteId,
    double? dumpsiteWeight,
    String? remarks,
    String status = 'N',
    List<File> photos = const [],
  });

  Future<Result<Map<String, dynamic>>> deleteCompostOperation(int id);
}

class CompostOperationsDataSourceImpl implements CompostOperationsDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _cacheKey = 'mcc_compost_operations_list_cache';
  static const String _createFormCacheKey =
      'mcc_compost_create_form_data_cache';
  static const String _inspectionsCacheKey = 'mcc_compost_inspections_cache';

  CompostOperationsDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<List<CompostOperationModel>>> getCompostOperations({
    int page = 1,
  }) async {
    try {
      final res = await apiService.get(ApiEndpoints.compostUnitOperations);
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
            .map(
              (e) => CompostOperationModel.fromJson(e as Map<String, dynamic>),
            )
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
        ServerFailure('Failed to load compost unit operations'),
      );
    } catch (e) {
      final cached = _getCached();
      if (cached.isNotEmpty) return Success(cached);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  List<CompostOperationModel> _getCached() {
    if (sharedPreferences == null) return [];
    final jsonStr = sharedPreferences!.getString(_cacheKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final list = jsonDecode(jsonStr) as List;
      return list
          .map((e) => CompostOperationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<Result<List<ProcessingUnitOptionModel>>> _fetchUnits(
    String endpoint,
    String unitType,
  ) async {
    try {
      final res = await apiService.get(endpoint);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        if (body['data'] is List) {
          rawList = body['data'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map(
              (e) =>
                  ProcessingUnitOptionModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return FailureResult(ServerFailure('Failed to load $unitType'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<ProcessingUnitOptionModel>>> getMccUnits(
    String districtCode,
  ) async {
    return _fetchUnits(ApiEndpoints.mccUnits(districtCode), 'MCC units');
  }

  @override
  Future<Result<List<ProcessingUnitOptionModel>>> getPwmuUnits(
    String districtCode,
  ) async {
    return _fetchUnits(ApiEndpoints.pwmuUnits(districtCode), 'PWMU units');
  }

  @override
  Future<Result<List<ProcessingUnitOptionModel>>> getSegregationUnits(
    String districtCode,
  ) async {
    return _fetchUnits(
      ApiEndpoints.segregationUnits(districtCode),
      'Segregation units',
    );
  }

  @override
  Future<Result<List<ProcessingUnitOptionModel>>> getVermicompostUnits(
    String districtCode,
  ) async {
    return _fetchUnits(
      ApiEndpoints.vermicompostUnits(districtCode),
      'Vermicompost units',
    );
  }

  @override
  Future<Result<List<ProcessingUnitOptionModel>>> getOtherUnits(
    String districtCode,
  ) async {
    return _fetchUnits(ApiEndpoints.otherUnits(districtCode), 'Other units');
  }

  @override
  Future<Result<CompostCreateFormDataModel>> getCompostCreateFormData() async {
    try {
      final res = await apiService.get(ApiEndpoints.compostUnitOperationsCreate);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final model = CompostCreateFormDataModel.fromJson(body);

        if (sharedPreferences != null) {
          await sharedPreferences!.setString(
            _createFormCacheKey,
            jsonEncode(body),
          );
        }

        return Success(model);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCachedCreateFormData();
        if (cached != null) return Success(cached);
        return const Success(
          CompostCreateFormDataModel(
            wasteProcessingRules: CompostCreateFormDataModel.defaultRules,
          ),
        );
      }
      return const Success(
        CompostCreateFormDataModel(
          wasteProcessingRules: CompostCreateFormDataModel.defaultRules,
        ),
      );
    } catch (e) {
      final cached = _getCachedCreateFormData();
      if (cached != null) return Success(cached);
      return const Success(
        CompostCreateFormDataModel(
          wasteProcessingRules: CompostCreateFormDataModel.defaultRules,
        ),
      );
    }
  }

  CompostCreateFormDataModel? _getCachedCreateFormData() {
    if (sharedPreferences == null) return null;
    final jsonStr = sharedPreferences!.getString(_createFormCacheKey);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return CompostCreateFormDataModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateCompostOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic compostUnitId,
    required double wetWaste,
    required double dryWaste,
    required double plasticWaste,
    required double sanitaryWaste,
    required double electronicWaste,
    double? totalWeightKg,
    dynamic existingPhotos,
    dynamic mccUnitId,
    dynamic segregationUnitId,
    dynamic vermicompostUnitId,
    dynamic plasticUnitId,
    dynamic otherUnitId,
    double? mccWeight,
    double? segregationWeight,
    double? vermicompostWeight,
    double? plasticWeight,
    double? otherWeight,
    double? balanceWeight,
    String processingMode = 'direct',
    int? pitNumber,
    String? compostStartDate,
    int operationalStatusId = 1,
    dynamic dumpsiteId,
    double? dumpsiteWeight,
    String? remarks,
    String status = 'N',
    List<File> photos = const [],
  }) async {
    final endpoint = ApiEndpoints.compostUnitOperationUpdate(id);

    String fmtNum(num val) =>
        val % 1 == 0 ? val.toInt().toString() : val.toString();

    final fields = <String, String>{
      if (districtCode != null && districtCode.isNotEmpty)
        'district_code': districtCode,
      if (blockCode != null && blockCode.isNotEmpty)
        'block_code': blockCode,
      if (panchayatCode != null && panchayatCode.isNotEmpty)
        'panchayat_code': panchayatCode,
      if (compostUnitId != null)
        'compost_unit_id': compostUnitId.toString(),
      'wet_waste_received': fmtNum(wetWaste),
      'dry_waste_received': fmtNum(dryWaste),
      'plastic_waste_received': fmtNum(plasticWaste),
      'sanitary_waste_received': fmtNum(sanitaryWaste),
      'electronic_waste_received': fmtNum(electronicWaste),
      'total_weight_kg': fmtNum(
        totalWeightKg ??
            (wetWaste +
                dryWaste +
                plasticWaste +
                sanitaryWaste +
                electronicWaste),
      ),
      'remarks': remarks ?? '',
      'status': status,
      'operational_status_id': operationalStatusId.toString(),
      'processing_mode': processingMode,
      if (pitNumber != null) 'pit_number': pitNumber.toString(),
      if (compostStartDate != null && compostStartDate.isNotEmpty)
        'compost_start_date': compostStartDate,
      if (dumpsiteId != null) 'dumpsite_id': dumpsiteId.toString(),
      if (dumpsiteWeight != null) 'dumpsite_weight': fmtNum(dumpsiteWeight),
      'existing_photos': existingPhotos != null
          ? existingPhotos.toString()
          : '1',
      'mcc_unit_id': mccUnitId?.toString() ?? '',
      'segregation_unit_id': segregationUnitId?.toString() ?? '',
      'vermicompost_unit_id': vermicompostUnitId?.toString() ?? '',
      'plastic_unit_id': plasticUnitId?.toString() ?? '',
      'other_unit_id': otherUnitId?.toString() ?? '',
      'mcc_weight': fmtNum(mccWeight ?? 0.0),
      'segregation_weight': fmtNum(segregationWeight ?? 0.0),
      'vermicompost_weight': fmtNum(vermicompostWeight ?? 0.0),
      'plastic_weight': fmtNum(plasticWeight ?? 0.0),
      'other_weight': fmtNum(otherWeight ?? 0.0),
      'balance_weight': fmtNum(balanceWeight ?? 0.0),
      '_method': 'PUT', // For multipart PHP/Laravel handling
    };

    if (photos.isNotEmpty) {
      final fileEntries = <MapEntry<String, File>>[];
      for (int i = 0; i < photos.length; i++) {
        fileEntries.add(MapEntry('photos[$i]', photos[i]));
      }

      return apiService.postMultipart(
        endpoint,
        fields: fields,
        fileEntries: fileEntries,
      );
    } else {
      // In Postman this is sent as form-data fields with _method: PUT
      final multipartRes = await apiService.postMultipart(
        endpoint,
        fields: fields,
      );
      if (multipartRes is Success<Map<String, dynamic>>) {
        return multipartRes;
      }

      final jsonBody = <String, dynamic>{
        if (districtCode != null && districtCode.isNotEmpty)
          'district_code': districtCode,
        if (blockCode != null && blockCode.isNotEmpty)
          'block_code': blockCode,
        if (panchayatCode != null && panchayatCode.isNotEmpty)
          'panchayat_code': panchayatCode,
        if (compostUnitId != null)
          'compost_unit_id': compostUnitId,
        'wet_waste_received': wetWaste,
        'dry_waste_received': dryWaste,
        'plastic_waste_received': plasticWaste,
        'sanitary_waste_received': sanitaryWaste,
        'electronic_waste_received': electronicWaste,
        'total_weight_kg': totalWeightKg ??
            (wetWaste +
                dryWaste +
                plasticWaste +
                sanitaryWaste +
                electronicWaste),
        'status': status,
        'existing_photos': existingPhotos ?? 1,
        'mcc_unit_id': mccUnitId,
        'segregation_unit_id': segregationUnitId,
        'vermicompost_unit_id': vermicompostUnitId,
        'plastic_unit_id': plasticUnitId,
        'other_unit_id': otherUnitId,
        'mcc_weight': mccWeight ?? 0.0,
        'segregation_weight': segregationWeight ?? 0.0,
        'vermicompost_weight': vermicompostWeight ?? 0.0,
        'plastic_weight': plasticWeight ?? 0.0,
        'other_weight': otherWeight ?? 0.0,
        'balance_weight': balanceWeight ?? 0.0,
        'operational_status_id': operationalStatusId,
        'processing_mode': processingMode,
        if (pitNumber != null) 'pit_number': pitNumber,
        if (compostStartDate != null && compostStartDate.isNotEmpty)
          'compost_start_date': compostStartDate,
        if (dumpsiteId != null) 'dumpsite_id': dumpsiteId,
        if (dumpsiteWeight != null) 'dumpsite_weight': dumpsiteWeight,
        'remarks': (remarks != null && remarks.isNotEmpty) ? remarks : null,
        'photos': [],
        '_method': 'PUT',
      };

      // Try PUT first, then POST if method not allowed
      final putRes = await apiService.put(endpoint, data: jsonBody);
      if (putRes is Success<Map<String, dynamic>>) {
        return putRes;
      } else {
        return apiService.post(endpoint, data: jsonBody);
      }
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteCompostOperation(int id) async {
    try {
      final endpoint = ApiEndpoints.compostUnitOperationDelete(id);
      return await apiService.delete(endpoint);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<CompostUnitInspectionModel>>> getCompostUnitInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic operationId,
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
        if (inspectionStatus != null && inspectionStatus.isNotEmpty)
          'inspection_status': inspectionStatus,
        if (fromDate != null && fromDate.isNotEmpty) 'from_date': fromDate,
        if (toDate != null && toDate.isNotEmpty) 'to_date': toDate,
        if (operationId != null && operationId.toString().isNotEmpty)
          'operation_id': operationId.toString(),
      };

      final res = await apiService.get(
        ApiEndpoints.compostUnitInspections,
        queryParams: queryParams,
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
            .map((e) =>
                CompostUnitInspectionModel.fromJson(e as Map<String, dynamic>))
            .toList();

        if (page == 1 && queryParams.length <= 2) {
          _saveInspectionsToCache(rawList);
        }

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCachedInspections();
        if (cached.isNotEmpty) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load compost unit inspections'),
      );
    } catch (e) {
      final cached = _getCachedInspections();
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> submitCompostUnitInspection({
    required dynamic operationId,
    dynamic inspectionId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  }) async {
    final fields = <String, String>{
      'operation_id': operationId.toString(),
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      'return_to': returnTo,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final files = <String, File?>{
      if (photo != null && photo.existsSync()) 'photo': photo,
    };

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.compostUnitInspectionCreate,
        fields: fields,
        files: files,
      );

      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  void _saveInspectionsToCache(List rawList) {
    if (sharedPreferences == null) return;
    try {
      sharedPreferences!.setString(_inspectionsCacheKey, jsonEncode(rawList));
    } catch (_) {}
  }

  List<CompostUnitInspectionModel> _getCachedInspections() {
    if (sharedPreferences == null) return [];
    final cached = sharedPreferences!.getString(_inspectionsCacheKey);
    if (cached != null && cached.isNotEmpty) {
      try {
        final raw = jsonDecode(cached);
        if (raw is List) {
          return raw
              .map((e) =>
                  CompostUnitInspectionModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    }
    return [];
  }
}
