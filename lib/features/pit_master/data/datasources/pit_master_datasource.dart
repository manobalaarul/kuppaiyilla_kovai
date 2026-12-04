import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/pit_entity.dart';

abstract class PitMasterDataSource {
  Future<Result<List<PitEntity>>> getPits({
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
    int page = 1,
  });

  Future<Result<PitEntity>> getPitDetail(
    int pitId, {
    bool isVermicompost = false,
  });
}

class PitMasterDataSourceImpl implements PitMasterDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;

  static const String _cacheKey = 'pit_master_list_cache';
  static const String _vermiCacheKey = 'vermi_pit_master_list_cache';
  static String _detailCacheKey(int id) => 'pit_master_detail_$id';
  static String _vermiDetailCacheKey(int id) => 'vermi_pit_master_detail_$id';

  PitMasterDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
  });

  @override
  Future<Result<List<PitEntity>>> getPits({
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
    int page = 1,
  }) async {
    final useVermi = isVermicompost || vermicompostUnitId != null;

    try {
      final queryParams = <String, String>{'page': page.toString()};
      if (useVermi) {
        if (vermicompostUnitId != null) {
          queryParams['vermicompost_unit_id'] = vermicompostUnitId.toString();
          queryParams['unit_id'] = vermicompostUnitId.toString();
        }
      } else {
        if (mccUnitId != null) {
          queryParams['mcc_unit_id'] = mccUnitId.toString();
          queryParams['mcc_id'] = mccUnitId.toString();
        }
      }

      final endpoint = useVermi
          ? ApiEndpoints.vermicompostPitMaster
          : ApiEndpoints.pitMaster;

      final res = await apiService.get(
        endpoint,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List<dynamic> rawList = [];

        if (body['data'] is Map && body['data']['items'] is List) {
          rawList = body['data']['items'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        } else if (body['data'] is List) {
          rawList = body['data'] as List;
        }

        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => PitEntity.fromJson(e))
            .toList();

        // Cache in SharedPreferences
        if (sharedPreferences != null && items.isNotEmpty) {
          try {
            final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
            final baseKey = useVermi ? _vermiCacheKey : _cacheKey;
            await sharedPreferences!.setString(baseKey, jsonStr);
            final unitId = useVermi ? vermicompostUnitId : mccUnitId;
            if (unitId != null) {
              await sharedPreferences!
                  .setString('${baseKey}_$unitId', jsonStr);
            }
          } catch (_) {}
        }

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _loadFromCache(
          mccUnitId: mccUnitId,
          vermicompostUnitId: vermicompostUnitId,
          isVermicompost: useVermi,
        );
        if (cached.isNotEmpty) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }

      return Success(
        _loadFromCache(
          mccUnitId: mccUnitId,
          vermicompostUnitId: vermicompostUnitId,
          isVermicompost: useVermi,
        ),
      );
    } catch (e) {
      final cached = _loadFromCache(
        mccUnitId: mccUnitId,
        vermicompostUnitId: vermicompostUnitId,
        isVermicompost: useVermi,
      );
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      return FailureResult(ServerFailure('Failed to load pit master: $e'));
    }
  }

  @override
  Future<Result<PitEntity>> getPitDetail(
    int pitId, {
    bool isVermicompost = false,
  }) async {
    try {
      final endpoint = isVermicompost
          ? ApiEndpoints.vermicompostPitMasterDetail(pitId)
          : ApiEndpoints.pitMasterDetail(pitId);

      final res = await apiService.get(endpoint);

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final dataObj = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;

        final pit = PitEntity.fromJson(dataObj);

        // Cache detail
        if (sharedPreferences != null) {
          try {
            final cacheKey = isVermicompost
                ? _vermiDetailCacheKey(pitId)
                : _detailCacheKey(pitId);
            await sharedPreferences!.setString(
              cacheKey,
              jsonEncode(pit.toJson()),
            );
          } catch (_) {}
        }

        return Success(pit);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _loadDetailFromCache(pitId, isVermicompost: isVermicompost);
        if (cached != null) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }

      final cached = _loadDetailFromCache(pitId, isVermicompost: isVermicompost);
      if (cached != null) return Success(cached);
      return const FailureResult(ServerFailure('Pit details not found.'));
    } catch (e) {
      final cached = _loadDetailFromCache(pitId, isVermicompost: isVermicompost);
      if (cached != null) return Success(cached);
      return FailureResult(ServerFailure('Failed to fetch pit details: $e'));
    }
  }

  List<PitEntity> _loadFromCache({
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
  }) {
    try {
      final baseKey = isVermicompost ? _vermiCacheKey : _cacheKey;
      final unitId = isVermicompost ? vermicompostUnitId : mccUnitId;
      final key = unitId != null ? '${baseKey}_$unitId' : baseKey;
      var cachedStr = sharedPreferences?.getString(key);
      if (cachedStr == null || cachedStr.isEmpty) {
        cachedStr = sharedPreferences?.getString(baseKey);
      }
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final List<dynamic> list = jsonDecode(cachedStr);
        return list
            .whereType<Map<String, dynamic>>()
            .map((e) => PitEntity.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  PitEntity? _loadDetailFromCache(int pitId, {bool isVermicompost = false}) {
    try {
      final cacheKey = isVermicompost
          ? _vermiDetailCacheKey(pitId)
          : _detailCacheKey(pitId);
      final cachedStr = sharedPreferences?.getString(cacheKey);
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final map = jsonDecode(cachedStr) as Map<String, dynamic>;
        return PitEntity.fromJson(map);
      }
    } catch (_) {}
    return null;
  }
}
