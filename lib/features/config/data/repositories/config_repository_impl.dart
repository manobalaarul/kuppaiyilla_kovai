import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../../../core/storage/hive_storage_service.dart';
import '../../domain/repositories/config_repository.dart';
import '../models/config_model.dart';

class ConfigRepositoryImpl implements ConfigRepository {
  final ApiService apiService;
  final HiveStorageService hiveStorageService;

  ConfigRepositoryImpl({
    required this.apiService,
    required this.hiveStorageService,
  });

  @override
  Future<Result<AppConfigModel>> fetchAndCacheConfig({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await getCachedConfig();
      if (cached != null) {
        _refreshInBackground();
        return Success(cached);
      }
    }

    return _fetchFromApi();
  }

  Future<void> _refreshInBackground() async {
    try {
      await _fetchFromApi();
    } catch (_) {}
  }

  Future<Result<AppConfigModel>> _fetchFromApi() async {
    final result = await apiService.get(ApiEndpoints.config);

    if (result is Success<Map<String, dynamic>>) {
      final jsonMap = result.data;
      await hiveStorageService.saveConfig(jsonMap);

      try {
        final config = AppConfigModel.fromJson(jsonMap);
        return Success(config);
      } catch (e) {
        return FailureResult(ServerFailure('Failed to parse app config: $e'));
      }
    } else if (result is FailureResult<Map<String, dynamic>>) {
      final cached = await getCachedConfig();
      if (cached != null) {
        return Success(cached);
      }
      return FailureResult(result.failure);
    }

    return const FailureResult(
      ServerFailure('Unexpected response from config API'),
    );
  }

  @override
  Future<AppConfigModel?> getCachedConfig() async {
    final jsonMap = hiveStorageService.getCachedConfig();
    if (jsonMap != null) {
      try {
        return AppConfigModel.fromJson(jsonMap);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  DateTime? getLastSyncedTime() {
    return hiveStorageService.getLastSyncedTime();
  }

  @override
  Future<Result<List<MasterBlock>>> fetchBlocksForDistrict(
    String districtCode,
  ) async {
    try {
      final res = await apiService.get(ApiEndpoints.blocks(districtCode));
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is List) {
          final list = data
              .map((e) => MasterBlock.fromJson(e as Map<String, dynamic>))
              .toList();
          return Success(list);
        }
      }
    } catch (_) {}

    final cached = await getCachedConfig();
    if (cached != null) {
      final filtered = cached.blocks
          .where((b) => b.districtCode == districtCode)
          .toList();
      return Success(filtered);
    }

    return const Success([]);
  }

  @override
  Future<Result<List<MasterPanchayat>>> fetchPanchayatsForBlock(
    String blockCode,
  ) async {
    try {
      final res = await apiService.get(ApiEndpoints.panchayats(blockCode));
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is List) {
          final list = data
              .map((e) => MasterPanchayat.fromJson(e as Map<String, dynamic>))
              .toList();
          return Success(list);
        }
      }
    } catch (_) {}

    final cached = await getCachedConfig();
    if (cached != null) {
      final filtered = cached.panchayats
          .where((p) => p.blockCode == blockCode)
          .toList();
      return Success(filtered);
    }

