import 'package:equatable/equatable.dart';
import 'door_to_door_entity.dart';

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

class DoorToDoorInspectionEntity extends Equatable {
  final dynamic id;
  final dynamic collectionId;
  final dynamic userId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? photoPath;
  final String? photoUrl;
  final String? remarks;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? habitationCode;
  final String? streetCode;
  final DoorToDoorEntity? collection;
  final InspectionOfficerUser? user;

  const DoorToDoorInspectionEntity({
    required this.id,
    required this.collectionId,
    this.userId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.photoPath,
    this.photoUrl,
    this.remarks,
    this.createdAt,
    this.updatedAt,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.habitationCode,
    this.streetCode,
    this.collection,
    this.user,
  });

  String get formattedStatus {
    final s = inspectionStatus.replaceAll('_', ' ');
    if (s.isEmpty) return s;
    return s.split(' ').map((w) {
      if (w.isEmpty) return w;
      return w[0].toUpperCase() + w.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  List<Object?> get props => [
    id,
    collectionId,
    userId,
    inspectionStatus,
    inspectionDate,
    photoPath,
    photoUrl,
    remarks,
    createdAt,
    updatedAt,
    collection,
    user,
  ];
}

class DoorToDoorInspectionFormData extends Equatable {
  final dynamic id;
  final String vehicleNumber;
  final String collectionDate;
  final String collectionDateFormatted;
  final dynamic weight;
  final String weightFormatted;
  final String? driverNames;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final String? habitationCode;
  final String? habitationName;
  final String? streetCode;
  final String? streetName;
  final String? photoUrl;
  final List<String> photoUrls;
  final bool hasPhotos;
  final String? status;
  final dynamic operationalStatusId;
  final String? operationalStatusName;
  final String? displayName;

  const DoorToDoorInspectionFormData({
    required this.id,
    required this.vehicleNumber,
    required this.collectionDate,
    required this.collectionDateFormatted,
    required this.weight,
    required this.weightFormatted,
    this.driverNames,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.habitationCode,
    this.habitationName,
    this.streetCode,
    this.streetName,
    this.photoUrl,
    this.photoUrls = const [],
    this.hasPhotos = false,
    this.status,
    this.operationalStatusId,
    this.operationalStatusName,
    this.displayName,
  });

  @override
  List<Object?> get props => [
    id,
    vehicleNumber,
    collectionDate,
    collectionDateFormatted,
    weight,
    weightFormatted,
    driverNames,
    districtCode,
    districtName,
    blockCode,
    blockName,
    panchayatCode,
    panchayatName,
    habitationCode,
    habitationName,
    streetCode,
    streetName,
    photoUrl,
    photoUrls,
    hasPhotos,
    status,
    operationalStatusId,
    operationalStatusName,
    displayName,
  ];
}

