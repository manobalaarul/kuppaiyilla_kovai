import '../../../../core/network/result.dart';
import '../../data/models/config_model.dart';

abstract class ConfigRepository {
  Future<Result<AppConfigModel>> fetchAndCacheConfig({
    bool forceRefresh = false,
  });
  Future<AppConfigModel?> getCachedConfig();
  DateTime? getLastSyncedTime();

  // Dynamic cascading master endpoints
  Future<Result<List<MasterBlock>>> fetchBlocksForDistrict(String districtCode);
  Future<Result<List<MasterPanchayat>>> fetchPanchayatsForBlock(
    String blockCode,
  );

  // Dynamic unit endpoints
  Future<Result<List<ConfigProcessingUnit>>> fetchProcessingUnits({
    String? wasteType,
    String? unitType,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<List<ConfigMccUnit>>> fetchMccUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<List<ConfigCompostUnit>>> fetchCompostUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<List<ConfigShedUnit>>> fetchShedUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<List<ConfigPwmuUnit>>> fetchPwmuUnits({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });
}
