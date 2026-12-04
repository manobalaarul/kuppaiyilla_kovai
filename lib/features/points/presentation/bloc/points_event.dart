import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class PointsEvent extends Equatable {
  const PointsEvent();

  @override
  List<Object?> get props => [];
}

class LoadPointsOverviewRequested extends PointsEvent {
  const LoadPointsOverviewRequested();
}

class AddBonusPointsRequested extends PointsEvent {
  final String? latitude;
  final String? longitude;
  final String? remarks;
  final String? attendanceDate;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final File? image;

  const AddBonusPointsRequested({
    this.latitude,
    this.longitude,
    this.remarks,
    this.attendanceDate,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.image,
  });

  @override
  List<Object?> get props => [
        latitude,
        longitude,
        remarks,
        attendanceDate,
        districtCode,
        blockCode,
        panchayatCode,
        image,
      ];
}
