import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class LoadAttendanceDataRequested extends AttendanceEvent {
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;

  const LoadAttendanceDataRequested({
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
  });

  @override
  List<Object?> get props => [districtCode, blockCode, panchayatCode];
}

class SubmitAttendanceRequested extends AttendanceEvent {
  final List<dynamic> userIds;
  final File image;
  final String? latitude;
  final String? longitude;
  final String? remarks;

  const SubmitAttendanceRequested({
    required this.userIds,
    required this.image,
    this.latitude,
    this.longitude,
    this.remarks,
  });

  @override
  List<Object?> get props => [userIds, image, latitude, longitude, remarks];
}
