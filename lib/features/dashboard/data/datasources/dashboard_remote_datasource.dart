import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../models/area_progress_model.dart';
import '../models/dashboard_summary_model.dart';

abstract class DashboardRemoteDataSource {
  Future<DashboardSummaryModel> getDashboardSummary();
  Future<List<AreaProgressModel>> getAreasProgress();
  Future<AreaProgressModel> recordCollection({
    required String areaName,
    required double additionalKg,
    String? proofPhotoPath,
  });
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiService apiService;
  final SharedPreferences sharedPreferences;

  static const String _areasKey = 'mcc_areas_progress_cache';
  static const String _summaryKey = 'mcc_dashboard_summary_cache';

  DashboardRemoteDataSourceImpl({
    required this.apiService,
    required this.sharedPreferences,
  });

  @override
  Future<DashboardSummaryModel> getDashboardSummary() async {
    final result = await apiService.get('/dashboard');

    if (result is Success<Map<String, dynamic>>) {
      final jsonMap = result.data;
      await sharedPreferences.setString(_summaryKey, jsonEncode(jsonMap));
      return DashboardSummaryModel.fromJson(jsonMap);
    }

    // Fallback to cache if network fails
    final cached = sharedPreferences.getString(_summaryKey);
    if (cached != null) {
      try {
        final map = jsonDecode(cached) as Map<String, dynamic>;
        return DashboardSummaryModel.fromJson(map);
      } catch (_) {}
    }

    if (result is FailureResult<Map<String, dynamic>>) {
      throw result.failure;
    }

    throw const ServerFailure('Unable to load dashboard data');
  }

  @override
  Future<List<AreaProgressModel>> getAreasProgress() async {
    await Future.delayed(const Duration(milliseconds: 400));
    final cached = sharedPreferences.getString(_areasKey);
    if (cached != null) {
      try {
        final List list = jsonDecode(cached);
        return list
            .map((e) => AreaProgressModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        return _defaultAreas();
      }
    }
    final initial = _defaultAreas();
    await _saveAreas(initial);
    return initial;
  }

  @override
  Future<AreaProgressModel> recordCollection({
    required String areaName,
    required double additionalKg,
    String? proofPhotoPath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final currentList = await getAreasProgress();
    final index = currentList.indexWhere((a) => a.areaName == areaName);

    if (index == -1) {
      throw const ValidationFailure('Selected area not found');
    }

    final target = currentList[index];
    final updated = AreaProgressModel(
      id: target.id,
      areaName: target.areaName,
      wardNo: target.wardNo,
      collectedKg: target.collectedKg + additionalKg,
      targetKg: target.targetKg,
      lastUpdated: DateTime.now(),
    );

    currentList[index] = updated;
    await _saveAreas(currentList);
    return updated;
  }

  Future<void> _saveAreas(List<AreaProgressModel> areas) async {
    final jsonList = areas.map((e) => e.toJson()).toList();
    await sharedPreferences.setString(_areasKey, jsonEncode(jsonList));
  }

  List<AreaProgressModel> _defaultAreas() {
    return [];
  }
}
