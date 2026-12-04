import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class DumpsiteEvent extends Equatable {
  const DumpsiteEvent();

  @override
  List<Object?> get props => [];
}

class LoadDumpsiteCleaningsRequested extends DumpsiteEvent {
  final bool refresh;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final dynamic dumpsiteId;
  final String? status;

  const LoadDumpsiteCleaningsRequested({
    this.refresh = false,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.dumpsiteId,
    this.status,
  });

  @override
  List<Object?> get props => [
        refresh,
        districtCode,
        blockCode,
        panchayatCode,
        dumpsiteId,
        status,
      ];
}

class LoadDumpsitesRequested extends DumpsiteEvent {
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? habitationCode;

  const LoadDumpsitesRequested({
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.habitationCode,
  });

  @override
  List<Object?> get props => [
        districtCode,
        blockCode,
        panchayatCode,
        habitationCode,
      ];
}

class CreateDumpsiteCleaningRequested extends DumpsiteEvent {
  final dynamic dumpsiteId;
  final double lengthM;
  final double breadthM;
  final double heightM;
  final double? area;
  final double? volume;
  final String isCleaned;
  final String status;
  final String latitude;
  final String longitude;
  final int dumpsiteAgeMonths;
  final String totalWeightKg;
  final dynamic cleanedBy;
  final String? remarks;
  final List<File> beforePhotos;
  final List<File> duringPhotos;
  final List<File> afterPhotos;

  const CreateDumpsiteCleaningRequested({
    required this.dumpsiteId,
    required this.lengthM,
    required this.breadthM,
    required this.heightM,
    this.area,
    this.volume,
    required this.isCleaned,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.dumpsiteAgeMonths,
    required this.totalWeightKg,
    required this.cleanedBy,
    this.remarks,
    this.beforePhotos = const [],
    this.duringPhotos = const [],
    this.afterPhotos = const [],
  });

  @override
  List<Object?> get props => [
        dumpsiteId,
        lengthM,
        breadthM,
        heightM,
        isCleaned,
        status,
        latitude,
        longitude,
        dumpsiteAgeMonths,
        totalWeightKg,
        cleanedBy,
        remarks,
        beforePhotos,
        duringPhotos,
        afterPhotos,
      ];
}

class UpdateDumpsiteCleaningRequested extends DumpsiteEvent {
  final dynamic id;
  final dynamic dumpsiteId;
  final double lengthM;
  final double breadthM;
  final double heightM;
  final double? area;
  final double? volume;
  final String isCleaned;
  final String status;
  final String latitude;
  final String longitude;
  final int dumpsiteAgeMonths;
  final String totalWeightKg;
  final dynamic cleanedBy;
  final String? remarks;
  final List<File> beforePhotos;
  final List<File> duringPhotos;
  final List<File> afterPhotos;

  const UpdateDumpsiteCleaningRequested({
    required this.id,
    required this.dumpsiteId,
    required this.lengthM,
    required this.breadthM,
    required this.heightM,
    this.area,
    this.volume,
    required this.isCleaned,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.dumpsiteAgeMonths,
    required this.totalWeightKg,
    required this.cleanedBy,
    this.remarks,
    this.beforePhotos = const [],
    this.duringPhotos = const [],
    this.afterPhotos = const [],
  });

  @override
  List<Object?> get props => [
        id,
        dumpsiteId,
        lengthM,
        breadthM,
        heightM,
        isCleaned,
        status,
        latitude,
        longitude,
        dumpsiteAgeMonths,
        totalWeightKg,
        cleanedBy,
        remarks,
        beforePhotos,
        duringPhotos,
        afterPhotos,
      ];
}

class LoadDumpsiteInspectionsRequested extends DumpsiteEvent {
  final bool refresh;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final dynamic dumpsiteId;
  final String? status;

  const LoadDumpsiteInspectionsRequested({
    this.refresh = false,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.dumpsiteId,
    this.status,
  });

  @override
  List<Object?> get props => [
        refresh,
        districtCode,
        blockCode,
        panchayatCode,
        dumpsiteId,
        status,
      ];
}

class CreateDumpsiteInspectionRequested extends DumpsiteEvent {
  final dynamic dumpsiteId;
  final String inspectionStatus;
  final String inspectionDate;
  final String latitude;
  final String longitude;
  final String? remarks;
  final File? photo;

  const CreateDumpsiteInspectionRequested({
    required this.dumpsiteId,
    required this.inspectionStatus,
    required this.inspectionDate,
    required this.latitude,
    required this.longitude,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        dumpsiteId,
        inspectionStatus,
        inspectionDate,
        latitude,
        longitude,
        remarks,
        photo,
      ];
}

class UpdateDumpsiteInspectionRequested extends DumpsiteEvent {
  final dynamic id;
  final dynamic dumpsiteId;
  final String inspectionStatus;
  final String inspectionDate;
  final String latitude;
  final String longitude;
  final String? remarks;
  final File? photo;

  const UpdateDumpsiteInspectionRequested({
    required this.id,
    required this.dumpsiteId,
    required this.inspectionStatus,
    required this.inspectionDate,
    required this.latitude,
    required this.longitude,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        id,
        dumpsiteId,
        inspectionStatus,
        inspectionDate,
        latitude,
        longitude,
        remarks,
        photo,
      ];
}
