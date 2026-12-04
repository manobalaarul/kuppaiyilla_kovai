import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/mcc_operation_entity.dart';
import '../models/mcc_operation_model.dart';

abstract class MccOperationsDataSource {
  Future<Result<MccOperationsResultData>> getMccOperations({
    int page = 1,
    MccOperationFilter? filter,
  });

  Future<Result<Map<String, dynamic>>> createMccOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic mccId,
    dynamic shedUnitId,
    dynamic compostUnitId,
    required String machineDate,
    required double totalWeight,
    required double shedWeight,
    required double balanceWeight,
    int? pitNumber,
    double? pitWeightEntry,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  });

  Future<Result<Map<String, dynamic>>> confirmReceipt({
    required int operationId,
    required bool isReceived,
    String sourceType = 'compost',
  });
}

class MccOperationsDataSourceImpl implements MccOperationsDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _cacheKey = 'mcc_unit_operations_list_cache';

  MccOperationsDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<MccOperationsResultData>> getMccOperations({
    int page = 1,
    MccOperationFilter? filter,
  }) async {
    try {
      final queryParams = <String, String>{'page': page.toString()};
      if (filter != null) {
        queryParams.addAll(filter.toQueryParams());
      }

      final res = await apiService.get(
        ApiEndpoints.mccUnitOperations,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final dataObj = body['data'] is Map
            ? body['data'] as Map<String, dynamic>
            : body;

        final tableType = dataObj['table_type']?.toString() ?? 'processed';

        List<dynamic> rawList = [];
        if (dataObj['items'] is List) {
          rawList = dataObj['items'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        } else if (body['data'] is List) {
          rawList = body['data'] as List;
        }

        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(
              (e) => MccOperationModel.fromJson(e, defaultTableType: tableType),
            )
            .toList();

        final summary = MccOperationsSummary.fromJson(
          dataObj['summary'] is Map<String, dynamic>
              ? dataObj['summary'] as Map<String, dynamic>
              : null,
        );

        final pagination = dataObj['pagination'] is Map
            ? dataObj['pagination'] as Map
            : null;
        final total =
            int.tryParse(pagination?['total']?.toString() ?? '0') ??
            items.length;
        final currentP =
            int.tryParse(pagination?['current_page']?.toString() ?? '1') ?? 1;
        final lastP =
            int.tryParse(pagination?['last_page']?.toString() ?? '1') ?? 1;

        final resultData = MccOperationsResultData(
          items: items,
          summary: summary,
          tableType: tableType,
          total: total,
          currentPage: currentP,
          lastPage: lastP,
        );

        // Cache locally for offline availability
        if (sharedPreferences != null && items.isNotEmpty) {
          try {
            final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
            await sharedPreferences!.setString(_cacheKey, jsonStr);
          } catch (_) {}
        }

        return Success(resultData);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _loadFromCache();
        if (cached.items.isNotEmpty) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }

      return Success(_loadFromCache());
    } catch (e) {
      final cached = _loadFromCache();
      if (cached.items.isNotEmpty) {
        return Success(cached);
      }
      return FailureResult(ServerFailure('Failed to load MCC operations: $e'));
    }
  }

  MccOperationsResultData _loadFromCache() {
    try {
      final cachedStr = sharedPreferences?.getString(_cacheKey);
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final List<dynamic> list = jsonDecode(cachedStr);
        final items = list
            .whereType<Map<String, dynamic>>()
            .map((e) => MccOperationModel.fromJson(e))
            .toList();
        return MccOperationsResultData(items: items, total: items.length);
      }
    } catch (_) {}
    return const MccOperationsResultData(items: []);
  }

  @override
  Future<Result<Map<String, dynamic>>> createMccOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic mccId,
    dynamic shedUnitId,
    dynamic compostUnitId,
    required String machineDate,
    required double totalWeight,
    required double shedWeight,
    required double balanceWeight,
    int? pitNumber,
    double? pitWeightEntry,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  }) async {
    const endpoint = ApiEndpoints.mccUnitOperationsCreate;

    String formatNum(double val) =>
        val % 1 == 0 ? val.toInt().toString() : val.toString();

    final fields = <String, String>{
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'mcc_id': mccId.toString(),
      if (compostUnitId != null) 'compost_unit_id': compostUnitId.toString(),
      if (shedUnitId != null) 'shed_unit_id': shedUnitId.toString(),
      'machine_date': machineDate,
      'total_weight': formatNum(totalWeight),
      'shed_weight': formatNum(shedWeight),
      'balance_weight': formatNum(balanceWeight),
      if (pitNumber != null) 'pit_number': pitNumber.toString(),
      if (pitWeightEntry != null)
        'pit_weight_entry': formatNum(pitWeightEntry),
      if (remarks != null && remarks.trim().isNotEmpty)
        'remarks': remarks.trim(),
    };

    final fileEntries = <MapEntry<String, File>>[];
    for (int i = 0; i < photos.length; i++) {
      fileEntries.add(MapEntry('photos', photos[i]));
    }
    for (int i = 0; i < pitPhotos.length; i++) {
      fileEntries.add(MapEntry('pit_photos', pitPhotos[i]));
    }

    return apiService.postMultipart(
      endpoint,
      fields: fields,
      fileEntries: fileEntries,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> confirmReceipt({
    required int operationId,
    required bool isReceived,
    String sourceType = 'compost',
  }) async {
    final endpoint = ApiEndpoints.mccConfirmReceipt(operationId);
    final fields = <String, String>{
      'action': isReceived ? 'YES' : 'NO',
      'source_type': sourceType,
    };
    return apiService.postMultipart(endpoint, fields: fields);
  }
}