    return const Success([]);
  }

  @override
  Future<Result<List<ConfigProcessingUnit>>> fetchProcessingUnits({
    String? wasteType,
    String? unitType,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    final queryParams = <String, String>{};
    if (wasteType != null && wasteType.isNotEmpty) {
      queryParams['waste_type'] = wasteType;
    }
    if (unitType != null && unitType.isNotEmpty) {
      queryParams['unit_type'] = unitType;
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

    try {
      final res = await apiService.get(
        ApiEndpoints.processingUnits,
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );

      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is List) {
          final list = data
              .map(
                (e) => ConfigProcessingUnit.fromJson(e as Map<String, dynamic>),
              )
              .toList();
          if (list.isNotEmpty || panchayatCode == null) {
            return Success(list);
          }
          // If empty for specific panchayat, fallback to block level
          final blockQueryParams = <String, String>{};
          if (wasteType != null && wasteType.isNotEmpty) {
            blockQueryParams['waste_type'] = wasteType;
          }
          if (districtCode != null && districtCode.isNotEmpty) {
            blockQueryParams['district_code'] = districtCode;
          }
          if (blockCode != null && blockCode.isNotEmpty) {
            blockQueryParams['block_code'] = blockCode;
          }
          final fallbackRes = await apiService.get(
            ApiEndpoints.processingUnits,
            queryParams: blockQueryParams,
          );
          if (fallbackRes is Success<Map<String, dynamic>>) {
            final fbData = fallbackRes.data['data'];
            if (fbData is List && fbData.isNotEmpty) {
              return Success(
                fbData
                    .map(
                      (e) => ConfigProcessingUnit.fromJson(
                        e as Map<String, dynamic>,
                      ),
                    )
                    .toList(),
              );
            }
          }
          return Success(list);
        }
      }
    } catch (_) {}

    final cached = await getCachedConfig();
    if (cached != null) {
      var filtered = cached.processingUnits;
      if (districtCode != null && districtCode.isNotEmpty) {
        filtered = filtered
            .where((u) => u.districtCode == districtCode)
            .toList();
      }
      if (blockCode != null && blockCode.isNotEmpty) {
        filtered = filtered.where((u) => u.blockCode == blockCode).toList();
      }
      if (panchayatCode != null && panchayatCode.isNotEmpty) {
        final pFiltered = filtered
            .where((u) => u.panchayatCode == panchayatCode)
            .toList();
        if (pFiltered.isNotEmpty) filtered = pFiltered;
      }
      if (wasteType != null && wasteType.isNotEmpty) {
        filtered = filtered
            .where((u) => u.wasteType == wasteType || u.wasteType == 'both')
            .toList();
      }
      return Success(filtered);
    }

    return const Success([]);
  }

  @override
  Future<Result<List<ConfigMccUnit>>> fetchMccUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    final queryParams = <String, String>{};
    if (districtCode != null && districtCode.isNotEmpty) {
      queryParams['district_code'] = districtCode;
    }
    if (blockCode != null && blockCode.isNotEmpty) {
      queryParams['block_code'] = blockCode;
    }
    if (panchayatCode != null && panchayatCode.isNotEmpty) {
      queryParams['panchayat_code'] = panchayatCode;
    }

    try {
      final res = await apiService.get(
        ApiEndpoints.unitsMcc,
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );

      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is List) {
          final list = data
              .map((e) => ConfigMccUnit.fromJson(e as Map<String, dynamic>))
              .toList();
          if (list.isNotEmpty || panchayatCode == null) {
            return Success(list);
          }
          // If empty for specific panchayat, fallback to block level
          final blockQueryParams = <String, String>{};
          if (districtCode != null && districtCode.isNotEmpty) {
            blockQueryParams['district_code'] = districtCode;
          }
          if (blockCode != null && blockCode.isNotEmpty) {
            blockQueryParams['block_code'] = blockCode;
          }
          final fallbackRes = await apiService.get(
            ApiEndpoints.unitsMcc,
            queryParams: blockQueryParams,
          );
          if (fallbackRes is Success<Map<String, dynamic>>) {
            final fbData = fallbackRes.data['data'];
            if (fbData is List && fbData.isNotEmpty) {
              return Success(
                fbData
                    .map(
                      (e) => ConfigMccUnit.fromJson(e as Map<String, dynamic>),
                    )
                    .toList(),
              );
            }
          }
          return Success(list);
        }
      }
    } catch (_) {}

    final cached = await getCachedConfig();
    if (cached != null) {
      var filtered = cached.mccUnits;
      if (districtCode != null && districtCode.isNotEmpty) {
        filtered = filtered
            .where((u) => u.districtCode == districtCode)
            .toList();
      }
      if (blockCode != null && blockCode.isNotEmpty) {
        filtered = filtered.where((u) => u.blockCode == blockCode).toList();
      }
      if (panchayatCode != null && panchayatCode.isNotEmpty) {
        final pFiltered = filtered
            .where((u) => u.panchayatCode == panchayatCode)
            .toList();
        if (pFiltered.isNotEmpty) filtered = pFiltered;
      }
      return Success(filtered);
    }

    return const Success([]);
  }

  @override
  Future<Result<List<ConfigCompostUnit>>> fetchCompostUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    final queryParams = <String, String>{};
    if (districtCode != null && districtCode.isNotEmpty) {
      queryParams['district_code'] = districtCode;
    }
    if (blockCode != null && blockCode.isNotEmpty) {
      queryParams['block_code'] = blockCode;
    }
    if (panchayatCode != null && panchayatCode.isNotEmpty) {
      queryParams['panchayat_code'] = panchayatCode;
    }

    try {
      final res = await apiService.get(
        ApiEndpoints.unitsCompost,
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );

      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is List) {
          final list = data
              .map((e) => ConfigCompostUnit.fromJson(e as Map<String, dynamic>))
              .toList();
          if (list.isNotEmpty || panchayatCode == null) {
            return Success(list);
          }
          // If empty for specific panchayat, fallback to block level
          final blockQueryParams = <String, String>{};
          if (districtCode != null && districtCode.isNotEmpty) {
            blockQueryParams['district_code'] = districtCode;
          }
          if (blockCode != null && blockCode.isNotEmpty) {
            blockQueryParams['block_code'] = blockCode;
          }
          final fallbackRes = await apiService.get(
            ApiEndpoints.unitsCompost,
            queryParams: blockQueryParams,
          );
          if (fallbackRes is Success<Map<String, dynamic>>) {
            final fbData = fallbackRes.data['data'];
            if (fbData is List && fbData.isNotEmpty) {
              return Success(
                fbData
                    .map(
                      (e) =>
                          ConfigCompostUnit.fromJson(e as Map<String, dynamic>),
                    )
                    .toList(),
              );
            }
          }
          return Success(list);
        }
      }
    } catch (_) {}

    final cached = await getCachedConfig();
    if (cached != null) {
      var filtered = cached.compostUnits;
      if (districtCode != null && districtCode.isNotEmpty) {
        filtered = filtered
            .where((u) => u.districtCode == districtCode)
            .toList();
      }
      if (blockCode != null && blockCode.isNotEmpty) {
        filtered = filtered.where((u) => u.blockCode == blockCode).toList();
      }
      if (panchayatCode != null && panchayatCode.isNotEmpty) {
        final pFiltered = filtered
            .where((u) => u.panchayatCode == panchayatCode)
            .toList();
        if (pFiltered.isNotEmpty) filtered = pFiltered;
      }
      return Success(filtered);
    }

    return const Success([]);
  }

  @override
  Future<Result<List<ConfigShedUnit>>> fetchShedUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    final queryParams = <String, String>{};
    if (districtCode != null && districtCode.isNotEmpty) {
      queryParams['district_code'] = districtCode;
    }
    if (blockCode != null && blockCode.isNotEmpty) {
      queryParams['block_code'] = blockCode;
    }
    if (panchayatCode != null && panchayatCode.isNotEmpty) {
      queryParams['panchayat_code'] = panchayatCode;
    }

    try {
      final res = await apiService.get(
        ApiEndpoints.unitsShed,
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );

      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is List) {
          final list = data
              .map((e) => ConfigShedUnit.fromJson(e as Map<String, dynamic>))
              .toList();
          if (list.isNotEmpty || panchayatCode == null) {
            return Success(list);
          }
          // If empty for specific panchayat, fallback to block level
          final blockQueryParams = <String, String>{};
          if (districtCode != null && districtCode.isNotEmpty) {
            blockQueryParams['district_code'] = districtCode;
          }
          if (blockCode != null && blockCode.isNotEmpty) {
            blockQueryParams['block_code'] = blockCode;
          }
          final fallbackRes = await apiService.get(
            ApiEndpoints.unitsShed,
            queryParams: blockQueryParams,
          );
          if (fallbackRes is Success<Map<String, dynamic>>) {
            final fbData = fallbackRes.data['data'];
            if (fbData is List && fbData.isNotEmpty) {
              return Success(
                fbData
                    .map(
                      (e) => ConfigShedUnit.fromJson(e as Map<String, dynamic>),
                    )
                    .toList(),
              );
            }
          }
          return Success(list);
        }
      }
    } catch (_) {}

    final cached = await getCachedConfig();
    if (cached != null) {
      var filtered = cached.scshUnits;
      if (districtCode != null && districtCode.isNotEmpty) {
        filtered = filtered
            .where((u) => u.districtCode == districtCode)
            .toList();
      }
      if (blockCode != null && blockCode.isNotEmpty) {
        filtered = filtered.where((u) => u.blockCode == blockCode).toList();
      }
      if (panchayatCode != null && panchayatCode.isNotEmpty) {
        final pFiltered = filtered
            .where((u) => u.panchayatCode == panchayatCode)
            .toList();
        if (pFiltered.isNotEmpty) filtered = pFiltered;
      }
      return Success(filtered);
    }

    return const Success([]);
  }

  @override
  Future<Result<List<ConfigPwmuUnit>>> fetchPwmuUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    final queryParams = <String, String>{};
    if (districtCode != null && districtCode.isNotEmpty) {
      queryParams['district_code'] = districtCode;
    }
    if (blockCode != null && blockCode.isNotEmpty) {
      queryParams['block_code'] = blockCode;
    }
    if (panchayatCode != null && panchayatCode.isNotEmpty) {
      queryParams['panchayat_code'] = panchayatCode;
    }

    try {
      final res = await apiService.get(
        ApiEndpoints.unitsPwmu,
        queryParams: queryParams.isNotEmpty ? queryParams : null,
      );

      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is List) {
          final list = data
              .map((e) => ConfigPwmuUnit.fromJson(e as Map<String, dynamic>))
              .toList();
          if (list.isNotEmpty || panchayatCode == null) {
            return Success(list);
          }
          // If empty for specific panchayat, fallback to block level
          final blockQueryParams = <String, String>{};
          if (districtCode != null && districtCode.isNotEmpty) {
            blockQueryParams['district_code'] = districtCode;
          }
          if (blockCode != null && blockCode.isNotEmpty) {
            blockQueryParams['block_code'] = blockCode;
          }
          final fallbackRes = await apiService.get(
            ApiEndpoints.unitsPwmu,
            queryParams: blockQueryParams,
          );
          if (fallbackRes is Success<Map<String, dynamic>>) {
            final fbData = fallbackRes.data['data'];
            if (fbData is List && fbData.isNotEmpty) {
              return Success(
                fbData
                    .map(
                      (e) => ConfigPwmuUnit.fromJson(e as Map<String, dynamic>),
                    )
                    .toList(),
              );
            }
          }
          return Success(list);
        }
      }
    } catch (_) {}

    final cached = await getCachedConfig();
    if (cached != null) {
      var filtered = cached.pwmuUnits;
      if (districtCode != null && districtCode.isNotEmpty) {
        filtered = filtered
            .where((u) => u.districtCode == districtCode)
            .toList();
      }
      if (blockCode != null && blockCode.isNotEmpty) {
        filtered = filtered.where((u) => u.blockCode == blockCode).toList();
      }
      if (panchayatCode != null && panchayatCode.isNotEmpty) {
        final pFiltered = filtered
            .where((u) => u.panchayatCode == panchayatCode)
            .toList();
        if (pFiltered.isNotEmpty) filtered = pFiltered;
      }
      return Success(filtered);
    }

    return const Success([]);
  }
}
