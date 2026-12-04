import 'package:equatable/equatable.dart';

class DumpsiteCleaningEntity extends Equatable {
  final dynamic id;
  final dynamic dumpsiteId;
  final String? dumpsiteName;
  final String? dumpsiteCode;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? habitationCode;
  final double? lengthM;
  final double? breadthM;
  final double? heightM;
  final String? dimensions;
  final double? totalAreaVolume;
  final double? volumeTons;
  final String isCleaned;
  final String status;
  final String? latitude;
  final String? longitude;
  final int? dumpsiteAgeMonths;
  final String? totalWeightKg;
  final dynamic cleanedBy;
  final String? cleanedByName;
  final String? cleaningDate;
  final String? remarks;
  final List<String> beforePhotos;
  final List<String> duringPhotos;
  final List<String> afterPhotos;
  final DateTime? createdAt;

  const DumpsiteCleaningEntity({
    required this.id,
    required this.dumpsiteId,
    this.dumpsiteName,
    this.dumpsiteCode,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.habitationCode,
    this.lengthM,
    this.breadthM,
    this.heightM,
    this.dimensions,
    this.totalAreaVolume,
    this.volumeTons,
    this.isCleaned = 'YES',
    this.status = 'completed',
    this.latitude,
    this.longitude,
    this.dumpsiteAgeMonths,
    this.totalWeightKg,
    this.cleanedBy,
    this.cleanedByName,
    this.cleaningDate,
    this.remarks,
    this.beforePhotos = const [],
    this.duringPhotos = const [],
    this.afterPhotos = const [],
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        dumpsiteId,
        dumpsiteName,
        dumpsiteCode,
        districtCode,
        blockCode,
        panchayatCode,
        habitationCode,
        lengthM,
        breadthM,
        heightM,
        dimensions,
        totalAreaVolume,
        volumeTons,
        isCleaned,
        status,
        latitude,
        longitude,
        dumpsiteAgeMonths,
        totalWeightKg,
        cleanedBy,
        cleanedByName,
        cleaningDate,
        remarks,
        beforePhotos,
        duringPhotos,
        afterPhotos,
        createdAt,
      ];
}
