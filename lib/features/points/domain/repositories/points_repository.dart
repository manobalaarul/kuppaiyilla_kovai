import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/points_entity.dart';

abstract class PointsRepository {
  Future<Result<PointsTodayStatus>> getTodayPoints();
  Future<Result<PointsSummaryData>> getPointsSummary();
  Future<Result<PointsHistoryData>> getPointsHistory({int page = 1});
  Future<Result<PointLogEntity>> getPointDetail(dynamic id);
  Future<Result<Map<String, dynamic>>> addPoints({
    String? latitude,
    String? longitude,
    String? remarks,
    String? attendanceDate,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    File? image,
  });
}
