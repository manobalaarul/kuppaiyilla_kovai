import 'package:equatable/equatable.dart';

class DumpsiteEntity extends Equatable {
  final dynamic id;
  final String name;
  final String code;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? habitationCode;
  final String? habitationName;
  final String? streetName;
  final String? landmark;
  final bool isActive;
  final double? latitude;
  final double? longitude;
  final String? status;

  const DumpsiteEntity({
    required this.id,
    required this.name,
    required this.code,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.habitationCode,
    this.habitationName,
    this.streetName,
    this.landmark,
    this.isActive = true,
    this.latitude,
    this.longitude,
    this.status,
  });

  String get displayName => code.isNotEmpty ? '$code - $name' : name;

  String get detailsSummary {
    final parts = <String>[
      if (name.trim().isNotEmpty) name.trim(),
      if (streetName != null && streetName!.trim().isNotEmpty)
        streetName!.trim(),
      if (landmark != null && landmark!.trim().isNotEmpty) landmark!.trim(),
    ];
    return parts.join(' | ');
  }

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        districtCode,
        blockCode,
        panchayatCode,
        habitationCode,
        habitationName,
        streetName,
        landmark,
        isActive,
        latitude,
        longitude,
        status,
      ];
}
