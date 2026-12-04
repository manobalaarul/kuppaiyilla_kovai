import '../../domain/entities/attendance_entity.dart';

class AttendanceRecordModel extends AttendanceRecordEntity {
  const AttendanceRecordModel({
    required super.id,
    required super.userId,
    required super.userName,
    super.username = '',
    super.attendanceDate,
    super.punchTime,
    super.status = 'present',
    super.statusLabel = 'Present',
    super.photoUrl,
    super.latitude,
    super.longitude,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.roleKey,
    super.remarks,
    super.isVerified = false,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRecordModel(
      id: json['id'],
      userId: json['user_id'],
      userName: (json['user_name'] ?? json['name'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      attendanceDate: json['attendance_date']?.toString(),
      punchTime: json['punch_time']?.toString(),
      status: (json['status'] ?? 'present').toString(),
      statusLabel: (json['status_label'] ?? 'Present').toString(),
      photoUrl: (json['photo_url'] ?? json['photo_path'])?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name']?.toString(),
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      roleKey: json['role_key']?.toString(),
      remarks: json['remarks']?.toString(),
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
    );
  }
}

class AttendanceUserModel extends AttendanceUserEntity {
  const AttendanceUserModel({
    required super.id,
    required super.name,
    super.username = '',
    super.mobile,
    super.roleKey,
    super.roleName,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.isMarkedToday = false,
  });

  factory AttendanceUserModel.fromJson(Map<String, dynamic> json) {
    return AttendanceUserModel(
      id: json['id'],
      name: (json['name'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      mobile: json['mobile']?.toString(),
      roleKey: json['role_key']?.toString(),
      roleName: json['role_name']?.toString(),
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name']?.toString(),
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      isMarkedToday:
          json['is_marked_today'] == true || json['is_marked_today'] == 1,
    );
  }
}

class AttendanceTodayModel extends AttendanceTodayData {
  const AttendanceTodayModel({
    super.attendanceDate = '',
    super.canRecordAttendance = true,
    super.total = 0,
    super.presentCount = 0,
    super.absentCount = 0,
    super.leaveCount = 0,
    super.records = const [],
  });

  factory AttendanceTodayModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? 0);

    final summary = json['today_summary'] is Map<String, dynamic>
        ? json['today_summary'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawRecords = (json['records'] as List?) ??
        (summary['records'] as List?) ??
        const [];

    return AttendanceTodayModel(
      attendanceDate: (json['attendance_date'] ?? '').toString(),
      canRecordAttendance: json['can_record_attendance'] != false,
      total: parseInt(summary['total'] ?? rawRecords.length),
      presentCount: parseInt(summary['present_count']),
      absentCount: parseInt(summary['absent_count']),
      leaveCount: parseInt(summary['leave_count']),
      records: rawRecords
          .whereType<Map<String, dynamic>>()
          .map(AttendanceRecordModel.fromJson)
          .toList(),
    );
  }
}

class AttendanceUsersModel extends AttendanceUsersData {
  const AttendanceUsersModel({
    super.attendanceDate = '',
    super.totalUsers = 0,
    super.markedTodayCount = 0,
    super.unmarkedTodayCount = 0,
    super.users = const [],
  });

  factory AttendanceUsersModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? 0);

    final rawUsers = (json['users'] as List?) ?? const [];

    return AttendanceUsersModel(
      attendanceDate: (json['attendance_date'] ?? '').toString(),
      totalUsers: parseInt(json['total_users'] ?? rawUsers.length),
      markedTodayCount: parseInt(json['marked_today_count']),
      unmarkedTodayCount: parseInt(json['unmarked_today_count']),
      users: rawUsers
          .whereType<Map<String, dynamic>>()
          .map(AttendanceUserModel.fromJson)
          .toList(),
    );
  }
}
