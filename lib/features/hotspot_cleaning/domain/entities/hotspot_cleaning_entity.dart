import 'package:equatable/equatable.dart';

class HotspotCleaningEntity extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic hotspotId;
  final String hotspotCode;
  final String hotspotCleaned;
  final String cleaningDate;
  final dynamic cleanedBy;
  final String status;
  final String? totalWeightKg;
  final dynamic hotsportCollectionId;
  final List<String> teamMembersList;
  final String? remarks;
  final int teamMembers;
  final List<String> beforePhotos;
  final List<String> duringPhotos;
  final List<String> afterPhotos;
  final DateTime? createdAt;
  final String? locationName;
  final String? panchayatName;
  final String? driverName;
  final String? driverUsername;
  final String? operationTargetType;
  final dynamic compostUnitId;
  final dynamic shedUnitId;
  final dynamic dumpsiteId;

  const HotspotCleaningEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.hotspotId,
    required this.hotspotCode,
    required this.hotspotCleaned,
    required this.cleaningDate,
    required this.cleanedBy,
    required this.status,
    this.totalWeightKg,
    this.hotsportCollectionId,
    this.teamMembersList = const [],
    this.remarks,
    this.teamMembers = 1,
    this.beforePhotos = const [],
    this.duringPhotos = const [],
    this.afterPhotos = const [],
    this.createdAt,
    this.locationName,
    this.panchayatName,
    this.driverName,
    this.driverUsername,
    this.operationTargetType,
    this.compostUnitId,
    this.shedUnitId,
    this.dumpsiteId,
  });

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    hotspotId,
    hotspotCode,
    hotspotCleaned,
    cleaningDate,
    cleanedBy,
    status,
    totalWeightKg,
    hotsportCollectionId,
    teamMembersList,
    remarks,
    teamMembers,
    beforePhotos,
    duringPhotos,
    afterPhotos,
    createdAt,
    locationName,
    panchayatName,
    driverName,
    driverUsername,
    operationTargetType,
    compostUnitId,
    shedUnitId,
    dumpsiteId,
  ];
}
