import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/segregation_shed_inspection_entity.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';
import '../models/segregation_shed_inspection_model.dart';
import '../models/segregation_shed_operation_model.dart';

abstract class SegregationShedDataSource {
  Future<Result<SegregationShedListResult>> getSegregationShedOperations({
    int page = 1,
    SegregationShedFilter? filter,
  });

  Future<Result<SegregationShedFormData>> getCreateFormData();

  Future<Result<Map<String, dynamic>>> getEditFormData(int id);

  Future<Result<Map<String, dynamic>>> createSegregationShedOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String operationDate,
    required double totalWeight,
    dynamic shedUnitId,
    dynamic compostUnitId,
    dynamic compostOperationId,
    double wetWasteWeight = 0.0,
    double dryWasteWeight = 0.0,
    double plasticWasteWeight = 0.0,
    double sanitaryWasteWeight = 0.0,
    double electronicWasteWeight = 0.0,
    String activeMode = 'categorization',
    double plasticBottlesWeight = 0.0,
    double plasticCoversWeight = 0.0,
    double milkCoverWeight = 0.0,
    double cardBoardWeight = 0.0,
    double othersWeight = 0.0,
    dynamic mccUnitId,
    double mccWeight = 0.0,
    dynamic vermicompostUnitId,
    double vermicompostWeight = 0.0,
    dynamic pwmuId,
    double pwmuWeight = 0.0,
    dynamic otherUnitId,
    double otherWeight = 0.0,
    int? pitNumber,
    double? pitWeightEntry,
    dynamic workerId,
    String status = 'open',
    int operationalStatusId = 1,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  });

  Future<Result<Map<String, dynamic>>> updateSegregationShedOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    required String operationDate,
    required double totalWeight,
    dynamic shedUnitId,
    dynamic compostUnitId,
    dynamic compostOperationId,
    double wetWasteWeight = 0.0,
    double dryWasteWeight = 0.0,
    double plasticWasteWeight = 0.0,
    double sanitaryWasteWeight = 0.0,
    double electronicWasteWeight = 0.0,
    String activeMode = 'categorization',
    double plasticBottlesWeight = 0.0,
    double plasticCoversWeight = 0.0,
    double milkCoverWeight = 0.0,
    double cardBoardWeight = 0.0,
    double othersWeight = 0.0,
    dynamic mccUnitId,
    double mccWeight = 0.0,
    dynamic vermicompostUnitId,
    double vermicompostWeight = 0.0,
    dynamic pwmuId,
    double pwmuWeight = 0.0,
    dynamic otherUnitId,
    double otherWeight = 0.0,
    int? pitNumber,
    double? pitWeightEntry,
    dynamic workerId,
    String status = 'open',
    int operationalStatusId = 1,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  });

  Future<Result<Map<String, dynamic>>> deleteSegregationShedOperation(int id);

  Future<Result<List<SegregationShedInspectionEntity>>>
  getSegregationShedInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic segregationShedUnitId,
    dynamic operationId,
  });

  Future<Result<Map<String, dynamic>>> submitSegregationShedInspection({
    dynamic inspectionId,
    dynamic segregationShedUnitId,
    dynamic operationId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  });
}

