import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceDataSource dataSource;

  AttendanceRepositoryImpl({required this.dataSource});

  @override
  Future<Result<AttendanceTodayData>> getTodayAttendance({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) {
    return dataSource.getTodayAttendance(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
    );
  }

  @override
  Future<Result<AttendanceUsersData>> getAttendanceUsers({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) {
    return dataSource.getAttendanceUsers(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> createAttendance({
    required List<dynamic> userIds,
    required File image,
    String? latitude,
    String? longitude,
    String? remarks,
  }) {
    return dataSource.createAttendance(
      userIds: userIds,
      image: image,
      latitude: latitude,
      longitude: longitude,
      remarks: remarks,
    );
  }
}
