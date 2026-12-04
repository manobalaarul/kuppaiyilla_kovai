import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/attendance_entity.dart';

abstract class AttendanceRepository {
  Future<Result<AttendanceTodayData>> getTodayAttendance({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<AttendanceUsersData>> getAttendanceUsers({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<Map<String, dynamic>>> createAttendance({
    required List<dynamic> userIds,
    required File image,
    String? latitude,
    String? longitude,
    String? remarks,
  });
}
