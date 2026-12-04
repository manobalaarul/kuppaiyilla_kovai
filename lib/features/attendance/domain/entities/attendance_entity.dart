import 'package:equatable/equatable.dart';

class AttendanceRecordEntity extends Equatable {
  final dynamic id;
  final dynamic userId;
  final String userName;
  final String username;
  final String? attendanceDate;
  final String? punchTime;
  final String status;
  final String statusLabel;
  final String? photoUrl;
  final String? latitude;
  final String? longitude;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final String? roleKey;
  final String? remarks;
  final bool isVerified;

  const AttendanceRecordEntity({
    required this.id,
    required this.userId,
    required this.userName,
    this.username = '',
    this.attendanceDate,
    this.punchTime,
    this.status = 'present',
    this.statusLabel = 'Present',
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.roleKey,
    this.remarks,
    this.isVerified = false,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        username,
        attendanceDate,
        punchTime,
        status,
        statusLabel,
        photoUrl,
        latitude,
        longitude,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
        roleKey,
        remarks,
        isVerified,
      ];
}

class AttendanceUserEntity extends Equatable {
  final dynamic id;
  final String name;
  final String username;
  final String? mobile;
  final String? roleKey;
  final String? roleName;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final bool isMarkedToday;

  const AttendanceUserEntity({
    required this.id,
    required this.name,
    this.username = '',
    this.mobile,
    this.roleKey,
    this.roleName,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.isMarkedToday = false,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        username,
        mobile,
        roleKey,
        roleName,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
        isMarkedToday,
      ];
}

class AttendanceTodayData extends Equatable {
  final String attendanceDate;
  final bool canRecordAttendance;
  final int total;
  final int presentCount;
  final int absentCount;
  final int leaveCount;
  final List<AttendanceRecordEntity> records;

  const AttendanceTodayData({
    this.attendanceDate = '',
    this.canRecordAttendance = true,
    this.total = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.leaveCount = 0,
    this.records = const [],
  });

  @override
  List<Object?> get props => [
        attendanceDate,
        canRecordAttendance,
        total,
        presentCount,
        absentCount,
        leaveCount,
        records,
      ];
}

class AttendanceUsersData extends Equatable {
  final String attendanceDate;
  final int totalUsers;
  final int markedTodayCount;
  final int unmarkedTodayCount;
  final List<AttendanceUserEntity> users;

  const AttendanceUsersData({
    this.attendanceDate = '',
    this.totalUsers = 0,
    this.markedTodayCount = 0,
    this.unmarkedTodayCount = 0,
    this.users = const [],
  });

  @override
  List<Object?> get props => [
        attendanceDate,
        totalUsers,
        markedTodayCount,
        unmarkedTodayCount,
        users,
      ];
}
