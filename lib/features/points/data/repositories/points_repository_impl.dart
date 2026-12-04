import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/points_entity.dart';
import '../../domain/repositories/points_repository.dart';
import '../datasources/points_datasource.dart';

class PointsRepositoryImpl implements PointsRepository {
  final PointsDataSource dataSource;

  PointsRepositoryImpl({required this.dataSource});

  @override
  Future<Result<PointsTodayStatus>> getTodayPoints() {
    return dataSource.getTodayPoints();
  }

  @override
  Future<Result<PointsSummaryData>> getPointsSummary() {
    return dataSource.getPointsSummary();
  }

  @override
  Future<Result<PointsHistoryData>> getPointsHistory({int page = 1}) {
    return dataSource.getPointsHistory(page: page);
  }

  @override
  Future<Result<PointLogEntity>> getPointDetail(dynamic id) {
    return dataSource.getPointDetail(id);
  }

  @override
  Future<Result<Map<String, dynamic>>> addPoints({
    String? latitude,
    String? longitude,
    String? remarks,
    String? attendanceDate,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    File? image,
  }) {
    return dataSource.addPoints(
      latitude: latitude,
      longitude: longitude,
      remarks: remarks,
      attendanceDate: attendanceDate,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      image: image,
    );
  }
}
