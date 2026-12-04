import 'package:equatable/equatable.dart';
import 'compost_operation_entity.dart';

class InspectionOfficerUser extends Equatable {
  final dynamic id;
  final String name;
  final String? email;
  final String? username;
  final String? mobile;
  final String? status;

  const InspectionOfficerUser({
    required this.id,
    required this.name,
    this.email,
    this.username,
    this.mobile,
    this.status,
  });

  factory InspectionOfficerUser.fromJson(Map<String, dynamic> json) {
    return InspectionOfficerUser(
      id: json['id'],
      name: (json['name'] ?? json['username'] ?? '').toString(),
      email: json['email']?.toString(),
      username: json['username']?.toString(),
      mobile: json['mobile']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (email != null) 'email': email,
    if (username != null) 'username': username,
    if (mobile != null) 'mobile': mobile,
    if (status != null) 'status': status,
  };

  @override
  List<Object?> get props => [id, name, email, username, mobile, status];
}

class CompostUnitInspectionEntity extends Equatable {
  final dynamic id;
  final dynamic operationId;
  final dynamic userId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? photoPath;
  final String? photoUrl;
  final String? remarks;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final CompostOperationEntity? operation;
  final InspectionOfficerUser? user;

  const CompostUnitInspectionEntity({
    required this.id,
    required this.operationId,
    this.userId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.photoPath,
    this.photoUrl,
    this.remarks,
    this.createdAt,
    this.updatedAt,
    this.operation,
    this.user,
  });

  String get formattedStatus {
    final s = inspectionStatus.replaceAll('_', ' ').trim();
    if (s.isEmpty) return 'Inspection Completed';
    return s.split(' ').where((w) => w.isNotEmpty).map((w) {
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join(' ');
  }

  String get formattedInspectionDate {
    if (inspectionDate.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(inspectionDate);
      return '${dt.day.toString().padLeft(2, '0')}-${_monthName(dt.month)}-${dt.year}';
    } catch (_) {
      return inspectionDate.split('T').first;
    }
  }

  static String _monthName(int month) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    if (month >= 1 && month <= 12) return m[month - 1];
    return month.toString();
  }

  @override
  List<Object?> get props => [
    id,
    operationId,
    userId,
    inspectionStatus,
    inspectionDate,
    photoPath,
    photoUrl,
    remarks,
    createdAt,
    updatedAt,
    operation,
    user,
  ];
}