class SegregationShedDataSourceImpl implements SegregationShedDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _cacheKey = 'mcc_segregation_shed_operations_cache';

  SegregationShedDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<SegregationShedListResult>> getSegregationShedOperations({
    int page = 1,
    SegregationShedFilter? filter,
  }) async {
    try {
      final queryParams = <String, String>{'page': page.toString()};
      if (filter != null) {
        queryParams.addAll(filter.toQueryParams());
      }

      final res = await apiService.get(
        ApiEndpoints.segregationShedUnitOperations,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final dataObj =
            body['data'] is Map ? body['data'] as Map<String, dynamic> : body;

        List rawList = [];
        if (dataObj['items'] is List) {
          rawList = dataObj['items'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        } else if (body['data'] is List) {
          rawList = body['data'] as List;
        }

        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => SegregationShedOperationModel.fromJson(e))
            .toList();

        final summary = SegregationShedSummary.fromJson(
          dataObj['summary'] is Map<String, dynamic>
              ? dataObj['summary'] as Map<String, dynamic>
              : (body['summary'] is Map<String, dynamic>
                  ? body['summary'] as Map<String, dynamic>
                  : null),
        );

        final pagination =
            dataObj['pagination'] is Map ? dataObj['pagination'] as Map : null;
        final total =
            int.tryParse(pagination?['total']?.toString() ?? '0') ?? items.length;
        final currentP =
            int.tryParse(pagination?['current_page']?.toString() ?? '1') ?? 1;
        final lastP =
            int.tryParse(pagination?['last_page']?.toString() ?? '1') ?? 1;

        if (sharedPreferences != null && items.isNotEmpty && page == 1) {
          try {
            final jsonList = items.map((e) => e.toJson()).toList();
            await sharedPreferences!.setString(_cacheKey, jsonEncode(jsonList));
          } catch (_) {}
        }

        return Success(
          SegregationShedListResult(
            items: items,
            summary: summary,
            total: total,
            currentPage: currentP,
            lastPage: lastP,
          ),
        );
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCached();
        if (cached.isNotEmpty) {
          return Success(SegregationShedListResult(items: cached));
        }
        return FailureResult(res.failure);
      }

      return Success(SegregationShedListResult(items: _getCached()));
    } catch (e) {
      final cached = _getCached();
      if (cached.isNotEmpty) {
        return Success(SegregationShedListResult(items: cached));
      }
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<SegregationShedFormData>> getCreateFormData() async {
    try {
      final res = await apiService.get(
        ApiEndpoints.segregationShedUnitOperationsCreate,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final dataObj =
            body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : body;
        return Success(SegregationShedFormData.fromJson(dataObj));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load form metadata'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getEditFormData(int id) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.segregationShedUnitOperationEdit(id),
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final dataObj =
            body['data'] is Map<String, dynamic> ? body['data'] as Map<String, dynamic> : body;
        return Success(dataObj);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load edit operation'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createSegregationShedOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String operationDate,
    required double totalWeight,
    dynamic shedUnitId,
    dynamic compostUnitId,
    dynamic compostOperationId,
    double wetWasteWeight = 0.0,
    double dryWasteWeight = 0.0,
    double plasticWasteWeight = 0.0,
    double sanitaryWasteWeight = 0.0,
    double electronicWasteWeight = 0.0,
    String activeMode = 'categorization',
    double plasticBottlesWeight = 0.0,
    double plasticCoversWeight = 0.0,
    double milkCoverWeight = 0.0,
    double cardBoardWeight = 0.0,
    double othersWeight = 0.0,
    dynamic mccUnitId,
    double mccWeight = 0.0,
    dynamic vermicompostUnitId,
    double vermicompostWeight = 0.0,
    dynamic pwmuId,
    double pwmuWeight = 0.0,
    dynamic otherUnitId,
    double otherWeight = 0.0,
    int? pitNumber,
    double? pitWeightEntry,
    dynamic workerId,
    String status = 'open',
    int operationalStatusId = 1,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  }) async {
    const endpoint = ApiEndpoints.segregationShedUnitOperationsCreate;

    final fields = <String, String>{
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'operation_date': operationDate,
      'total_weight': totalWeight.toStringAsFixed(2),
      if (shedUnitId != null) 'shed_unit_id': shedUnitId.toString(),
      if (compostUnitId != null) 'compost_unit_id': compostUnitId.toString(),
      if (compostOperationId != null)
        'compost_operation_id': compostOperationId.toString(),
      'wet_waste_weight': wetWasteWeight.toStringAsFixed(2),
      'dry_waste_weight': dryWasteWeight.toStringAsFixed(2),
      'plastic_waste_weight': plasticWasteWeight.toStringAsFixed(2),
      'sanitary_waste_weight': sanitaryWasteWeight.toStringAsFixed(2),
      'electronic_waste_weight': electronicWasteWeight.toStringAsFixed(2),
      'active_mode': activeMode,
      'plastic_bottles_weight': plasticBottlesWeight.toStringAsFixed(2),
      'plastic_covers_weight': plasticCoversWeight.toStringAsFixed(2),
      'milk_cover_weight': milkCoverWeight.toStringAsFixed(2),
      'card_board_weight': cardBoardWeight.toStringAsFixed(2),
      'others_weight': othersWeight.toStringAsFixed(2),
      if (mccUnitId != null) 'mcc_unit_id': mccUnitId.toString(),
      'mcc_weight': mccWeight.toStringAsFixed(2),
      if (vermicompostUnitId != null)
        'vermicompost_unit_id': vermicompostUnitId.toString(),
      'vermicompost_weight': vermicompostWeight.toStringAsFixed(2),
      if (pwmuId != null) 'pwmu_id': pwmuId.toString(),
      'pwmu_weight': pwmuWeight.toStringAsFixed(2),
      if (otherUnitId != null) 'other_unit_id': otherUnitId.toString(),
      'other_weight': otherWeight.toStringAsFixed(2),
      if (pitNumber != null) 'pit_number': pitNumber.toString(),
      if (pitWeightEntry != null)
        'pit_weight_entry': pitWeightEntry.toStringAsFixed(2),
      if (workerId != null) 'worker_id': workerId.toString(),
      'status': status,
      'operational_status_id': operationalStatusId.toString(),
      if (remarks != null && remarks.trim().isNotEmpty) 'remarks': remarks.trim(),
    };

    final fileEntries = <MapEntry<String, File>>[];
    for (final p in photos) {
      fileEntries.add(MapEntry('photos[]', p));
    }
    for (final p in pitPhotos) {
      fileEntries.add(MapEntry('pit_photos[]', p));
    }

    if (fileEntries.isNotEmpty) {
      return apiService.postMultipart(
        endpoint,
        fields: fields,
        fileEntries: fileEntries,
      );
    } else {
      return apiService.post(endpoint, data: fields);
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateSegregationShedOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    required String operationDate,
    required double totalWeight,
    dynamic shedUnitId,
    dynamic compostUnitId,
    dynamic compostOperationId,
    double wetWasteWeight = 0.0,
    double dryWasteWeight = 0.0,
    double plasticWasteWeight = 0.0,
    double sanitaryWasteWeight = 0.0,
    double electronicWasteWeight = 0.0,
    String activeMode = 'categorization',
    double plasticBottlesWeight = 0.0,
    double plasticCoversWeight = 0.0,
    double milkCoverWeight = 0.0,
    double cardBoardWeight = 0.0,
    double othersWeight = 0.0,
    dynamic mccUnitId,
    double mccWeight = 0.0,
    dynamic vermicompostUnitId,
    double vermicompostWeight = 0.0,
    dynamic pwmuId,
    double pwmuWeight = 0.0,
    dynamic otherUnitId,
    double otherWeight = 0.0,
    int? pitNumber,
    double? pitWeightEntry,
    dynamic workerId,
    String status = 'open',
    int operationalStatusId = 1,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  }) async {
    final endpoint = ApiEndpoints.segregationShedUnitOperationUpdate(id);

    final fields = <String, String>{
      if (districtCode != null) 'district_code': districtCode,
      if (blockCode != null) 'block_code': blockCode,
      if (panchayatCode != null) 'panchayat_code': panchayatCode,
      'operation_date': operationDate,
      'total_weight': totalWeight.toStringAsFixed(2),
      if (shedUnitId != null) 'shed_unit_id': shedUnitId.toString(),
      if (compostUnitId != null) 'compost_unit_id': compostUnitId.toString(),
      if (compostOperationId != null)
        'compost_operation_id': compostOperationId.toString(),
      'wet_waste_weight': wetWasteWeight.toStringAsFixed(2),
      'dry_waste_weight': dryWasteWeight.toStringAsFixed(2),
      'plastic_waste_weight': plasticWasteWeight.toStringAsFixed(2),
      'sanitary_waste_weight': sanitaryWasteWeight.toStringAsFixed(2),
      'electronic_waste_weight': electronicWasteWeight.toStringAsFixed(2),
      'active_mode': activeMode,
      'plastic_bottles_weight': plasticBottlesWeight.toStringAsFixed(2),
      'plastic_covers_weight': plasticCoversWeight.toStringAsFixed(2),
      'milk_cover_weight': milkCoverWeight.toStringAsFixed(2),
      'card_board_weight': cardBoardWeight.toStringAsFixed(2),
      'others_weight': othersWeight.toStringAsFixed(2),
      if (mccUnitId != null) 'mcc_unit_id': mccUnitId.toString(),
      'mcc_weight': mccWeight.toStringAsFixed(2),
      if (vermicompostUnitId != null)
        'vermicompost_unit_id': vermicompostUnitId.toString(),
      'vermicompost_weight': vermicompostWeight.toStringAsFixed(2),
      if (pwmuId != null) 'pwmu_id': pwmuId.toString(),
      'pwmu_weight': pwmuWeight.toStringAsFixed(2),
      if (otherUnitId != null) 'other_unit_id': otherUnitId.toString(),
      'other_weight': otherWeight.toStringAsFixed(2),
      if (pitNumber != null) 'pit_number': pitNumber.toString(),
      if (pitWeightEntry != null)
        'pit_weight_entry': pitWeightEntry.toStringAsFixed(2),
      if (workerId != null) 'worker_id': workerId.toString(),
      'status': status,
      'operational_status_id': operationalStatusId.toString(),
      if (remarks != null && remarks.trim().isNotEmpty) 'remarks': remarks.trim(),
    };

    final fileEntries = <MapEntry<String, File>>[];
    for (final p in photos) {
      fileEntries.add(MapEntry('photos[]', p));
    }
    for (final p in pitPhotos) {
      fileEntries.add(MapEntry('pit_photos[]', p));
    }

    if (fileEntries.isNotEmpty) {
      return apiService.postMultipart(
        endpoint,
        fields: {
          ...fields,
          '_method': 'PUT', // Laravel method spoofing for multipart PUT
        },
        fileEntries: fileEntries,
      );
    } else {
      return apiService.put(endpoint, data: fields);
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteSegregationShedOperation(int id) async {
    return apiService.delete(
      ApiEndpoints.segregationShedUnitOperationDelete(id),
    );
  }

  @override
  Future<Result<List<SegregationShedInspectionEntity>>>
  getSegregationShedInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic segregationShedUnitId,
    dynamic operationId,
  }) async {
    try {
      final queryParams = <String, String>{'page': page.toString()};
      if (districtCode != null && districtCode.isNotEmpty) {
        queryParams['district_code'] = districtCode;
      }
      if (blockCode != null && blockCode.isNotEmpty) {
        queryParams['block_code'] = blockCode;
      }
      if (panchayatCode != null && panchayatCode.isNotEmpty) {
        queryParams['panchayat_code'] = panchayatCode;
      }
      if (inspectionStatus != null && inspectionStatus.isNotEmpty) {
        queryParams['inspection_status'] = inspectionStatus;
      }
      if (fromDate != null && fromDate.isNotEmpty) {
        queryParams['from_date'] = fromDate;
      }
      if (toDate != null && toDate.isNotEmpty) {
        queryParams['to_date'] = toDate;
      }
      if (segregationShedUnitId != null &&
          segregationShedUnitId.toString().isNotEmpty) {
        queryParams['segregation_shed_unit_id'] =
            segregationShedUnitId.toString();
      }
      if (operationId != null && operationId.toString().isNotEmpty) {
        queryParams['operation_id'] = operationId.toString();
      }

      final res = await apiService.get(
        ApiEndpoints.segregationShedUnitInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final dataObj =
            body['data'] is Map ? body['data'] as Map<String, dynamic> : body;
        List rawList = [];
        if (dataObj['items'] is List) {
          rawList = dataObj['items'] as List;
        } else if (dataObj['inspections'] is List) {
          rawList = dataObj['inspections'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        } else if (body['data'] is List) {
          rawList = body['data'] as List;
        }

        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(SegregationShedInspectionModel.fromJson)
            .toList();
        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load segregation shed inspections'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> submitSegregationShedInspection({
    dynamic inspectionId,
    dynamic segregationShedUnitId,
    dynamic operationId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) async {
    final isEdit = inspectionId != null;
    final endpoint = isEdit
        ? ApiEndpoints.segregationShedUnitInspectionUpdate(inspectionId)
        : ApiEndpoints.segregationShedUnitInspections;

    final fields = <String, String>{
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      if (segregationShedUnitId != null &&
          segregationShedUnitId.toString().isNotEmpty)
        'segregation_shed_unit_id': segregationShedUnitId.toString(),
      if (operationId != null && operationId.toString().isNotEmpty)
        'operation_id': operationId.toString(),
      if (remarks != null && remarks.trim().isNotEmpty)
        'remarks': remarks.trim(),
      if (isEdit) '_method': 'PUT',
    };

    final fileEntries = <MapEntry<String, File>>[];
    if (photo != null && photo.existsSync()) {
      fileEntries.add(MapEntry('photo', photo));
    }

    if (fileEntries.isNotEmpty) {
      return apiService.postMultipart(
        endpoint,
        fields: fields,
        fileEntries: fileEntries,
      );
    }
    if (isEdit) {
      return apiService.put(endpoint, data: fields);
    }
    return apiService.post(endpoint, data: fields);
  }

  List<SegregationShedOperationModel> _getCached() {
    if (sharedPreferences == null) return [];
    try {
      final jsonStr = sharedPreferences!.getString(_cacheKey);
      if (jsonStr == null || jsonStr.isEmpty) return [];
      final list = jsonDecode(jsonStr) as List;
      return list
          .map((e) =>
              SegregationShedOperationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
