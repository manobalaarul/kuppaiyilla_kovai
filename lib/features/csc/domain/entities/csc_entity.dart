import 'package:equatable/equatable.dart';

class CscEntity extends Equatable {
  final dynamic id;
  final dynamic masterCscId;
  final dynamic cscId;
  final String cscCode;
  final String cscName;
  final String? districtCode;
  final String? blockCode;
  final String? address;
  final String? inchargeName;
  final String? inchargePhone;
  final bool isActive;
  final dynamic workerId;
  final DateTime? inspectionDate;
  final String? photoBefore;
  final String? photoAfter;
  final String? photoComplete;
  final String? latitude;
  final String? longitude;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CscEntity({
    required this.id,
    this.masterCscId,
    this.cscId,
    required this.cscCode,
    required this.cscName,
    this.districtCode,
    this.blockCode,
    this.address,
    this.inchargeName,
    this.inchargePhone,
    required this.isActive,
    this.workerId,
    this.inspectionDate,
    this.photoBefore,
    this.photoAfter,
    this.photoComplete,
    this.latitude,
    this.longitude,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    masterCscId,
    cscId,
    cscCode,
    cscName,
    districtCode,
    blockCode,
    address,
    inchargeName,
    inchargePhone,
    isActive,
    workerId,
    inspectionDate,
    photoBefore,
    photoAfter,
    photoComplete,
    latitude,
    longitude,
    createdAt,
    updatedAt,
  ];
}
